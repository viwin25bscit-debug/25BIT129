import 'package:material_ui/material_ui.dart';

import '../core/constants/community_sample_data.dart';
import '../core/theme/app_theme.dart';
import '../models/community_models.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';

/// Displays upcoming, ongoing, and completed plantation events with search and status filters.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<PlantingEvent> _events = List.of(CommunitySampleData.events);
  EventStatus? _selectedStatus;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedStatus = null;
    });
  }

  void _toggleJoin(String id) {
    setState(() {
      _events = [
        for (final event in _events)
          if (event.id == id && event.status != EventStatus.completed)
            event.copyWith(
              isJoined: !event.isJoined,
              volunteersCount: event.isJoined
                  ? event.volunteersCount - 1
                  : event.volunteersCount + 1,
            )
          else
            event,
      ];
    });
  }

  List<PlantingEvent> get _filteredEvents {
    final query = _query.trim().toLowerCase();
    return _events.where((event) {
      if (_selectedStatus != null && event.status != _selectedStatus) {
        return false;
      }
      if (query.isEmpty) return true;
      return event.title.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query);
    }).toList();
  }

  int _countByStatus(EventStatus status) =>
      _events.where((event) => event.status == status).length;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredEvents;

    return Scaffold(
      appBar: AppBar(title: const Text('Plantation Events')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Upcoming',
                  value: '${_countByStatus(EventStatus.upcoming)}',
                  icon: Icons.event_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Ongoing',
                  value: '${_countByStatus(EventStatus.ongoing)}',
                  icon: Icons.play_circle_outline_rounded,
                  accentColor: AppTheme.leafGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Completed',
                  value: '${_countByStatus(EventStatus.completed)}',
                  icon: Icons.check_circle_outline_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search events or locations...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text('All (${_events.length})'),
                    selected: _selectedStatus == null,
                    onSelected: (_) => setState(() => _selectedStatus = null),
                  ),
                ),
                for (final status in EventStatus.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text('${status.label} (${_countByStatus(status)})'),
                      selected: _selectedStatus == status,
                      onSelected: (selected) {
                        setState(() {
                          _selectedStatus = selected ? status : null;
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${filtered.length} ${filtered.length == 1 ? 'event' : 'events'}',
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: EmptyState(
                icon: Icons.event_busy_outlined,
                title: 'No matching events',
                message: 'Try another search term or clear your status filter.',
                actionLabel: 'Reset filters',
                onAction: _resetFilters,
              ),
            )
          else
            for (final event in filtered) ...[
              _EventCard(
                event: event,
                onToggleJoin: () => _toggleJoin(event.id),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.onToggleJoin,
  });

  final PlantingEvent event;
  final VoidCallback onToggleJoin;

  Color _statusColor(EventStatus status, ColorScheme scheme) {
    switch (status) {
      case EventStatus.upcoming:
        return scheme.primary;
      case EventStatus.ongoing:
        return AppTheme.leafGreen;
      case EventStatus.completed:
        return scheme.onSurfaceVariant;
    }
  }

  IconData _statusIcon(EventStatus status) {
    switch (status) {
      case EventStatus.upcoming:
        return Icons.forest_outlined;
      case EventStatus.ongoing:
        return Icons.eco_rounded;
      case EventStatus.completed:
        return Icons.task_alt_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final badgeColor = _statusColor(event.status, colorScheme);
    final isCompleted = event.status == EventStatus.completed;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: badgeColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_statusIcon(event.status), color: badgeColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.title, style: textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(event.dateLabel, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withAlpha(24),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    event.status.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                event.description,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(event.location, style: textTheme.bodySmall),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${event.volunteersCount} volunteers • ${event.targetSaplings} saplings',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (isCompleted)
                  Text(
                    'Done',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                else if (event.isJoined)
                  OutlinedButton(
                    onPressed: onToggleJoin,
                    child: const Text('Joined'),
                  )
                else
                  FilledButton(
                    onPressed: onToggleJoin,
                    child: const Text('Join Drive'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

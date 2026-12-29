import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/community_models.dart';
import '../state/events_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';

/// Displays and manages upcoming, ongoing, and completed plantation events.
class EventsScreen extends StatefulWidget {
  const EventsScreen({
    super.key,
    required this.eventsController,
  });

  final EventsController eventsController;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  EventStatus? _selectedStatus;
  bool _registeredOnly = false;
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
      _registeredOnly = false;
    });
  }

  List<PlantingEvent> _filteredEvents(List<PlantingEvent> events) {
    final query = _query.trim().toLowerCase();
    return events.where((event) {
      if (_registeredOnly && !widget.eventsController.isRegistered(event.id)) {
        return false;
      }
      if (_selectedStatus != null && event.status != _selectedStatus) {
        return false;
      }
      if (query.isEmpty) return true;
      return event.title.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _handleRegister(
    BuildContext context,
    PlantingEvent event,
  ) async {
    final success = await widget.eventsController.registerForEvent(event.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Registered for "${event.title}"'
                : 'Already registered for "${event.title}"',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _handleWithdraw(
    BuildContext context,
    PlantingEvent event,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Withdraw registration?'),
        content: Text('Cancel your spot in "${event.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep Spot'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await widget.eventsController.withdrawFromEvent(event.id);
    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Withdrew from "${event.title}"'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  void _openEventForm(BuildContext context, {PlantingEvent? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EventFormSheet(
        existing: existing,
        onSave: (event) {
          if (existing == null) {
            widget.eventsController.addEvent(event);
          } else {
            widget.eventsController.updateEvent(event);
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  existing == null
                      ? 'Created event "${event.title}"'
                      : 'Updated event "${event.title}"',
                ),
                duration: const Duration(seconds: 2),
              ),
            );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PlantingEvent event,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete event?'),
        content: Text('Remove "${event.title}" at ${event.location}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await widget.eventsController.deleteEvent(event.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${event.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.eventsController.addEvent(event),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.eventsController,
      builder: (context, _) {
        final allEvents = widget.eventsController.events;
        final filtered = _filteredEvents(allEvents);

        return Scaffold(
          appBar: AppBar(title: const Text('Plantation Events')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEventForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Event'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.screenPadding,
              AppTheme.screenPadding,
              AppTheme.screenPadding,
              96,
            ),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Upcoming',
                      value:
                          '${widget.eventsController.countByStatus(EventStatus.upcoming)}',
                      icon: Icons.event_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      label: 'Ongoing',
                      value:
                          '${widget.eventsController.countByStatus(EventStatus.ongoing)}',
                      icon: Icons.play_circle_outline_rounded,
                      accentColor: AppTheme.leafGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatTile(
                      label: 'Completed',
                      value:
                          '${widget.eventsController.countByStatus(EventStatus.completed)}',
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
                        label: Text('All (${allEvents.length})'),
                        selected: _selectedStatus == null && !_registeredOnly,
                        onSelected: (_) => setState(() {
                          _selectedStatus = null;
                          _registeredOnly = false;
                        }),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(
                          _registeredOnly
                              ? Icons.how_to_reg_rounded
                              : Icons.person_outline_rounded,
                          size: 16,
                        ),
                        label: Text(
                          'Registered (${widget.eventsController.registeredCount})',
                        ),
                        selected: _registeredOnly,
                        onSelected: (selected) {
                          setState(() => _registeredOnly = selected);
                        },
                      ),
                    ),
                    for (final status in EventStatus.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            '${status.label} (${widget.eventsController.countByStatus(status)})',
                          ),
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
                style:
                    textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              if (allEvents.isEmpty)
                EmptyState(
                  icon: Icons.event_note_outlined,
                  title: 'No events scheduled yet',
                  message: 'Create your first community plantation event.',
                  actionLabel: 'Create Event',
                  onAction: () => _openEventForm(context),
                )
              else if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: 'No matching events',
                    message:
                        'Try another search term or clear your status filter.',
                    actionLabel: 'Reset filters',
                    onAction: _resetFilters,
                  ),
                )
              else
                for (final event in filtered) ...[
                  _EventCard(
                    event: event,
                    isRegistered:
                        widget.eventsController.isRegistered(event.id),
                    onRegister: () => _handleRegister(context, event),
                    onWithdraw: () => _handleWithdraw(context, event),
                    onEdit: () => _openEventForm(context, existing: event),
                    onDelete: () => _confirmDelete(context, event),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.isRegistered,
    required this.onRegister,
    required this.onWithdraw,
    required this.onEdit,
    required this.onDelete,
  });

  final PlantingEvent event;
  final bool isRegistered;
  final VoidCallback onRegister;
  final VoidCallback onWithdraw;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
                IconButton(
                  tooltip: 'Edit event',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                ),
                IconButton(
                  tooltip: 'Delete event',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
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
                else if (isRegistered)
                  OutlinedButton.icon(
                    onPressed: onWithdraw,
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Withdraw'),
                  )
                else
                  FilledButton.icon(
                    onPressed: onRegister,
                    icon: const Icon(Icons.how_to_reg_outlined, size: 16),
                    label: const Text('Register'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EventFormSheet extends StatefulWidget {
  const _EventFormSheet({
    required this.onSave,
    this.existing,
  });

  final PlantingEvent? existing;
  final ValueChanged<PlantingEvent> onSave;

  @override
  State<_EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<_EventFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _dateLabelController;
  late final TextEditingController _saplingsController;
  late final TextEditingController _volunteersController;
  late final TextEditingController _descriptionController;
  late EventStatus _status;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _locationController = TextEditingController(text: existing?.location ?? '');
    _dateLabelController = TextEditingController(
      text: existing?.dateLabel ??
          '${Formatters.shortDate(DateTime.now().add(const Duration(days: 7)))} • 8:00 AM',
    );
    _saplingsController = TextEditingController(
      text: existing != null ? '${existing.targetSaplings}' : '50',
    );
    _volunteersController = TextEditingController(
      text: existing != null ? '${existing.volunteersCount}' : '10',
    );
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _status = existing?.status ?? EventStatus.upcoming;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _dateLabelController.dispose();
    _saplingsController.dispose();
    _volunteersController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() {
        _dateLabelController.text = '${Formatters.shortDate(picked)} • 8:00 AM';
      });
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final existing = widget.existing;
    final event = PlantingEvent(
      id: existing?.id ?? 'ev-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      location: _locationController.text.trim(),
      dateLabel: _dateLabelController.text.trim(),
      targetSaplings: int.parse(_saplingsController.text.trim()),
      volunteersCount: int.tryParse(_volunteersController.text.trim()) ?? 0,
      status: _status,
      description: _descriptionController.text.trim(),
      isJoined: existing?.isJoined ?? false,
    );

    widget.onSave(event);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.of(context).viewInsets;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + viewInsets.bottom),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.existing == null
                      ? 'Create Plantation Event'
                      : 'Edit Plantation Event',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Event title *',
                    prefixIcon: Icon(Icons.event_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter an event title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location / Site *',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dateLabelController,
                  decoration: InputDecoration(
                    labelText: 'Date & time *',
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    suffixIcon: IconButton(
                      tooltip: 'Pick date',
                      onPressed: _pickDate,
                      icon: const Icon(Icons.edit_calendar_outlined),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a date/time label';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _saplingsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Target saplings *',
                          prefixIcon: Icon(Icons.park_outlined),
                        ),
                        validator: (value) {
                          final parsed = int.tryParse((value ?? '').trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Enter > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _volunteersController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Volunteers',
                          prefixIcon: Icon(Icons.groups_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Status', style: textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final status in EventStatus.values)
                      ChoiceChip(
                        label: Text(status.label),
                        selected: _status == status,
                        onSelected: (_) => setState(() => _status = status),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Activities, species planned, what to bring...',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      widget.existing == null ? 'Create Event' : 'Update Event',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../core/constants/community_sample_data.dart';
import '../core/theme/app_theme.dart';
import '../models/community_models.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';
import '../widgets/stat_tile.dart';

/// TREVIA Home Dashboard showing planting statistics, events, members, and recent activities.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.tripController,
    required this.settingsController,
    required this.onNavigateToTrips,
  });

  final TripController tripController;
  final SettingsController settingsController;
  final VoidCallback onNavigateToTrips;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PlantingStats _stats = CommunitySampleData.stats;
  late List<PlantingEvent> _events = List.of(CommunitySampleData.events);
  final List<CommunityMember> _members = CommunitySampleData.members;
  final List<RecentActivity> _activities = CommunitySampleData.activities;

  void _toggleJoinEvent(String eventId) {
    setState(() {
      _events = [
        for (final event in _events)
          if (event.id == eventId)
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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final percent = (_stats.goalProgress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.eco_rounded, color: colorScheme.primary, size: 24),
            const SizedBox(width: 8),
            const Text('TREVIA'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Events',
            onPressed: widget.onNavigateToTrips,
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        children: [
          // Hero Goal Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.heroGradient,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(42),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Community Impact',
                        style: textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$percent% of goal',
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.white.withAlpha(235),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '${_stats.treesPlanted} Trees Planted',
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 26,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Target: ${_stats.goalTrees} saplings • ${_stats.survivalRatePercent}% survival rate',
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withAlpha(220),
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _stats.goalProgress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withAlpha(55),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.sectionSpacing),

          // Planting Statistics Grid
          Text('Planting Statistics', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Trees Planted',
                  value: '${_stats.treesPlanted}',
                  icon: Icons.park_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'CO₂ Offset (kg)',
                  value: '${(_stats.co2OffsetKg / 1000).toStringAsFixed(1)}t',
                  icon: Icons.cloud_done_outlined,
                  accentColor: AppTheme.leafGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Active Members',
                  value: '${_stats.activeMembers}',
                  icon: Icons.groups_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Upcoming Events',
                  value: '${_stats.upcomingEvents}',
                  icon: Icons.event_outlined,
                  accentColor: AppTheme.leafGreen,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.sectionSpacing),

          // Upcoming Events Section
          Row(
            children: [
              Text('Upcoming Events', style: textTheme.titleMedium),
              const Spacer(),
              TextButton(
                onPressed: widget.onNavigateToTrips,
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final event in _events) ...[
            _EventCard(
              event: event,
              onToggleJoin: () => _toggleJoinEvent(event.id),
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 10),

          // Members Section
          Text('Active Members', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _members.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) =>
                  _MemberCard(member: _members[index]),
            ),
          ),

          const SizedBox(height: AppTheme.sectionSpacing),

          // Recent Activities Feed
          Text('Recent Activities', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < _activities.length; i++) ...[
                  _ActivityRow(activity: _activities[i]),
                  if (i < _activities.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.forest_outlined,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: textTheme.titleMedium?.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${event.dateLabel} • ${event.location}',
                    style: textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.volunteersCount} volunteers • ${event.targetSaplings} saplings',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            event.isJoined
                ? OutlinedButton(
                    onPressed: onToggleJoin,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                    ),
                    child: const Text('Joined'),
                  )
                : FilledButton(
                    onPressed: onToggleJoin,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                    ),
                    child: const Text('Join'),
                  ),
          ],
        ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});

  final CommunityMember member;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final accent = AppTheme.tripPalette[
        member.colorIndex.abs() % AppTheme.tripPalette.length];

    return SizedBox(
      width: 112,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: accent.withAlpha(36),
                child: Text(
                  member.initials,
                  style: textTheme.labelLarge?.copyWith(color: accent),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                member.name.split(' ').first,
                style: textTheme.labelLarge?.copyWith(fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${member.treesPlanted} trees',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.activity});

  final RecentActivity activity;

  IconData _iconFor(CommunityActivityType type) {
    switch (type) {
      case CommunityActivityType.planting:
        return Icons.eco_outlined;
      case CommunityActivityType.event:
        return Icons.event_available_outlined;
      case CommunityActivityType.member:
        return Icons.person_add_outlined;
      case CommunityActivityType.milestone:
        return Icons.emoji_events_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          _iconFor(activity.type),
          size: 20,
          color: colorScheme.primary,
        ),
      ),
      title: Text(
        activity.title,
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        activity.subtitle,
        style: textTheme.bodySmall,
      ),
      trailing: Text(
        activity.timeAgo,
        style: textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

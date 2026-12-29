import 'package:material_ui/material_ui.dart';

import '../core/constants/community_sample_data.dart';
import '../core/theme/app_theme.dart';
import '../models/community_models.dart';

/// Displays upcoming community planting drives and workshops with RSVP toggle.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late List<PlantingEvent> _events = List.of(CommunitySampleData.events);

  void _toggleJoin(String id) {
    setState(() {
      _events = [
        for (final event in _events)
          if (event.id == id)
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

    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        itemCount: _events.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final event = _events[index];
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
                            Text(event.title, style: textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(event.dateLabel, style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                      event.isJoined
                          ? OutlinedButton(
                              onPressed: () => _toggleJoin(event.id),
                              child: const Text('Joined'),
                            )
                          : FilledButton(
                              onPressed: () => _toggleJoin(event.id),
                              child: const Text('Join Drive'),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';
import '../widgets/empty_state.dart';

/// Day-grouped itinerary starter view (expanded in M3).
class ItineraryView extends StatelessWidget {
  const ItineraryView({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    if (trip.itinerary.isEmpty) {
      return const EmptyState(
        icon: Icons.event_note_outlined,
        title: 'No activities yet',
        message: 'Add daily activities to build your itinerary.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trip.itinerary.length,
      itemBuilder: (context, index) {
        final item = trip.itinerary[index];
        return ListTile(
          leading: Icon(
            item.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
          ),
          title: Text(item.title),
          subtitle: Text('Day ${item.dayIndex} • ${item.time}'),
        );
      },
    );
  }
}

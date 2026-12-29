import 'package:material_ui/material_ui.dart';

import '../models/trip.dart';

/// Modal bottom sheet starter for creating or editing a trip (implemented in M2).
class TripFormSheet extends StatelessWidget {
  const TripFormSheet({super.key, this.initialTrip});

  final Trip? initialTrip;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              initialTrip == null ? 'New Trip' : 'Edit Trip',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text('Trip form fields will be implemented in M2.'),
          ],
        ),
      ),
    );
  }
}

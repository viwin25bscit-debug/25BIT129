import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/trip_card.dart';

/// Trips list screen — starter layout ready for M2 search/filter & CRUD.
class TripsScreen extends StatelessWidget {
  const TripsScreen({
    super.key,
    required this.tripController,
    required this.settingsController,
  });

  final TripController tripController;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trips')),
      body: ListenableBuilder(
        listenable: Listenable.merge([tripController, settingsController]),
        builder: (context, _) {
          final trips = tripController.trips;
          if (trips.isEmpty) {
            return const EmptyState(
              icon: Icons.luggage_outlined,
              title: 'No trips planned',
              message: 'Your planned trips will appear here.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            itemCount: trips.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => TripCard(
              trip: trips[index],
              currencySymbol: settingsController.currencySymbol,
            ),
          );
        },
      ),
    );
  }
}

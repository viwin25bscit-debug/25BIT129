import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';
import '../widgets/trip_card.dart';

/// Home dashboard screen — starter layout ready for M2 expansion.
class HomeScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trevia')),
      body: ListenableBuilder(
        listenable: Listenable.merge([tripController, settingsController]),
        builder: (context, _) {
          final nextTrip = tripController.nextTrip;
          final currency = settingsController.currencySymbol;

          return ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Total Trips',
                      value: '${tripController.trips.length}',
                      icon: Icons.luggage_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Upcoming',
                      value: '${tripController.upcomingTrips.length}',
                      icon: Icons.schedule,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.sectionSpacing),
              Text(
                'Next Trip',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              if (nextTrip != null)
                TripCard(
                  trip: nextTrip,
                  currencySymbol: currency,
                  onTap: onNavigateToTrips,
                )
              else
                EmptyState(
                  icon: Icons.explore_outlined,
                  title: 'No upcoming trips yet',
                  message: 'Create your first itinerary in the Trips tab.',
                  actionLabel: 'Go to Trips',
                  onAction: onNavigateToTrips,
                ),
            ],
          );
        },
      ),
    );
  }
}

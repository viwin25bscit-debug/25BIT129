import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';
import '../widgets/trip_card.dart';

/// Home dashboard screen featuring TREVIA's Forest & Leaf Green hero banner.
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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('TREVIA')),
      body: ListenableBuilder(
        listenable: Listenable.merge([tripController, settingsController]),
        builder: (context, _) {
          final nextTrip = tripController.nextTrip;
          final currency = settingsController.currencySymbol;

          return ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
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
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(42),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.eco_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Plan smarter, travel lighter',
                          style: textTheme.labelLarge?.copyWith(
                            color: Colors.white.withAlpha(235),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      nextTrip != null
                          ? nextTrip.title
                          : 'Your next journey starts here',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nextTrip != null
                          ? nextTrip.destination
                          : 'Organize itineraries, packing lists, and budgets offline.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.sectionSpacing),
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
                style: textTheme.titleMedium,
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

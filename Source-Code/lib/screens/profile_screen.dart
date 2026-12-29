import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/plantation_record.dart';
import '../state/events_controller.dart';
import '../state/favourites_controller.dart';
import '../state/plantation_records_controller.dart';
import '../state/planting_list_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/stat_tile.dart';
import 'favourites_planting_screen.dart';
import 'growth_tracking_screen.dart';
import 'plantation_records_screen.dart';
import 'statistics_screen.dart';

/// Member profile screen with eco-stats, saved trees, plantation records, charts, theme selector, and onboarding replay.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.settingsController,
    required this.favouritesController,
    required this.plantingListController,
    required this.plantationRecordsController,
    required this.eventsController,
  });

  final SettingsController settingsController;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final PlantationRecordsController plantationRecordsController;
  final EventsController eventsController;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          settingsController,
          favouritesController,
          plantingListController,
          plantationRecordsController,
        ]),
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.screenPadding),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colorScheme.primaryContainer,
                        child: Icon(
                          Icons.person_rounded,
                          size: 30,
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TREVIA Planter',
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Local Chapter • Eco Volunteer',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(
                    child: StatTile(
                      label: 'My Trees',
                      value: '28',
                      icon: Icons.park_outlined,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Events Joined',
                      value: '4',
                      icon: Icons.event_available_outlined,
                      accentColor: AppTheme.leafGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.sectionSpacing),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Appearance', style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Forest & Leaf Green Material 3 theme',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined),
                              label: Text('Light'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined),
                              label: Text('Dark'),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined),
                              label: Text('System'),
                            ),
                          ],
                          selected: {settingsController.themeMode},
                          onSelectionChanged: (selection) {
                            settingsController.setThemeMode(selection.first);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.bar_chart_rounded),
                      title: const Text('Statistics & Charts'),
                      subtitle: const Text(
                        'Planting totals, tree health & monthly progress',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => StatisticsScreen(
                              recordsController: plantationRecordsController,
                              plantingListController: plantingListController,
                              eventsController: eventsController,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.trending_up_rounded),
                      title: const Text('Growth Tracking'),
                      subtitle: Text(
                        '${plantationRecordsController.treesByStage(GrowthStage.healthy)} healthy • '
                        '${plantationRecordsController.treesByStage(GrowthStage.needsAttention)} need attention',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => GrowthTrackingScreen(
                              recordsController: plantationRecordsController,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.edit_note_rounded),
                      title: const Text('Plantation Records'),
                      subtitle: Text(
                        '${plantationRecordsController.recordCount} logs • ${plantationRecordsController.totalTreesLogged} trees recorded',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PlantationRecordsScreen(
                              recordsController: plantationRecordsController,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.yard_outlined),
                      title: const Text('Favourites & Planting List'),
                      subtitle: Text(
                        '${favouritesController.count} saved • ${plantingListController.totalSaplings} saplings planned',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FavouritesPlantingScreen(
                              favouritesController: favouritesController,
                              plantingListController: plantingListController,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.auto_stories_outlined),
                      title: const Text('View Onboarding'),
                      subtitle: const Text('Replay the TREVIA introduction'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => settingsController.resetOnboarding(),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.eco_outlined),
                      title: Text('TREVIA'),
                      subtitle:
                          Text('Version 1.0.0 — community tree-planting app'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/storage_service.dart';
import 'state/community_feed_controller.dart';
import 'state/events_controller.dart';
import 'state/favourites_controller.dart';
import 'state/plantation_records_controller.dart';
import 'state/planting_list_controller.dart';
import 'state/settings_controller.dart';
import 'state/trip_controller.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await SharedPreferencesStorageService.create();
  final settingsController = SettingsController(storage);
  final tripController = TripController(storage);
  final favouritesController = FavouritesController(storage);
  final plantingListController = PlantingListController(storage);
  final plantationRecordsController = PlantationRecordsController(storage);
  final eventsController = EventsController(storage);
  final feedController = CommunityFeedController(storage);

  await Future.wait([
    settingsController.load(),
    tripController.load(),
    favouritesController.load(),
    plantingListController.load(),
    plantationRecordsController.load(),
    eventsController.load(),
    feedController.load(),
  ]);

  runApp(
    TreviaApp(
      storage: storage,
      tripController: tripController,
      settingsController: settingsController,
      favouritesController: favouritesController,
      plantingListController: plantingListController,
      plantationRecordsController: plantationRecordsController,
      eventsController: eventsController,
      feedController: feedController,
    ),
  );
}

class TreviaApp extends StatelessWidget {
  const TreviaApp({
    super.key,
    required this.storage,
    required this.tripController,
    required this.settingsController,
    required this.favouritesController,
    required this.plantingListController,
    required this.plantationRecordsController,
    required this.eventsController,
    required this.feedController,
    this.showSplash = true,
  });

  final StorageService storage;
  final TripController tripController;
  final SettingsController settingsController;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final PlantationRecordsController plantationRecordsController;
  final EventsController eventsController;
  final CommunityFeedController feedController;
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        return MaterialApp(
          title: 'TREVIA',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settingsController.themeMode,
          home: _AppEntryGate(
            storage: storage,
            tripController: tripController,
            settingsController: settingsController,
            favouritesController: favouritesController,
            plantingListController: plantingListController,
            plantationRecordsController: plantationRecordsController,
            eventsController: eventsController,
            feedController: feedController,
            showSplash: showSplash,
          ),
        );
      },
    );
  }
}

class _AppEntryGate extends StatefulWidget {
  const _AppEntryGate({
    required this.storage,
    required this.tripController,
    required this.settingsController,
    required this.favouritesController,
    required this.plantingListController,
    required this.plantationRecordsController,
    required this.eventsController,
    required this.feedController,
    required this.showSplash,
  });

  final StorageService storage;
  final TripController tripController;
  final SettingsController settingsController;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final PlantationRecordsController plantationRecordsController;
  final EventsController eventsController;
  final CommunityFeedController feedController;
  final bool showSplash;

  @override
  State<_AppEntryGate> createState() => _AppEntryGateState();
}

class _AppEntryGateState extends State<_AppEntryGate> {
  late bool _showingSplash = widget.showSplash;

  @override
  Widget build(BuildContext context) {
    if (_showingSplash) {
      return SplashScreen(
        onFinished: () {
          setState(() => _showingSplash = false);
        },
      );
    }

    if (!widget.settingsController.hasCompletedOnboarding) {
      return OnboardingScreen(
        onComplete: () {
          widget.settingsController.completeOnboarding();
        },
      );
    }

    return AppShell(
      storage: widget.storage,
      tripController: widget.tripController,
      settingsController: widget.settingsController,
      favouritesController: widget.favouritesController,
      plantingListController: widget.plantingListController,
      plantationRecordsController: widget.plantationRecordsController,
      eventsController: widget.eventsController,
      feedController: widget.feedController,
    );
  }
}

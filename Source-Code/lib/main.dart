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

  // Friendly fallback UI if a widget throws unexpectedly in production.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.error_outline_rounded, size: 40),
              SizedBox(height: 12),
              Text(
                'Something went wrong while rendering this view.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  };

  try {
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
  } catch (error) {
    runApp(_StartupErrorApp(message: '$error'));
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TREVIA',
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 48,
                  color: AppTheme.forestGreen,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to load local TREVIA data',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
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

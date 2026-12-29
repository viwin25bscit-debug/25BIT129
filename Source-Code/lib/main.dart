import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/storage_service.dart';
import 'state/settings_controller.dart';
import 'state/trip_controller.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await SharedPreferencesStorageService.create();
  final settingsController = SettingsController(storage);
  final tripController = TripController(storage);

  await Future.wait([
    settingsController.load(),
    tripController.load(),
  ]);

  runApp(
    TreviaApp(
      tripController: tripController,
      settingsController: settingsController,
    ),
  );
}

class TreviaApp extends StatelessWidget {
  const TreviaApp({
    super.key,
    required this.tripController,
    required this.settingsController,
    this.showSplash = true,
  });

  final TripController tripController;
  final SettingsController settingsController;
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
            tripController: tripController,
            settingsController: settingsController,
            showSplash: showSplash,
          ),
        );
      },
    );
  }
}

class _AppEntryGate extends StatefulWidget {
  const _AppEntryGate({
    required this.tripController,
    required this.settingsController,
    required this.showSplash,
  });

  final TripController tripController;
  final SettingsController settingsController;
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
      tripController: widget.tripController,
      settingsController: widget.settingsController,
    );
  }
}

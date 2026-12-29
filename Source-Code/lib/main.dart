import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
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
  });

  final TripController tripController;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Trevia',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settingsController.themeMode,
          home: AppShell(
            tripController: tripController,
            settingsController: settingsController,
          ),
        );
      },
    );
  }
}

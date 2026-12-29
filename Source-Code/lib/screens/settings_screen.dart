import 'package:material_ui/material_ui.dart';

import '../state/settings_controller.dart';
import '../state/trip_controller.dart';

/// Settings starter screen with theme mode switcher (expanded in M6).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.tripController,
    required this.settingsController,
  });

  final TripController tripController;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: const Text('Theme'),
                subtitle: Text(settingsController.themeMode.name.toUpperCase()),
              ),
              ListTile(
                leading: const Icon(Icons.attach_money),
                title: const Text('Currency Symbol'),
                subtitle: Text(settingsController.currencySymbol),
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Trevia'),
                subtitle: Text('Version 1.0.0 — offline-first travel planner'),
              ),
            ],
          );
        },
      ),
    );
  }
}

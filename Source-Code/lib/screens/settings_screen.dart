import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../state/settings_controller.dart';
import '../state/trip_controller.dart';

/// Settings screen with interactive Light / Dark / System theme selector.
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
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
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
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _ColorSwatch(
                            label: 'Forest',
                            color: AppTheme.forestGreen,
                          ),
                          const SizedBox(width: 12),
                          _ColorSwatch(
                            label: 'Leaf',
                            color: AppTheme.leafGreen,
                          ),
                          const SizedBox(width: 12),
                          _ColorSwatch(
                            label: 'Surface',
                            color: colorScheme.primaryContainer,
                          ),
                        ],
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
                      leading: const Icon(Icons.attach_money),
                      title: const Text('Currency Symbol'),
                      subtitle: Text(settingsController.currencySymbol),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.auto_stories_outlined),
                      title: const Text('View Onboarding'),
                      subtitle: const Text('Replay the TREVIA introduction'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        settingsController.resetOnboarding();
                      },
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(Icons.eco_outlined),
                      title: Text('TREVIA'),
                      subtitle:
                          Text('Version 1.0.0 — offline-first travel planner'),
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

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final borderColor = Theme.of(context).colorScheme.outlineVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

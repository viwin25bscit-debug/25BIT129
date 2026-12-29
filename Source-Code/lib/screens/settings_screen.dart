import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../state/settings_controller.dart';

/// Settings & About screen with Theme, Notifications, Language, Privacy, and App Info.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsController,
  });

  final SettingsController settingsController;

  static const List<String> _languages = [
    'English',
    'Hindi',
    'Tamil',
    'Spanish',
    'French',
  ];

  Future<void> _showLanguagePicker(BuildContext context) async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Select Language'),
        children: [
          for (final lang in _languages)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(lang),
              child: Row(
                children: [
                  Expanded(child: Text(lang)),
                  if (settingsController.language == lang)
                    Icon(
                      Icons.check_rounded,
                      color: Theme.of(dialogContext).colorScheme.primary,
                    ),
                ],
              ),
            ),
        ],
      ),
    );

    if (selected != null) {
      await settingsController.setLanguage(selected);
    }
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Privacy & Local Data'),
        content: const Text(
          'TREVIA is designed to be offline-first. Your profile, favourite trees, '
          'planting list, plantation records, event registrations, and community posts '
          'are stored locally on your device. No account login or cloud tracking is required.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('About TREVIA'),
        content: const Text(
          'TREVIA v1.0.0\n\n'
          'A community tree-planting and eco-tracking companion built with Flutter '
          'and Material 3 (Forest Green & Leaf Green design system).\n\n'
          'Platforms: Android & Web\n'
          'Package ID: com.example.trevia',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & About')),
      body: ListenableBuilder(
        listenable: settingsController,
        builder: (context, _) {
          final notificationsOn = settingsController.notificationsEnabled;

          return ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
              // Theme Section
              Text('Theme', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Forest & Leaf Green Material 3 theme',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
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
                          const _ColorSwatch(
                            label: 'Forest',
                            color: AppTheme.forestGreen,
                          ),
                          const SizedBox(width: 12),
                          const _ColorSwatch(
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

              const SizedBox(height: AppTheme.sectionSpacing),

              // Notifications Section
              Text('Notifications', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Push Notifications'),
                      subtitle: const Text('Enable planting & community alerts'),
                      value: notificationsOn,
                      onChanged: settingsController.setNotificationsEnabled,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.event_outlined),
                      title: const Text('Event Reminders'),
                      subtitle:
                          const Text('Remind before joined plantation drives'),
                      value: notificationsOn &&
                          settingsController.eventRemindersEnabled,
                      onChanged: notificationsOn
                          ? settingsController.setEventRemindersEnabled
                          : null,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.eco_outlined),
                      title: const Text('Growth & Care Alerts'),
                      subtitle:
                          const Text('Watering checks for trees needing care'),
                      value: notificationsOn &&
                          settingsController.growthRemindersEnabled,
                      onChanged: notificationsOn
                          ? settingsController.setGrowthRemindersEnabled
                          : null,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // Language Section
              Text('Language', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('App Language'),
                  subtitle: Text(settingsController.language),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLanguagePicker(context),
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // Privacy Section
              Text('Privacy', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.analytics_outlined),
                      title: const Text('Share Anonymous Stats'),
                      subtitle:
                          const Text('Help improve local planting insights'),
                      value: settingsController.shareAnonymousStats,
                      onChanged: settingsController.setShareAnonymousStats,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy Policy'),
                      subtitle: const Text('Offline-first local storage details'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showPrivacyDialog(context),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // App Information Section
              Text('App Information', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded),
                      title: const Text('About TREVIA'),
                      subtitle: const Text('Version 1.0.0 • Android & Web'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showAboutDialog(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.auto_stories_outlined),
                      title: const Text('View Onboarding'),
                      subtitle: const Text('Replay the TREVIA introduction'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                        settingsController.resetOnboarding();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/plantation_record.dart';
import '../services/storage_service.dart';
import '../state/community_feed_controller.dart';
import '../state/events_controller.dart';
import '../state/favourites_controller.dart';
import '../state/plantation_records_controller.dart';
import '../state/planting_list_controller.dart';
import '../state/settings_controller.dart';
import '../widgets/stat_tile.dart';
import 'export_backup_screen.dart';
import 'favourites_planting_screen.dart';
import 'growth_tracking_screen.dart';
import 'plantation_records_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

/// Editable member profile with live planting totals, event participation, and achievements.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.storage,
    required this.settingsController,
    required this.favouritesController,
    required this.plantingListController,
    required this.plantationRecordsController,
    required this.eventsController,
    required this.feedController,
  });

  final StorageService storage;
  final SettingsController settingsController;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final PlantationRecordsController plantationRecordsController;
  final EventsController eventsController;
  final CommunityFeedController feedController;

  void _openEditProfile(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProfileSheet(
        settingsController: settingsController,
        onSaved: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Profile updated'),
                duration: Duration(seconds: 2),
              ),
            );
        },
      ),
    );
  }

  List<_Achievement> _buildAchievements() {
    final treesLogged = plantationRecordsController.totalTreesLogged;
    final eventsJoined = eventsController.registeredCount;
    final favCount = favouritesController.count;
    final healthyCount =
        plantationRecordsController.treesByStage(GrowthStage.healthy);

    return [
      _Achievement(
        title: 'First Sapling',
        subtitle: 'Log at least 1 tree',
        icon: Icons.eco_outlined,
        isUnlocked: treesLogged >= 1,
      ),
      _Achievement(
        title: 'Green Thumb',
        subtitle: 'Log 10+ trees planted',
        icon: Icons.park_rounded,
        isUnlocked: treesLogged >= 10,
      ),
      _Achievement(
        title: 'Event Champion',
        subtitle: 'Join 2+ planting drives',
        icon: Icons.how_to_reg_rounded,
        isUnlocked: eventsJoined >= 2,
      ),
      _Achievement(
        title: 'Species Collector',
        subtitle: 'Save 2+ favourite trees',
        icon: Icons.favorite_rounded,
        isUnlocked: favCount >= 2,
      ),
      _Achievement(
        title: 'Care Steward',
        subtitle: 'Keep 5+ trees healthy',
        icon: Icons.verified_outlined,
        isUnlocked: healthyCount >= 5,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => _openEditProfile(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Settings & About',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    settingsController: settingsController,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          settingsController,
          favouritesController,
          plantingListController,
          plantationRecordsController,
          eventsController,
        ]),
        builder: (context, _) {
          final achievements = _buildAchievements();
          final unlockedCount =
              achievements.where((item) => item.isUnlocked).length;

          return ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
              // Editable Profile Hero Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: colorScheme.primary,
                            child: Text(
                              settingsController.profileInitials,
                              style: textTheme.titleLarge?.copyWith(
                                color: colorScheme.onPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  settingsController.profileName,
                                  style: textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${settingsController.profileRole} • ${settingsController.profileChapter}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _openEditProfile(context),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                            ),
                          ),
                        ],
                      ),
                      if (settingsController.profileBio.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          settingsController.profileBio,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // Live Planting Totals & Participation
              Text('Planting & Participation', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Trees Logged',
                      value: '${plantationRecordsController.totalTreesLogged}',
                      icon: Icons.park_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Events Joined',
                      value: '${eventsController.registeredCount}',
                      icon: Icons.event_available_outlined,
                      accentColor: AppTheme.leafGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Planned Saplings',
                      value: '${plantingListController.totalSaplings}',
                      icon: Icons.yard_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Favourites',
                      value: '${favouritesController.count}',
                      icon: Icons.favorite_outline_rounded,
                      accentColor: AppTheme.leafGreen,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // Achievements Section
              Row(
                children: [
                  Text('Achievements', style: textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    '$unlockedCount / ${achievements.length} unlocked',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < achievements.length; i++) ...[
                      _AchievementRow(achievement: achievements[i]),
                      if (i < achievements.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // Quick Access Tools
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
                      leading: const Icon(Icons.backup_outlined),
                      title: const Text('Export & Backup'),
                      subtitle: const Text(
                        'CSV/PDF reports & safe local backup',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ExportBackupScreen(
                              storage: storage,
                              settingsController: settingsController,
                              favouritesController: favouritesController,
                              plantingListController: plantingListController,
                              recordsController: plantationRecordsController,
                              eventsController: eventsController,
                              feedController: feedController,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Appearance Switcher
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

class _Achievement {
  const _Achievement({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isUnlocked,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isUnlocked;
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.achievement});

  final _Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final unlocked = achievement.isUnlocked;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: unlocked
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          achievement.icon,
          size: 20,
          color: unlocked
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        achievement.title,
        style: textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: unlocked
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(achievement.subtitle, style: textTheme.bodySmall),
      trailing: Icon(
        unlocked ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
        size: 20,
        color: unlocked ? AppTheme.leafGreen : colorScheme.outline,
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.settingsController,
    required this.onSaved,
  });

  final SettingsController settingsController;
  final VoidCallback onSaved;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _chapterController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.settingsController.profileName);
    _roleController =
        TextEditingController(text: widget.settingsController.profileRole);
    _chapterController =
        TextEditingController(text: widget.settingsController.profileChapter);
    _bioController =
        TextEditingController(text: widget.settingsController.profileBio);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _chapterController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await widget.settingsController.updateProfile(
      name: _nameController.text,
      role: _roleController.text,
      chapter: _chapterController.text,
      bio: _bioController.text,
    );

    if (!mounted) return;
    widget.onSaved();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + viewInsets.bottom),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit Profile',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Display name *',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _roleController,
                  decoration: const InputDecoration(
                    labelText: 'Role *',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your role';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _chapterController,
                  decoration: const InputDecoration(
                    labelText: 'Chapter / Neighborhood *',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your chapter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bioController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Bio',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

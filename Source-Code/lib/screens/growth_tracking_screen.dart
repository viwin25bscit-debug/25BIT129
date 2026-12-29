import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/plantation_record.dart';
import '../state/plantation_records_controller.dart';
import '../widgets/empty_state.dart';

/// Dedicated screen to track and update tree growth across the 5 lifecycle statuses.
class GrowthTrackingScreen extends StatefulWidget {
  const GrowthTrackingScreen({
    super.key,
    required this.recordsController,
  });

  final PlantationRecordsController recordsController;

  @override
  State<GrowthTrackingScreen> createState() => _GrowthTrackingScreenState();
}

class _GrowthTrackingScreenState extends State<GrowthTrackingScreen> {
  GrowthStage? _selectedStage;

  Color _stageColor(GrowthStage stage, ColorScheme scheme) {
    switch (stage) {
      case GrowthStage.planned:
        return scheme.onSurfaceVariant;
      case GrowthStage.newlyPlanted:
        return const Color(0xFF0F766E);
      case GrowthStage.growing:
        return AppTheme.leafGreen;
      case GrowthStage.healthy:
        return AppTheme.forestGreenLight;
      case GrowthStage.needsAttention:
        return const Color(0xFFC2410C);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.recordsController,
      builder: (context, _) {
        final records = widget.recordsController.records;
        final filtered = _selectedStage == null
            ? records
            : records
                .where((record) => record.growthStage == _selectedStage)
                .toList();

        final totalTrees = widget.recordsController.totalTreesLogged;
        final thrivingTrees =
            widget.recordsController.treesByStage(GrowthStage.healthy) +
                widget.recordsController.treesByStage(GrowthStage.growing);
        final healthRatio =
            totalTrees <= 0 ? 0.0 : (thrivingTrees / totalTrees).clamp(0.0, 1.0);

        return Scaffold(
          appBar: AppBar(title: const Text('Growth Tracking')),
          body: ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
              // Overall Growth Summary
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppTheme.heroGradient,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Growth Overview',
                      style: textTheme.labelLarge?.copyWith(
                        color: Colors.white.withAlpha(230),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(healthRatio * 100).round()}% Growing or Healthy',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$thrivingTrees of $totalTrees logged trees thriving • '
                      '${widget.recordsController.treesByStage(GrowthStage.needsAttention)} need attention',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: healthRatio,
                        minHeight: 8,
                        backgroundColor: Colors.white.withAlpha(55),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.sectionSpacing),

              // Status Filter Strip with live tree counts
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text('All ($totalTrees)'),
                        selected: _selectedStage == null,
                        onSelected: (_) =>
                            setState(() => _selectedStage = null),
                      ),
                    ),
                    for (final stage in GrowthStage.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(stage.icon, size: 16),
                          label: Text(
                            '${stage.label} (${widget.recordsController.treesByStage(stage)})',
                          ),
                          selected: _selectedStage == stage,
                          onSelected: (selected) {
                            setState(() {
                              _selectedStage = selected ? stage : null;
                            });
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: EmptyState(
                    icon: Icons.park_outlined,
                    title: 'No trees in this status',
                    message:
                        'Update any record status or log a new plantation session.',
                  ),
                )
              else
                for (final record in filtered) ...[
                  _GrowthCard(
                    record: record,
                    stageColor: _stageColor(record.growthStage, colorScheme),
                    onChangeStage: (newStage) {
                      widget.recordsController
                          .updateGrowthStage(record.id, newStage);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              '${record.speciesName} marked as ${newStage.label}',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _GrowthCard extends StatelessWidget {
  const _GrowthCard({
    required this.record,
    required this.stageColor,
    required this.onChangeStage,
  });

  final PlantationRecord record;
  final Color stageColor;
  final ValueChanged<GrowthStage> onChangeStage;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: stageColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(record.growthStage.icon, color: stageColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${record.speciesName} (${record.quantity})',
                        style: textTheme.titleMedium?.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${Formatters.fullDate(record.plantedDate)} • ${record.location}',
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<GrowthStage>(
                  tooltip: 'Update growth status',
                  onSelected: onChangeStage,
                  itemBuilder: (context) => [
                    for (final stage in GrowthStage.values)
                      PopupMenuItem(
                        value: stage,
                        child: Row(
                          children: [
                            Icon(stage.icon, size: 18),
                            const SizedBox(width: 10),
                            Text(stage.label),
                          ],
                        ),
                      ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: stageColor.withAlpha(24),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: stageColor.withAlpha(70)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          record.growthStage.label,
                          style: textTheme.labelSmall?.copyWith(
                            color: stageColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_drop_down_rounded,
                          size: 16,
                          color: stageColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (record.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                record.notes,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

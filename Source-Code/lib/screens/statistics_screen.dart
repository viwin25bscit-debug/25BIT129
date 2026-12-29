import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/plantation_record.dart';
import '../state/events_controller.dart';
import '../state/plantation_records_controller.dart';
import '../state/planting_list_controller.dart';
import '../widgets/stat_tile.dart';

/// Displays live planting totals, tree health breakdown, and monthly progress charts from saved data.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({
    super.key,
    required this.recordsController,
    required this.plantingListController,
    required this.eventsController,
  });

  final PlantationRecordsController recordsController;
  final PlantingListController plantingListController;
  final EventsController eventsController;

  Color _stageColor(GrowthStage stage, ColorScheme scheme) {
    switch (stage) {
      case GrowthStage.planned:
        return scheme.outline;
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

  List<_MonthlyTotal> _buildMonthlySeries(List<PlantationRecord> records) {
    final now = DateTime.now();
    final buckets = <DateTime, int>{};

    for (var i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      buckets[monthDate] = 0;
    }

    for (final record in records) {
      final key = DateTime(record.plantedDate.year, record.plantedDate.month, 1);
      if (buckets.containsKey(key)) {
        buckets[key] = (buckets[key] ?? 0) + record.quantity;
      }
    }

    final formatter = DateFormat('MMM');
    return buckets.entries
        .map(
          (entry) => _MonthlyTotal(
            label: formatter.format(entry.key),
            trees: entry.value,
          ),
        )
        .toList();
  }

  List<MapEntry<String, int>> _topSpecies(List<PlantationRecord> records) {
    final counts = <String, int>{};
    for (final record in records) {
      counts[record.speciesName] =
          (counts[record.speciesName] ?? 0) + record.quantity;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        recordsController,
        plantingListController,
        eventsController,
      ]),
      builder: (context, _) {
        final records = recordsController.records;
        final totalTrees = recordsController.totalTreesLogged;
        final monthlySeries = _buildMonthlySeries(records);
        final maxMonthly = monthlySeries.fold<int>(
          1,
          (maxVal, item) => item.trees > maxVal ? item.trees : maxVal,
        );
        final topSpecies = _topSpecies(records);
        final maxSpecies = topSpecies.isEmpty ? 1 : topSpecies.first.value;

        return Scaffold(
          appBar: AppBar(title: const Text('Statistics & Charts')),
          body: ListView(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            children: [
              // Planting Totals KPI Grid
              Text('Planting Totals', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Trees Logged',
                      value: '$totalTrees',
                      icon: Icons.park_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Planned List',
                      value: '${plantingListController.totalSaplings}',
                      icon: Icons.yard_outlined,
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
                      label: 'Saved Records',
                      value: '${recordsController.recordCount}',
                      icon: Icons.assignment_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      label: 'Events Joined',
                      value: '${eventsController.registeredCount}',
                      icon: Icons.how_to_reg_outlined,
                      accentColor: AppTheme.leafGreen,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // Tree Health Breakdown Chart
              Text('Tree Health Breakdown', style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (totalTrees > 0) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            height: 14,
                            child: Row(
                              children: [
                                for (final stage in GrowthStage.values)
                                  if (recordsController.treesByStage(stage) > 0)
                                    Expanded(
                                      flex:
                                          recordsController.treesByStage(stage),
                                      child: Container(
                                        color: _stageColor(stage, colorScheme),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      for (final stage in GrowthStage.values) ...[
                        _HorizontalBarRow(
                          label: stage.label,
                          value: recordsController.treesByStage(stage),
                          ratio: totalTrees == 0
                              ? 0
                              : recordsController.treesByStage(stage) /
                                  totalTrees,
                          color: _stageColor(stage, colorScheme),
                          trailing:
                              '${recordsController.treesByStage(stage)} (${totalTrees == 0 ? 0 : ((recordsController.treesByStage(stage) / totalTrees) * 100).round()}%)',
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppTheme.sectionSpacing),

              // Monthly Progress Bar Chart
              Text('Monthly Progress (Last 6 Months)',
                  style: textTheme.titleMedium),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                  child: SizedBox(
                    height: 170,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final item in monthlySeries)
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  '${item.trees}',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: item.trees > 0
                                        ? colorScheme.primary
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: 24,
                                  height: item.trees == 0
                                      ? 6
                                      : (item.trees / maxMonthly) * 112 + 8,
                                  decoration: BoxDecoration(
                                    color: item.trees > 0
                                        ? colorScheme.primary
                                        : colorScheme.outlineVariant,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.label,
                                  style: textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              if (topSpecies.isNotEmpty) ...[
                const SizedBox(height: AppTheme.sectionSpacing),
                Text('Top Species Planted', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.screenPadding),
                    child: Column(
                      children: [
                        for (var i = 0; i < topSpecies.length; i++) ...[
                          _HorizontalBarRow(
                            label: topSpecies[i].key,
                            value: topSpecies[i].value,
                            ratio: topSpecies[i].value / maxSpecies,
                            color: AppTheme.tripPalette[
                                i % AppTheme.tripPalette.length],
                            trailing: '${topSpecies[i].value} trees',
                          ),
                          if (i < topSpecies.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class _MonthlyTotal {
  const _MonthlyTotal({required this.label, required this.trees});

  final String label;
  final int trees;
}

class _HorizontalBarRow extends StatelessWidget {
  const _HorizontalBarRow({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
    required this.trailing,
  });

  final String label;
  final int value;
  final double ratio;
  final Color color;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            Text(
              trailing,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: colorScheme.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

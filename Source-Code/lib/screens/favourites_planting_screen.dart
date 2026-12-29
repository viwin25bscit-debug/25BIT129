import 'package:material_ui/material_ui.dart';

import '../core/constants/tree_catalogue_data.dart';
import '../core/theme/app_theme.dart';
import '../models/tree_species.dart';
import '../state/favourites_controller.dart';
import '../state/planting_list_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';
import 'tree_detail_screen.dart';

/// Tabbed manager for saved Favourite trees and local Planting List quantities.
class FavouritesPlantingScreen extends StatelessWidget {
  const FavouritesPlantingScreen({
    super.key,
    required this.favouritesController,
    required this.plantingListController,
    this.initialTabIndex = 0,
  });

  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final int initialTabIndex;

  void _openDetails(BuildContext context, TreeSpecies tree) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TreeDetailScreen(
          tree: tree,
          favouritesController: favouritesController,
          plantingListController: plantingListController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        favouritesController,
        plantingListController,
      ]),
      builder: (context, _) {
        final favTrees = TreeCatalogueData.species
            .where((tree) => favouritesController.isFavourite(tree.id))
            .toList();
        final listEntries = TreeCatalogueData.species
            .where((tree) => plantingListController.contains(tree.id))
            .toList();

        return DefaultTabController(
          initialIndex: initialTabIndex,
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('My Trees'),
              actions: [
                if (listEntries.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear planting list',
                    onPressed: () {
                      plantingListController.clearAll();
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Planting list cleared'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                    },
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: 'Planting List (${plantingListController.totalSaplings})'),
                  Tab(text: 'Favourites (${favTrees.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _PlantingListTab(
                  trees: listEntries,
                  plantingListController: plantingListController,
                  onTapTree: (tree) => _openDetails(context, tree),
                ),
                _FavouritesTab(
                  trees: favTrees,
                  favouritesController: favouritesController,
                  plantingListController: plantingListController,
                  onTapTree: (tree) => _openDetails(context, tree),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlantingListTab extends StatelessWidget {
  const _PlantingListTab({
    required this.trees,
    required this.plantingListController,
    required this.onTapTree,
  });

  final List<TreeSpecies> trees;
  final PlantingListController plantingListController;
  final ValueChanged<TreeSpecies> onTapTree;

  @override
  Widget build(BuildContext context) {
    if (trees.isEmpty) {
      return const EmptyState(
        icon: Icons.yard_outlined,
        title: 'Your planting list is empty',
        message: 'Open any tree from the catalogue to plan sapling quantities.',
      );
    }

    final totalSaplings = plantingListController.totalSaplings;
    final estimatedCo2Kg = totalSaplings * 22;

    return ListView(
      padding: const EdgeInsets.all(AppTheme.screenPadding),
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Planned Saplings',
                value: '$totalSaplings',
                icon: Icons.park_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                label: 'Est. CO₂ / yr',
                value: '${estimatedCo2Kg}kg',
                icon: Icons.cloud_done_outlined,
                accentColor: AppTheme.leafGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.sectionSpacing),
        for (final tree in trees) ...[
          _PlantingItemCard(
            tree: tree,
            quantity: plantingListController.quantityFor(tree.id),
            onTap: () => onTapTree(tree),
            onIncrement: () => plantingListController.addOrIncrement(tree.id),
            onDecrement: () => plantingListController.decrement(tree.id),
            onRemove: () => plantingListController.remove(tree.id),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _PlantingItemCard extends StatelessWidget {
  const _PlantingItemCard({
    required this.tree,
    required this.quantity,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final TreeSpecies tree;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final accent = AppTheme.tripPalette[
        tree.colorIndex.abs() % AppTheme.tripPalette.length];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withAlpha(36),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(tree.category.icon, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tree.commonName,
                      style: textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    Text(
                      tree.category.label,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Decrease quantity',
                onPressed: onDecrement,
                icon: const Icon(Icons.remove_circle_outline_rounded),
                color: colorScheme.primary,
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Increase quantity',
                onPressed: onIncrement,
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: colorScheme.primary,
              ),
              IconButton(
                tooltip: 'Remove from list',
                onPressed: onRemove,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FavouritesTab extends StatelessWidget {
  const _FavouritesTab({
    required this.trees,
    required this.favouritesController,
    required this.plantingListController,
    required this.onTapTree,
  });

  final List<TreeSpecies> trees;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final ValueChanged<TreeSpecies> onTapTree;

  @override
  Widget build(BuildContext context) {
    if (trees.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'No favourite trees yet',
        message: 'Tap the heart on any tree to save it to your favourites.',
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return ListView.separated(
      padding: const EdgeInsets.all(AppTheme.screenPadding),
      itemCount: trees.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final tree = trees[index];
        final qty = plantingListController.quantityFor(tree.id);
        final accent = AppTheme.tripPalette[
            tree.colorIndex.abs() % AppTheme.tripPalette.length];

        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            onTap: () => onTapTree(tree),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withAlpha(36),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(tree.category.icon, color: accent),
            ),
            title: Text(
              tree.commonName,
              style: textTheme.titleMedium?.copyWith(fontSize: 15),
            ),
            subtitle: Text(
              '${tree.category.label} • ${tree.growthRate} growth',
              style: textTheme.bodySmall,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () {
                    plantingListController.addOrIncrement(tree.id);
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: Text(qty > 0 ? '$qty' : 'Plan'),
                ),
                IconButton(
                  tooltip: 'Remove from favourites',
                  onPressed: () =>
                      favouritesController.toggleFavourite(tree.id),
                  icon: Icon(
                    Icons.favorite_rounded,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

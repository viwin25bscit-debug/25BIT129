import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/tree_species.dart';
import '../state/favourites_controller.dart';
import '../state/planting_list_controller.dart';

/// Detailed tree view showing visuals, information, benefits, planting steps, favourites, and planting quantity.
class TreeDetailScreen extends StatelessWidget {
  const TreeDetailScreen({
    super.key,
    required this.tree,
    required this.favouritesController,
    required this.plantingListController,
  });

  final TreeSpecies tree;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;

  void _toggleFavourite(BuildContext context) {
    final wasFavourite = favouritesController.isFavourite(tree.id);
    favouritesController.toggleFavourite(tree.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasFavourite
                ? '${tree.commonName} removed from favourites'
                : '${tree.commonName} saved to favourites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _addToPlantingList(BuildContext context) {
    plantingListController.addOrIncrement(tree.id);
    final qty = plantingListController.quantityFor(tree.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${tree.commonName} added to planting list ($qty)'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final accent = AppTheme.tripPalette[
        tree.colorIndex.abs() % AppTheme.tripPalette.length];

    return ListenableBuilder(
      listenable: Listenable.merge([
        favouritesController,
        plantingListController,
      ]),
      builder: (context, _) {
        final isFav = favouritesController.isFavourite(tree.id);
        final qty = plantingListController.quantityFor(tree.id);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: accent,
                foregroundColor: Colors.white,
                actions: [
                  IconButton(
                    tooltip: isFav
                        ? 'Remove from favourites'
                        : 'Add to favourites',
                    onPressed: () => _toggleFavourite(context),
                    icon: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_border,
                      color: isFav ? const Color(0xFFFFB4AB) : Colors.white,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [accent, AppTheme.forestGreen],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -24,
                          bottom: -24,
                          child: Icon(
                            tree.category.icon,
                            size: 190,
                            color: Colors.white.withAlpha(36),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 56, 20, 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withAlpha(46),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        tree.category.label,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(55),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${tree.plantedCount} planted',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  tree.commonName,
                                  style: textTheme.headlineSmall?.copyWith(
                                    color: Colors.white,
                                    fontSize: 28,
                                  ),
                                ),
                                Text(
                                  tree.scientificName,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withAlpha(225),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(AppTheme.screenPadding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      children: [
                        Expanded(
                          child: _SpecCard(
                            icon: Icons.wb_sunny_outlined,
                            label: 'Sunlight',
                            value: tree.sunlight,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SpecCard(
                            icon: Icons.water_drop_outlined,
                            label: 'Water',
                            value: tree.waterNeeds,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _SpecCard(
                            icon: Icons.height_rounded,
                            label: 'Mature Height',
                            value: tree.matureHeight,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SpecCard(
                            icon: Icons.trending_up_rounded,
                            label: 'Growth Rate',
                            value: tree.growthRate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.sectionSpacing),
                    Text('About this Tree', style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.screenPadding),
                        child: Text(
                          tree.description,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                    if (tree.benefits.isNotEmpty) ...[
                      const SizedBox(height: AppTheme.sectionSpacing),
                      Text('Key Benefits', style: textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.screenPadding),
                          child: Column(
                            children: [
                              for (var i = 0; i < tree.benefits.length; i++) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.eco_rounded,
                                      size: 18,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        tree.benefits[i],
                                        style: textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                if (i < tree.benefits.length - 1)
                                  const SizedBox(height: 10),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (tree.plantingSteps.isNotEmpty) ...[
                      const SizedBox(height: AppTheme.sectionSpacing),
                      Text(
                        'Planting Instructions',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppTheme.screenPadding),
                          child: Column(
                            children: [
                              for (var i = 0;
                                  i < tree.plantingSteps.length;
                                  i++) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: colorScheme.primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        '${i + 1}',
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colorScheme.onPrimaryContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        tree.plantingSteps[i],
                                        style: textTheme.bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                if (i < tree.plantingSteps.length - 1)
                                  const SizedBox(height: 12),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => _toggleFavourite(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    child: Icon(
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? colorScheme.error : colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: qty > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppTheme.buttonRadius,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton(
                                  tooltip: 'Decrease quantity',
                                  onPressed: () => plantingListController
                                      .decrement(tree.id),
                                  icon: const Icon(Icons.remove_rounded),
                                ),
                                Text(
                                  '$qty in Planting List',
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Increase quantity',
                                  onPressed: () => plantingListController
                                      .addOrIncrement(tree.id),
                                  icon: const Icon(Icons.add_rounded),
                                ),
                              ],
                            ),
                          )
                        : FilledButton.icon(
                            onPressed: () => _addToPlantingList(context),
                            icon: const Icon(Icons.yard_outlined),
                            label: const Text('Add to Planting List'),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SpecCard extends StatelessWidget {
  const _SpecCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 18,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: textTheme.labelSmall),
                  Text(
                    value,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

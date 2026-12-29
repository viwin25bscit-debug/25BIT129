import 'package:material_ui/material_ui.dart';

import '../core/constants/tree_catalogue_data.dart';
import '../core/theme/app_theme.dart';
import '../models/tree_species.dart';
import '../state/favourites_controller.dart';
import '../state/planting_list_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';
import 'favourites_planting_screen.dart';
import 'tree_detail_screen.dart';

/// Searchable and filterable TREVIA tree catalogue with favourites and detail view.
class TreesScreen extends StatefulWidget {
  const TreesScreen({
    super.key,
    required this.favouritesController,
    required this.plantingListController,
  });

  final FavouritesController favouritesController;
  final PlantingListController plantingListController;

  @override
  State<TreesScreen> createState() => _TreesScreenState();
}

class _TreesScreenState extends State<TreesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  TreeCategory? _selectedCategory;
  bool _showFavouritesOnly = false;
  String _selectedGrowthRate = 'All';
  bool _sortByPlantedDesc = true;

  static const List<String> _growthRates = ['All', 'Fast', 'Medium', 'Slow'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
      _showFavouritesOnly = false;
      _selectedGrowthRate = 'All';
      _sortByPlantedDesc = true;
    });
  }

  List<TreeSpecies> get _filteredSpecies {
    final query = _query.trim().toLowerCase();
    final items = TreeCatalogueData.species.where((tree) {
      if (_showFavouritesOnly &&
          !widget.favouritesController.isFavourite(tree.id)) {
        return false;
      }
      if (_selectedCategory != null && tree.category != _selectedCategory) {
        return false;
      }
      if (_selectedGrowthRate != 'All' &&
          tree.growthRate != _selectedGrowthRate) {
        return false;
      }
      if (query.isEmpty) return true;
      return tree.commonName.toLowerCase().contains(query) ||
          tree.scientificName.toLowerCase().contains(query) ||
          tree.category.label.toLowerCase().contains(query);
    }).toList();

    items.sort((a, b) {
      if (_sortByPlantedDesc) {
        return b.plantedCount.compareTo(a.plantedCount);
      }
      return a.commonName.compareTo(b.commonName);
    });

    return items;
  }

  void _openTreeDetails(BuildContext context, TreeSpecies tree) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TreeDetailScreen(
          tree: tree,
          favouritesController: widget.favouritesController,
          plantingListController: widget.plantingListController,
        ),
      ),
    );
  }

  void _openMyTrees(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FavouritesPlantingScreen(
          favouritesController: widget.favouritesController,
          plantingListController: widget.plantingListController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final totalPlanted = TreeCatalogueData.species
        .fold<int>(0, (sum, tree) => sum + tree.plantedCount);

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.favouritesController,
        widget.plantingListController,
      ]),
      builder: (context, _) {
        final filtered = _filteredSpecies;
        final favCount = widget.favouritesController.count;
        final plannedCount = widget.plantingListController.totalSaplings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tree Catalogue'),
            actions: [
              IconButton(
                tooltip: 'Favourites & Planting List ($plannedCount)',
                onPressed: () => _openMyTrees(context),
                icon: Badge(
                  isLabelVisible: plannedCount > 0,
                  label: Text('$plannedCount'),
                  child: const Icon(Icons.yard_outlined),
                ),
              ),
              IconButton(
                tooltip: _sortByPlantedDesc
                    ? 'Sorted by most planted'
                    : 'Sorted by name',
                onPressed: () {
                  setState(() => _sortByPlantedDesc = !_sortByPlantedDesc);
                },
                icon: Icon(
                  _sortByPlantedDesc
                      ? Icons.sort_rounded
                      : Icons.sort_by_alpha_rounded,
                ),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.screenPadding,
                  AppTheme.screenPadding,
                  AppTheme.screenPadding,
                  0,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            label: 'Trees Planted',
                            value: '$totalPlanted',
                            icon: Icons.park_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatTile(
                            label: 'Favourites',
                            value: '$favCount',
                            icon: Icons.favorite_outline_rounded,
                            accentColor: AppTheme.leafGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search common or scientific name...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear search',
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: const Text('All'),
                              selected: _selectedCategory == null &&
                                  !_showFavouritesOnly,
                              onSelected: (_) {
                                setState(() {
                                  _selectedCategory = null;
                                  _showFavouritesOnly = false;
                                });
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(
                                _showFavouritesOnly
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 16,
                              ),
                              label: Text('Favourites ($favCount)'),
                              selected: _showFavouritesOnly,
                              onSelected: (selected) {
                                setState(() => _showFavouritesOnly = selected);
                              },
                            ),
                          ),
                          for (final category in TreeCategory.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                avatar: Icon(category.icon, size: 16),
                                label: Text(category.label),
                                selected: _selectedCategory == category,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory =
                                        selected ? category : null;
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          '${filtered.length} species',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            setState(() => _selectedGrowthRate = value);
                          },
                          itemBuilder: (context) => [
                            for (final rate in _growthRates)
                              PopupMenuItem(
                                value: rate,
                                child: Text(
                                  rate == 'All'
                                      ? 'All growth rates'
                                      : '$rate growth',
                                ),
                              ),
                          ],
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.tune_rounded, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                _selectedGrowthRate == 'All'
                                    ? 'Growth: All'
                                    : 'Growth: $_selectedGrowthRate',
                                style: textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ]),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: _showFavouritesOnly
                        ? Icons.favorite_border_rounded
                        : Icons.search_off_rounded,
                    title: _showFavouritesOnly
                        ? 'No favourite trees yet'
                        : 'No matching trees',
                    message: _showFavouritesOnly
                        ? 'Tap the heart on any tree to save it here.'
                        : 'Try another search term or clear your active filters.',
                    actionLabel: 'Reset filters',
                    onAction: _resetFilters,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.screenPadding,
                    0,
                    AppTheme.screenPadding,
                    AppTheme.screenPadding,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 260,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.80,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final tree = filtered[index];
                        final isFav =
                            widget.favouritesController.isFavourite(tree.id);
                        return _TreeCatalogueCard(
                          tree: tree,
                          isFavourite: isFav,
                          onTap: () => _openTreeDetails(context, tree),
                          onToggleFavourite: () => widget.favouritesController
                              .toggleFavourite(tree.id),
                        );
                      },
                      childCount: filtered.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TreeCatalogueCard extends StatelessWidget {
  const _TreeCatalogueCard({
    required this.tree,
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
  });

  final TreeSpecies tree;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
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
                      right: -10,
                      bottom: -10,
                      child: Icon(
                        tree.category.icon,
                        size: 76,
                        color: Colors.white.withAlpha(42),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(55),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${tree.plantedCount} planted',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: onToggleFavourite,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withAlpha(55),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isFavourite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 16,
                                    color: isFavourite
                                        ? const Color(0xFFFFB4AB)
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Icon(
                            tree.category.icon,
                            size: 30,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tree.commonName,
                      style: textTheme.titleMedium?.copyWith(fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tree.scientificName,
                      style: textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tree.category.label,
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

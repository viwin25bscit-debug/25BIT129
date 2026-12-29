import 'package:material_ui/material_ui.dart';

import '../core/constants/tree_catalogue_data.dart';
import '../core/theme/app_theme.dart';
import '../models/tree_species.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';

/// Searchable and filterable TREVIA tree catalogue with offline botanical visuals.
class TreesScreen extends StatefulWidget {
  const TreesScreen({super.key});

  @override
  State<TreesScreen> createState() => _TreesScreenState();
}

class _TreesScreenState extends State<TreesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  TreeCategory? _selectedCategory;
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
      _selectedGrowthRate = 'All';
      _sortByPlantedDesc = true;
    });
  }

  List<TreeSpecies> get _filteredSpecies {
    final query = _query.trim().toLowerCase();
    final items = TreeCatalogueData.species.where((tree) {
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

  void _showTreeDetails(BuildContext context, TreeSpecies tree) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = AppTheme.tripPalette[
        tree.colorIndex.abs() % AppTheme.tripPalette.length];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [accent, AppTheme.forestGreen],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -14,
                        bottom: -18,
                        child: Icon(
                          tree.category.icon,
                          size: 120,
                          color: Colors.white.withAlpha(38),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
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
                            const SizedBox(height: 8),
                            Text(
                              tree.commonName,
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              tree.scientificName,
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white.withAlpha(220),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  tree.description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _SpecPill(
                      icon: Icons.wb_sunny_outlined,
                      label: 'Sunlight',
                      value: tree.sunlight,
                    ),
                    _SpecPill(
                      icon: Icons.water_drop_outlined,
                      label: 'Water',
                      value: tree.waterNeeds,
                    ),
                    _SpecPill(
                      icon: Icons.height_rounded,
                      label: 'Height',
                      value: tree.matureHeight,
                    ),
                    _SpecPill(
                      icon: Icons.trending_up_rounded,
                      label: 'Growth',
                      value: tree.growthRate,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.check_rounded),
                    label: Text('${tree.plantedCount} planted in TREVIA'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredSpecies;
    final totalPlanted = TreeCatalogueData.species
        .fold<int>(0, (sum, tree) => sum + tree.plantedCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tree Catalogue'),
        actions: [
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
                        label: 'Species Listed',
                        value: '${TreeCatalogueData.species.length}',
                        icon: Icons.eco_outlined,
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
                // Category filter chips
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: const Text('All'),
                          selected: _selectedCategory == null,
                          onSelected: (_) {
                            setState(() => _selectedCategory = null);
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
                                _selectedCategory = selected ? category : null;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // Growth rate filter + count row
                Row(
                  children: [
                    Text(
                      '${filtered.length} ${filtered.length == 1 ? 'species' : 'species'}',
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
                              rate == 'All' ? 'All growth rates' : '$rate growth',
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
                icon: Icons.search_off_rounded,
                title: 'No matching trees',
                message: 'Try another search term or clear your active filters.',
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
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.80,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final tree = filtered[index];
                    return _TreeCatalogueCard(
                      tree: tree,
                      onTap: () => _showTreeDetails(context, tree),
                    );
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TreeCatalogueCard extends StatelessWidget {
  const _TreeCatalogueCard({
    required this.tree,
    required this.onTap,
  });

  final TreeSpecies tree;
  final VoidCallback onTap;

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
            // Offline botanical visual banner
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
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                          Icon(
                            tree.category.icon,
                            size: 32,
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

class _SpecPill extends StatelessWidget {
  const _SpecPill({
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: textTheme.labelSmall),
              Text(
                value,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

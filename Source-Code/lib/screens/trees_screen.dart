import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../widgets/stat_tile.dart';

/// Tracks planted tree batches and species across TREVIA sites.
class TreesScreen extends StatefulWidget {
  const TreesScreen({super.key});

  @override
  State<TreesScreen> createState() => _TreesScreenState();
}

class _TreesScreenState extends State<TreesScreen> {
  String _query = '';

  static const List<_TreeRecord> _records = [
    _TreeRecord(
      species: 'Neem (Azadirachta indica)',
      site: 'Greenbelt Park, Zone A',
      count: 420,
      status: 'Thriving',
    ),
    _TreeRecord(
      species: 'Banyan (Ficus benghalensis)',
      site: 'East Courtyard Lawn',
      count: 148,
      status: 'Healthy',
    ),
    _TreeRecord(
      species: 'Peepal (Ficus religiosa)',
      site: 'Riverside Trail',
      count: 265,
      status: 'Thriving',
    ),
    _TreeRecord(
      species: 'Gulmohar (Delonix regia)',
      site: 'Community Nursery',
      count: 195,
      status: 'Growing',
    ),
    _TreeRecord(
      species: 'Bamboo (Bambusa vulgaris)',
      site: 'North Slope Buffer',
      count: 220,
      status: 'Healthy',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final filtered = _records.where((record) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return record.species.toLowerCase().contains(q) ||
          record.site.toLowerCase().contains(q);
    }).toList();

    final totalCount =
        _records.fold<int>(0, (sum, record) => sum + record.count);

    return Scaffold(
      appBar: AppBar(title: const Text('Trees')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        children: [
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Total Trees',
                  value: '$totalCount',
                  icon: Icons.park_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Species',
                  value: '${_records.length}',
                  icon: Icons.eco_outlined,
                  accentColor: AppTheme.leafGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.sectionSpacing),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Search species or planting site...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 14),
          for (final record in filtered) ...[
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.park_rounded,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Text(
                  record.species,
                  style: textTheme.titleMedium?.copyWith(fontSize: 15),
                ),
                subtitle: Text(record.site, style: textTheme.bodySmall),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${record.count}',
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    Text(
                      record.status,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _TreeRecord {
  const _TreeRecord({
    required this.species,
    required this.site,
    required this.count,
    required this.status,
  });

  final String species;
  final String site;
  final int count;
  final String status;
}

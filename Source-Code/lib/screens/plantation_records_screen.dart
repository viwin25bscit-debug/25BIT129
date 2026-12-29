import 'package:material_ui/material_ui.dart';

import '../core/constants/tree_catalogue_data.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/plantation_record.dart';
import '../state/plantation_records_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';

/// Displays, searches, filters, edits, and deletes saved planting history records.
class PlantationRecordsScreen extends StatefulWidget {
  const PlantationRecordsScreen({
    super.key,
    required this.recordsController,
  });

  final PlantationRecordsController recordsController;

  @override
  State<PlantationRecordsScreen> createState() =>
      _PlantationRecordsScreenState();
}

class _PlantationRecordsScreenState extends State<PlantationRecordsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  GrowthStage? _selectedStage;
  bool _sortByNewest = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedStage = null;
      _sortByNewest = true;
    });
  }

  List<PlantationRecord> _filterRecords(List<PlantationRecord> all) {
    final query = _query.trim().toLowerCase();
    final filtered = all.where((record) {
      if (_selectedStage != null && record.growthStage != _selectedStage) {
        return false;
      }
      if (query.isEmpty) return true;
      return record.speciesName.toLowerCase().contains(query) ||
          record.location.toLowerCase().contains(query) ||
          record.notes.toLowerCase().contains(query) ||
          record.growthStage.label.toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      if (_sortByNewest) {
        return b.plantedDate.compareTo(a.plantedDate);
      }
      return b.quantity.compareTo(a.quantity);
    });

    return filtered;
  }

  void _openForm(BuildContext context, {PlantationRecord? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PlantationFormSheet(
        existing: existing,
        onSave: (record) {
          if (existing == null) {
            widget.recordsController.addRecord(record);
          } else {
            widget.recordsController.updateRecord(record);
          }
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  existing == null
                      ? 'Saved plantation record for ${record.speciesName}'
                      : 'Updated ${record.speciesName} record',
                ),
                duration: const Duration(seconds: 2),
              ),
            );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PlantationRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete record?'),
        content: Text(
          'Remove ${record.speciesName} (${record.quantity}) logged at ${record.location}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await widget.recordsController.deleteRecord(record.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted ${record.speciesName} record'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.recordsController.addRecord(record),
          ),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.recordsController,
      builder: (context, _) {
        final allRecords = widget.recordsController.records;
        final filtered = _filterRecords(allRecords);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Planting History'),
            actions: [
              IconButton(
                tooltip: _sortByNewest
                    ? 'Sorted by newest'
                    : 'Sorted by highest quantity',
                onPressed: () {
                  setState(() => _sortByNewest = !_sortByNewest);
                },
                icon: Icon(
                  _sortByNewest
                      ? Icons.schedule_rounded
                      : Icons.bar_chart_rounded,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Log Plantation'),
          ),
          body: allRecords.isEmpty
              ? EmptyState(
                  icon: Icons.edit_note_rounded,
                  title: 'No plantation records yet',
                  message:
                      'Log your first tree planting session with species, quantity, location, and growth details.',
                  actionLabel: 'Log Plantation',
                  onAction: () => _openForm(context),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.screenPadding,
                    AppTheme.screenPadding,
                    AppTheme.screenPadding,
                    96,
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            label: 'Records Logged',
                            value: '${widget.recordsController.recordCount}',
                            icon: Icons.assignment_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatTile(
                            label: 'Trees Logged',
                            value:
                                '${widget.recordsController.totalTreesLogged}',
                            icon: Icons.park_outlined,
                            accentColor: AppTheme.leafGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search species, site, or notes...',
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
                              selected: _selectedStage == null,
                              onSelected: (_) {
                                setState(() => _selectedStage = null);
                              },
                            ),
                          ),
                          for (final stage in GrowthStage.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                avatar: Icon(stage.icon, size: 16),
                                label: Text(stage.label),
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
                    const SizedBox(height: 10),
                    Text(
                      '${filtered.length} of ${allRecords.length} records',
                      style: textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (filtered.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No matching records',
                          message:
                              'Try another search term or clear your active stage filter.',
                          actionLabel: 'Reset filters',
                          onAction: _resetFilters,
                        ),
                      )
                    else
                      for (final record in filtered) ...[
                        _RecordCard(
                          record: record,
                          onEdit: () => _openForm(context, existing: record),
                          onDelete: () => _confirmDelete(context, record),
                        ),
                        const SizedBox(height: 12),
                      ],
                  ],
                ),
        );
      },
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.onEdit,
    required this.onDelete,
  });

  final PlantationRecord record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    record.growthStage.icon,
                    color: colorScheme.onPrimaryContainer,
                  ),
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
                IconButton(
                  tooltip: 'Edit record',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
                IconButton(
                  tooltip: 'Delete record',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _BadgeChip(
                  label: record.growthStage.label,
                  color: colorScheme.primary,
                ),
                if (record.heightCm > 0)
                  _BadgeChip(
                    label: '${record.heightCm.toStringAsFixed(0)} cm tall',
                    color: colorScheme.secondary,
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

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _PlantationFormSheet extends StatefulWidget {
  const _PlantationFormSheet({
    required this.onSave,
    this.existing,
  });

  final PlantationRecord? existing;
  final ValueChanged<PlantationRecord> onSave;

  @override
  State<_PlantationFormSheet> createState() => _PlantationFormSheetState();
}

class _PlantationFormSheetState extends State<_PlantationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _speciesController;
  late final TextEditingController _quantityController;
  late final TextEditingController _locationController;
  late final TextEditingController _heightController;
  late final TextEditingController _notesController;
  late DateTime _selectedDate;
  late GrowthStage _growthStage;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _speciesController =
        TextEditingController(text: existing?.speciesName ?? '');
    _quantityController = TextEditingController(
      text: existing != null ? '${existing.quantity}' : '1',
    );
    _locationController =
        TextEditingController(text: existing?.location ?? '');
    _heightController = TextEditingController(
      text: existing != null && existing.heightCm > 0
          ? existing.heightCm.toStringAsFixed(0)
          : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _selectedDate = existing?.plantedDate ?? DateTime.now();
    _growthStage = existing?.growthStage ?? GrowthStage.newlyPlanted;
  }

  @override
  void dispose() {
    _speciesController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    _heightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final record = PlantationRecord(
      id: widget.existing?.id ??
          'rec-${DateTime.now().microsecondsSinceEpoch}',
      speciesName: _speciesController.text.trim(),
      quantity: int.parse(_quantityController.text.trim()),
      plantedDate: _selectedDate,
      location: _locationController.text.trim(),
      growthStage: _growthStage,
      heightCm: double.tryParse(_heightController.text.trim()) ?? 0,
      notes: _notesController.text.trim(),
    );

    widget.onSave(record);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
                  widget.existing == null
                      ? 'Log Plantation Record'
                      : 'Edit Plantation Record',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final tree in TreeCatalogueData.species)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(tree.commonName),
                            onPressed: () {
                              _speciesController.text = tree.commonName;
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _speciesController,
                  decoration: const InputDecoration(
                    labelText: 'Tree species *',
                    prefixIcon: Icon(Icons.eco_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a tree species name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantity *',
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                        validator: (value) {
                          final parsed = int.tryParse((value ?? '').trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Enter > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _heightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Height (cm)',
                          prefixIcon: Icon(Icons.height_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location / Site *',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter the planting location';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date planted',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(Formatters.fullDate(_selectedDate)),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Growth stage', style: textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final stage in GrowthStage.values)
                      ChoiceChip(
                        avatar: Icon(stage.icon, size: 16),
                        label: Text(stage.label),
                        selected: _growthStage == stage,
                        onSelected: (_) {
                          setState(() => _growthStage = stage);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Growth notes',
                    hintText: 'Soil condition, watering, new shoots...',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      widget.existing == null ? 'Save Record' : 'Update Record',
                    ),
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

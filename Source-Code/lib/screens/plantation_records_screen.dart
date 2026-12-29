import 'package:material_ui/material_ui.dart';

import '../core/constants/tree_catalogue_data.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/plantation_record.dart';
import '../state/plantation_records_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_tile.dart';

/// Displays saved plantation records and opens a validated form to log new ones.
class PlantationRecordsScreen extends StatelessWidget {
  const PlantationRecordsScreen({
    super.key,
    required this.recordsController,
  });

  final PlantationRecordsController recordsController;

  void _openForm(BuildContext context, {PlantationRecord? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PlantationFormSheet(
        existing: existing,
        onSave: (record) {
          if (existing == null) {
            recordsController.addRecord(record);
          } else {
            recordsController.updateRecord(record);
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: recordsController,
      builder: (context, _) {
        final records = recordsController.records;

        return Scaffold(
          appBar: AppBar(title: const Text('Plantation Records')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Log Plantation'),
          ),
          body: records.isEmpty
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
                            value: '${recordsController.recordCount}',
                            icon: Icons.assignment_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatTile(
                            label: 'Trees Logged',
                            value: '${recordsController.totalTreesLogged}',
                            icon: Icons.park_outlined,
                            accentColor: AppTheme.leafGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.sectionSpacing),
                    for (final record in records) ...[
                      _RecordCard(
                        record: record,
                        onEdit: () => _openForm(context, existing: record),
                        onDelete: () {
                          recordsController.deleteRecord(record.id);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Deleted ${record.speciesName} record',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        },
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
                PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') onEdit();
                    if (action == 'delete') onDelete();
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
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
    _growthStage = existing?.growthStage ?? GrowthStage.sapling;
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
                // Quick species suggestions from catalogue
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

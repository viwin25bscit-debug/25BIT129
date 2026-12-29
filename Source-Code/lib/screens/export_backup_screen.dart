import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../services/export_backup_service.dart';
import '../services/storage_service.dart';
import '../state/community_feed_controller.dart';
import '../state/events_controller.dart';
import '../state/favourites_controller.dart';
import '../state/plantation_records_controller.dart';
import '../state/planting_list_controller.dart';
import '../state/settings_controller.dart';

/// Offline CSV/PDF export and validated local JSON backup & restore screen.
class ExportBackupScreen extends StatefulWidget {
  const ExportBackupScreen({
    super.key,
    required this.storage,
    required this.settingsController,
    required this.favouritesController,
    required this.plantingListController,
    required this.recordsController,
    required this.eventsController,
    required this.feedController,
  });

  final StorageService storage;
  final SettingsController settingsController;
  final FavouritesController favouritesController;
  final PlantingListController plantingListController;
  final PlantationRecordsController recordsController;
  final EventsController eventsController;
  final CommunityFeedController feedController;

  @override
  State<ExportBackupScreen> createState() => _ExportBackupScreenState();
}

class _ExportBackupScreenState extends State<ExportBackupScreen> {
  static const String localBackupKey = 'trevia_local_backup_v1';

  String? _savedBackupJson;
  BackupPayload? _savedBackupMeta;

  @override
  void initState() {
    super.initState();
    _loadBackupMeta();
  }

  Future<void> _loadBackupMeta() async {
    final raw = await widget.storage.readString(localBackupKey);
    if (!mounted) return;
    if (raw == null || raw.isEmpty) {
      setState(() {
        _savedBackupJson = null;
        _savedBackupMeta = null;
      });
      return;
    }
    try {
      final parsed = ExportBackupService.validateAndParseBackupJson(raw);
      setState(() {
        _savedBackupJson = raw;
        _savedBackupMeta = parsed;
      });
    } on FormatException {
      setState(() {
        _savedBackupJson = null;
        _savedBackupMeta = null;
      });
    }
  }

  String _generateCurrentBackupJson() {
    return ExportBackupService.createBackupJson(
      settings: widget.settingsController.settings,
      favouriteTreeIds: widget.favouritesController.favouriteIds,
      plantingList: widget.plantingListController.items,
      records: widget.recordsController.records,
      events: widget.eventsController.events,
      registeredEventIds: widget.eventsController.registeredEventIds,
      posts: widget.feedController.posts,
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _exportCsv() async {
    final csv = ExportBackupService.buildPlantationRecordsCsv(
      widget.recordsController.records,
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('CSV Export Preview'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: SelectableText(
              csv,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: csv));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              _showSnackBar('CSV copied to clipboard');
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy CSV'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf() async {
    final pdfBytes = ExportBackupService.buildPlantationReportPdf(
      profileName: widget.settingsController.profileName,
      records: widget.recordsController.records,
      eventsJoined: widget.eventsController.registeredCount,
      plannedSaplings: widget.plantingListController.totalSaplings,
    );
    final summary = ExportBackupService.buildReportLines(
      profileName: widget.settingsController.profileName,
      records: widget.recordsController.records,
      eventsJoined: widget.eventsController.registeredCount,
      plannedSaplings: widget.plantingListController.totalSaplings,
    );
    final sizeKb = (pdfBytes.length / 1024).toStringAsFixed(1);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('PDF Report Ready ($sizeKb KB)'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: SelectableText(
              summary,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: base64Encode(pdfBytes)),
              );
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              _showSnackBar('PDF base64 payload copied ($sizeKb KB)');
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy PDF'),
          ),
        ],
      ),
    );
  }

  Future<void> _createLocalBackup() async {
    final json = _generateCurrentBackupJson();
    await widget.storage.writeString(localBackupKey, json);
    await _loadBackupMeta();
    if (!mounted) return;
    _showSnackBar('Local backup snapshot saved');
  }

  Future<void> _copyBackupJson() async {
    final json = _savedBackupJson ?? _generateCurrentBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    _showSnackBar('Backup JSON copied to clipboard');
  }

  Future<void> _applyRestore(BackupPayload payload) async {
    await Future.wait([
      widget.storage.writeString(
        SettingsController.storageKey,
        jsonEncode(payload.settings.toJson()),
      ),
      widget.storage.writeString(
        FavouritesController.storageKey,
        jsonEncode(payload.favouriteTreeIds),
      ),
      widget.storage.writeString(
        PlantingListController.storageKey,
        jsonEncode(payload.plantingList),
      ),
      widget.storage.writeString(
        PlantationRecordsController.storageKey,
        jsonEncode(payload.records.map((r) => r.toJson()).toList()),
      ),
      widget.storage.writeString(
        EventsController.storageKey,
        jsonEncode(payload.events.map((e) => e.toJson()).toList()),
      ),
      widget.storage.writeString(
        EventsController.registrationsKey,
        jsonEncode(payload.registeredEventIds),
      ),
      widget.storage.writeString(
        CommunityFeedController.storageKey,
        jsonEncode(payload.posts.map((p) => p.toJson()).toList()),
      ),
    ]);

    await Future.wait([
      widget.settingsController.load(),
      widget.favouritesController.load(),
      widget.plantingListController.load(),
      widget.recordsController.load(),
      widget.eventsController.load(),
      widget.feedController.load(),
    ]);
  }

  Future<void> _restoreFromSaved() async {
    final raw = _savedBackupJson;
    if (raw == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore local backup?'),
        content: Text(
          'Replace current data with the snapshot from '
          '${Formatters.fullDate(_savedBackupMeta!.exportedAt)} '
          '(${_savedBackupMeta!.records.length} records, '
          '${_savedBackupMeta!.events.length} events)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final payload = ExportBackupService.validateAndParseBackupJson(raw);
      await _applyRestore(payload);
      if (!mounted) return;
      _showSnackBar('Backup restored successfully');
    } on FormatException catch (err) {
      if (!mounted) return;
      _showSnackBar('Restore failed: ${err.message}');
    }
  }

  Future<void> _restoreFromPasteDialog() async {
    final controller = TextEditingController();
    String? errorText;

    final raw = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Restore from JSON Backup'),
          content: SizedBox(
            width: 480,
            child: TextField(
              controller: controller,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'Paste TREVIA backup JSON here...',
                errorText: errorText,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                try {
                  ExportBackupService.validateAndParseBackupJson(
                    controller.text,
                  );
                  Navigator.of(dialogContext).pop(controller.text);
                } on FormatException catch (err) {
                  setDialogState(() => errorText = err.message);
                }
              },
              child: const Text('Validate & Restore'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();
    if (raw == null || !mounted) return;

    final payload = ExportBackupService.validateAndParseBackupJson(raw);
    await _applyRestore(payload);
    if (!mounted) return;
    _showSnackBar('Restored ${payload.records.length} records from backup');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final meta = _savedBackupMeta;

    return Scaffold(
      appBar: AppBar(title: const Text('Export & Backup')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        children: [
          Text('Export Data', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: const Text('Export Plantation Records (CSV)'),
                  subtitle: Text(
                    '${widget.recordsController.recordCount} records ready for spreadsheets',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _exportCsv,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: const Text('Export Summary Report (PDF)'),
                  subtitle: const Text(
                    'Generate a single-page PDF 1.4 report offline',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _exportPdf,
                ),
              ],
            ),
          ),

          const SizedBox(height: AppTheme.sectionSpacing),

          Text('Local Backup & Restore', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Create Local Backup'),
                  subtitle: Text(
                    meta != null
                        ? 'Last saved: ${Formatters.fullDate(meta.exportedAt)} '
                            '(${meta.records.length} records)'
                        : 'Save a safe local snapshot of all TREVIA data',
                  ),
                  trailing: FilledButton(
                    onPressed: _createLocalBackup,
                    child: const Text('Save'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.copy_all_outlined),
                  title: const Text('Copy Backup JSON'),
                  subtitle: const Text('Store a copy externally for safety'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _copyBackupJson,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('Restore Last Local Backup'),
                  subtitle: Text(
                    meta != null
                        ? 'Verified snapshot ready to restore'
                        : 'No local snapshot saved yet',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  enabled: meta != null,
                  onTap: meta != null ? _restoreFromSaved : null,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.file_upload_outlined),
                  title: const Text('Restore from Pasted JSON'),
                  subtitle: const Text('Validates schema before restoring'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _restoreFromPasteDialog,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

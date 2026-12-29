import 'dart:convert';
import 'dart:typed_data';

import '../core/utils/formatters.dart';
import '../models/app_settings.dart';
import '../models/community_models.dart';
import '../models/feed_post.dart';
import '../models/plantation_record.dart';

/// Parsed and validated TREVIA backup payload ready for safe restore.
class BackupPayload {
  const BackupPayload({
    required this.exportedAt,
    required this.settings,
    required this.favouriteTreeIds,
    required this.plantingList,
    required this.records,
    required this.events,
    required this.registeredEventIds,
    required this.posts,
  });

  final DateTime exportedAt;
  final AppSettings settings;
  final List<String> favouriteTreeIds;
  final Map<String, int> plantingList;
  final List<PlantationRecord> records;
  final List<PlantingEvent> events;
  final List<String> registeredEventIds;
  final List<FeedPost> posts;
}

/// Pure-Dart service for CSV/PDF export generation and safe JSON backup/restore.
class ExportBackupService {
  ExportBackupService._();

  static const int currentSchemaVersion = 1;
  static const String appId = 'TREVIA';

  /// Generates an RFC-4180 CSV string for saved plantation records.
  static String buildPlantationRecordsCsv(List<PlantationRecord> records) {
    final buffer = StringBuffer();
    buffer.writeln(
      'ID,Species,Quantity,Planted Date,Location,Growth Stage,Height (cm),Notes',
    );

    for (final record in records) {
      buffer.writeln([
        _escapeCsv(record.id),
        _escapeCsv(record.speciesName),
        record.quantity.toString(),
        _escapeCsv(Formatters.fullDate(record.plantedDate)),
        _escapeCsv(record.location),
        _escapeCsv(record.growthStage.label),
        record.heightCm.toStringAsFixed(0),
        _escapeCsv(record.notes),
      ].join(','));
    }

    return buffer.toString();
  }

  /// Generates a human-readable plain summary suitable for PDF preview or text export.
  static String buildReportLines({
    required String profileName,
    required List<PlantationRecord> records,
    required int eventsJoined,
    required int plannedSaplings,
  }) {
    final totalTrees =
        records.fold<int>(0, (sum, record) => sum + record.quantity);
    final buffer = StringBuffer();
    buffer.writeln('TREVIA Plantation Report');
    buffer.writeln('Generated: ${Formatters.fullDate(DateTime.now())}');
    buffer.writeln('Member: $profileName');
    buffer.writeln('----------------------------------------');
    buffer.writeln('Total Trees Logged: $totalTrees');
    buffer.writeln('Total Records: ${records.length}');
    buffer.writeln('Planned Saplings: $plannedSaplings');
    buffer.writeln('Events Joined: $eventsJoined');
    buffer.writeln('----------------------------------------');
    buffer.writeln('Saved Plantation Records:');
    for (final record in records) {
      buffer.writeln(
        '- ${record.speciesName} (${record.quantity}) | '
        '${Formatters.fullDate(record.plantedDate)} | '
        '${record.location} | ${record.growthStage.label}',
      );
    }
    return buffer.toString();
  }

  /// Builds a valid, single-page PDF 1.4 document in pure Dart (zero native deps).
  static Uint8List buildPlantationReportPdf({
    required String profileName,
    required List<PlantationRecord> records,
    required int eventsJoined,
    required int plannedSaplings,
  }) {
    final lines = buildReportLines(
      profileName: profileName,
      records: records,
      eventsJoined: eventsJoined,
      plannedSaplings: plannedSaplings,
    ).split('\n');

    final content = StringBuffer()
      ..writeln('BT')
      ..writeln('/F1 11 Tf')
      ..writeln('48 760 Td')
      ..writeln('16 TL');

    for (final line in lines.take(42)) {
      final safe = _escapePdfText(line);
      content.writeln('($safe) Tj T*');
    }
    content.writeln('ET');

    final streamBytes = latin1.encode(content.toString());
    final objects = <String>[
      '1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n',
      '2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n',
      '3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
          '/Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >> endobj\n',
      '4 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n',
      '5 0 obj << /Length ${streamBytes.length} >> stream\n'
          '${content}endstream endobj\n',
    ];

    final pdf = StringBuffer('%PDF-1.4\n');
    final offsets = <int>[0];
    for (final obj in objects) {
      offsets.add(pdf.length);
      pdf.write(obj);
    }

    final xrefOffset = pdf.length;
    pdf.writeln('xref');
    pdf.writeln('0 ${objects.length + 1}');
    pdf.writeln('0000000000 65535 f ');
    for (var i = 1; i < offsets.length; i++) {
      pdf.writeln('${offsets[i].toString().padLeft(10, '0')} 00000 n ');
    }
    pdf.writeln('trailer << /Size ${objects.length + 1} /Root 1 0 R >>');
    pdf.writeln('startxref');
    pdf.writeln('$xrefOffset');
    pdf.write('%%EOF');

    return Uint8List.fromList(latin1.encode(pdf.toString()));
  }

  /// Creates a versioned JSON backup string containing all local TREVIA data.
  static String createBackupJson({
    required AppSettings settings,
    required Set<String> favouriteTreeIds,
    required Map<String, int> plantingList,
    required List<PlantationRecord> records,
    required List<PlantingEvent> events,
    required Set<String> registeredEventIds,
    required List<FeedPost> posts,
  }) {
    final map = <String, dynamic>{
      'app': appId,
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'favouriteTreeIds': favouriteTreeIds.toList(),
      'plantingList': plantingList,
      'records': records.map((record) => record.toJson()).toList(),
      'events': events.map((event) => event.toJson()).toList(),
      'registeredEventIds': registeredEventIds.toList(),
      'posts': posts.map((post) => post.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Validates and parses a JSON backup string before any destructive restore.
  static BackupPayload validateAndParseBackupJson(String rawJson) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException {
      throw const FormatException('Invalid JSON format.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }

    if (decoded['app'] != appId) {
      throw const FormatException('This file is not a valid TREVIA backup.');
    }

    final version = decoded['schemaVersion'];
    if (version is! int || version > currentSchemaVersion) {
      throw const FormatException('Unsupported backup schema version.');
    }

    final settingsJson = decoded['settings'] as Map<String, dynamic>? ?? {};
    final favs = (decoded['favouriteTreeIds'] as List<dynamic>? ?? [])
        .whereType<String>()
        .toList();

    final listMap = <String, int>{};
    final rawList = decoded['plantingList'] as Map<String, dynamic>? ?? {};
    rawList.forEach((key, value) {
      final qty = (value as num?)?.toInt() ?? 0;
      if (qty > 0) listMap[key] = qty;
    });

    final records = (decoded['records'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(PlantationRecord.fromJson)
        .toList();

    final events = (decoded['events'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(PlantingEvent.fromJson)
        .toList();

    final regIds = (decoded['registeredEventIds'] as List<dynamic>? ?? [])
        .whereType<String>()
        .toList();

    final posts = (decoded['posts'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(FeedPost.fromJson)
        .toList();

    return BackupPayload(
      exportedAt: DateTime.tryParse(decoded['exportedAt'] as String? ?? '') ??
          DateTime.now(),
      settings: AppSettings.fromJson(settingsJson),
      favouriteTreeIds: favs,
      plantingList: listMap,
      records: records,
      events: events,
      registeredEventIds: regIds,
      posts: posts,
    );
  }

  static String _escapeCsv(String value) {
    final needsQuotes = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  static String _escapePdfText(String value) {
    return value
        .replaceAll(r'\', r'\\')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)')
        .replaceAll(RegExp(r'[^\x20-\x7E]'), ' ');
  }
}

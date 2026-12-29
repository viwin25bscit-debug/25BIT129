import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/plantation_record.dart';
import '../services/storage_service.dart';

/// Offline-first controller persisting plantation records and growth statuses via StorageService.
class PlantationRecordsController extends ChangeNotifier {
  PlantationRecordsController(this._storage);

  static const String storageKey = 'trevia_plantation_records_v1';

  final StorageService _storage;
  List<PlantationRecord> _records = [];

  List<PlantationRecord> get records => List.unmodifiable(_records);

  int get recordCount => _records.length;

  int get totalTreesLogged =>
      _records.fold<int>(0, (sum, record) => sum + record.quantity);

  int countByStage(GrowthStage stage) =>
      _records.where((record) => record.growthStage == stage).length;

  int treesByStage(GrowthStage stage) => _records
      .where((record) => record.growthStage == stage)
      .fold<int>(0, (sum, record) => sum + record.quantity);

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw == null || raw.isEmpty) {
      final today = DateTime.now();
      _records = [
        PlantationRecord(
          id: 'rec-seed-1',
          speciesName: 'Neem',
          quantity: 12,
          plantedDate: today.subtract(const Duration(days: 10)),
          location: 'Greenbelt Park, Zone A',
          growthStage: GrowthStage.newlyPlanted,
          heightCm: 48,
          notes: 'Mulched with dry leaves; healthy new shoots.',
        ),
        PlantationRecord(
          id: 'rec-seed-2',
          speciesName: 'Peepal',
          quantity: 6,
          plantedDate: today.subtract(const Duration(days: 28)),
          location: 'East Courtyard Lawn',
          growthStage: GrowthStage.healthy,
          heightCm: 92,
          notes: 'Watered weekly; strong stem development.',
        ),
        PlantationRecord(
          id: 'rec-seed-3',
          speciesName: 'Gulmohar',
          quantity: 4,
          plantedDate: today.subtract(const Duration(days: 19)),
          location: 'West Walkway',
          growthStage: GrowthStage.needsAttention,
          heightCm: 36,
          notes: 'Leaves slightly dry; schedule extra watering this week.',
        ),
      ];
      await _persist();
    } else {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _records = decoded
          .whereType<Map<String, dynamic>>()
          .map(PlantationRecord.fromJson)
          .toList()
        ..sort((a, b) => b.plantedDate.compareTo(a.plantedDate));
    }
    notifyListeners();
  }

  Future<void> addRecord(PlantationRecord record) async {
    _records = [record, ..._records]
      ..sort((a, b) => b.plantedDate.compareTo(a.plantedDate));
    await _persist();
    notifyListeners();
  }

  Future<void> updateRecord(PlantationRecord updated) async {
    _records = [
      for (final record in _records)
        if (record.id == updated.id) updated else record,
    ]..sort((a, b) => b.plantedDate.compareTo(a.plantedDate));
    await _persist();
    notifyListeners();
  }

  Future<void> updateGrowthStage(String recordId, GrowthStage stage) async {
    _records = [
      for (final record in _records)
        if (record.id == recordId)
          record.copyWith(growthStage: stage)
        else
          record,
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteRecord(String id) async {
    _records = _records.where((record) => record.id != id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.writeString(
      storageKey,
      jsonEncode(_records.map((record) => record.toJson()).toList()),
    );
  }
}

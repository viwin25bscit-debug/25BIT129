import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// Persists tree planting list quantities locally via StorageService.
class PlantingListController extends ChangeNotifier {
  PlantingListController(this._storage);

  static const String storageKey = 'trevia_planting_list_v1';

  final StorageService _storage;
  final Map<String, int> _quantities = {};

  Map<String, int> get items => Map.unmodifiable(_quantities);

  int get uniqueCount => _quantities.length;

  int get totalSaplings =>
      _quantities.values.fold<int>(0, (sum, qty) => sum + qty);

  int quantityFor(String treeId) => _quantities[treeId] ?? 0;

  bool contains(String treeId) => (_quantities[treeId] ?? 0) > 0;

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _quantities.clear();
      decoded.forEach((key, value) {
        final qty = (value as num?)?.toInt() ?? 0;
        if (qty > 0) {
          _quantities[key] = qty;
        }
      });
      notifyListeners();
    }
  }

  Future<void> addOrIncrement(String treeId, {int by = 1}) async {
    final next = (_quantities[treeId] ?? 0) + by;
    if (next <= 0) {
      _quantities.remove(treeId);
    } else {
      _quantities[treeId] = next;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> decrement(String treeId) async {
    final current = _quantities[treeId] ?? 0;
    if (current <= 1) {
      _quantities.remove(treeId);
    } else {
      _quantities[treeId] = current - 1;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> setQuantity(String treeId, int quantity) async {
    if (quantity <= 0) {
      _quantities.remove(treeId);
    } else {
      _quantities[treeId] = quantity;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> remove(String treeId) async {
    _quantities.remove(treeId);
    await _persist();
    notifyListeners();
  }

  Future<void> clearAll() async {
    _quantities.clear();
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.writeString(storageKey, jsonEncode(_quantities));
  }
}

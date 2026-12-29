import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// Persists favourite tree species IDs offline using StorageService.
class FavouritesController extends ChangeNotifier {
  FavouritesController(this._storage);

  static const String storageKey = 'trevia_favourite_trees_v1';

  final StorageService _storage;
  final Set<String> _favouriteIds = {};

  Set<String> get favouriteIds => Set.unmodifiable(_favouriteIds);
  int get count => _favouriteIds.length;

  bool isFavourite(String treeId) => _favouriteIds.contains(treeId);

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _favouriteIds
        ..clear()
        ..addAll(decoded.whereType<String>());
      notifyListeners();
    }
  }

  Future<void> toggleFavourite(String treeId) async {
    if (_favouriteIds.contains(treeId)) {
      _favouriteIds.remove(treeId);
    } else {
      _favouriteIds.add(treeId);
    }
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.writeString(
      storageKey,
      jsonEncode(_favouriteIds.toList()),
    );
  }
}

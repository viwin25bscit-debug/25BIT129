import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/constants/sample_data.dart';
import '../models/trip.dart';
import '../services/storage_service.dart';

/// Manages trips, derived stats, and local JSON persistence.
class TripController extends ChangeNotifier {
  TripController(this._storage);

  static const String storageKey = 'trevia_trips_v1';

  final StorageService _storage;
  List<Trip> _trips = [];
  bool _isLoaded = false;

  List<Trip> get trips => List.unmodifiable(_trips);
  bool get isLoaded => _isLoaded;

  List<Trip> get upcomingTrips =>
      _trips.where((trip) => trip.isUpcoming()).toList()
        ..sort((a, b) => a.startDate.compareTo(b.startDate));

  Trip? get nextTrip => upcomingTrips.isEmpty ? null : upcomingTrips.first;

  double get totalSpent =>
      _trips.fold(0, (sum, trip) => sum + trip.totalSpent);

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw == null || raw.isEmpty) {
      _trips = SampleData.initialTrips();
      await _persist();
    } else {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _trips = decoded
          .whereType<Map<String, dynamic>>()
          .map(Trip.fromJson)
          .toList();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addTrip(Trip trip) async {
    _trips = [..._trips, trip];
    await _persist();
    notifyListeners();
  }

  Future<void> updateTrip(Trip updated) async {
    _trips = [
      for (final trip in _trips)
        if (trip.id == updated.id) updated else trip,
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteTrip(String tripId) async {
    _trips = _trips.where((trip) => trip.id != tripId).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> resetSampleData() async {
    _trips = SampleData.initialTrips();
    await _persist();
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _trips = [];
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final encoded = jsonEncode(_trips.map((trip) => trip.toJson()).toList());
    await _storage.writeString(storageKey, encoded);
  }
}

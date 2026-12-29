import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/constants/community_sample_data.dart';
import '../models/community_models.dart';
import '../services/storage_service.dart';

/// Persists plantation events and participant registrations with duplicate prevention.
class EventsController extends ChangeNotifier {
  EventsController(this._storage);

  static const String storageKey = 'trevia_events_v1';
  static const String registrationsKey = 'trevia_registered_events_v1';

  final StorageService _storage;
  List<PlantingEvent> _events = [];
  final Set<String> _registeredEventIds = {};

  List<PlantingEvent> get events => List.unmodifiable(_events);

  Set<String> get registeredEventIds => Set.unmodifiable(_registeredEventIds);

  int get registeredCount => _registeredEventIds.length;

  bool isRegistered(String eventId) => _registeredEventIds.contains(eventId);

  int countByStatus(EventStatus status) =>
      _events.where((event) => event.status == status).length;

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw == null || raw.isEmpty) {
      _events = List.of(CommunitySampleData.events);
      await _persistEvents();
    } else {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _events = decoded
          .whereType<Map<String, dynamic>>()
          .map(PlantingEvent.fromJson)
          .toList();
    }

    final rawRegs = await _storage.readString(registrationsKey);
    if (rawRegs == null || rawRegs.isEmpty) {
      _registeredEventIds
        ..clear()
        ..addAll(
          _events
              .where((event) =>
                  event.isJoined && event.status != EventStatus.completed)
              .map((event) => event.id),
        );
      await _persistRegistrations();
    } else {
      final decodedRegs = jsonDecode(rawRegs) as List<dynamic>;
      _registeredEventIds
        ..clear()
        ..addAll(decodedRegs.whereType<String>());
    }

    // Keep each event's isJoined flag strictly in sync with _registeredEventIds
    _events = [
      for (final event in _events)
        event.copyWith(isJoined: _registeredEventIds.contains(event.id)),
    ];

    notifyListeners();
  }

  Future<void> addEvent(PlantingEvent event) async {
    _events = [
      event.copyWith(isJoined: _registeredEventIds.contains(event.id)),
      ..._events,
    ];
    await _persistEvents();
    notifyListeners();
  }

  Future<void> updateEvent(PlantingEvent updated) async {
    // If an event becomes completed, keep its registration state read-only.
    _events = [
      for (final event in _events)
        if (event.id == updated.id)
          updated.copyWith(isJoined: _registeredEventIds.contains(updated.id))
        else
          event,
    ];
    await _persistEvents();
    notifyListeners();
  }

  Future<void> deleteEvent(String eventId) async {
    _events = _events.where((event) => event.id != eventId).toList();
    final removedReg = _registeredEventIds.remove(eventId);
    await _persistEvents();
    if (removedReg) {
      await _persistRegistrations();
    }
    notifyListeners();
  }

  /// Registers the user for an event. Returns false if already registered or completed.
  Future<bool> registerForEvent(String eventId) async {
    final index = _events.indexWhere((event) => event.id == eventId);
    if (index == -1) return false;

    final target = _events[index];
    if (target.status == EventStatus.completed) return false;
    if (_registeredEventIds.contains(eventId)) return false;

    _registeredEventIds.add(eventId);
    _events = [
      for (final event in _events)
        if (event.id == eventId)
          event.copyWith(
            isJoined: true,
            volunteersCount: event.volunteersCount + 1,
          )
        else
          event,
    ];

    await Future.wait([_persistEvents(), _persistRegistrations()]);
    notifyListeners();
    return true;
  }

  /// Withdraws the user from an event. Returns false if not registered or completed.
  Future<bool> withdrawFromEvent(String eventId) async {
    final index = _events.indexWhere((event) => event.id == eventId);
    if (index == -1) return false;

    final target = _events[index];
    if (target.status == EventStatus.completed) return false;
    if (!_registeredEventIds.contains(eventId)) return false;

    _registeredEventIds.remove(eventId);
    _events = [
      for (final event in _events)
        if (event.id == eventId)
          event.copyWith(
            isJoined: false,
            volunteersCount:
                event.volunteersCount > 0 ? event.volunteersCount - 1 : 0,
          )
        else
          event,
    ];

    await Future.wait([_persistEvents(), _persistRegistrations()]);
    notifyListeners();
    return true;
  }

  Future<void> toggleJoin(String eventId) async {
    if (_registeredEventIds.contains(eventId)) {
      await withdrawFromEvent(eventId);
    } else {
      await registerForEvent(eventId);
    }
  }

  Future<void> _persistEvents() async {
    await _storage.writeString(
      storageKey,
      jsonEncode(_events.map((event) => event.toJson()).toList()),
    );
  }

  Future<void> _persistRegistrations() async {
    await _storage.writeString(
      registrationsKey,
      jsonEncode(_registeredEventIds.toList()),
    );
  }
}

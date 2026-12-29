import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/constants/community_sample_data.dart';
import '../models/community_models.dart';
import '../services/storage_service.dart';

/// Persists plantation events locally with create, edit, delete, and RSVP actions.
class EventsController extends ChangeNotifier {
  EventsController(this._storage);

  static const String storageKey = 'trevia_events_v1';

  final StorageService _storage;
  List<PlantingEvent> _events = [];

  List<PlantingEvent> get events => List.unmodifiable(_events);

  int countByStatus(EventStatus status) =>
      _events.where((event) => event.status == status).length;

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw == null || raw.isEmpty) {
      _events = List.of(CommunitySampleData.events);
      await _persist();
    } else {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _events = decoded
          .whereType<Map<String, dynamic>>()
          .map(PlantingEvent.fromJson)
          .toList();
    }
    notifyListeners();
  }

  Future<void> addEvent(PlantingEvent event) async {
    _events = [event, ..._events];
    await _persist();
    notifyListeners();
  }

  Future<void> updateEvent(PlantingEvent updated) async {
    _events = [
      for (final event in _events)
        if (event.id == updated.id) updated else event,
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> deleteEvent(String eventId) async {
    _events = _events.where((event) => event.id != eventId).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> toggleJoin(String eventId) async {
    _events = [
      for (final event in _events)
        if (event.id == eventId && event.status != EventStatus.completed)
          event.copyWith(
            isJoined: !event.isJoined,
            volunteersCount: event.isJoined
                ? (event.volunteersCount > 0 ? event.volunteersCount - 1 : 0)
                : event.volunteersCount + 1,
          )
        else
          event,
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.writeString(
      storageKey,
      jsonEncode(_events.map((event) => event.toJson()).toList()),
    );
  }
}

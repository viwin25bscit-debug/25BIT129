import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../services/storage_service.dart';

/// Manages persisted theme mode, currency, onboarding, and editable profile details.
class SettingsController extends ChangeNotifier {
  SettingsController(this._storage);

  static const String storageKey = 'trevia_settings_v1';

  final StorageService _storage;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  String get currencySymbol => _settings.currencySymbol;
  bool get hasCompletedOnboarding => _settings.hasCompletedOnboarding;
  String get profileName => _settings.profileName;
  String get profileChapter => _settings.profileChapter;
  String get profileRole => _settings.profileRole;
  String get profileBio => _settings.profileBio;

  String get profileInitials {
    final parts = _settings.profileName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'TP';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _settings = AppSettings.fromJson(decoded);
      notifyListeners();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _persist();
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _settings = _settings.copyWith(currencySymbol: symbol);
    await _persist();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String chapter,
    required String role,
    required String bio,
  }) async {
    _settings = _settings.copyWith(
      profileName: name.trim(),
      profileChapter: chapter.trim(),
      profileRole: role.trim(),
      profileBio: bio.trim(),
    );
    await _persist();
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    if (_settings.hasCompletedOnboarding) return;
    _settings = _settings.copyWith(hasCompletedOnboarding: true);
    await _persist();
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    _settings = _settings.copyWith(hasCompletedOnboarding: false);
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.writeString(storageKey, jsonEncode(_settings.toJson()));
  }
}

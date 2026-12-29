import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over key-value persistence so state controllers stay testable.
abstract class StorageService {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<void> remove(String key);
}

/// Offline-first storage backed by SharedPreferences (Android & Web).
class SharedPreferencesStorageService implements StorageService {
  SharedPreferencesStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPreferencesStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesStorageService(prefs);
  }

  @override
  Future<String?> readString(String key) async => _prefs.getString(key);

  @override
  Future<void> writeString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}

/// In-memory storage for widget and unit tests.
class InMemoryStorageService implements StorageService {
  final Map<String, String> _store = {};

  @override
  Future<String?> readString(String key) async => _store[key];

  @override
  Future<void> writeString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }
}

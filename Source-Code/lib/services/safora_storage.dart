import 'package:shared_preferences/shared_preferences.dart';

/// Simple key-value storage abstraction so state can be persisted offline
/// on device and tested cleanly in memory without platform channels.
abstract class SaforaStorage {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

/// Device persistence backed by `shared_preferences` (Android & Web).
class SharedPreferencesStorage implements SaforaStorage {
  SharedPreferencesStorage._(this._prefs);

  static const String stateKey = 'safora_state_v1';

  final SharedPreferences _prefs;

  static Future<SharedPreferencesStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesStorage._(prefs);
  }

  @override
  Future<String?> read() async => _prefs.getString(stateKey);

  @override
  Future<void> write(String value) async {
    await _prefs.setString(stateKey, value);
  }

  @override
  Future<void> clear() async {
    await _prefs.remove(stateKey);
  }
}

/// Lightweight in-memory fallback used in tests or if local storage fails.
class InMemorySaforaStorage implements SaforaStorage {
  String? _data;

  @override
  Future<String?> read() async => _data;

  @override
  Future<void> write(String value) async {
    _data = value;
  }

  @override
  Future<void> clear() async {
    _data = null;
  }
}

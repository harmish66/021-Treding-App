import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/core/constants/app_constants.dart';

/// Abstraction over local key-value persistence.
/// Handles JSON serialization, schema versioning, and graceful recovery
/// from missing or corrupted stored data.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  /// Ensures schema version is recorded and compatible.
  Future<void> initialize() async {
    final storedVersion = _prefs.getInt(AppConstants.keySchemaVersion);
    if (storedVersion == null) {
      await _prefs.setInt(
        AppConstants.keySchemaVersion,
        AppConstants.storageSchemaVersion,
      );
    }
  }

  String? getString(String key) {
    try {
      return _prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  Future<bool> setString(String key, String value) async {
    return _prefs.setString(key, value);
  }

  int? getInt(String key) {
    try {
      return _prefs.getInt(key);
    } catch (_) {
      return null;
    }
  }

  Future<bool> setInt(String key, int value) async {
    return _prefs.setInt(key, value);
  }

  /// Reads and decodes a JSON list safely.
  /// Returns null if the key is missing or if stored data is corrupted.
  List<Map<String, dynamic>>? getJsonList(String key) {
    final raw = getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> setJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    final encoded = jsonEncode(value);
    return setString(key, encoded);
  }

  Future<bool> remove(String key) => _prefs.remove(key);
}

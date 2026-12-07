import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Abstraction over SharedPreferences (non-sensitive preferences & state snapshots)
/// and FlutterSecureStorage (sensitive auth & refresh tokens).
class LocalStorageService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;
  final bool enableSecureStorage;

  /// In-memory fallback for environments where platform secure storage
  /// channels are unavailable (e.g., unit/widget tests).
  final Map<String, String> _memorySecureFallback = {};

  LocalStorageService({
    required SharedPreferences prefs,
    FlutterSecureStorage? secureStorage,
    this.enableSecureStorage = true,
  })  : _prefs = prefs,
        _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<void> saveAuthToken(String token) async {
    _memorySecureFallback[AppConstants.authTokenKey] = token;
    if (!enableSecureStorage) return;
    try {
      await _secureStorage.write(key: AppConstants.authTokenKey, value: token);
    } catch (_) {
      // Fallback safely in headless/test environments
    }
  }

  Future<String?> getAuthToken() async {
    if (enableSecureStorage) {
      try {
        final value = await _secureStorage.read(key: AppConstants.authTokenKey);
        if (value != null) return value;
      } catch (_) {
        // Fallback safely in headless/test environments
      }
    }
    return _memorySecureFallback[AppConstants.authTokenKey];
  }

  Future<void> clearAuthToken() async {
    _memorySecureFallback.remove(AppConstants.authTokenKey);
    if (!enableSecureStorage) return;
    try {
      await _secureStorage.delete(key: AppConstants.authTokenKey);
    } catch (_) {}
  }

  Future<void> saveJson(String key, Map<String, dynamic> json) async {
    await _prefs.setString(key, jsonEncode(json));
  }

  Map<String, dynamic>? getJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  Future<void> saveString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> saveStringList(String key, List<String> values) async {
    await _prefs.setStringList(key, values);
  }

  List<String> getStringList(String key) => _prefs.getStringList(key) ?? [];
}

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/models/auth_models.dart';

/// Contract for persisting authenticated session credentials and server config.
abstract class SessionStorageService {
  Future<void> saveSession(AuthSession session);

  Future<AuthSession?> readSession();

  Future<void> clearSession();

  Future<void> saveServerConfig({
    required String serverUrl,
    required String database,
  });

  Future<({String serverUrl, String database})?> readServerConfig();
}

/// Secure session persistence backed by [FlutterSecureStorage], with safe
/// in-memory fallback when platform plugins are unavailable (e.g. widget tests).
class SecureStorageService implements SessionStorageService {
  SecureStorageService({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _sessionKey = 'aura_luxe_auth_session';
  static const String _serverUrlKey = 'aura_luxe_server_url';
  static const String _databaseKey = 'aura_luxe_database';

  final Map<String, String> _memoryFallback = <String, String>{};

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      _memoryFallback[key] = value;
    } on PlatformException {
      _memoryFallback[key] = value;
    }
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on MissingPluginException {
      return _memoryFallback[key];
    } on PlatformException {
      return _memoryFallback[key];
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: key);
    } on MissingPluginException {
      _memoryFallback.remove(key);
    } on PlatformException {
      _memoryFallback.remove(key);
    }
  }

  @override
  Future<void> saveSession(AuthSession session) async {
    await _write(_sessionKey, jsonEncode(session.toJson()));
    await saveServerConfig(
      serverUrl: session.serverUrl,
      database: session.database,
    );
  }

  @override
  Future<AuthSession?> readSession() async {
    final String? raw = await _read(_sessionKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final AuthSession session = AuthSession.fromJson(decoded);
        if (session.sessionToken.isEmpty) {
          return null;
        }
        return session;
      }
      if (decoded is Map) {
        final AuthSession session =
            AuthSession.fromJson(Map<String, dynamic>.from(decoded));
        if (session.sessionToken.isEmpty) {
          return null;
        }
        return session;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<void> clearSession() async {
    await _delete(_sessionKey);
  }

  @override
  Future<void> saveServerConfig({
    required String serverUrl,
    required String database,
  }) async {
    await _write(_serverUrlKey, serverUrl.trim());
    await _write(_databaseKey, database.trim());
  }

  @override
  Future<({String serverUrl, String database})?> readServerConfig() async {
    final String? url = await _read(_serverUrlKey);
    final String? db = await _read(_databaseKey);
    if ((url == null || url.isEmpty) && (db == null || db.isEmpty)) {
      return null;
    }
    return (serverUrl: url ?? '', database: db ?? '');
  }
}

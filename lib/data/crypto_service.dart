import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Encrypts vault data with AES-GCM and keeps the key in secure storage.
///
/// On Android the key is stored with the platform secure storage plugin.
/// On web secure storage is not hardware-backed, so the key is kept in local
/// browser storage instead. The app never claims hardware security on web.
class CryptoService {
  CryptoService({FlutterSecureStorage? secureStorage})
    : _secure = secureStorage ?? const FlutterSecureStorage(),
      _memoryOnly = false;

  /// Keeps the encryption key in memory only, without touching platform
  /// secure storage or shared preferences. Used by tests and headless tools.
  CryptoService.inMemory() : _secure = null, _memoryOnly = true;

  static const _secureKeyName = 'absher_vault_key';
  static const _webKeyName = 'absher_vault_key';
  static const _backupIterations = 120000;

  final FlutterSecureStorage? _secure;
  final bool _memoryOnly;
  final AesGcm _algorithm = AesGcm.with256bits();
  SecretKey? _key;
  bool _usingSecureStorage = false;

  /// True when the key lives in the platform secure storage (Android).
  bool get usesSecureStorage => _usingSecureStorage;

  /// On Android and iOS the key must be in the platform secure storage.
  /// The app never writes the key to plain shared preferences there.
  bool get _requiresSecureStorage =>
      !kIsWeb &&
      !_memoryOnly &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    if (_key != null) return;
    final bytes = await _readKey() ?? await _createKey();
    _key = SecretKey(bytes);
  }

  Future<List<int>?> _readKey() async {
    if (_memoryOnly) return null;
    if (!kIsWeb && _secure != null) {
      String? stored;
      try {
        stored = await _secure.read(key: _secureKeyName);
      } catch (_) {
        // On Android and iOS a missing secure storage is an error.
        if (_requiresSecureStorage) {
          throw StateError('Secure storage is not available');
        }
      }
      if (stored != null && stored.isNotEmpty) {
        _usingSecureStorage = true;
        return base64Decode(stored);
      }
      if (_requiresSecureStorage) {
        // Move a key from an older version, when it is still in plain
        // preferences, into the platform secure storage.
        try {
          final prefs = await SharedPreferences.getInstance();
          final legacy = prefs.getString(_webKeyName);
          if (legacy != null && legacy.isNotEmpty) {
            await _secure.write(key: _secureKeyName, value: legacy);
            await prefs.remove(_webKeyName);
            _usingSecureStorage = true;
            return base64Decode(legacy);
          }
        } catch (_) {
          throw StateError('Secure storage is not available');
        }
        return null;
      }
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_webKeyName);
      if (stored != null && stored.isNotEmpty) return base64Decode(stored);
    } catch (_) {
      // Key will be created again.
    }
    return null;
  }

  Future<List<int>> _createKey() async {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final encoded = base64Encode(bytes);
    if (_memoryOnly) return bytes;
    if (!kIsWeb && _secure != null) {
      try {
        await _secure.write(key: _secureKeyName, value: encoded);
        _usingSecureStorage = true;
        return bytes;
      } catch (_) {
        // On Android and iOS the key is never saved in plain storage.
        if (_requiresSecureStorage) {
          throw StateError('Secure storage is not available');
        }
      }
    }
    if (_requiresSecureStorage) {
      throw StateError('Secure storage is not available');
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_webKeyName, encoded);
    } catch (_) {
      // The key stays in memory for this session.
    }
    return bytes;
  }

  Future<SecretKey> get _secretKey async {
    await init();
    return _key!;
  }

  /// Encrypts bytes into nonce + cipher text + MAC.
  Future<Uint8List> encrypt(Uint8List plain) async {
    final box = await _algorithm.encrypt(plain, secretKey: await _secretKey);
    return Uint8List.fromList(box.concatenation());
  }

  /// Decrypts bytes from [encrypt]. Throws on wrong key or corrupt data.
  Future<Uint8List> decrypt(Uint8List data) async {
    final box = SecretBox.fromConcatenation(
      data,
      nonceLength: 12,
      macLength: 16,
    );
    final clear = await _algorithm.decrypt(box, secretKey: await _secretKey);
    return Uint8List.fromList(clear);
  }

  /// Encrypts a backup with a user password (PBKDF2 + AES-GCM).
  Future<Uint8List> encryptWithPassword(Uint8List data, String password) async {
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final key = await _deriveKey(password, salt);
    final box = await _algorithm.encrypt(data, secretKey: key);
    final envelope = {
      'v': 1,
      'kdf': 'pbkdf2-sha256',
      'iter': _backupIterations,
      'salt': base64Encode(salt),
      'data': base64Encode(box.concatenation()),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  /// Decrypts a backup from [encryptWithPassword]. Throws on a wrong password.
  Future<Uint8List> decryptWithPassword(Uint8List data, String password) async {
    final map = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
    if (map['kdf'] != 'pbkdf2-sha256') {
      throw const FormatException('Unknown backup format');
    }
    final salt = base64Decode(map['salt'] as String);
    final iter = (map['iter'] as num).toInt();
    final boxBytes = base64Decode(map['data'] as String);
    final key = await _deriveKey(password, salt, iterations: iter);
    final box = SecretBox.fromConcatenation(
      boxBytes,
      nonceLength: 12,
      macLength: 16,
    );
    final clear = await _algorithm.decrypt(box, secretKey: key);
    return Uint8List.fromList(clear);
  }

  Future<SecretKey> _deriveKey(
    String password,
    List<int> salt, {
    int iterations = _backupIterations,
  }) async {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
  }
}

import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/document.dart';
import 'blob_store.dart';
import 'crypto_service.dart';
import 'document_store.dart';
import 'drift_document_store.dart';

/// Holds the saved documents and the local profile. Persists everything
/// encrypted on the device and never talks to a network.
class DocumentRepository extends ChangeNotifier {
  DocumentRepository({
    DocumentStore? store,
    BlobStoreBase? blobs,
    CryptoService? crypto,
  }) {
    final effectiveStore = store ?? DriftDocumentStore();
    _store = effectiveStore;
    _crypto = crypto ?? CryptoService();
    if (blobs != null) {
      _blobs = blobs;
    } else if (effectiveStore is DriftDocumentStore) {
      _blobs = createBlobStore(effectiveStore.database);
    } else {
      _blobs = MemoryBlobStore();
    }
  }

  late DocumentStore _store;
  late CryptoService _crypto;
  late BlobStoreBase _blobs;

  static const _prefOwnerName = 'profile_owner_name';
  static const _prefWalletId = 'profile_wallet_id';
  static const _prefProfilePhoto = 'profile_photo_key';
  static const _prefDismissedNotifications = 'dismissed_notifications';
  static const _profileBlobKey = 'profile_meta';
  static const _backupVersion = 1;
  static const _defaultOwnerName = 'طارق المنصور';
  static const _defaultWalletId = '2352098434';

  final List<DocumentRecord> _documents = [];
  final Set<String> _dismissedNotifications = {};
  String _ownerName = _defaultOwnerName;
  String _walletId = _defaultWalletId;
  String? _profilePhotoKey;
  bool _loaded = false;
  String? _lastError;

  bool get loaded => _loaded;
  String? get lastError => _lastError;
  String get ownerName => _ownerName;
  String get walletId => _walletId;
  String? get profilePhotoKey => _profilePhotoKey;

  /// All documents, newest first.
  List<DocumentRecord> get documents => List.unmodifiable(_documents);

  bool get isEmpty => _documents.isEmpty;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  DocumentRecord? byId(String id) {
    for (final d in _documents) {
      if (d.id == id) return d;
    }
    return null;
  }

  Future<void> load() async {
    if (_loaded) return;
    try {
      await _crypto.init();
      final payloads = await _store.loadAll();
      _documents.clear();
      for (final payload in payloads) {
        try {
          final clear = await _crypto.decrypt(payload);
          final record = DocumentRecord.fromJson(
            jsonDecode(utf8.decode(clear)) as Map<String, dynamic>,
          );
          if (record.id.isNotEmpty) _documents.add(record);
        } catch (_) {
          // Corrupt or unreadable row: skip it and keep the rest usable.
        }
      }
      _sortDocuments();
      final pref = await _prefs;
      await _loadProfile(pref);
      _profilePhotoKey = pref.getString(_prefProfilePhoto);
      _dismissedNotifications
        ..clear()
        ..addAll(pref.getStringList(_prefDismissedNotifications) ?? const []);
      _lastError = null;
    } catch (e) {
      _lastError = e.toString();
    }
    _loaded = true;
    notifyListeners();
  }

  void _sortDocuments() {
    _documents.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<String> _newId() async {
    final random = Random.secure();
    return DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
        random.nextInt(1 << 30).toRadixString(36);
  }

  Future<void> _writeRecord(DocumentRecord record) async {
    final payload = await _crypto.encrypt(
      Uint8List.fromList(utf8.encode(jsonEncode(record.toJson()))),
    );
    await _store.upsert(record.id, payload, record.updatedAt);
  }

  Future<void> _putImage(String key, Uint8List bytes) async {
    final encrypted = await _crypto.encrypt(bytes);
    await _blobs.put(key, encrypted);
  }

  /// Creates or updates a document. Image bytes, when given, replace the
  /// matching stored image. Returns the saved record.
  Future<DocumentRecord> saveDocument(
    DocumentRecord record, {
    Uint8List? frontBytes,
    Uint8List? backBytes,
    Uint8List? photoBytes,
    bool removeFront = false,
    bool removeBack = false,
    bool removePhoto = false,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final isNew = record.createdAt == 0;
    final id = isNew ? await _newId() : record.id;
    var next = DocumentRecord(
      id: id,
      type: record.type,
      fullName: record.fullName.trim(),
      documentNumber: record.documentNumber.trim(),
      expiryDate: record.expiryDate,
      frontKey: record.frontKey,
      backKey: record.backKey,
      photoKey: record.photoKey,
      createdAt: isNew ? now : record.createdAt,
      updatedAt: now,
    );

    if (removeFront && next.frontKey != null) {
      await _blobs.delete(next.frontKey!);
      next = next.copyWith(clearFront: true);
    }
    if (frontBytes != null) {
      final key = '${id}_front';
      await _putImage(key, frontBytes);
      next = next.copyWith(frontKey: key);
    }
    if (removeBack && next.backKey != null) {
      await _blobs.delete(next.backKey!);
      next = next.copyWith(clearBack: true);
    }
    if (backBytes != null) {
      final key = '${id}_back';
      await _putImage(key, backBytes);
      next = next.copyWith(backKey: key);
    }
    if (removePhoto && next.photoKey != null) {
      await _blobs.delete(next.photoKey!);
      next = next.copyWith(clearPhoto: true);
    }
    if (photoBytes != null) {
      final key = '${id}_photo';
      await _putImage(key, photoBytes);
      next = next.copyWith(photoKey: key);
    }

    await _writeRecord(next);
    _documents.removeWhere((d) => d.id == id);
    _documents.add(next);
    _sortDocuments();
    notifyListeners();
    return next;
  }

  /// Deletes a document and its stored images.
  Future<void> deleteDocument(String id) async {
    final index = _documents.indexWhere((d) => d.id == id);
    if (index < 0) return;
    final record = _documents[index];
    await _deleteRecordFiles(record);
    await _store.delete(id);
    _documents.removeAt(index);
    final removed = _dismissedNotifications
        .where((key) => key.startsWith('${record.id}|'))
        .toList();
    if (removed.isNotEmpty) {
      _dismissedNotifications.removeAll(removed);
      await _saveDismissedNotifications();
    }
    notifyListeners();
  }

  Future<void> _deleteRecordFiles(DocumentRecord record) async {
    for (final key in [record.frontKey, record.backKey, record.photoKey]) {
      if (key != null && key.isNotEmpty) await _blobs.delete(key);
    }
  }

  /// Reads and decrypts a stored file. Returns null when it is missing or
  /// corrupt, so the UI can show a placeholder instead of crashing.
  Future<Uint8List?> imageBytes(String? key) async {
    if (key == null || key.isEmpty) return null;
    try {
      final data = await _blobs.get(key);
      if (data == null || data.isEmpty) return null;
      return await _crypto.decrypt(data);
    } catch (_) {
      return null;
    }
  }

  // Profile ---------------------------------------------------------------

  /// Reads the encrypted profile blob. When an older version kept the name
  /// and wallet ID in plain preferences, they are moved into the blob once.
  Future<void> _loadProfile(SharedPreferences pref) async {
    _ownerName = _defaultOwnerName;
    _walletId = _defaultWalletId;
    final stored = await _blobs.get(_profileBlobKey);
    if (stored != null && stored.isNotEmpty) {
      try {
        final clear = await _crypto.decrypt(stored);
        final map = jsonDecode(utf8.decode(clear)) as Map<String, dynamic>;
        _ownerName = (map['ownerName'] as String?) ?? _defaultOwnerName;
        _walletId = (map['walletId'] as String?) ?? _defaultWalletId;
        return;
      } catch (_) {
        // Unreadable blob: fall back to legacy values below.
      }
    }
    final legacyName = pref.getString(_prefOwnerName);
    final legacyId = pref.getString(_prefWalletId);
    if (legacyName != null) _ownerName = legacyName;
    if (legacyId != null) _walletId = legacyId;
    if (legacyName != null || legacyId != null) {
      try {
        await _saveProfileMeta();
      } catch (_) {
        // Keep the values in memory when storage is not ready.
      }
    }
  }

  /// Saves the profile encrypted and removes plain preference copies.
  Future<void> _saveProfileMeta() async {
    final payload = await _crypto.encrypt(
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({'ownerName': _ownerName, 'walletId': _walletId}),
        ),
      ),
    );
    await _blobs.put(_profileBlobKey, payload);
    final pref = await _prefs;
    await pref.remove(_prefOwnerName);
    await pref.remove(_prefWalletId);
  }

  Future<void> setProfile({String? ownerName, String? walletId}) async {
    if (ownerName != null) _ownerName = ownerName.trim();
    if (walletId != null) _walletId = walletId.trim();
    await _saveProfileMeta();
    notifyListeners();
  }

  Future<void> setProfilePhoto(Uint8List? bytes) async {
    final pref = await _prefs;
    if (bytes == null) {
      if (_profilePhotoKey != null) await _blobs.delete(_profilePhotoKey!);
      _profilePhotoKey = null;
      await pref.remove(_prefProfilePhoto);
    } else {
      const key = 'profile_photo';
      await _putImage(key, bytes);
      _profilePhotoKey = key;
      await pref.setString(_prefProfilePhoto, key);
    }
    notifyListeners();
  }

  Future<Uint8List?> profilePhotoBytes() => imageBytes(_profilePhotoKey);

  // Queries ---------------------------------------------------------------

  List<DocumentRecord> documentsOf(Iterable<DocumentType> types) {
    final set = types.toSet();
    return _documents.where((d) => set.contains(d.type)).toList();
  }

  List<DocumentRecord> search(String query, {Iterable<DocumentType>? types}) {
    final q = query.trim().toLowerCase();
    final set = types?.toSet();
    return _documents.where((d) {
      if (set != null && !set.contains(d.type)) return false;
      if (q.isEmpty) return true;
      return d.fullName.toLowerCase().contains(q) ||
          d.documentNumber.toLowerCase().contains(q) ||
          d.type.name.toLowerCase().contains(q);
    }).toList();
  }

  String _notificationKey(DocumentRecord d) => '${d.id}|${d.expiryDate}';

  Future<void> _saveDismissedNotifications() async {
    try {
      final pref = await _prefs;
      await pref.setStringList(
        _prefDismissedNotifications,
        _dismissedNotifications.toList(),
      );
    } catch (_) {}
  }

  /// Documents that are already expired, most recently expired first.
  /// System notifications use only this list.
  List<DocumentRecord> expired() => _sortedByExpiry(
    _documents.where((d) {
      final left = d.daysUntilExpiry();
      return left != null &&
          left < 0 &&
          !_dismissedNotifications.contains(_notificationKey(d));
    }),
  );

  /// Documents that expire within [days] days but are not expired yet.
  /// Used for the in-app pre-notification report, soonest first.
  List<DocumentRecord> expiringSoon({int days = 30}) => _sortedByExpiry(
    _documents.where((d) {
      final left = d.daysUntilExpiry();
      return left != null &&
          left >= 0 &&
          left <= days &&
          !_dismissedNotifications.contains(_notificationKey(d));
    }),
  );

  /// Hides the current expiry alerts until a document gets a new expiry date.
  /// Returns the number of alerts that were cleared.
  Future<int> clearNotifications() async {
    final active = [
      ..._documents.where((d) => (d.daysUntilExpiry() ?? 0) < 0),
      ..._documents.where((d) {
        final left = d.daysUntilExpiry();
        return left != null && left >= 0 && left <= 30;
      }),
    ];
    if (active.isEmpty) return 0;
    _dismissedNotifications.addAll(active.map(_notificationKey));
    await _saveDismissedNotifications();
    notifyListeners();
    return active.length;
  }

  List<DocumentRecord> _sortedByExpiry(Iterable<DocumentRecord> docs) {
    return docs.toList()..sort(
      (a, b) => (a.expiryDateTime ?? DateTime(9999)).compareTo(
        b.expiryDateTime ?? DateTime(9999),
      ),
    );
  }

  // Backup ----------------------------------------------------------------

  /// Builds an encrypted backup with the profile, settings and all documents.
  Future<Uint8List> exportBackup(
    String password, {
    Map<String, dynamic>? settings,
  }) async {
    final docs = <Map<String, dynamic>>[];
    for (final d in _documents) {
      Future<String?> encode(String? key) async {
        final bytes = await imageBytes(key);
        return bytes == null ? null : base64Encode(bytes);
      }

      docs.add({
        'record': d.toJson(),
        'front': await encode(d.frontKey),
        'back': await encode(d.backKey),
        'photo': await encode(d.photoKey),
      });
    }
    final profilePhoto = await profilePhotoBytes();
    final payload = {
      'app': 'absher',
      'version': _backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': {
        'ownerName': _ownerName,
        'walletId': _walletId,
        'photo': profilePhoto == null ? null : base64Encode(profilePhoto),
      },
      'settings': ?settings,
      'documents': docs,
    };
    return _crypto.encryptWithPassword(
      Uint8List.fromList(utf8.encode(jsonEncode(payload))),
      password,
    );
  }

  static final RegExp _recordIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  static Uint8List? _decodeImage(Object? value) {
    if (value == null) return null;
    if (value is! String || value.isEmpty) {
      throw const FormatException('Invalid backup image');
    }
    try {
      return base64Decode(value);
    } catch (_) {
      throw const FormatException('Invalid backup image');
    }
  }

  /// Replaces local data with the contents of an encrypted backup.
  /// The whole backup is checked before any local data is changed.
  /// Throws [FormatException] when the password is wrong or the file is bad.
  /// Returns the saved settings map from the backup (empty when not present).
  Future<Map<String, dynamic>> importBackup(
    Uint8List bytes,
    String password,
  ) async {
    final Uint8List clear;
    try {
      clear = await _crypto.decryptWithPassword(bytes, password);
    } catch (_) {
      throw const FormatException('Wrong password or corrupt backup');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(clear));
    } catch (_) {
      throw const FormatException('Corrupt backup');
    }
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'absher') {
      throw const FormatException('Not an absher backup');
    }
    final version = decoded['version'];
    if (version is! int || version < 1 || version > _backupVersion) {
      throw FormatException('Unsupported backup version: $version');
    }

    // Validate the profile.
    final rawProfile = decoded['profile'];
    if (rawProfile != null && rawProfile is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup profile');
    }
    final profile = (rawProfile as Map<String, dynamic>?) ?? const {};
    final profileName = profile['ownerName'];
    final profileWallet = profile['walletId'];
    if ((profileName != null && profileName is! String) ||
        (profileWallet != null && profileWallet is! String)) {
      throw const FormatException('Invalid backup profile');
    }
    final profilePhoto = _decodeImage(profile['photo']);

    // Validate all documents and images before touching local data.
    final rawDocs = decoded['documents'];
    if (rawDocs != null && rawDocs is! List) {
      throw const FormatException('Invalid backup documents');
    }
    final entries =
        <
          (
            DocumentRecord record,
            Uint8List? front,
            Uint8List? back,
            Uint8List? photo,
          )
        >[];
    final seenIds = <String>{};
    for (final entry in (rawDocs as List?) ?? const []) {
      if (entry is! Map<String, dynamic>) {
        throw const FormatException('Invalid document entry');
      }
      final rawRecord = entry['record'];
      if (rawRecord is! Map<String, dynamic>) {
        throw const FormatException('Invalid document record');
      }
      final DocumentRecord record;
      try {
        record = DocumentRecord.fromJson(rawRecord);
      } catch (_) {
        throw const FormatException('Invalid document record');
      }
      if (!_recordIdPattern.hasMatch(record.id)) {
        throw const FormatException('Invalid document id');
      }
      if (!seenIds.add(record.id)) {
        throw const FormatException('Duplicate document id');
      }
      entries.add((
        record,
        _decodeImage(entry['front']),
        _decodeImage(entry['back']),
        _decodeImage(entry['photo']),
      ));
    }

    // The backup is valid: replace local data now.
    for (final d in List<DocumentRecord>.from(_documents)) {
      await _deleteRecordFiles(d);
    }
    await _store.clear();
    _documents.clear();
    if (_profilePhotoKey != null) await _blobs.delete(_profilePhotoKey!);
    _profilePhotoKey = null;

    _ownerName = (profileName as String?) ?? _defaultOwnerName;
    _walletId = (profileWallet as String?) ?? _defaultWalletId;
    if (profilePhoto != null) {
      await _putImage('profile_photo', profilePhoto);
      _profilePhotoKey = 'profile_photo';
    }

    for (final (base, front, back, photo) in entries) {
      String? frontKey;
      if (front != null) {
        frontKey = '${base.id}_front';
        await _putImage(frontKey, front);
      }
      String? backKey;
      if (back != null) {
        backKey = '${base.id}_back';
        await _putImage(backKey, back);
      }
      String? photoKey;
      if (photo != null) {
        photoKey = '${base.id}_photo';
        await _putImage(photoKey, photo);
      }
      final record = base.copyWith(
        frontKey: frontKey,
        backKey: backKey,
        photoKey: photoKey,
        clearFront: frontKey == null,
        clearBack: backKey == null,
        clearPhoto: photoKey == null,
      );
      await _writeRecord(record);
      _documents.add(record);
    }
    _sortDocuments();

    _dismissedNotifications.clear();
    final pref = await _prefs;
    await pref.remove(_prefDismissedNotifications);
    await _saveProfileMeta();
    if (_profilePhotoKey != null) {
      await pref.setString(_prefProfilePhoto, _profilePhotoKey!);
    } else {
      await pref.remove(_prefProfilePhoto);
    }
    notifyListeners();

    final rawSettings = decoded['settings'];
    if (rawSettings is Map<String, dynamic>) {
      return Map<String, dynamic>.from(rawSettings);
    }
    return const {};
  }

  /// Closes the database. Used in tests.
  Future<void> close() async {
    await _store.close();
  }
}

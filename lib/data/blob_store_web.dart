import 'dart:typed_data';

import 'package:drift/drift.dart';

import 'app_database.dart';
import 'blob_store_base.dart';

/// Creates the web store backed by the Drift database.
BlobStoreBase createBlobStore(AppDatabase db) => BlobStore(db);

/// Web store: encrypted files live in the Drift database (IndexedDB).
class BlobStore implements BlobStoreBase {
  BlobStore(this._db);

  final AppDatabase _db;

  @override
  Future<void> put(String key, Uint8List bytes) async {
    await _db
        .into(_db.webFiles)
        .insertOnConflictUpdate(WebFilesCompanion.insert(id: key, data: bytes));
  }

  @override
  Future<Uint8List?> get(String key) async {
    try {
      final row = await (_db.select(
        _db.webFiles,
      )..where((t) => t.id.equals(key))).getSingleOrNull();
      return row?.data;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> delete(String key) async {
    await (_db.delete(_db.webFiles)..where((t) => t.id.equals(key))).go();
  }

  @override
  Future<void> clear() async {
    await _db.delete(_db.webFiles).go();
  }

  @override
  Future<List<String>> keys() async {
    try {
      final rows = await _db.select(_db.webFiles).get();
      return [for (final r in rows) r.id];
    } catch (_) {
      return [];
    }
  }
}

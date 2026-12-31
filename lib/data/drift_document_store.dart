import 'dart:typed_data';

import 'package:drift/drift.dart';

import 'app_database.dart';
import 'document_store.dart';

/// Drift/SQLite store for encrypted document records.
class DriftDocumentStore implements DocumentStore {
  DriftDocumentStore([AppDatabase? database]) : _db = database ?? AppDatabase();

  final AppDatabase _db;

  AppDatabase get database => _db;

  @override
  Future<List<Uint8List>> loadAll() async {
    final rows = await _db.select(_db.documentRows).get();
    return [for (final r in rows) Uint8List.fromList(r.payload)];
  }

  @override
  Future<void> upsert(String id, Uint8List payload, int updatedAt) async {
    await _db
        .into(_db.documentRows)
        .insertOnConflictUpdate(
          DocumentRowsCompanion.insert(
            id: id,
            payload: payload,
            updatedAt: updatedAt,
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    await (_db.delete(_db.documentRows)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<void> clear() async {
    await _db.delete(_db.documentRows).go();
  }

  @override
  Future<void> close() async {
    await _db.close();
  }
}

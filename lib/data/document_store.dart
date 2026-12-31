import 'dart:typed_data';

/// Stores encrypted document records. The Drift store persists to SQLite,
/// the memory store is used by tests.
abstract class DocumentStore {
  Future<List<Uint8List>> loadAll();

  Future<void> upsert(String id, Uint8List payload, int updatedAt);

  Future<void> delete(String id);

  Future<void> clear();

  Future<void> close();
}

/// In-memory store used by tests.
class MemoryDocumentStore implements DocumentStore {
  final Map<String, Uint8List> _rows = {};

  @override
  Future<List<Uint8List>> loadAll() async => _rows.values.toList();

  @override
  Future<void> upsert(String id, Uint8List payload, int updatedAt) async {
    _rows[id] = Uint8List.fromList(payload);
  }

  @override
  Future<void> delete(String id) async {
    _rows.remove(id);
  }

  @override
  Future<void> clear() async {
    _rows.clear();
  }

  @override
  Future<void> close() async {}
}

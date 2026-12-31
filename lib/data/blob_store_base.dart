import 'dart:typed_data';

/// Stores encrypted binary files behind a string key.
abstract class BlobStoreBase {
  Future<void> put(String key, Uint8List bytes);

  Future<Uint8List?> get(String key);

  Future<void> delete(String key);

  Future<void> clear();

  Future<List<String>> keys();
}

/// In-memory store used by tests.
class MemoryBlobStore implements BlobStoreBase {
  final Map<String, Uint8List> _data = {};

  @override
  Future<void> put(String key, Uint8List bytes) async {
    _data[key] = Uint8List.fromList(bytes);
  }

  @override
  Future<Uint8List?> get(String key) async => _data[key];

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }

  @override
  Future<void> clear() async {
    _data.clear();
  }

  @override
  Future<List<String>> keys() async => _data.keys.toList();
}

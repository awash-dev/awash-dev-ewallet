import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';
import 'blob_store_base.dart';

/// Creates the native file store. [db] is unused on native platforms.
BlobStoreBase createBlobStore(AppDatabase db) => BlobStore();

/// Native store: encrypted files live in the app private documents directory.
class BlobStore implements BlobStoreBase {
  BlobStore();

  Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'absher_vault'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _file(String key) async {
    final dir = await _dir();
    return File(p.join(dir.path, '$key.bin'));
  }

  @override
  Future<void> put(String key, Uint8List bytes) async {
    final file = await _file(key);
    await file.writeAsBytes(bytes, flush: true);
  }

  @override
  Future<Uint8List?> get(String key) async {
    try {
      final file = await _file(key);
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      final file = await _file(key);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Missing or locked files are ignored.
    }
  }

  @override
  Future<void> clear() async {
    try {
      final dir = await _dir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // Ignore cleanup errors.
    }
  }

  @override
  Future<List<String>> keys() async {
    try {
      final dir = await _dir();
      if (!await dir.exists()) return [];
      return [
        for (final entity in dir.listSync())
          if (entity is File && entity.path.endsWith('.bin'))
            p.basenameWithoutExtension(entity.path),
      ];
    } catch (_) {
      return [];
    }
  }
}

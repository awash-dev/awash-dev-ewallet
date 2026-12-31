import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Encrypted document metadata rows. The payload is AES-GCM encrypted JSON.
class DocumentRows extends Table {
  TextColumn get id => text()();
  BlobColumn get payload => blob()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Encrypted file bytes. Used on web, where there is no private file system.
class WebFiles extends Table {
  TextColumn get id => text()();
  BlobColumn get data => blob()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [DocumentRows, WebFiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _open() {
    return driftDatabase(
      name: 'absher_vault',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}

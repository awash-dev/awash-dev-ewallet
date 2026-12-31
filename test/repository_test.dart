import 'dart:convert';
import 'dart:typed_data';

import 'package:absher/data/blob_store_base.dart';
import 'package:absher/data/crypto_service.dart';
import 'package:absher/data/document_repository.dart';
import 'package:absher/data/document_store.dart';
import 'package:absher/models/document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('document CRUD, encryption, search, backup and restart', () async {
    bool sameBytes(List<int>? a, List<int>? b) =>
        a != null && b != null && a.join(',') == b.join(',');
    final store = MemoryDocumentStore();
    final blobs = MemoryBlobStore();
    // Same key for both repositories, as after an app restart.
    final crypto = CryptoService.inMemory();
    final repo = DocumentRepository(store: store, blobs: blobs, crypto: crypto);
    await repo.load();
    expect(repo.documents, isEmpty);
    expect(repo.loaded, isTrue);

    final image = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8, 9]);
    final expiry = formatIsoDate(DateTime.now().add(const Duration(days: 10)));
    final saved = await repo.saveDocument(
      DocumentRecord(
        id: '',
        type: DocumentType.passport,
        fullName: 'Test User',
        documentNumber: 'P-100',
        expiryDate: expiry,
      ),
      frontBytes: image,
    );

    expect(saved.id, isNotEmpty);
    expect(repo.documents.length, 1);
    expect(sameBytes(await repo.imageBytes(saved.frontKey), image), isTrue);

    // Stored file is encrypted, not the raw image.
    final raw = await blobs.get(saved.frontKey!);
    expect(raw, isNotNull);
    expect(raw!.length, greaterThan(image.length));

    // Search and filters.
    expect(repo.search('p-100').length, 1);
    expect(repo.search('Test').length, 1);
    expect(repo.search('missing'), isEmpty);
    expect(repo.documentsOf([DocumentType.passport]).length, 1);
    expect(repo.documentsOf([DocumentType.visa]), isEmpty);

    // Expiry reminders include the document.
    expect(repo.expiringSoon().length, 1);

    // Clear notifications hides the current alerts.
    await repo.clearNotifications();
    expect(repo.expiringSoon(), isEmpty);
    expect(repo.expired(), isEmpty);

    // Backup export, delete, import.
    final backup = await repo.exportBackup('secret123');
    await repo.deleteDocument(saved.id);
    expect(repo.documents, isEmpty);
    expect(await repo.imageBytes(saved.frontKey), isNull);

    await expectLater(
      repo.importBackup(backup, 'wrong-password'),
      throwsA(isA<FormatException>()),
    );
    await repo.importBackup(backup, 'secret123');
    expect(repo.documents.length, 1);
    expect(repo.documents.first.fullName, 'Test User');
    // Import clears the dismissed alerts, so the reminder is active again.
    expect(repo.expiringSoon().length, 1);
    expect(
      sameBytes(await repo.imageBytes(repo.documents.first.frontKey), image),
      isTrue,
    );

    // Profile edit is saved.
    await repo.setProfile(ownerName: 'New Name', walletId: '999');
    expect(repo.ownerName, 'New Name');
    expect(repo.walletId, '999');

    // Restart: a new repository with the same storage reads the same data.
    final repo2 = DocumentRepository(
      store: store,
      blobs: blobs,
      crypto: crypto,
    );
    await repo2.load();
    expect(repo2.documents.length, 1);
    expect(repo2.documents.first.documentNumber, 'P-100');
    expect(repo2.ownerName, 'New Name');
    expect(repo2.walletId, '999');

    await repo.close();
    await repo2.close();
  });

  test(
    'import rejects bad version and bad ids without changing data',
    () async {
      final repo = DocumentRepository(
        store: MemoryDocumentStore(),
        blobs: MemoryBlobStore(),
        crypto: CryptoService.inMemory(),
      );
      await repo.load();
      await repo.saveDocument(
        const DocumentRecord(
          id: '',
          type: DocumentType.passport,
          fullName: 'Keep',
          documentNumber: 'K-1',
        ),
      );

      Future<Uint8List> backupWith(Map<String, dynamic> payload) async {
        final crypto = CryptoService.inMemory();
        return crypto.encryptWithPassword(
          Uint8List.fromList(utf8.encode(jsonEncode(payload))),
          'secret123',
        );
      }

      final badVersion = await backupWith({
        'app': 'absher',
        'version': 99,
        'documents': [],
      });
      await expectLater(
        repo.importBackup(badVersion, 'secret123'),
        throwsA(isA<FormatException>()),
      );
      expect(repo.documents.length, 1);

      final badId = await backupWith({
        'app': 'absher',
        'version': 1,
        'documents': [
          {
            'record': {'id': '../evil', 'type': 'passport', 'fullName': 'X'},
          },
        ],
      });
      await expectLater(
        repo.importBackup(badId, 'secret123'),
        throwsA(isA<FormatException>()),
      );
      expect(repo.documents.length, 1);

      // Settings are exported and returned on import.
      final backup = await repo.exportBackup(
        'secret123',
        settings: {'locale': 'en'},
      );
      final restored = await repo.importBackup(backup, 'secret123');
      expect(restored['locale'], 'en');
      expect(repo.documents.single.fullName, 'Keep');
      await repo.close();
    },
  );
}

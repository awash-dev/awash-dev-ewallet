import 'dart:convert';
import 'dart:typed_data';

import 'package:absher/data/blob_store_base.dart';
import 'package:absher/data/crypto_service.dart';
import 'package:absher/data/document_repository.dart';
import 'package:absher/data/document_store.dart';
import 'package:absher/main.dart';
import 'package:absher/models/document.dart';
import 'package:absher/screens/document_editor_screen.dart';
import 'package:absher/state/app_settings.dart';
import 'package:absher/theme/app_theme.dart';
import 'package:absher/widgets/document_card.dart';
import 'package:absher/widgets/image_viewer.dart';
import 'package:absher/widgets/wallet_bottom_nav.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<DocumentRepository> _pumpApp(
  WidgetTester tester, {
  AppSettings? settings,
  ThemeMode? themeMode,
  List<DocumentRecord> documents = const [],
  Map<String, Object>? initialPrefs,
}) async {
  SharedPreferences.setMockInitialValues(
    initialPrefs ?? const {'settings_locale': 'ar'},
  );
  final appSettings = settings ?? AppSettings();
  await appSettings.load();
  if (themeMode != null) {
    await appSettings.setThemeMode(themeMode);
  }
  final repo = DocumentRepository(
    store: MemoryDocumentStore(),
    blobs: MemoryBlobStore(),
    crypto: CryptoService.inMemory(),
  );
  await repo.load();
  for (final doc in documents) {
    await repo.saveDocument(doc);
  }
  await tester.pumpWidget(
    HafizatiApp(settings: appSettings, repository: repo, showSplash: false),
  );
  await tester.pumpAndSettle();
  return repo;
}

Brightness _brightnessAt(WidgetTester tester, Finder finder) {
  return Theme.of(tester.element(finder)).brightness;
}

Future<void> _goBack(WidgetTester tester) async {
  await tester.tap(find.byTooltip('رجوع').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home shows wallet, adds a document and deletes it', (
    WidgetTester tester,
  ) async {
    final repo = await _pumpApp(tester);

    // Header, profile card, actions and empty state are all present.
    // The header shows the palm logo instead of the app title.
    expect(find.text('Awash Dev'), findsOneWidget);
    expect(find.text('absher'), findsNothing);
    expect(find.text('طارق المنصور'), findsOneWidget);
    // search is now available in the cards screen
    expect(find.byIcon(Icons.settings), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none), findsWidgets);
    expect(find.text('الوصول السريع'), findsOneWidget);
    expect(find.text('لا توجد وثائق محفوظة'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsWidgets);
    expect(tester.takeException(), isNull);

    // Open the add form from the floating button.
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.byType(DocumentEditorScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'طارق المنصور');
    await tester.enterText(find.byType(TextField).at(1), '1234567890');
    final editorScroll = find
        .descendant(
          of: find.byType(DocumentEditorScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('حفظ'),
      200,
      scrollable: editorScroll,
    );
    await tester.ensureVisible(find.text('حفظ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(repo.documents.length, 1);
    expect(find.byType(DocumentCard), findsOneWidget);
    expect(tester.takeException(), isNull);

    // A normal tap opens only the image viewer. With no image stored it shows
    // a message and does not open any details page.
    await tester.tap(find.byType(DocumentCard));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.text('تفاصيل الوثيقة'), findsNothing);

    // Long-press opens the edit/delete menu.
    await tester.longPress(find.byType(DocumentCard));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentEditorScreen), findsNothing);
    expect(find.text('تفاصيل الوثيقة'), findsNothing);
    expect(find.text('تعديل الوثيقة'), findsOneWidget);
    expect(find.text('حذف الوثيقة'), findsOneWidget);
    await tester.tap(find.text('حذف الوثيقة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    expect(repo.documents, isEmpty);
    expect(find.text('لا توجد وثائق محفوظة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Five bottom tabs are ordered Home, Cards, Scan, Alerts, '
      'Profile', (WidgetTester tester) async {
    await _pumpApp(tester);

    final nav = find.byType(WalletBottomNav);
    // Only the active tab shows its label. Other tabs show an outline icon.
    final navLabels = tester
        .widgetList<Text>(find.descendant(of: nav, matching: find.byType(Text)))
        .map((t) => t.data)
        .toList();
    expect(navLabels, ['الرئيسية']);
    final navIcons = tester
        .widgetList<Icon>(find.descendant(of: nav, matching: find.byType(Icon)))
        .map((i) => i.icon)
        .toList();
    expect(navIcons, [
      Icons.home_rounded,
      Icons.credit_card_outlined,
      Icons.document_scanner_outlined,
      Icons.notifications_none_rounded,
      Icons.person_outline,
    ]);
    expect(
      find.descendant(of: nav, matching: find.byType(InkWell)),
      findsNWidgets(5),
    );
    expect(find.text('المزيد'), findsNothing);
    expect(find.text('More'), findsNothing);

    // Cards tab: no search bar on tab screens.
    await tester.tap(
      find.descendant(
        of: nav,
        matching: find.byIcon(Icons.credit_card_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('جميع البطاقات'), findsOneWidget);
    // search is now available in the cards screen
    expect(find.text('معلوماتي الشخصية'), findsNothing);

    // Scan tab.
    await tester.tap(
      find.descendant(
        of: nav,
        matching: find.byIcon(Icons.document_scanner_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('مسح بطاقة'), findsOneWidget);
    expect(find.text('جميع البطاقات'), findsNothing);

    // Notifications tab: expiry report with no documents.
    await tester.tap(
      find.descendant(
        of: nav,
        matching: find.byIcon(Icons.notifications_none_rounded),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لا توجد تنبيهات'), findsOneWidget);
    expect(find.text('الوصول السريع'), findsNothing);

    // Profile tab: the header has no back arrow.
    await tester.tap(
      find.descendant(of: nav, matching: find.byIcon(Icons.person_outline)),
    );
    await tester.pumpAndSettle();
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('النسخ الاحتياطي'), findsOneWidget);
    expect(find.byTooltip('رجوع'), findsNothing);

    // Back to Home.
    await tester.tap(
      find.descendant(of: nav, matching: find.byIcon(Icons.home_outlined)),
    );
    await tester.pumpAndSettle();
    expect(find.text('الوصول السريع'), findsOneWidget);
    expect(find.text('مسح'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings sheet changes language and keeps persisted values', (
    WidgetTester tester,
  ) async {
    final settings = AppSettings();
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpApp(tester, settings: settings);

    // Arabic is the default language on first launch.
    expect(settings.locale.languageCode, 'ar');

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final movingTop = tester.getTopLeft(find.text('اللغة')).dy;
    await tester.pumpAndSettle();
    final settledTop = tester.getTopLeft(find.text('اللغة')).dy;

    // The sheet slides up from the bottom and settles anchored at the bottom.
    expect(movingTop, greaterThan(settledTop));
    final sheet = find.byType(BottomSheet);
    expect(sheet, findsOneWidget);
    final sheetRect = tester.getRect(sheet);
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(sheetRect.bottom, moreOrLessEquals(screenHeight));
    expect(sheetRect.center.dy, greaterThan(screenHeight / 2));
    expect(sheetRect.height, lessThan(screenHeight));

    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    // Arabic is the first option and is selected by default.
    expect(
      tester.getCenter(find.text('العربية')).dx,
      greaterThan(tester.getCenter(find.text('English')).dx),
    );
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('العربية'),
          matching: find.byType(InkWell),
        ),
        matching: find.byIcon(Icons.radio_button_checked),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(settings.locale.languageCode, 'en');

    final firstSwitch = find.byType(Switch).first;
    expect(tester.widget<Switch>(firstSwitch).value, isTrue);
    await tester.tap(firstSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(firstSwitch).value, isFalse);
    expect(settings.notifications, isFalse);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);

    // Home and Profile show English labels in English mode.
    expect(find.text('Quick access'), findsOneWidget);
    expect(find.text('My documents and digital cards'), findsWidgets);
    await tester.tap(
      find.descendant(
        of: find.byType(WalletBottomNav),
        matching: find.byIcon(Icons.person_outline),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);

    // A new AppSettings instance reads the saved values back.
    final reloaded = AppSettings();
    await reloaded.load();
    expect(reloaded.locale.languageCode, 'en');
    expect(reloaded.notifications, isFalse);
    expect(reloaded.themeMode, ThemeMode.system);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Home with saved documents renders and keeps data across themes',
    (WidgetTester tester) async {
      final settings = AppSettings();
      final repo = await _pumpApp(
        tester,
        settings: settings,
        themeMode: ThemeMode.light,
        documents: const [
          DocumentRecord(
            id: '',
            type: DocumentType.identityCard,
            fullName: 'طارق المنصور',
            documentNumber: '1234567890',
          ),
          DocumentRecord(
            id: '',
            type: DocumentType.passport,
            fullName: 'طارق المنصور',
            documentNumber: 'P9988776',
            expiryDate: '2030-01-01',
          ),
        ],
      );

      // Light theme: saved documents, header and quick access are visible.
      expect(
        _brightnessAt(tester, find.byType(Scaffold).first),
        Brightness.light,
      );
      expect(find.byType(DocumentCard), findsNWidgets(2));
      expect(find.text('الوصول السريع'), findsOneWidget);

      expect(find.text('لا توجد وثائق محفوظة'), findsNothing);
      expect(tester.takeException(), isNull);

      // Switch to dark: nothing disappears and data is not reset.
      await settings.setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(
        _brightnessAt(tester, find.byType(Scaffold).first),
        Brightness.dark,
      );
      expect(find.byType(DocumentCard), findsNWidgets(2));
      expect(find.text('الوصول السريع'), findsOneWidget);
      expect(repo.documents.length, 2);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first))
            .scaffoldBackgroundColor,
        WalletColors.dark.surface,
      );
      expect(tester.takeException(), isNull);

      // Switch back to light: theme-aware surfaces follow the active mode.
      await settings.setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(
        _brightnessAt(tester, find.byType(Scaffold).first),
        Brightness.light,
      );
      expect(find.byType(DocumentCard), findsNWidgets(2));
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first))
            .scaffoldBackgroundColor,
        WalletColors.light.surface,
      );
      expect(tester.takeException(), isNull);
    },
  );

  test('Theme mode defaults to system', () {
    expect(AppSettings().themeMode, ThemeMode.system);
  });

  testWidgets('System theme follows platform brightness changes', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    final settings = AppSettings();
    await _pumpApp(tester, settings: settings);

    expect(settings.themeMode, ThemeMode.system);
    expect(
      _brightnessAt(tester, find.byType(Scaffold).first),
      Brightness.light,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(_brightnessAt(tester, find.byType(Scaffold).first), Brightness.dark);
    expect(find.text('الوصول السريع'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(
      _brightnessAt(tester, find.byType(Scaffold).first),
      Brightness.light,
    );
    expect(find.text('الوصول السريع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('All screens render in ${mode.name} theme', (
      WidgetTester tester,
    ) async {
      await _pumpApp(
        tester,
        themeMode: mode,
        documents: const [
          DocumentRecord(
            id: '',
            type: DocumentType.identityCard,
            fullName: 'طارق المنصور',
            documentNumber: '1234567890',
          ),
          DocumentRecord(
            id: '',
            type: DocumentType.passport,
            fullName: 'طارق المنصور',
            documentNumber: 'P9988776',
          ),
        ],
      );
      final expected = mode == ThemeMode.light
          ? Brightness.light
          : Brightness.dark;

      // Home with document cards.
      expect(_brightnessAt(tester, find.byType(Scaffold).first), expected);
      expect(find.byType(DocumentCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      // Long-press opens the edit/delete menu (no details page).
      await tester.longPress(find.byType(DocumentCard).first);
      await tester.pumpAndSettle();
      expect(find.text('تفاصيل الوثيقة'), findsNothing);
      expect(find.text('حذف الوثيقة'), findsOneWidget);
      expect(_brightnessAt(tester, find.text('حذف الوثيقة')), expected);
      expect(tester.takeException(), isNull);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      // Document editor.
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();
      expect(find.byType(DocumentEditorScreen), findsOneWidget);
      expect(_brightnessAt(tester, find.text('إضافة وثيقة')), expected);
      expect(find.text('نوع الوثيقة'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _goBack(tester);

      // The header bell opens the Alerts tab.
      await tester.tap(find.byTooltip('الإشعارات'));
      await tester.pumpAndSettle();
      expect(find.text('الإشعارات'), findsWidgets);
      expect(find.text('لا توجد تنبيهات'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.descendant(
          of: find.byType(WalletBottomNav),
          matching: find.byIcon(Icons.home_outlined),
        ),
      );
      await tester.pumpAndSettle();

      // Settings sheet.
      await tester.tap(find.byTooltip('الإعدادات'));
      await tester.pumpAndSettle();
      expect(find.text('اللغة'), findsOneWidget);
      expect(find.text('الحماية الحيوية'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('تم'));
      await tester.pumpAndSettle();

      // Profile tab.
      await tester.tap(
        find.descendant(
          of: find.byType(WalletBottomNav),
          matching: find.byIcon(Icons.person_outline),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('اللغة'), findsOneWidget);
      expect(_brightnessAt(tester, find.text('اللغة')), expected);
      expect(tester.takeException(), isNull);

      // Cards tab.
      await tester.tap(
        find.descendant(
          of: find.byType(WalletBottomNav),
          matching: find.byIcon(Icons.credit_card_outlined),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('جميع البطاقات'), findsOneWidget);
      expect(_brightnessAt(tester, find.text('جميع البطاقات')), expected);
      expect(find.byType(DocumentCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      // Scan tab.
      await tester.tap(
        find.descendant(
          of: find.byType(WalletBottomNav),
          matching: find.byIcon(Icons.document_scanner_outlined),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('مسح بطاقة'), findsOneWidget);
      expect(_brightnessAt(tester, find.text('مسح بطاقة')), expected);
      expect(tester.takeException(), isNull);

      // Back to Home.
      await tester.tap(
        find.descendant(
          of: find.byType(WalletBottomNav),
          matching: find.byIcon(Icons.home_outlined),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('الوصول السريع'), findsOneWidget);
      expect(find.byType(DocumentCard), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Editor dropdown saves the selected type and trims fields', (
    WidgetTester tester,
  ) async {
    final repo = await _pumpApp(tester);

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pumpAndSettle();
    expect(find.byType(DocumentEditorScreen), findsOneWidget);

    // Pick Passport from the document-type dropdown.
    await tester.tap(find.byType(DropdownButtonFormField<DocumentType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('جواز السفر').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '  طارق المنصور  ');
    await tester.enterText(find.byType(TextField).at(1), '  P-12345  ');

    final editorScroll = find
        .descendant(
          of: find.byType(DocumentEditorScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('حفظ'),
      200,
      scrollable: editorScroll,
    );
    await tester.ensureVisible(find.text('حفظ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(repo.documents.length, 1);
    final saved = repo.documents.single;
    expect(saved.type, DocumentType.passport);
    expect(saved.fullName, 'طارق المنصور');
    expect(saved.documentNumber, 'P-12345');
    expect(find.byType(DocumentEditorScreen), findsNothing);
    expect(find.byType(DocumentCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Image viewer switches sides and has no header flip icons', (
    WidgetTester tester,
  ) async {
    await _pumpApp(tester);
    final bytes = Uint8List.fromList(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      ),
    );

    showImageViewer(tester.element(find.byType(Scaffold).first), [
      ViewerImage(bytes: bytes, label: 'الوجه الأمامي'),
      ViewerImage(bytes: bytes, label: 'الوجه الخلفي'),
    ]);
    await tester.pumpAndSettle();

    // Front image is shown; title and selected chip both carry its label.
    expect(find.text('الوجه الأمامي'), findsNWidgets(2));
    expect(find.text('الوجه الخلفي'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);

    // No rotate or reset icons in the top header.
    expect(find.byIcon(Icons.rotate_right), findsNothing);
    expect(find.byIcon(Icons.restart_alt), findsNothing);
    expect(find.byTooltip('تدوير'), findsNothing);
    expect(find.byTooltip('إعادة الضبط'), findsNothing);

    // Switch to the back image.
    await tester.tap(find.text('الوجه الخلفي'));
    await tester.pumpAndSettle();
    expect(find.text('الوجه الخلفي'), findsNWidgets(2));
    expect(find.text('الوجه الأمامي'), findsOneWidget);

    // Switch back to the front image.
    await tester.tap(find.text('الوجه الأمامي'));
    await tester.pumpAndSettle();
    expect(find.text('الوجه الأمامي'), findsNWidgets(2));

    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.text('الوصول السريع'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

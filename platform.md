# Awash Dev eWallet — Platform Functions (Current)

App: **Awash Dev eWallet** (Hafizati / حافظتي digital wallet UI).
Stack: Flutter + Dart, `material_ui` package, Arabic RTL by default with an English LTR option.
Targets: Android and Web (Microsoft Edge). No backend, cloud database or external APIs.

## Theme and localization

- `lib/theme/app_theme.dart` builds separate light and dark `ThemeData` (`buildWalletTheme`).
- `MaterialApp.themeMode` is always `ThemeMode.system`; the app follows platform brightness automatically and updates when the system brightness changes. There is no manual theme selector.
- All screens, dialogs, sheets, inputs, pickers, snackbars and controls read colors from `Theme.of(context).colorScheme` via `WalletColors.of(context)`.
- System status bar is transparent; icon brightness and the navigation bar follow the active light/dark theme.
- Arabic (`ar`, RTL) is the default locale; English (`en`, LTR) is selectable in Settings. All text switches instantly, including the app name `Awash Dev eWallet`, which stays untranslated.

## Screens

### Splash (`lib/screens/splash_screen.dart` + native splash)
- In-app splash lasts about 2 seconds. Light theme uses `assets/images/splash.png`; dark theme uses the transparent foreground icon and `Awash Dev eWallet` title on the themed surface.
- Native splash configured in `pubspec.yaml` (`flutter_native_splash`) with light `#F9F9F9` and dark `#101418` backgrounds; `assets/images/icon_foreground.png` is the dark image and Android 12 uses dark variants.
- After the splash, biometric unlock is prompted when the lock is enabled; otherwise the shell opens.

### Home (`lib/screens/home_screen.dart`)
- Emerald header: logo, `Awash Dev eWallet` title (Arabic `حافظتي` subtitle/logo), search, settings and notifications (expiry reminders) buttons.
  - Search opens the documents search list.
  - Settings opens the settings bottom sheet (slides up from the bottom).
  - Notifications opens the expiry-reminders sheet.
- Identity card: profile photo (tap to change from gallery), owner name, wallet ID and copy button. Copy puts the wallet ID on the clipboard and shows a toast for 2 seconds. Tapping the card opens the Profile screen.
- Document section (`My documents and digital cards` / `وثائقي وبطاقاتي الرقمية`):
  - Empty state with add-document button, or a horizontal row of document cards; tapping a card opens document details.
  - `View All` switches to the Cards tab.
- Quick Access:
  - Documents/cards tile opens the Cards tab.
  - Expiry reminders tile opens the reminders sheet with the count of expiring documents.
  - Biometric security tile opens Settings; its subtitle follows the biometric switch.
  - Personal info tile opens Profile.
- Floating add-document button opens the editor (bottom-left, clear of the bottom nav).
- Profile name, wallet ID and photo changes made on Profile appear on Home immediately.

### Profile (`lib/screens/profile_screen.dart`)
- Centered green header with back button (returns to Home tab) and title `My profile`.
- Personal info card: profile photo overlapping the card top (tap to change), owner name, wallet ID with copy button/toast, and an edit action.
- Edit-profile dialog validates non-empty trimmed name and wallet ID, saves to the repository (synced to Home) and shows a snackbar.
- Two equal category cards: Resident ID (right in RTL) and Passport (left), each with its document count and opening a filtered list.
- Full-width category rows: Visa, Driving License, Shahada, each with count and opening a filtered list.

### Documents lists (`lib/screens/documents_screen.dart`)
- Used for the Cards tab (all documents), the Travel tab (Passports + Visas only), search from Home, and category lists from Profile.
- Local search matches name, document number and type label; filter chips for the relevant types; empty state; delete via details.
- List items display icon/color per type, name, number, expiry status and personal-copy hint.

### Document editor (`lib/screens/document_editor_screen.dart`)
- Add and edit use the same form; edit mode is prefilled from the record and existing images.
- Document type is a themed dropdown with only the five categories: Resident ID (`identityCard`, legacy `idCard` rows remap to it), Driving License, Passport, Visa, Shahada (legacy removed types remap to Shahada).
- Required trimmed fields: Full Name, Document Number; optional Expiry Date via date picker (clearable).
- Image slots: Front Image, Back Image, Profile Photo. Each supports selecting from the gallery, preview, replace and remove; existing stored images can be kept or removed.
- Save validates input, persists encrypted record and image blobs, shows a snackbar and returns to the previous screen. Errors are caught and reported.

### Document details (`lib/screens/document_details_screen.dart`)
- Flip card shows front/back image or a placeholder; tap to flip. Image buttons open the full-screen viewer at the tapped image.
- Shows type, name, number, expiry status, optional profile photo, and a personal-copy notice (`نسخة شخصية غير موثقة` / unverified personal copy).
- Edit opens the prefilled editor; Delete asks for confirmation, removes the record and encrypted images, and returns to the list.
- Shared/image bytes are loaded from encrypted blob storage through the repository.

### Image viewer (`lib/widgets/image_viewer.dart`)
- Full-screen dark viewer with pinch zoom (`InteractiveViewer`, 1x–6x), rotate (quarter turns), reset (zoom + rotation), and close.
- When multiple images are supplied (front/back/photo), chips switch the active image and reset zoom/rotation; the header shows the active label.
- Black status/navigation bars with light icons for this screen only.

### Bottom navigation (`lib/widgets/wallet_bottom_nav.dart`)
- Four tabs: Home, Profile, Cards, Travel. No More tab.
- Home opens the home screen; Profile opens profile; Cards opens all documents; Travel opens passports and visas.

### Settings (`lib/widgets/settings_sheet.dart`)
- Modal bottom sheet opened from Home header and Quick Access: anchored to the bottom of the screen with rounded top corners and a drag handle, slides up from the bottom (and back down on dismiss) instead of appearing as a centered dialog.
- Language: `العربية` (default) / `English`.
- Notifications switch: enabling requests permission (Android/iOS runtime permission; on web, browser Notification permission from the user gesture). Denied permission shows `notificationsDenied` and keeps the switch off. Persisted via `SharedPreferences`.
- Biometric lock switch: checks device support and authenticates before enabling; unavailable/failed states show a localized message. When enabled, the app locks on launch and re-locks when backgrounded/hidden (`paused`/`hidden`) and prompts again on `resumed`.
- Backup: Export writes a password-protected encrypted backup file; Import lets the user pick a backup file and enter a password, validates it and restores records/images. Errors are shown to the user.
- No About row; only language, notifications, biometric lock and backup/restore.

## Reminders and notifications

- `lib/widgets/reminders_sheet.dart`: bottom-sheet style dialog listing documents expired or expiring within 30 days; tapping one opens its details. Shows an empty message when none.
- `lib/data/notification_service.dart`:
  - Initializes `flutter_local_notifications` with a high-importance Android channel (`expiry_reminders`).
  - `requestPermission`: web uses `WebFlutterLocalNotificationsPlugin` status/permission request; Android requests runtime notification permission; iOS requests alert/badge/sound.
  - `scheduleDailyReminder`: non-web only; schedules a repeating daily reminder (`periodicallyShow`, `RepeatInterval.daily`, `AndroidScheduleMode.inexactAllowWhileIdle`).
  - `showExpiryReminder`: immediate notification (id 1001); on web only when browser permission is granted.
  - `cancelDailyReminder`: cancels the daily reminder (id 1002) on non-web.
- `lib/screens/app_shell.dart`: when notifications are enabled and `repo.expiringSoon()` is not empty, schedules the daily reminder and shows one immediate in-app notification per session; cancels the daily reminder otherwise.

## Data and security

- `lib/data/document_repository.dart`: owns documents, images, owner name, wallet ID, profile photo, search, filters, expiry checks (`expiringSoon`), backup export/import and notifications to the UI.
- Document records, profile photo and images are persisted locally encrypted:
  - `lib/data/drift_document_store.dart` / `app_database.dart`: Drift/SQLite storage.
  - `lib/data/blob_store*.dart`: encrypted image blobs (IO file storage and web storage via conditional imports).
  - `lib/data/crypto_service.dart`: AES-GCM encryption helpers; `CryptoService()` uses a persistent key; `CryptoService.inMemory()` is available for tests.
  - `SharedPreferences` stores UI settings (locale, notifications switch, biometric switch) via `lib/state/app_settings.dart`.
- Backup export/import is encrypted with a user-provided password (wrong password raises a format error; tested).

## Platform setup

- App name: `Awash Dev eWallet` on Android, iOS, web, Windows and Linux.
- Debug banner: off.
- Launcher icons: generated from `assets/images/logo.png` (Android standard + adaptive, iOS, web). Adaptive foreground: `assets/images/icon_foreground.png`.
- Fonts in `assets/fonts/`: Cairo, IBM Plex Sans Arabic, Source Code Pro.
- Android manifest (`android/app/src/main/AndroidManifest.xml`): notification permission, `RECEIVE_BOOT_COMPLETED`, and `flutter_local_notifications` scheduled notification receivers/boot receiver so daily reminders survive reboot.
- Android build: `compileSdk = 37`, core library desugaring enabled with `desugar_jdk_libs:2.1.4` (required by `flutter_local_notifications`).
- Web (`web/index.html`, `web/manifest.json`): title/description `Awash Dev eWallet – personal digital document wallet`.

## Tests

- `test/repository_test.dart`: document CRUD, image encryption at rest, search, type filters, expiry detection, backup export/wrong-password/import, profile edit, restart/reload.
- `test/widget_test.dart` (10 widget tests + 1 plain test):
  - Home shows wallet, adds a document through the editor and deletes it with confirmation.
  - Four tabs open their screens and More is gone.
  - Settings is anchored at the bottom, slides up from the bottom, changes language, persists values, re-reads saved values, notification toggle.
  - Home with saved documents renders in light/dark and keeps data across theme switches.
  - Theme mode defaults to system and follows platform brightness changes.
  - All screens (Home, details, editor, reminders, settings, Profile, Cards, Travel) render in both light and dark themes.
  - Editor dropdown selects Passport, trims fields, saves and returns.
  - Image viewer switches sides, rotates and resets.
- Verified builds: `flutter build web` and `flutter build apk --debug` both succeed; `flutter analyze` reports no issues; `dart format lib test` is clean.

## Known platform limitations

- Web notifications cannot be scheduled in the background; web only supports immediate notifications after the user grants browser permission.
- Native splash regeneration requires `dart run flutter_native_splash:create` after editing splash config; icons require `dart run flutter_launcher_icons`.
- Device-only checks (real Android notification permission/scheduling, biometric prompt, reboot behavior, Edge browser notification permission) cannot be fully exercised by widget tests and need manual verification on device/browser.

## Awash Dev eWallet 2.0 redesign

- Branding: Absher/Saudi government branding removed from UI; app is now Awash Dev eWallet by Awash Dev Solution PLC.
- Design system: primary #064E3B, accent #10B981, dark background #0D1117, dark surface #161D26, light background #F6F8F7.
- Home: compact app bar with logo, name, search, add, settings and notifications; compact horizontal profile summary with masked wallet ID; horizontal document carousel; individual minimal action tiles.
- Document cards: one reusable WalletCard (DocumentCard alias) with 1.6 aspect ratio, 20px radius, neutral category icons, subtle pattern, masked document number, expiry status and personal-copy label.
- Cards screen: compact app bar with search and add actions, horizontal filters, responsive list/grid, reduced spacing, safe bottom padding.
- Profile: compact avatar, name, masked wallet ID, edit action, document statistics and category list tiles.
- Bottom navigation: compact Material 3 style bar with SafeArea and selected-state indicators.
- Preserved: encrypted storage, biometric lock, backup/restore, localization, notifications and repository architecture.

## Remaining limitations

- Native platform builds (Android/iOS) were not executed in this environment; only web build and tests were verified.
- Launcher icons and splash assets are unchanged and may be regenerated if branding assets are replaced.

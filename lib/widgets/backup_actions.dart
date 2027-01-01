import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../state/app_settings.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';

String _dateStamp(DateTime d) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}${two(d.month)}${two(d.day)}_${two(d.hour)}${two(d.minute)}';
}

/// Automatic export name: أبشر + owner name + date and time.
/// Spaces become underscores and unsafe file-name characters are removed.
String backupFileName({required String ownerName, required DateTime when}) {
  final slug = ownerName
      .trim()
      .replaceAll(RegExp(r'\s+'), '_')
      .replaceAll(RegExp(r'[^A-Za-z0-9_\-\u0600-\u06FF]'), '');
  final parts = <String>['أبشر', if (slug.isNotEmpty) slug, _dateStamp(when)];
  return '${parts.join('_')}.absher';
}

Future<void> exportBackupFlow(BuildContext context) async {
  final s = AppStrings.of(context);
  final repo = RepositoryScope.of(context);
  final password = await _askPassword(
    context,
    title: s.exportBackup,
    note: s.backupNote,
    hint: s.backupPasswordHint,
  );
  if (password == null || !context.mounted) return;
  if (password.length < 4) {
    _message(context, s.passwordTooShort);
    return;
  }
  try {
    final settings = AppSettingsScope.of(context);
    final data = await repo.exportBackup(
      password,
      settings: {
        'locale': settings.locale.languageCode,
        'themeMode': settings.themeMode.index,
        'notifications': settings.notifications,
      },
    );
    final uri = await FilePicker.saveFile(
      fileName: backupFileName(ownerName: repo.ownerName, when: DateTime.now()),
      bytes: data,
      mimeType: 'application/octet-stream',
      dialogTitle: s.exportBackup,
    );
    if (!context.mounted) return;
    if (uri != null) _message(context, s.exportSuccess);
  } catch (_) {
    if (context.mounted) _message(context, s.exportFailed);
  }
}

Future<void> importBackupFlow(BuildContext context) async {
  final s = AppStrings.of(context);
  final repo = RepositoryScope.of(context);
  try {
    final file = await FilePicker.pickFile(dialogTitle: s.importBackup);
    if (file == null || !context.mounted) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;
    final password = await _askPassword(
      context,
      title: s.importBackup,
      note: s.backupNote,
      hint: s.backupPasswordHint,
    );
    if (password == null || !context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final c = WalletColors.of(dialogContext);
        return AlertDialog(
          backgroundColor: c.surfaceContainerHigh,
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
                ),
                child: Icon(
                  Icons.download_for_offline_outlined,
                  size: 20,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: AppMetrics.gutterSm),
              Expanded(child: Text(s.importConfirmTitle)),
            ],
          ),
          content: Text(s.importConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(s.importBackup),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    final settings = AppSettingsScope.of(context);
    final restored = await repo.importBackup(bytes, password);
    // Apply the settings saved in the backup when they are valid.
    final locale = restored['locale'];
    if (locale is String) {
      await settings.setLocale(Locale(locale == 'en' ? 'en' : 'ar'));
    }
    final themeIndex = restored['themeMode'];
    if (themeIndex is int &&
        themeIndex >= 0 &&
        themeIndex < ThemeMode.values.length) {
      await settings.setThemeMode(ThemeMode.values[themeIndex]);
    }
    final notifications = restored['notifications'];
    if (notifications is bool) {
      await settings.setNotifications(notifications);
    }
    if (context.mounted) _message(context, s.importSuccess);
  } catch (_) {
    if (context.mounted) _message(context, s.importFailed);
  }
}

void _message(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<String?> _askPassword(
  BuildContext context, {
  required String title,
  required String note,
  required String hint,
}) {
  final s = AppStrings.of(context);
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final c = WalletColors.of(dialogContext);
      return AlertDialog(
        backgroundColor: c.surfaceContainerHigh,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
              ),
              child: Icon(Icons.lock_outline, size: 20, color: c.primary),
            ),
            const SizedBox(width: AppMetrics.gutterSm),
            Expanded(child: Text(title)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              note,
              style: AppText.bodySmall.copyWith(color: c.onSurfaceVariant),
            ),
            const SizedBox(height: AppMetrics.gutterMd),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              style: AppText.bodyMedium,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppText.bodySmall.copyWith(
                  color: c.onSurfaceVariant,
                ),
                filled: true,
                fillColor: c.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text),
            child: Text(s.done),
          ),
        ],
      );
    },
  );
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../screens/document_editor_screen.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/wallet_page_route.dart';
import 'image_viewer.dart';

/// Opens the saved images of [doc] in the full-screen viewer, starting at
/// [initialKey] (the front image by default). The user can slide between the
/// front and back images. Returns false when no image is stored.
Future<bool> openDocumentImages(
  BuildContext context,
  DocumentRecord doc, {
  String? initialKey,
}) async {
  final s = AppStrings.of(context);
  final repo = RepositoryScope.of(context);
  final sources = <(String?, String)>[
    (doc.frontKey, s.frontSide),
    (doc.backKey, s.backSide),
    (doc.photoKey, s.photoSide),
  ];
  final images = <ViewerImage>[];
  var initialIndex = 0;
  for (final (key, label) in sources) {
    if (key == null) continue;
    final bytes = await repo.imageBytes(key);
    if (bytes == null) continue;
    if (key == initialKey) initialIndex = images.length;
    images.add(ViewerImage(bytes: bytes, label: label));
  }
  if (images.isEmpty) return false;
  if (!context.mounted) return true;
  await showImageViewer(context, images, initialIndex: initialIndex);
  return true;
}

enum _DocumentAction { edit, copyNumber, delete }

/// Long-press menu for a document: copy number, edit or delete. There is no
/// details page.
Future<void> showDocumentActions(
  BuildContext context,
  DocumentRecord doc,
) async {
  final s = AppStrings.of(context);
  final c = WalletColors.of(context);
  final action = await showModalBottomSheet<_DocumentAction>(
    context: context,
    backgroundColor: c.surfaceContainerHigh,
    showDragHandle: true,
    builder: (sheetContext) {
      final sheetColors = WalletColors.of(sheetContext);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.edit_outlined, color: sheetColors.primary),
              title: Text(
                s.editDocument,
                style: AppText.labelLarge.copyWith(
                  color: sheetColors.onSurface,
                ),
              ),
              onTap: () => Navigator.of(sheetContext).pop(_DocumentAction.edit),
            ),
            ListTile(
              leading: Icon(Icons.copy_rounded, color: sheetColors.primary),
              title: Text(
                s.copyDocumentNumber,
                style: AppText.labelLarge.copyWith(
                  color: sheetColors.onSurface,
                ),
              ),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_DocumentAction.copyNumber),
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: sheetColors.error),
              title: Text(
                s.deleteDocument,
                style: AppText.labelLarge.copyWith(color: sheetColors.error),
              ),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_DocumentAction.delete),
            ),
          ],
        ),
      );
    },
  );
  if (action == null || !context.mounted) return;
  if (action == _DocumentAction.edit) {
    await Navigator.of(context).push<bool>(
      WalletPageRoute<bool>(
        builder: (_) => DocumentEditorScreen(initial: doc),
      ),
    );
  } else if (action == _DocumentAction.copyNumber) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    await Clipboard.setData(ClipboardData(text: doc.documentNumber.trim()));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s.documentNumberCopied)));
  } else if (action == _DocumentAction.delete) {
    await deleteDocument(context, doc);
  }
}

/// Asks for confirmation, then deletes [doc] and shows a short message.
Future<void> deleteDocument(BuildContext context, DocumentRecord doc) async {
  final s = AppStrings.of(context);
  final repo = RepositoryScope.of(context);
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
                color: c.error.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
              ),
              child: Icon(Icons.delete_outline, size: 20, color: c.error),
            ),
            const SizedBox(width: AppMetrics.gutterSm),
            Expanded(child: Text(s.deleteDocument)),
          ],
        ),
        content: Text(s.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: c.error,
              foregroundColor: c.onError,
            ),
            child: Text(s.delete),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  await repo.deleteDocument(doc.id);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s.documentDeleted)));
}

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';

/// Asks the user to pick the camera or the gallery, then returns the chosen
/// image. Returns null when the user cancels.
Future<XFile?> pickImageWithSource(
  BuildContext context, {
  double? maxWidth,
  int? imageQuality,
}) async {
  final s = AppStrings.of(context);
  final c = WalletColors.of(context);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: c.surfaceContainerHigh,
    showDragHandle: true,
    builder: (sheetContext) {
      final sheetColors = WalletColors.of(sheetContext);
      Widget option(IconData icon, String label, ImageSource value) {
        return ListTile(
          leading: Icon(icon, color: sheetColors.primary),
          title: Text(
            label,
            style: AppText.labelLarge.copyWith(color: sheetColors.onSurface),
          ),
          onTap: () => Navigator.of(sheetContext).pop(value),
        );
      }

      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(Icons.photo_camera_outlined, s.camera, ImageSource.camera),
            option(
              Icons.photo_library_outlined,
              s.gallery,
              ImageSource.gallery,
            ),
          ],
        ),
      );
    },
  );
  if (source == null) return null;
  return ImagePicker().pickImage(
    source: source,
    maxWidth: maxWidth,
    imageQuality: imageQuality,
  );
}

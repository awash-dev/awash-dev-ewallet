import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/document_card.dart';
import '../widgets/image_picker_sheet.dart';
import '../widgets/page_header.dart';

/// Document add / edit form with a clean, modern layout:
/// filled floating-label fields, a grouped image upload card and one primary
/// action button.
class DocumentEditorScreen extends StatefulWidget {
  const DocumentEditorScreen({
    super.key,
    this.initial,
    this.initialType,
    this.initialFrontBytes,
  });

  final DocumentRecord? initial;
  final DocumentType? initialType;
  final Uint8List? initialFrontBytes;

  @override
  State<DocumentEditorScreen> createState() => _DocumentEditorScreenState();
}

class _DocumentEditorScreenState extends State<DocumentEditorScreen> {
  late DocumentType _type;
  late final TextEditingController _fullName;
  late final TextEditingController _docNumber;
  late String _expiryDate;

  Uint8List? _frontBytes;
  Uint8List? _backBytes;
  Uint8List? _photoBytes;
  bool _removeFront = false;
  bool _removeBack = false;
  bool _removePhoto = false;
  bool _saving = false;
  String? _nameError;
  String? _numberError;
  Future<Uint8List?>? _existingFront;
  Future<Uint8List?>? _existingBack;
  Future<Uint8List?>? _existingPhoto;
  bool _imagesLoaded = false;

  @override
  void initState() {
    super.initState();
    final d = widget.initial;
    _type = d?.type ?? widget.initialType ?? DocumentType.identityCard;
    _fullName = TextEditingController(text: d?.fullName ?? '');
    if (widget.initialFrontBytes != null) {
      _frontBytes = widget.initialFrontBytes;
      _removeFront = false;
    }
    _docNumber = TextEditingController(text: d?.documentNumber ?? '');
    _expiryDate = d?.expiryDate ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_imagesLoaded) {
      _imagesLoaded = true;
      final repo = RepositoryScope.of(context);
      final d = widget.initial;
      // Only load an image when the document has one. A new document has no
      // images, so all image rows must start in the empty state.
      Future<Uint8List?>? load(String? key) =>
          key == null || key.isEmpty ? null : repo.imageBytes(key);
      _existingFront = load(d?.frontKey);
      _existingBack = load(d?.backKey);
      _existingPhoto = load(d?.photoKey);
    }
  }

  @override
  void dispose() {
    _fullName.dispose();
    _docNumber.dispose();
    super.dispose();
  }

  Future<void> _pickImage(int target) async {
    final s = AppStrings.of(context);
    try {
      final picked = await pickImageWithSource(
        context,
        maxWidth: 2000,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        if (target == 0) {
          _frontBytes = bytes;
          _removeFront = false;
        } else if (target == 1) {
          _backBytes = bytes;
          _removeBack = false;
        } else {
          _photoBytes = bytes;
          _removePhoto = false;
        }
      });
    } catch (_) {
      if (mounted) _snack(s.pickImageFailed);
    }
  }

  void _removeImage(int target) {
    setState(() {
      if (target == 0) {
        _frontBytes = null;
        _removeFront = true;
      } else if (target == 1) {
        _backBytes = null;
        _removeBack = true;
      } else {
        _photoBytes = null;
        _removePhoto = true;
      }
    });
  }

  void _snack(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickDate({
    required String current,
    required ValueChanged<String> onPicked,
  }) async {
    final now = DateTime.now();
    final initial = parseDate(current) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year + 30),
    );
    if (picked != null) onPicked(formatIsoDate(picked));
  }

  Future<void> _save() async {
    if (_saving) return;
    final s = AppStrings.of(context);
    _nameError = null;
    _numberError = null;
    if (_fullName.text.trim().isEmpty) {
      setState(() => _nameError = s.requiredField);
      return;
    }
    if (_docNumber.text.trim().isEmpty) {
      setState(() => _numberError = s.requiredField);
      return;
    }
    setState(() => _saving = true);
    final repo = RepositoryScope.of(context);
    final base = widget.initial;
    final name = _fullName.text.trim();
    final number = _docNumber.text.trim();
    final record =
        base?.copyWith(
          type: _type,
          fullName: name,
          documentNumber: number,
          expiryDate: _expiryDate,
        ) ??
        DocumentRecord(
          id: '',
          type: _type,
          fullName: name,
          documentNumber: number,
          expiryDate: _expiryDate,
        );
    try {
      await repo.saveDocument(
        record,
        frontBytes: _frontBytes,
        backBytes: _backBytes,
        photoBytes: _photoBytes,
        removeFront: _removeFront,
        removeBack: _removeBack,
        removePhoto: _removePhoto,
      );
      if (!mounted) return;
      _snack(s.documentSaved);
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(s.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final editing = widget.initial != null;
    final c = WalletColors.of(context);

    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppMetrics.maxContentWidth,
            ),
            child: Column(
              children: [
                WalletPageHeader(
                  title: editing ? s.editDocument : s.addDocument,
                  onBack: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppMetrics.pageMargin,
                      AppMetrics.gutterLg,
                      AppMetrics.pageMargin,
                      48,
                    ),
                    children: [
                      _TypeDropdown(
                        value: _type,
                        labelFor: (type) => s.typeLabel(type.name),
                        onChanged: (type) => setState(() => _type = type),
                      ),
                      const SizedBox(height: AppMetrics.gutterMd),
                      _TextField(
                        label: s.fullName,
                        controller: _fullName,
                        textInputAction: TextInputAction.next,
                        errorText: _nameError,
                      ),
                      const SizedBox(height: AppMetrics.gutterMd),
                      _TextField(
                        label: s.documentNumber,
                        controller: _docNumber,
                        textInputAction: TextInputAction.done,
                        errorText: _numberError,
                      ),
                      const SizedBox(height: AppMetrics.gutterMd),
                      _DateField(
                        label: s.expiryDate,
                        value: _expiryDate,
                        onTap: () => _pickDate(
                          current: _expiryDate,
                          onPicked: (v) => setState(() => _expiryDate = v),
                        ),
                        onClear: _expiryDate.isEmpty
                            ? null
                            : () => setState(() => _expiryDate = ''),
                      ),
                      const SizedBox(height: AppMetrics.gutterXl),
                      Text(
                        s.images,
                        style: AppText.titleMedium.copyWith(color: c.onSurface),
                      ),
                      const SizedBox(height: AppMetrics.gutterSm),
                      _ImageCard(
                        children: [
                          _ImageTile(
                            label: s.frontImage,
                            bytes: _frontBytes,
                            existing: _removeFront ? null : _existingFront,
                            onPick: () => _pickImage(0),
                            onRemove: () => _removeImage(0),
                          ),
                          const Divider(height: 1),
                          _ImageTile(
                            label: s.backImage,
                            bytes: _backBytes,
                            existing: _removeBack ? null : _existingBack,
                            onPick: () => _pickImage(1),
                            onRemove: () => _removeImage(1),
                          ),
                          const Divider(height: 1),
                          _ImageTile(
                            label: s.profilePhoto,
                            bytes: _photoBytes,
                            existing: _removePhoto ? null : _existingPhoto,
                            onPick: () => _pickImage(2),
                            onRemove: () => _removeImage(2),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppMetrics.gutterXl),
                      _SaveButton(
                        saving: _saving,
                        label: s.save,
                        onTap: _saving ? null : _save,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared filled input look: no idle border, soft fill, clear focus ring.
InputDecoration _fieldDecoration(
  WalletColors c, {
  required String label,
  String? errorText,
}) {
  final radius = BorderRadius.circular(14);
  final hasError = errorText != null && errorText.isNotEmpty;
  return InputDecoration(
    labelText: label,
    errorText: errorText,
    filled: true,
    fillColor: c.surfaceContainerHigh,
    floatingLabelStyle: AppText.labelMedium.copyWith(
      color: hasError ? c.error : c.primary,
    ),
    labelStyle: AppText.bodyMedium.copyWith(color: c.onSurfaceVariant),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: c.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: c.error, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: c.error, width: 1.5),
    ),
  );
}

class _TypeDropdown extends StatelessWidget {
  const _TypeDropdown({
    required this.value,
    required this.labelFor,
    required this.onChanged,
  });

  final DocumentType value;
  final String Function(DocumentType type) labelFor;
  final ValueChanged<DocumentType> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final radius = BorderRadius.circular(14);
    return DropdownButtonFormField<DocumentType>(
      initialValue: value,
      isExpanded: true,
      dropdownColor: c.surfaceContainerHigh,
      borderRadius: radius,
      icon: Icon(Icons.expand_more, color: c.onSurfaceVariant),
      style: AppText.bodyMedium.copyWith(color: c.onSurface),
      decoration: _fieldDecoration(c, label: s.documentType),
      items: [
        for (final type in DocumentType.values)
          DropdownMenuItem<DocumentType>(
            value: type,
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: docStyleFor(type).background,
                    borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
                  ),
                  child: Icon(
                    docStyleFor(type).icon,
                    size: 16,
                    color: docStyleFor(type).foreground,
                  ),
                ),
                const SizedBox(width: AppMetrics.gutterSm),
                Expanded(
                  child: Text(
                    labelFor(type),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyMedium.copyWith(color: c.onSurface),
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: (type) {
        if (type != null) onChanged(type);
      },
    );
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.label,
    required this.controller,
    this.textInputAction,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final TextInputAction? textInputAction;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return TextField(
      controller: controller,
      textInputAction: textInputAction,
      style: AppText.bodyMedium.copyWith(color: c.onSurface),
      decoration: _fieldDecoration(c, label: label, errorText: errorText),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Material(
      color: c.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelSmall.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value.isEmpty ? '—' : value,
                      style: AppText.bodyMedium.copyWith(
                        color: value.isEmpty ? c.onSurfaceVariant : c.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  tooltip: s.close,
                  onPressed: onClear,
                  icon: Icon(Icons.close, size: 18, color: c.onSurfaceVariant),
                ),
              Icon(Icons.calendar_today_outlined, size: 18, color: c.primary),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageCard extends StatelessWidget {
  const _ImageCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        border: Border.all(color: c.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    required this.label,
    required this.bytes,
    required this.existing,
    required this.onPick,
    required this.onRemove,
  });

  final String label;
  final Uint8List? bytes;
  final Future<Uint8List?>? existing;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final hasImage = bytes != null || existing != null;
    return InkWell(
      onTap: onPick,
      child: Padding(
        padding: const EdgeInsets.all(AppMetrics.gutterMd),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
              child: SizedBox(
                width: 48,
                height: 48,
                child: hasImage
                    ? _preview()
                    : Container(
                        color: c.surfaceContainerHigh,
                        child: Icon(
                          Icons.image_outlined,
                          size: 22,
                          color: c.onSurfaceVariant,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: AppMetrics.gutterMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelLarge.copyWith(color: c.onCard),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasImage ? s.changeImage : s.addImage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelSmall.copyWith(color: c.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppMetrics.gutterSm),
            if (hasImage)
              IconButton(
                tooltip: s.remove,
                onPressed: onRemove,
                icon: Icon(Icons.delete_outline, size: 20, color: c.error),
              )
            else
              Icon(
                Icons.add_photo_alternate_outlined,
                size: 20,
                color: c.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _preview() {
    if (bytes != null) {
      return Image.memory(bytes!, fit: BoxFit.cover, gaplessPlayback: true);
    }
    return FutureBuilder<Uint8List?>(
      future: existing,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) {
          return Container(
            color: WalletColors.of(context).surfaceContainerHigh,
            child: Icon(
              Icons.image_outlined,
              size: 22,
              color: WalletColors.of(context).onSurfaceVariant,
            ),
          );
        }
        return Image.memory(data, fit: BoxFit.cover, gaplessPlayback: true);
      },
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.saving,
    required this.label,
    required this.onTap,
  });

  final bool saving;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: onTap == null ? c.primary.withValues(alpha: 0.6) : c.primary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Center(
            child: saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: c.onPrimary,
                    ),
                  )
                : Text(
                    label,
                    style: AppText.labelLarge.copyWith(color: c.onPrimary),
                  ),
          ),
        ),
      ),
    );
  }
}

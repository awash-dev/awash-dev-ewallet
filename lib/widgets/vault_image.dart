import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/document_repository.dart';

/// Shows a decrypted vault image, or [placeholder] when it is missing.
/// Keeps the load future stable so the widget does not rebuild in a loop.
class VaultImage extends StatefulWidget {
  const VaultImage({
    super.key,
    required this.repository,
    required this.imageKey,
    required this.placeholder,
    this.fit = BoxFit.cover,
  });

  final DocumentRepository repository;
  final String? imageKey;
  final Widget placeholder;
  final BoxFit fit;

  @override
  State<VaultImage> createState() => _VaultImageState();
}

class _VaultImageState extends State<VaultImage> {
  Future<Uint8List?>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant VaultImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageKey != widget.imageKey ||
        oldWidget.repository != widget.repository) {
      _load();
    }
  }

  void _load() {
    final key = widget.imageKey;
    _future = (key == null || key.isEmpty)
        ? null
        : widget.repository.imageBytes(key);
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) return widget.placeholder;
    return FutureBuilder<Uint8List?>(
      future: future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return widget.placeholder;
        return Image.memory(data, fit: widget.fit, gaplessPlayback: true);
      },
    );
  }
}

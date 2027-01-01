import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/wallet_page_route.dart';
import '../widgets/page_header.dart';
import '../widgets/wallet_shared.dart';
import 'document_editor_screen.dart';

/// Scan tab: take a photo of a card or choose one from the gallery, then open
/// the document editor with the photo already attached.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _busy = false;

  Future<void> _pickAndOpen(ImageSource source) async {
    if (_busy) return;
    final s = AppStrings.of(context);
    setState(() => _busy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2000,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      await Navigator.of(context).push<bool>(
        WalletPageRoute<bool>(
          builder: (_) => DocumentEditorScreen(initialFrontBytes: bytes),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(s.pickImageFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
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
                WalletPageHeader(title: s.tabScan),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      AppMetrics.pageMargin,
                      AppMetrics.gutterMd,
                      AppMetrics.pageMargin,
                      MediaQuery.paddingOf(context).bottom + 110,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ScanCard(
                          title: s.scanCard,
                          desc: s.scanDesc,
                          onTap: () => _pickAndOpen(ImageSource.camera),
                        ),
                        const SizedBox(height: AppMetrics.gutterMd),
                        _GalleryTile(
                          label: s.gallery,
                          onTap: () => _pickAndOpen(ImageSource.gallery),
                        ),
                      ],
                    ),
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

class _ScanCard extends StatelessWidget {
  const _ScanCard({
    required this.title,
    required this.desc,
    required this.onTap,
  });

  final String title;
  final String desc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [c.primary, Color.lerp(c.primary, Colors.white, 0.28)!],
            ),
            borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
            boxShadow: [
              BoxShadow(
                color: c.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppMetrics.gutterXl),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  child: const Icon(
                    Icons.document_scanner_outlined,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppMetrics.gutterLg),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppText.headlineSmall.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppMetrics.gutterXs),
                Text(
                  desc,
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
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

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppMetrics.gutterMd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
            border: Border.all(color: c.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
                ),
                child: Icon(
                  Icons.photo_library_outlined,
                  size: 22,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: AppMetrics.gutterMd),
              Expanded(
                child: Text(
                  label,
                  style: AppText.labelLarge.copyWith(color: c.onCard),
                ),
              ),
              Icon(forwardChevron(context), color: c.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

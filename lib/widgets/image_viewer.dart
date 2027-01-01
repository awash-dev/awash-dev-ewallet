import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';
import '../widgets/wallet_page_route.dart';

/// One image shown inside the full-screen viewer.
class ViewerImage {
  const ViewerImage({required this.bytes, required this.label});

  final Uint8List bytes;
  final String label;
}

/// Opens a full-screen viewer with zoom and side switching when more than
/// one image is provided.
Future<void> showImageViewer(
  BuildContext context,
  List<ViewerImage> images, {
  int initialIndex = 0,
}) {
  if (images.isEmpty) return Future<void>.value();
  final start = initialIndex.clamp(0, images.length - 1);
  return Navigator.of(context).push<void>(
    WalletPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _ImageViewerPage(images: images, initialIndex: start),
    ),
  );
}

class _ImageViewerPage extends StatefulWidget {
  const _ImageViewerPage({required this.images, required this.initialIndex});

  final List<ViewerImage> images;
  final int initialIndex;

  @override
  State<_ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<_ImageViewerPage> {
  final TransformationController _transform = TransformationController();
  late final PageController _pageController = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransformChanged);
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransformChanged);
    _transform.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
  }

  void _resetTransform() {
    _transform.value = Matrix4.identity();
  }

  void _select(int index) {
    if (index == _index) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _onPageChanged(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    _resetTransform();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final active = widget.images[_index];
    final hasMultiple = widget.images.length > 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.black,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.black,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppMetrics.pageMargin,
                  AppMetrics.gutterSm,
                  AppMetrics.pageMargin,
                  AppMetrics.gutterSm,
                ),
                child: Row(
                  children: [
                    _CircleButton(
                      icon: Icons.close,
                      tooltip: s.close,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: AppMetrics.gutterSm),
                    Expanded(
                      child: Text(
                        active.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.labelLarge.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              if (hasMultiple)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppMetrics.pageMargin,
                    AppMetrics.gutterXs,
                    AppMetrics.pageMargin,
                    AppMetrics.gutterSm,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppMetrics.gutterSm,
                    runSpacing: AppMetrics.gutterXs,
                    children: [
                      for (var i = 0; i < widget.images.length; i++)
                        _SideChip(
                          label: widget.images[i].label,
                          selected: i == _index,
                          onTap: () => _select(i),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.images.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, i) {
                    final image = widget.images[i];
                    final content = SizedBox.expand(
                      child: Center(
                        child: Image.memory(
                          image.bytes,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        ),
                      ),
                    );
                    if (i != _index) return content;
                    return InteractiveViewer(
                      transformationController: _transform,
                      minScale: 1,
                      maxScale: 6,
                      panEnabled: _zoomed,
                      child: content,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideChip extends StatelessWidget {
  const _SideChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterMd,
            vertical: AppMetrics.gutterSm,
          ),
          child: Text(
            label,
            style: AppText.labelMedium.copyWith(
              color: selected ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.16),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

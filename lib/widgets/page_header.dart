import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';

/// Emerald page header with an optional back button and trailing actions.
class WalletPageHeader extends StatelessWidget {
  const WalletPageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
    this.height = AppMetrics.headerHeight,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    // The header color fills the status bar area too.
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: top + height,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppMetrics.section),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: top),
            child: SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppMetrics.pageMargin,
                ),
                child: Row(
                  children: [
                    if (onBack != null) ...[
                      _HeaderButton(
                        icon: AppStrings.of(context).isRtl
                            ? Icons.arrow_forward
                            : Icons.arrow_back,
                        tooltip: AppStrings.of(context).back,
                        onTap: onBack!,
                        background: c.surface,
                        foreground: c.onSurface,
                      ),
                      const SizedBox(width: AppMetrics.gutterMd),
                    ],
                    Expanded(
                      child: Text(
                        title,
                        textAlign: onBack != null
                            ? TextAlign.center
                            : TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.headlineMedium.copyWith(
                          color: c.onPrimaryContainer,
                        ),
                      ),
                    ),
                    for (final action in actions) ...[
                      const SizedBox(width: AppMetrics.gutterSm),
                      action,
                    ],
                    if (onBack != null && actions.isEmpty)
                      const SizedBox(width: 36 + AppMetrics.gutterMd),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 20, color: foreground),
          ),
        ),
      ),
    );
  }
}

/// Circular action button for headers.
class WalletHeaderAction extends StatelessWidget {
  const WalletHeaderAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.light = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  /// Light icon on the emerald header (true) or dark icon on a light circle.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return _HeaderButton(
      icon: icon,
      tooltip: tooltip,
      onTap: onTap,
      background: light
          ? c.onPrimaryContainer.withValues(alpha: 0.12)
          : c.surface,
      foreground: light ? c.onPrimaryContainer : c.onSurface,
    );
  }
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';

/// Surface page header with an optional back button and trailing actions.
/// Matches the compact headers used by the tab screens.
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
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: c.isDark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: c.isDark
                    ? Brightness.dark
                    : Brightness.light,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border(bottom: BorderSide(color: c.outlineVariant)),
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
                        style: AppText.headlineSmall.copyWith(
                          color: c.onSurface,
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
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surfaceContainerHigh,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 20, color: c.onSurface),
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
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _HeaderButton(icon: icon, tooltip: tooltip, onTap: onTap);
  }
}

import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';

/// Forward chevron that follows the reading direction.
IconData forwardChevron(BuildContext context) {
  return Directionality.of(context) == TextDirection.rtl
      ? Icons.chevron_left
      : Icons.chevron_right;
}

/// Rounded slate tile used for icon buttons and icon badges.
class WalletIconBadge extends StatelessWidget {
  const WalletIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.iconSize = 24,
    this.backgroundColor,
    this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    final badge = Material(
      color: backgroundColor ?? c.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: color),
        ),
      ),
    );
    if (tooltip == null) return badge;
    return Tooltip(message: tooltip!, child: badge);
  }
}

/// Copy button used next to the wallet number.
class WalletCopyButton extends StatelessWidget {
  const WalletCopyButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Tooltip(
      message: AppStrings.of(context).copyWalletTooltip,
      child: Material(
        color: c.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
          onTap: onTap,
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.copy, size: 16, color: c.primary),
          ),
        ),
      ),
    );
  }
}

/// Wallet number with label and copy action.
class WalletIdRow extends StatelessWidget {
  const WalletIdRow({
    super.key,
    required this.walletId,
    required this.numberColor,
    required this.onCopy,
  });

  final String walletId;
  final Color numberColor;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.of(context).walletIdLabel,
          style: AppText.bodySmall.copyWith(color: c.onSurfaceVariant),
        ),
        const SizedBox(width: AppMetrics.gutterSm),
        Text(
          walletId,
          style: AppText.monoSmall.copyWith(
            color: numberColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: AppMetrics.gutterSm),
        WalletCopyButton(onTap: onCopy),
      ],
    );
  }
}

/// Floating action button used to add a document.
class WalletFab extends StatelessWidget {
  const WalletFab({super.key, required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.primary,
        shape: const CircleBorder(),
        elevation: 6,
        shadowColor: c.cardShadow,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(Icons.add_card, size: 24, color: c.onPrimary),
          ),
        ),
      ),
    );
  }
}

/// Fixed toast shown after the wallet number is copied.
class WalletCopyToast extends StatelessWidget {
  const WalletCopyToast({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: AppMetrics.surfaceExit,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterLg,
            vertical: AppMetrics.gutterSm,
          ),
          decoration: BoxDecoration(
            color: c.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
            border: Border.all(color: c.primary),
            boxShadow: [
              BoxShadow(
                color: c.cardShadow,
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            AppStrings.of(context).walletIdCopied,
            textAlign: TextAlign.center,
            style: AppText.labelMedium.copyWith(color: c.onSurface),
          ),
        ),
      ),
    );
  }
}

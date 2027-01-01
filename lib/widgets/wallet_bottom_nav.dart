import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';

/// Centered, rounded, floating bottom navigation bar with five tabs.
///
/// The active tab expands into a colored pill with its icon and label. The
/// other tabs show only an outline icon. An optional alert badge sits on the
/// Alerts tab.
class WalletBottomNav extends StatelessWidget {
  const WalletBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    this.alertCount = 0,
  });

  /// Active tab: 0 home, 1 cards, 2 scan, 3 notifications, 4 profile.
  final int selectedIndex;

  /// Called with the tab index.
  final ValueChanged<int> onTap;

  /// Number of active alerts shown as a badge on the Alerts tab.
  final int alertCount;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final items = [
      (
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: s.tabHome,
        badge: 0,
      ),
      (
        icon: Icons.credit_card_outlined,
        activeIcon: Icons.credit_card_rounded,
        label: s.tabCards,
        badge: 0,
      ),
      (
        icon: Icons.document_scanner_outlined,
        activeIcon: Icons.document_scanner_rounded,
        label: s.tabScan,
        badge: 0,
      ),
      (
        icon: Icons.notifications_none_rounded,
        activeIcon: Icons.notifications_rounded,
        label: s.tabNotifications,
        badge: alertCount,
      ),
      (
        icon: Icons.person_outline,
        activeIcon: Icons.person_rounded,
        label: s.tabProfile,
        badge: 0,
      ),
    ];
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppMetrics.maxContentWidth),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
              border: Border.all(
                color: c.outlineVariant.withValues(alpha: 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: c.cardShadow.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < items.length; i++)
                      _NavItem(
                        icon: items[i].icon,
                        activeIcon: items[i].activeIcon,
                        label: items[i].label,
                        badge: items[i].badge,
                        selected: selectedIndex == i,
                        onTap: () => onTap(i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    final color = selected ? c.onPrimary : c.onSurfaceVariant;
    const anim = Duration(milliseconds: 280);
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          splashColor: c.primary.withValues(alpha: 0.12),
          highlightColor: c.primary.withValues(alpha: 0.06),
          child: AnimatedSize(
            duration: anim,
            curve: Curves.easeOutCubic,
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: anim,
              curve: Curves.easeOutCubic,
              height: 46,
              padding: EdgeInsets.symmetric(horizontal: selected ? 18 : 12),
              decoration: BoxDecoration(
                color: selected ? c.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: c.primary.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        selected ? activeIcon : icon,
                        size: 22,
                        color: color,
                      ),
                      if (badge > 0)
                        Positioned(
                          right: -8,
                          top: -6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            constraints: const BoxConstraints(minWidth: 15),
                            decoration: BoxDecoration(
                              color: c.error,
                              borderRadius: BorderRadius.circular(
                                AppMetrics.radiusFull,
                              ),
                              border: Border.all(
                                color: c.surfaceContainerHigh,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              badge > 99 ? '99+' : '$badge',
                              textAlign: TextAlign.center,
                              style: AppText.labelSmall.copyWith(
                                color: c.onError,
                                fontSize: 9,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Text(
                      label,
                      maxLines: 1,
                      style: AppText.labelLarge.copyWith(
                        color: c.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

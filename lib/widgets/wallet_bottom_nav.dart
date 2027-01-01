import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../theme/app_theme.dart';

/// Floating bottom navigation bar with five tabs and an optional alert badge.
class WalletBottomNav extends StatelessWidget {
  const WalletBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    this.alertCount = 0,
  });

  /// Active tab: 0 home, 1 cards, 2 travel, 3 notifications, 4 profile.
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
      (icon: Icons.home_rounded, label: s.tabHome, badge: 0),
      (icon: Icons.credit_card_rounded, label: s.tabCards, badge: 0),
      (icon: Icons.flight_rounded, label: s.tabTravel, badge: 0),
      (
        icon: Icons.notifications_rounded,
        label: s.tabNotifications,
        badge: alertCount,
      ),
      (icon: Icons.person_rounded, label: s.tabProfile, badge: 0),
    ];
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppMetrics.maxContentWidth),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppMetrics.radiusXl + 4),
              border: Border.all(color: c.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: c.cardShadow,
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavItem(
                        icon: items[i].icon,
                        label: items[i].label,
                        badge: items[i].badge,
                        selected: selectedIndex == i,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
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
    required this.label,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    final color = selected ? c.onPrimary : c.onSurfaceVariant;
    const anim = Duration(milliseconds: 240);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: anim,
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: selected ? c.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: c.primary.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedScale(
                      scale: selected ? 1.08 : 1.0,
                      duration: anim,
                      curve: Curves.easeOutBack,
                      child: Icon(icon, size: 21, color: color),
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
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: anim,
                style: AppText.labelSmall.copyWith(
                  color: selected ? c.primary : c.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

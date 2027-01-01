import 'package:material_ui/material_ui.dart';

import '../data/notification_service.dart';
import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/app_settings.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/expiry_report.dart';
import '../widgets/wallet_bottom_nav.dart';
import 'documents_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

/// Root shell with five bottom navigation tabs, in this order:
/// Home, Cards, Travel, Notifications, Profile.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  static const _cardsTab = 1;
  static const _travelTab = 2;
  static const _notificationsTab = 3;
  static const _profileTab = 4;

  int _index = 0;
  AlertFilter _alertFilter = AlertFilter.all;
  int _alertFilterRequest = 0;
  String? _reminderKey;
  bool _notifiedThisSession = false;

  late final AnimationController _tabAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  late final Animation<double> _tabFade = CurvedAnimation(
    parent: _tabAnim,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _tabSlide = Tween<Offset>(
    begin: const Offset(0, 0.02),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _tabAnim, curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _tabAnim.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = AppSettingsScope.of(context);
    final repo = RepositoryScope.of(context);
    // System notifications cover expired documents and documents that expire
    // within 30 days. The daily reminder is updated when the list changes.
    final expired = repo.expired();
    final soon = repo.expiringSoon();
    final active =
        settings.notifications && (expired.isNotEmpty || soon.isNotEmpty);
    String keys(Iterable<DocumentRecord> docs) =>
        docs.map((d) => '${d.id}|${d.expiryDate}').join(';');
    final key = active ? '${keys(expired)}#${keys(soon)}' : '';
    if (_reminderKey == key) return;
    _reminderKey = key;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _syncReminders(
        notifications: settings.notifications,
        hasExpired: expired.isNotEmpty,
        hasSoon: soon.isNotEmpty,
      ),
    );
  }

  Future<void> _syncReminders({
    required bool notifications,
    required bool hasExpired,
    required bool hasSoon,
  }) async {
    if (!mounted) return;
    if (!notifications || (!hasExpired && !hasSoon)) {
      await NotificationService.cancelDailyReminder();
      return;
    }
    final s = AppStrings.of(context);
    final body = [
      if (hasExpired) s.expiredNotificationBody,
      if (hasSoon) s.soonNotificationBody,
    ].join('\n');
    await NotificationService.scheduleDailyReminder(
      title: s.expiryNotificationTitle,
      body: body,
    );
    if (!_notifiedThisSession) {
      _notifiedThisSession = true;
      await NotificationService.showExpiryReminder(
        title: s.expiryNotificationTitle,
        body: body,
      );
    }
  }

  void _setIndex(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    _tabAnim.forward(from: 0);
  }

  /// Opens the Alerts tab with the given filter, for example from a Home
  /// stat card.
  void _openAlerts(AlertFilter filter) {
    final changed = filter != _alertFilter || _index != _notificationsTab;
    setState(() {
      _alertFilter = filter;
      _alertFilterRequest++;
      _index = _notificationsTab;
    });
    if (changed) _tabAnim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final alertCount = repo.expired().length + repo.expiringSoon().length;
    return Scaffold(
      backgroundColor: WalletColors.of(context).surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: _tabFade,
              child: SlideTransition(
                position: _tabSlide,
                child: IndexedStack(
                  index: _index,
                  children: [
                    HomeScreen(
                      onOpenProfile: () => _setIndex(_profileTab),
                      onOpenCards: () => _setIndex(_cardsTab),
                      onOpenTravel: () => _setIndex(_travelTab),
                      onOpenNotifications: () => _setIndex(_notificationsTab),
                      onOpenExpiring: () => _openAlerts(AlertFilter.soon),
                      onOpenExpired: () => _openAlerts(AlertFilter.expired),
                    ),
                    DocumentsScreen(
                      key: const ValueKey('tab-cards'),
                      title: s.cardsTitle,
                      embedded: true,
                    ),
                    DocumentsScreen(
                      key: const ValueKey('tab-travel'),
                      title: s.travelTitle,
                      types: const [DocumentType.passport, DocumentType.visa],
                      embedded: true,
                    ),
                    NotificationsScreen(
                      key: const ValueKey('tab-notifications'),
                      initialFilter: _alertFilter,
                      filterRequest: _alertFilterRequest,
                    ),
                    const ProfileScreen(key: ValueKey('tab-profile')),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: WalletBottomNav(
              selectedIndex: _index,
              onTap: _setIndex,
              alertCount: alertCount,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/document_actions.dart';
import '../widgets/expiry_report.dart';
import '../widgets/page_header.dart';

/// Notifications tab: expiry alerts with filter chips and clear action.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  AlertFilter _filter = AlertFilter.all;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    final expired = repo.expired();
    final soon = repo.expiringSoon();
    final empty = expired.isEmpty && soon.isEmpty;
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WalletPageHeader(
                  title: s.notificationsTitle,
                  actions: [
                    if (!empty)
                      WalletHeaderAction(
                        icon: Icons.delete_sweep_outlined,
                        tooltip: s.clearNotifications,
                        onTap: () => _clear(context),
                      ),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      AppMetrics.pageMargin,
                      AppMetrics.gutterMd,
                      AppMetrics.pageMargin,
                      MediaQuery.paddingOf(context).bottom + 120,
                    ),
                    child: empty
                        ? const _AlertsEmptyState()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _FilterBar(
                                filter: _filter,
                                expiredCount: expired.length,
                                soonCount: soon.length,
                                onChanged: (value) =>
                                    setState(() => _filter = value),
                              ),
                              const SizedBox(height: AppMetrics.gutterMd),
                              ExpiryReport(
                                filter: _filter,
                                onOpen: (doc) => _open(context, doc),
                                onOpenLongPress: (doc) =>
                                    _openDetails(context, doc),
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

  Future<void> _clear(BuildContext context) async {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    await repo.clearNotifications();
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s.notificationsCleared)));
  }

  Future<void> _open(BuildContext context, DocumentRecord doc) async {
    final opened = await openDocumentImages(context, doc);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).noImageStored)),
      );
    }
  }

  void _openDetails(BuildContext context, DocumentRecord doc) {
    showDocumentActions(context, doc);
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filter,
    required this.expiredCount,
    required this.soonCount,
    required this.onChanged,
  });

  final AlertFilter filter;
  final int expiredCount;
  final int soonCount;
  final ValueChanged<AlertFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final items = [
      (AlertFilter.all, s.isRtl ? 'الكل' : 'All', expiredCount + soonCount),
      (AlertFilter.expired, s.expiredSection, expiredCount),
      (AlertFilter.soon, s.expiringSoonLabel, soonCount),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in items) ...[
            _FilterChip(
              label: item.$2,
              count: item.$3,
              selected: filter == item.$1,
              color: item.$1 == AlertFilter.expired
                  ? c.error
                  : item.$1 == AlertFilter.soon
                  ? c.tertiary
                  : c.primary,
              onTap: () => onChanged(item.$1),
            ),
            const SizedBox(width: AppMetrics.gutterSm),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: selected ? color : c.card,
      borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterMd,
            vertical: AppMetrics.gutterSm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
            border: Border.all(color: selected ? color : c.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.labelMedium.copyWith(
                  color: selected ? Colors.white : c.onSurface,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.25)
                      : color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
                ),
                child: Text(
                  '$count',
                  style: AppText.labelSmall.copyWith(
                    color: selected ? Colors.white : color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertsEmptyState extends StatelessWidget {
  const _AlertsEmptyState();

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Container(
      margin: const EdgeInsets.only(top: AppMetrics.gutterLg),
      padding: const EdgeInsets.all(AppMetrics.gutterXl),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  c.primary.withValues(alpha: 0.18),
                  c.primaryContainer.withValues(alpha: 0.4),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 36,
              color: c.primary,
            ),
          ),
          const SizedBox(height: AppMetrics.gutterLg),
          Text(
            s.noNotificationsTitle,
            textAlign: TextAlign.center,
            style: AppText.titleMedium.copyWith(color: c.onCard),
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          Text(
            s.noNotificationsDesc,
            textAlign: TextAlign.center,
            style: AppText.bodySmall.copyWith(color: c.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

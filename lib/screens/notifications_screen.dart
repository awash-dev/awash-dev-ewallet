import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/document_actions.dart';
import '../widgets/expiry_report.dart';
import '../widgets/page_header.dart';

/// Notifications tab: expiry report for expired documents and
/// pre-notification for documents that expire soon.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    final empty = repo.expired().isEmpty && repo.expiringSoon().isEmpty;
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
                        ? _AlertsEmptyState()
                        : ExpiryReport(
                            onOpen: (doc) => _open(context, doc),
                            onOpenLongPress: (doc) =>
                                _openDetails(context, doc),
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

class _AlertsEmptyState extends StatelessWidget {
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
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  c.primary.withValues(alpha: 0.18),
                  c.primaryContainer.withValues(alpha: 0.4),
                ],
              ),
              borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
            ),
            child: Icon(
              Icons.notifications_off_outlined,
              size: 34,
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

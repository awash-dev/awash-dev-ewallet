import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import 'document_card.dart';

/// Expiry report shown in the Notifications tab and the reminders sheet.
///
/// Two groups:
/// - Expired: documents that already ended. System notifications use only
///   these documents.
/// - Expiring soon: documents that end within 30 days. This is the in-app
///   pre-notification report.
class ExpiryReport extends StatelessWidget {
  const ExpiryReport({
    super.key,
    required this.onOpen,
    required this.onOpenLongPress,
  });

  final ValueChanged<DocumentRecord> onOpen;
  final ValueChanged<DocumentRecord> onOpenLongPress;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    final expired = repo.expired();
    final soon = repo.expiringSoon();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryTile(
                count: expired.length,
                label: s.expiredSection,
                icon: Icons.error_outline,
                color: c.error,
                background: c.error.withValues(alpha: 0.12),
              ),
            ),
            const SizedBox(width: AppMetrics.gutterMd),
            Expanded(
              child: _SummaryTile(
                count: soon.length,
                label: s.soonSection,
                icon: Icons.schedule,
                color: c.tertiary,
                background: c.tertiary.withValues(alpha: 0.14),
              ),
            ),
          ],
        ),
        if (expired.isNotEmpty) ...[
          const SizedBox(height: AppMetrics.gutterLg),
          _SectionTitle(
            label: s.expiredSection,
            count: expired.length,
            color: c.error,
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          for (var i = 0; i < expired.length; i++) ...[
            if (i > 0) const SizedBox(height: AppMetrics.gutterSm),
            _ExpiryRow(
              doc: expired[i],
              icon: Icons.event_busy,
              color: c.error,
              onTap: () => onOpen(expired[i]),
              onLongPress: () => onOpenLongPress(expired[i]),
            ),
          ],
        ],
        if (soon.isNotEmpty) ...[
          const SizedBox(height: AppMetrics.gutterLg),
          _SectionTitle(
            label: s.soonSection,
            count: soon.length,
            color: c.tertiary,
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          for (var i = 0; i < soon.length; i++) ...[
            if (i > 0) const SizedBox(height: AppMetrics.gutterSm),
            _ExpiryRow(
              doc: soon[i],
              icon: Icons.event,
              color: c.tertiary,
              onTap: () => onOpen(soon[i]),
              onLongPress: () => onOpenLongPress(soon[i]),
            ),
          ],
        ],
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
  });

  final int count;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Container(
      padding: const EdgeInsets.all(AppMetrics.gutterMd),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        border: Border.all(color: c.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const Spacer(),
              Text(
                '$count',
                style: AppText.headlineMedium.copyWith(color: c.onCard),
              ),
            ],
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.labelSmall.copyWith(color: c.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppMetrics.gutterSm),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.titleMedium.copyWith(color: c.onSurface),
          ),
        ),
        Text(
          '$count',
          style: AppText.labelMedium.copyWith(color: c.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _ExpiryRow extends StatelessWidget {
  const _ExpiryRow({
    required this.doc,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.onLongPress,
  });

  final DocumentRecord doc;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final expiry = doc.expiryDate.isEmpty
        ? expiryLabel(doc, s)
        : '${doc.expiryDate} • ${expiryLabel(doc, s)}';
    return DocumentListTile(
      icon: icon,
      color: color,
      title: s.typeLabel(doc.type.name),
      subtitle: expiry,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

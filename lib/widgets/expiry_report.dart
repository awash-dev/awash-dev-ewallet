import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import 'document_card.dart';
import 'wallet_shared.dart';

/// Filter for the alerts list.
enum AlertFilter { all, expired, soon }

/// Expiry report shown in the Notifications tab and the reminders sheet.
class ExpiryReport extends StatelessWidget {
  const ExpiryReport({
    super.key,
    required this.onOpen,
    required this.onOpenLongPress,
    this.filter = AlertFilter.all,
  });

  final ValueChanged<DocumentRecord> onOpen;
  final ValueChanged<DocumentRecord> onOpenLongPress;
  final AlertFilter filter;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    final allExpired = repo.expired();
    final allSoon = repo.expiringSoon();
    final showExpired =
        filter == AlertFilter.all || filter == AlertFilter.expired;
    final showSoon = filter == AlertFilter.all || filter == AlertFilter.soon;
    final expired = showExpired ? allExpired : const <DocumentRecord>[];
    final soon = showSoon ? allSoon : const <DocumentRecord>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryTile(
                count: allExpired.length,
                label: s.expiredSection,
                icon: Icons.error_outline_rounded,
                color: c.error,
                background: c.error.withValues(alpha: 0.12),
                selected: filter == AlertFilter.expired,
              ),
            ),
            const SizedBox(width: AppMetrics.gutterMd),
            Expanded(
              child: _SummaryTile(
                count: allSoon.length,
                label: s.expiringSoonLabel,
                icon: Icons.schedule_rounded,
                color: c.tertiary,
                background: c.tertiary.withValues(alpha: 0.14),
                selected: filter == AlertFilter.soon,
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
          _AlertGroup(
            docs: expired,
            icon: Icons.event_busy_rounded,
            color: c.error,
            onOpen: onOpen,
            onOpenLongPress: onOpenLongPress,
          ),
        ],
        if (soon.isNotEmpty) ...[
          const SizedBox(height: AppMetrics.gutterLg),
          _SectionTitle(
            label: s.soonSection,
            count: soon.length,
            color: c.tertiary,
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          _AlertGroup(
            docs: soon,
            icon: Icons.event_available_rounded,
            color: c.tertiary,
            onOpen: onOpen,
            onOpenLongPress: onOpenLongPress,
          ),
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
    required this.selected,
  });

  final int count;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Container(
      padding: const EdgeInsets.all(AppMetrics.gutterMd),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.10) : c.card,
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        border: Border.all(
          color: selected ? color : c.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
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
            maxLines: 1,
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
          ),
          child: Text(
            '$count',
            style: AppText.labelSmall.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _AlertGroup extends StatelessWidget {
  const _AlertGroup({
    required this.docs,
    required this.icon,
    required this.color,
    required this.onOpen,
    required this.onOpenLongPress,
  });

  final List<DocumentRecord> docs;
  final IconData icon;
  final Color color;
  final ValueChanged<DocumentRecord> onOpen;
  final ValueChanged<DocumentRecord> onOpenLongPress;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: WalletColors.of(context).card,
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        border: Border.all(color: WalletColors.of(context).outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < docs.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: WalletColors.of(context).outlineVariant,
              ),
            _ExpiryRow(
              doc: docs[i],
              icon: icon,
              color: color,
              onTap: () => onOpen(docs[i]),
              onLongPress: () => onOpenLongPress(docs[i]),
            ),
          ],
        ],
      ),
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
    final c = WalletColors.of(context);
    final style = docStyleFor(doc.type);
    final expiry = doc.expiryDate.isEmpty
        ? expiryLabel(doc, s)
        : '${doc.expiryDate} • ${expiryLabel(doc, s)}';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterMd,
            vertical: AppMetrics.gutterSm,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: style.background.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
                ),
                child: Icon(style.icon, size: 21, color: style.background),
              ),
              const SizedBox(width: AppMetrics.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.typeLabel(doc.type.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.titleMedium.copyWith(color: c.onCard),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(icon, size: 13, color: color),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            expiry,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelSmall.copyWith(color: color),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                forwardChevron(context),
                size: 20,
                color: c.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

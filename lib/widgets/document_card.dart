import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../theme/app_theme.dart';

/// Visual style for a document type.
class DocStyle {
  const DocStyle({
    required this.background,
    required this.gradientEnd,
    required this.foreground,
    required this.accent,
    required this.icon,
  });

  /// Start color of the card background.
  final Color background;

  /// End color of the card gradient.
  final Color gradientEnd;

  /// Text and icon color on the card.
  final Color foreground;

  /// Accent color for the number, icon and chips.
  final Color accent;

  final IconData icon;
}

/// Returns the card style for a document type.
DocStyle docStyleFor(DocumentType type) {
  switch (type) {
    case DocumentType.identityCard:
    case DocumentType.residentId:
      return const DocStyle(
        background: Color(0xFF0F766E),
        gradientEnd: Color(0xFF14B8A6),
        foreground: Colors.white,
        accent: Color(0xFF99F6E4),
        icon: Icons.badge_outlined,
      );
    case DocumentType.governmentId:
    case DocumentType.shahada:
      return const DocStyle(
        background: Color(0xFF1D4ED8),
        gradientEnd: Color(0xFF3B82F6),
        foreground: Colors.white,
        accent: Color(0xFFBFDBFE),
        icon: Icons.verified_outlined,
      );
    case DocumentType.drivingLicense:
      return const DocStyle(
        background: Color(0xFF7C3AED),
        gradientEnd: Color(0xFFA78BFA),
        foreground: Colors.white,
        accent: Color(0xFFE9D5FF),
        icon: Icons.directions_car_outlined,
      );
    case DocumentType.passport:
      return const DocStyle(
        background: Color(0xFFB45309),
        gradientEnd: Color(0xFFF59E0B),
        foreground: Colors.white,
        accent: Color(0xFFFDE68A),
        icon: Icons.menu_book_outlined,
      );
    case DocumentType.visa:
      return const DocStyle(
        background: Color(0xFFBE123C),
        gradientEnd: Color(0xFFF43F5E),
        foreground: Colors.white,
        accent: Color(0xFFFECDD3),
        icon: Icons.flight_takeoff_outlined,
      );
    case DocumentType.bankCard:
      return const DocStyle(
        background: Color(0xFF1E3A8A),
        gradientEnd: Color(0xFF3B82F6),
        foreground: Colors.white,
        accent: Color(0xFFBFDBFE),
        icon: Icons.credit_card_outlined,
      );
    case DocumentType.healthInsurance:
      return const DocStyle(
        background: Color(0xFF047857),
        gradientEnd: Color(0xFF10B981),
        foreground: Colors.white,
        accent: Color(0xFFA7F3D0),
        icon: Icons.health_and_safety_outlined,
      );
    case DocumentType.vehicleRegistration:
      return const DocStyle(
        background: Color(0xFF4B5563),
        gradientEnd: Color(0xFF9CA3AF),
        foreground: Colors.white,
        accent: Color(0xFFE5E7EB),
        icon: Icons.directions_car_filled_outlined,
      );
    case DocumentType.studentId:
      return const DocStyle(
        background: Color(0xFF7C2D12),
        gradientEnd: Color(0xFFF97316),
        foreground: Colors.white,
        accent: Color(0xFFFED7AA),
        icon: Icons.school_outlined,
      );
    case DocumentType.workPermit:
      return const DocStyle(
        background: Color(0xFF312E81),
        gradientEnd: Color(0xFF6366F1),
        foreground: Colors.white,
        accent: Color(0xFFC7D2FE),
        icon: Icons.work_outline,
      );
  }
}

/// Arabic preview title for a document type.
String _arabicCardTitle(DocumentType type, AppStrings s) {
  switch (type) {
    case DocumentType.residentId:
      return 'هوية مقيم';
    case DocumentType.drivingLicense:
      return 'رخصة القيادة';
    case DocumentType.passport:
      return 'جواز السفر';
    case DocumentType.visa:
      return 'تأشيرة';
    case DocumentType.shahada:
      return 'شهادة';
    case DocumentType.bankCard:
      return 'بطاقة بنكية';
    case DocumentType.healthInsurance:
      return 'تأمين صحي';
    case DocumentType.vehicleRegistration:
      return 'تسجيل مركبة';
    case DocumentType.studentId:
      return 'هوية طالب';
    case DocumentType.workPermit:
      return 'تصريح عمل';
    case DocumentType.identityCard:
    case DocumentType.governmentId:
      return s.typeLabel(type.name);
  }
}

/// Title shown on a document preview card.
String cardTitleFor(DocumentType type, AppStrings s) {
  return s.isRtl ? _arabicCardTitle(type, s) : s.typeLabel(type.name);
}

/// Masks all but the last four characters of a sensitive number.
String maskDocumentNumber(String number) {
  final trimmed = number.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.length <= 4) return trimmed;
  return '•••• ${trimmed.substring(trimmed.length - 4)}';
}

/// Masks a wallet id, keeping only the last four digits visible.
String maskWalletId(String id) {
  final trimmed = id.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.length <= 4) return trimmed;
  return '•••• ${trimmed.substring(trimmed.length - 4)}';
}

/// Reusable document preview card: neutral themed card with a subtle pattern,
/// category icon, masked document number and expiry status.
class WalletVisualCard extends StatelessWidget {
  const WalletVisualCard({super.key, required this.record});

  final DocumentRecord record;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final style = docStyleFor(record.type);
    final title = cardTitleFor(record.type, s);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.background, style.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: style.background.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Subtle decorative pattern.
            Positioned.fill(
              child: CustomPaint(
                painter: _CardPatternPainter(
                  color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          style.icon,
                          size: 18,
                          color: style.foreground,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.labelLarge.copyWith(
                            color: style.foreground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            s.personalCopy,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelSmall.copyWith(
                              color: style.foreground,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    maskDocumentNumber(record.documentNumber),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.monoMedium.copyWith(color: style.foreground),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          record.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodySmall.copyWith(
                            color: style.foreground.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            expiryLabel(record, s),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelSmall.copyWith(
                              color: style.foreground,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef DocumentVisualCard = WalletVisualCard;

/// Short expiry status text for a document.
String expiryLabel(DocumentRecord doc, AppStrings s) {
  final days = doc.daysUntilExpiry();
  if (days == null) return s.noExpiry;
  if (days < 0) return s.expired;
  if (days == 0) return s.expiresToday;
  return s.expiresInDays(days);
}

/// Wallet card shown in the home document row and category pages.
/// Shaped with a 1.6:1 aspect ratio and 20px rounded corners.
class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.record,
    required this.onTap,
    this.onLongPress,
    this.width = 236,
    this.aspectRatio = 1.6,
  });

  final DocumentRecord record;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final double width;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            onLongPress: onLongPress,
            child: WalletVisualCard(record: record),
          ),
        ),
      ),
    );
  }
}

typedef DocumentCard = WalletCard;

/// Returns a distinct card color for the given list index.
Color cardColorForIndex(int index) {
  const colors = <Color>[
    Color(0xFF0F766E),
    Color(0xFF1D4ED8),
    Color(0xFF7C3AED),
    Color(0xFFB45309),
    Color(0xFFBE123C),
  ];
  return colors[index % colors.length];
}

/// Returns the human-readable name for [cardColorForIndex].
String cardColorNameForIndex(int index) => 'Card';

/// Row tile used in document lists and category lists.
class DocumentListTile extends StatelessWidget {
  const DocumentListTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterMd,
            vertical: AppMetrics.gutterSm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
            border: Border.all(color: c.outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: AppMetrics.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.titleMedium.copyWith(color: c.onCard),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.labelSmall.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppMetrics.gutterSm),
                trailing!,
              ] else if (onTap != null)
                Icon(
                  AppStrings.of(context).isRtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  size: 22,
                  color: c.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered empty state with an icon, title and description.
class WalletEmptyState extends StatelessWidget {
  const WalletEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.action,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppMetrics.gutterXl,
        vertical: AppMetrics.section,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: c.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
            ),
            child: Icon(icon, size: 30, color: c.primary),
          ),
          const SizedBox(height: AppMetrics.gutterLg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.titleMedium.copyWith(color: c.onCard),
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          Text(
            description,
            textAlign: TextAlign.center,
            style: AppText.bodySmall.copyWith(color: c.onSurfaceVariant),
          ),
          if (action != null) ...[
            const SizedBox(height: AppMetrics.gutterLg),
            action!,
          ],
        ],
      ),
    );
  }
}

class _CardPatternPainter extends CustomPainter {
  const _CardPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 18.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CardPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

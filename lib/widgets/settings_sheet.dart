import 'package:material_ui/material_ui.dart';

import '../data/notification_service.dart';
import '../localization/app_strings.dart';
import '../state/app_settings.dart';
import '../theme/app_theme.dart';
import 'backup_actions.dart';

/// Bottom sheet with language, notifications, biometric and backup.
/// Slides up from the bottom of the screen.
Future<void> showSettingsSheet(BuildContext context) {
  final c = WalletColors.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: c.surface.withValues(alpha: 0.8),
    builder: (sheetContext) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  Future<void> _toggleBiometric(
    BuildContext context,
    AppSettings settings,
    bool value,
  ) async {
    final s = AppStrings.of(context);
    if (value && !settings.biometricSupported) {
      _message(context, s.biometricUnavailable);
      return;
    }
    final ok = await settings.setBiometric(value, s.biometricReason);
    if (!ok && context.mounted) {
      _message(context, s.biometricFailed);
    }
  }

  Future<void> _toggleNotifications(
    BuildContext context,
    AppSettings settings,
    bool value,
  ) async {
    final s = AppStrings.of(context);
    if (value) {
      final granted = await NotificationService.requestPermission();
      if (!granted) {
        if (context.mounted) _message(context, s.notificationsDenied);
        return;
      }
    }
    await settings.setNotifications(value);
  }

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final settings = AppSettingsScope.of(context);
    final isRtl = settings.isRtl;
    final c = WalletColors.of(context);

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppMetrics.maxContentWidth,
          maxHeight: 600,
        ),
        child: Material(
          color: c.surfaceContainerHigh,
          clipBehavior: Clip.antiAlias,
          elevation: 8,
          shadowColor: c.cardShadow,
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppMetrics.radiusXl),
            ),
            side: BorderSide(color: c.outlineVariant),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DragHandle(color: c.outlineVariant),
                _SheetHeader(s: s),
                const SizedBox(height: AppMetrics.gutterXs),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionLabel(text: s.language),
                        const SizedBox(height: AppMetrics.gutterSm),
                        Row(
                          children: [
                            Expanded(
                              child: _LanguageOption(
                                label: s.arabicLabel,
                                selected: isRtl,
                                onTap: () =>
                                    settings.setLocale(const Locale('ar')),
                              ),
                            ),
                            const SizedBox(width: AppMetrics.gutterMd),
                            Expanded(
                              child: _LanguageOption(
                                label: s.englishLabel,
                                selected: !isRtl,
                                onTap: () =>
                                    settings.setLocale(const Locale('en')),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppMetrics.gutterXl),
                        _SectionLabel(text: s.notificationsTitle),
                        const SizedBox(height: AppMetrics.gutterSm),
                        _SwitchRow(
                          icon: Icons.notifications_none,
                          color: c.primary,
                          title: s.notificationsTitle,
                          subtitle: s.notificationsSubtitle,
                          value: settings.notifications,
                          onChanged: (v) =>
                              _toggleNotifications(context, settings, v),
                        ),
                        const SizedBox(height: AppMetrics.gutterSm),
                        _SwitchRow(
                          icon: Icons.fingerprint,
                          color: c.secondary,
                          title: s.biometricLock,
                          subtitle: settings.biometricSupported
                              ? s.biometricLockSubtitle
                              : s.biometricUnavailable,
                          value: settings.biometric,
                          onChanged: (v) =>
                              _toggleBiometric(context, settings, v),
                        ),
                        const SizedBox(height: AppMetrics.gutterXl),
                        _SectionLabel(text: s.backup),
                        const SizedBox(height: AppMetrics.gutterSm),
                        Row(
                          children: [
                            Expanded(
                              child: _ActionTile(
                                icon: Icons.upload_file,
                                label: s.exportBackup,
                                onTap: () => exportBackupFlow(context),
                              ),
                            ),
                            const SizedBox(width: AppMetrics.gutterMd),
                            Expanded(
                              child: _ActionTile(
                                icon: Icons.download_for_offline_outlined,
                                label: s.importBackup,
                                onTap: () => importBackupFlow(context),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppMetrics.gutterXs),
                        Text(
                          s.backupNote,
                          style: AppText.labelSmall.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppMetrics.gutterLg),
                      ],
                    ),
                  ),
                ),
                _SheetDone(s: s),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppMetrics.gutterMd),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
          ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.s});

  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppMetrics.gutterXl),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.settings,
              style: AppText.headlineMedium.copyWith(color: c.onSurface),
            ),
          ),
          Tooltip(
            message: s.close,
            child: Material(
              color: c.surfaceContainerHighest,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).pop(),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(Icons.close, size: 20, color: c.onSurface),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppMetrics.gutterXl),
      child: Text(
        text,
        style: AppText.labelMedium.copyWith(color: c.onSurfaceVariant),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterMd,
            vertical: AppMetrics.gutterMd,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
            border: Border.all(
              color: selected ? c.primary : c.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 20,
                color: selected ? c.primary : c.onSurfaceVariant,
              ),
              const SizedBox(width: AppMetrics.gutterSm),
              Expanded(
                child: Text(
                  label,
                  style: AppText.labelLarge.copyWith(
                    color: selected ? c.primary : c.onCard,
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

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppMetrics.gutterMd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
            border: Border.all(color: c.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: c.primary),
              const SizedBox(height: AppMetrics.gutterSm),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelMedium.copyWith(color: c.onCard),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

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
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
            ),
            child: Icon(icon, size: 22, color: color),
          ),
          const SizedBox(width: AppMetrics.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.labelLarge.copyWith(color: c.onCard),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppText.labelSmall.copyWith(color: c.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppMetrics.gutterSm),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: c.onPrimary,
            activeTrackColor: c.primary,
          ),
        ],
      ),
    );
  }
}

class _SheetDone extends StatelessWidget {
  const _SheetDone({required this.s});

  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppMetrics.gutterXl),
      child: Material(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
          onTap: () => Navigator.of(context).pop(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppMetrics.gutterMd),
            child: Center(
              child: Text(
                s.done,
                style: AppText.labelLarge.copyWith(color: c.onPrimaryContainer),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

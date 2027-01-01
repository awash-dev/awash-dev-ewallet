import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/document_repository.dart';
import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/document_actions.dart';
import '../widgets/document_card.dart';
import '../widgets/image_picker_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/vault_image.dart';
import '../widgets/wallet_shared.dart';
import 'document_editor_screen.dart';

/// Home screen of the Awash Dev eWallet: profile summary, stats, recent
/// documents and quick actions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenProfile,
    required this.onOpenCards,
    required this.onOpenTravel,
    required this.onOpenNotifications,
    required this.onOpenExpiring,
    required this.onOpenExpired,
  });

  final VoidCallback onOpenProfile;
  final VoidCallback onOpenCards;
  final VoidCallback onOpenTravel;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenExpiring;
  final VoidCallback onOpenExpired;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _walletVisible = false;

  Future<void> _copyWalletId() async {
    final repo = RepositoryScope.of(context);
    await Clipboard.setData(ClipboardData(text: repo.walletId));
    if (!mounted) return;
    _snack(AppStrings.of(context).walletIdCopied);
  }

  Future<void> _pickProfilePhoto() async {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    try {
      final picked = await pickImageWithSource(
        context,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      await repo.setProfilePhoto(bytes);
    } catch (_) {
      if (mounted) _snack(s.pickImageFailed);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openCard(DocumentRecord doc) async {
    final opened = await openDocumentImages(context, doc);
    if (!opened && mounted) _snack(AppStrings.of(context).noImageStored);
  }

  Future<void> _openEditor() {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const DocumentEditorScreen()),
    );
  }

  Future<void> _scanCard() async {
    final s = AppStrings.of(context);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 2000,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => DocumentEditorScreen(initialFrontBytes: bytes),
        ),
      );
    } catch (_) {
      if (mounted) _snack(s.pickImageFailed);
    }
  }

  Future<void> _showSearch() async {
    final repo = RepositoryScope.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SearchSheet(repo: repo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    final docs = repo.documents;
    final expired = repo.expired();
    final soon = repo.expiringSoon();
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
              children: [
                _HomeAppBar(
                  onSearch: _showSearch,
                  onSettings: () => showSettingsSheet(context),
                  onNotifications: widget.onOpenNotifications,
                  onAdd: _openEditor,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      AppMetrics.pageMargin,
                      AppMetrics.gutterMd,
                      AppMetrics.pageMargin,
                      MediaQuery.paddingOf(context).bottom + 110,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ProfileSummaryCard(
                          walletVisible: _walletVisible,
                          onToggleWallet: () =>
                              setState(() => _walletVisible = !_walletVisible),
                          onCopy: _copyWalletId,
                          onEditPhoto: _pickProfilePhoto,
                          onTap: widget.onOpenProfile,
                        ),
                        const SizedBox(height: AppMetrics.gutterMd),
                        _StatsRow(
                          total: docs.length,
                          expiring: soon.length,
                          expired: expired.length,
                          onTotalTap: widget.onOpenCards,
                          onExpiringTap: widget.onOpenExpiring,
                          onExpiredTap: widget.onOpenExpired,
                        ),
                        if (soon.isNotEmpty || expired.isNotEmpty) ...[
                          const SizedBox(height: AppMetrics.gutterMd),
                          _ExpiryBanner(
                            expiredCount: expired.length,
                            soonCount: soon.length,
                            onTap: widget.onOpenNotifications,
                          ),
                        ],
                        const SizedBox(height: AppMetrics.gutterLg),
                        _SectionHeader(onViewAll: widget.onOpenCards),
                        const SizedBox(height: AppMetrics.gutterSm),
                        if (docs.isEmpty)
                          _EmptyDocumentsCard(onAdd: _openEditor)
                        else
                          SizedBox(
                            height: 152,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: docs.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: AppMetrics.gutterMd),
                              itemBuilder: (context, index) {
                                final doc = docs[index];
                                return WalletCard(
                                  record: doc,
                                  onTap: () => _openCard(doc),
                                  onLongPress: () =>
                                      showDocumentActions(context, doc),
                                );
                              },
                            ),
                          ),
                        const SizedBox(height: AppMetrics.gutterLg),
                        Text(
                          s.quickAccess,
                          style: AppText.headlineSmall.copyWith(
                            color: c.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppMetrics.gutterSm),
                        _QuickAccessGrid(
                          onOpenCards: widget.onOpenCards,
                          onOpenTravel: widget.onOpenTravel,
                          onOpenReminders: widget.onOpenNotifications,
                          onOpenProfile: widget.onOpenProfile,
                          onScan: _scanCard,
                          onAdd: _openEditor,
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
}

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar({
    required this.onSearch,
    required this.onSettings,
    required this.onNotifications,
    required this.onAdd,
  });

  final VoidCallback onSearch;
  final VoidCallback onSettings;
  final VoidCallback onNotifications;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppMetrics.pageMargin,
        top + AppMetrics.gutterSm,
        AppMetrics.pageMargin,
        AppMetrics.gutterSm,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.outlineVariant)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.primary, c.primaryContainer],
              ),
              borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
            ),
            child: Icon(
              Icons.account_balance_wallet_rounded,
              size: 20,
              color: c.onPrimary,
            ),
          ),
          const SizedBox(width: AppMetrics.gutterSm),
          Expanded(
            child: Text(
              s.appTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.headlineSmall.copyWith(color: c.onSurface),
            ),
          ),
          _IconAction(
            icon: Icons.search_rounded,
            tooltip: s.searchLabel,
            onTap: onSearch,
          ),
          _IconAction(icon: Icons.add, tooltip: s.addDocument, onTap: onAdd),
          _IconAction(
            icon: Icons.settings,
            tooltip: s.settings,
            onTap: onSettings,
          ),
          _IconAction(
            icon: Icons.notifications_none,
            tooltip: s.notificationsLabel,
            onTap: onNotifications,
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 22, color: c.onSurface),
    );
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  const _ProfileSummaryCard({
    required this.walletVisible,
    required this.onToggleWallet,
    required this.onCopy,
    required this.onEditPhoto,
    required this.onTap,
  });

  final bool walletVisible;
  final VoidCallback onToggleWallet;
  final VoidCallback onCopy;
  final VoidCallback onEditPhoto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.primary, c.primaryContainer],
        ),
        borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
        boxShadow: [
          BoxShadow(
            color: c.primary.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppMetrics.radiusXl),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppMetrics.gutterLg),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onEditPhoto,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                    ),
                    child: ClipOval(
                      child: VaultImage(
                        repository: repo,
                        imageKey: repo.profilePhotoKey,
                        placeholder: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppMetrics.gutterMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        repo.ownerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.titleMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              walletVisible
                                  ? repo.walletId
                                  : maskWalletId(repo.walletId),
                              style: AppText.monoSmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: onToggleWallet,
                            icon: Icon(
                              walletVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            iconSize: 18,
                            onPressed: onCopy,
                            icon: const Icon(Icons.copy, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(forwardChevron(context), color: Colors.white70),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.total,
    required this.expiring,
    required this.expired,
    required this.onTotalTap,
    required this.onExpiringTap,
    required this.onExpiredTap,
  });

  final int total;
  final int expiring;
  final int expired;
  final VoidCallback onTotalTap;
  final VoidCallback onExpiringTap;
  final VoidCallback onExpiredTap;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: s.allDocuments,
            value: '$total',
            icon: Icons.folder_copy_outlined,
            color: c.primary,
            onTap: onTotalTap,
          ),
        ),
        const SizedBox(width: AppMetrics.gutterSm),
        Expanded(
          child: _StatCard(
            label: s.expiringSoonLabel,
            value: '$expiring',
            icon: Icons.schedule_rounded,
            color: c.tertiary,
            onTap: onExpiringTap,
          ),
        ),
        const SizedBox(width: AppMetrics.gutterSm),
        Expanded(
          child: _StatCard(
            label: s.expired,
            value: '$expired',
            icon: Icons.error_outline_rounded,
            color: c.error,
            onTap: onExpiredTap,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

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
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
                ),
                child: Icon(icon, size: 17, color: color),
              ),
              const SizedBox(height: AppMetrics.gutterSm),
              Text(
                value,
                style: AppText.headlineMedium.copyWith(color: c.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelSmall.copyWith(color: c.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpiryBanner extends StatelessWidget {
  const _ExpiryBanner({
    required this.expiredCount,
    required this.soonCount,
    required this.onTap,
  });

  final int expiredCount;
  final int soonCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final hasExpired = expiredCount > 0;
    final color = hasExpired ? c.error : c.tertiary;
    final parts = <String>[
      if (hasExpired) s.expiredCount(expiredCount),
      if (soonCount > 0) s.soonCount(soonCount),
    ];
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppMetrics.gutterMd),
          child: Row(
            children: [
              Icon(
                hasExpired
                    ? Icons.warning_amber_rounded
                    : Icons.notifications_active_outlined,
                color: color,
              ),
              const SizedBox(width: AppMetrics.gutterSm),
              Expanded(
                child: Text(
                  parts.join(' · '),
                  style: AppText.labelMedium.copyWith(color: c.onSurface),
                ),
              ),
              Icon(forwardChevron(context), size: 20, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.onViewAll});

  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            s.documentsSection,
            style: AppText.headlineSmall.copyWith(color: c.onSurface),
          ),
        ),
        TextButton(onPressed: onViewAll, child: Text(s.viewAll)),
      ],
    );
  }
}

class _EmptyDocumentsCard extends StatelessWidget {
  const _EmptyDocumentsCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        border: Border.all(color: c.outlineVariant),
      ),
      child: WalletEmptyState(
        icon: Icons.add_card,
        title: s.emptyDocsTitle,
        description: s.emptyDocsDesc,
        action: _PrimaryPill(label: s.addDocument, onTap: onAdd),
      ),
    );
  }
}

class _PrimaryPill extends StatelessWidget {
  const _PrimaryPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return Material(
      color: c.primary,
      borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterLg,
            vertical: AppMetrics.gutterSm,
          ),
          child: Text(
            label,
            style: AppText.labelLarge.copyWith(color: c.onPrimary),
          ),
        ),
      ),
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid({
    required this.onOpenCards,
    required this.onOpenTravel,
    required this.onOpenReminders,
    required this.onOpenProfile,
    required this.onScan,
    required this.onAdd,
  });

  final VoidCallback onOpenCards;
  final VoidCallback onOpenTravel;
  final VoidCallback onOpenReminders;
  final VoidCallback onOpenProfile;
  final VoidCallback onScan;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final tiles = [
      (Icons.credit_card_rounded, s.tabCards, c.primary, onOpenCards),
      (Icons.flight_rounded, s.tabTravel, c.primary, onOpenTravel),
      (
        Icons.notifications_active_outlined,
        s.notificationsTitle,
        c.tertiary,
        onOpenReminders,
      ),
      (Icons.person_rounded, s.myProfile, c.primary, onOpenProfile),
      (Icons.document_scanner_outlined, s.scanCard, c.primary, onScan),
      (Icons.add_rounded, s.addDocument, c.primary, onAdd),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - AppMetrics.gutterSm) / 2;
        return Wrap(
          spacing: AppMetrics.gutterSm,
          runSpacing: AppMetrics.gutterSm,
          children: [
            for (final tile in tiles)
              SizedBox(
                width: tileWidth,
                child: Material(
                  color: c.card,
                  borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
                    onTap: tile.$4,
                    child: Container(
                      padding: const EdgeInsets.all(AppMetrics.gutterMd),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppMetrics.radiusLg,
                        ),
                        border: Border.all(color: c.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: tile.$3.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppMetrics.radiusSm,
                              ),
                            ),
                            child: Icon(tile.$1, size: 18, color: tile.$3),
                          ),
                          const SizedBox(width: AppMetrics.gutterSm),
                          Expanded(
                            child: Text(
                              tile.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.labelMedium.copyWith(
                                color: c.onCard,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SearchSheet extends StatefulWidget {
  const _SearchSheet({required this.repo});

  final DocumentRepository repo;

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  final _controller = TextEditingController();
  List<DocumentRecord> _results = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    setState(() => _results = widget.repo.search(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.72,
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppMetrics.radiusXl),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppMetrics.gutterMd),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (_) => _search(),
                decoration: InputDecoration(
                  hintText: s.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: _results.isEmpty
                  ? WalletEmptyState(
                      icon: Icons.search_off_rounded,
                      title: s.noResultsTitle,
                      description: s.noResultsDesc,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppMetrics.pageMargin,
                        0,
                        AppMetrics.pageMargin,
                        AppMetrics.gutterLg,
                      ),
                      itemCount: _results.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppMetrics.gutterSm),
                      itemBuilder: (context, index) {
                        final doc = _results[index];
                        final style = docStyleFor(doc.type);
                        return DocumentListTile(
                          icon: style.icon,
                          color: style.accent,
                          title: doc.fullName,
                          subtitle:
                              '${s.typeLabel(doc.type.name)} · ${doc.documentNumber}',
                          onTap: () {
                            final navigator = Navigator.of(context);
                            navigator.pop();
                            navigator.push<bool>(
                              MaterialPageRoute<bool>(
                                builder: (_) =>
                                    DocumentEditorScreen(initial: doc),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

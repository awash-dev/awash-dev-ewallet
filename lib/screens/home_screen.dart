import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../data/document_repository.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/document_actions.dart';
import '../widgets/document_card.dart';
import '../widgets/image_picker_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/vault_image.dart';
import 'document_editor_screen.dart';

/// Home screen of the Awash Dev eWallet: profile summary and recent documents.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenProfile,
    required this.onOpenCards,
    required this.onOpenNotifications,
  });

  final VoidCallback onOpenProfile;
  final VoidCallback onOpenCards;
  final VoidCallback onOpenNotifications;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _walletVisible = false;

  @override
  void dispose() {
    super.dispose();
  }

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

  Future<void> _showSearch() async {
    final repo = RepositoryScope.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _SearchSheet(repo: repo);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    final docs = repo.documents;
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
                _AppBar(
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
                      MediaQuery.paddingOf(context).bottom + 100,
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
                        const SizedBox(height: AppMetrics.gutterLg),
                        _SectionHeader(onViewAll: widget.onOpenCards),
                        const SizedBox(height: AppMetrics.gutterSm),
                        if (docs.isEmpty)
                          Container(
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(
                                AppMetrics.radiusLg,
                              ),
                              border: Border.all(color: c.outlineVariant),
                            ),
                            child: WalletEmptyState(
                              icon: Icons.add_card,
                              title: s.emptyDocsTitle,
                              description: s.emptyDocsDesc,
                              action: _CompactButton(
                                label: s.addDocument,
                                onTap: _openEditor,
                              ),
                            ),
                          )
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
                        _ActionTiles(
                          docCount: docs.length,
                          expiredCount: repo.expired().length,
                          expiringCount: repo.expiringSoon().length,
                          onOpenCards: widget.onOpenCards,
                          onOpenReminders: widget.onOpenNotifications,
                          onOpenSecurity: () => showSettingsSheet(context),
                          onOpenProfile: widget.onOpenProfile,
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

class _AppBar extends StatelessWidget {
  const _AppBar({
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
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c.primary,
              borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
            ),
            child: const Icon(
              Icons.account_balance_wallet,
              size: 18,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: AppMetrics.gutterSm),
          Expanded(
            child: Text(
              AppStrings.of(context).appTitle,
              style: AppText.headlineSmall.copyWith(color: c.onSurface),
            ),
          ),
          _IconAction(
            icon: Icons.search,
            tooltip: s.isRtl ? 'بحث' : 'Search',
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
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        boxShadow: [
          BoxShadow(
            color: c.primary.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppMetrics.radiusLg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppMetrics.gutterMd),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onEditPhoto,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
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
                        style: AppText.titleMedium.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              walletVisible
                                  ? repo.walletId
                                  : maskWalletId(repo.walletId),
                              style: AppText.monoSmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                          IconButton(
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
                            iconSize: 18,
                            onPressed: onCopy,
                            icon: const Icon(Icons.copy, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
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

class _CompactButton extends StatelessWidget {
  const _CompactButton({required this.label, required this.onTap});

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

class _ActionTiles extends StatelessWidget {
  const _ActionTiles({
    required this.docCount,
    required this.expiredCount,
    required this.expiringCount,
    required this.onOpenCards,
    required this.onOpenReminders,
    required this.onOpenSecurity,
    required this.onOpenProfile,
  });

  final int docCount;
  final int expiredCount;
  final int expiringCount;
  final VoidCallback onOpenCards;
  final VoidCallback onOpenReminders;
  final VoidCallback onOpenSecurity;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final tiles = [
      (Icons.credit_card, s.tabCards, onOpenCards),
      (Icons.event, s.notificationsTitle, onOpenReminders),
      (Icons.fingerprint, s.security, onOpenSecurity),
      (Icons.person_outline, s.myProfile, onOpenProfile),
    ];
    return Wrap(
      spacing: AppMetrics.gutterSm,
      runSpacing: AppMetrics.gutterSm,
      children: [
        for (final tile in tiles)
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - 32 - 8) / 2,
            child: Material(
              color: c.card,
              borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
                onTap: tile.$3,
                child: Padding(
                  padding: const EdgeInsets.all(AppMetrics.gutterMd),
                  child: Row(
                    children: [
                      Icon(tile.$1, size: 20, color: c.primary),
                      const SizedBox(width: AppMetrics.gutterSm),
                      Expanded(
                        child: Text(
                          tile.$2,
                          style: AppText.labelMedium.copyWith(color: c.onCard),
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
  List<dynamic> _results = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final repo = widget.repo;
    setState(() => _results = repo.search(_controller.text) as List<dynamic>);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.7,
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
                onChanged: (_) => _search(),
                decoration: InputDecoration(
                  hintText: s.isRtl ? 'بحث' : 'Search',
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _results.length,
                itemBuilder: (context, index) {
                  final doc = _results[index] as DocumentRecord;
                  return ListTile(
                    title: Text(doc.fullName),
                    subtitle: Text(doc.documentNumber),
                    onTap: () => Navigator.of(context).pop(),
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

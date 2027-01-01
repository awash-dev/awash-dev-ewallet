import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/document_card.dart';
import '../widgets/image_picker_sheet.dart';
import '../widgets/vault_image.dart';
import 'documents_screen.dart';

/// Profile tab: personal info and document categories.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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

  Future<void> _pickPhoto() async {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    try {
      final picked = await pickImageWithSource(
        context,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (picked == null) return;
      await repo.setProfilePhoto(await picked.readAsBytes());
    } catch (_) {
      if (mounted) _snack(s.pickImageFailed);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _openDocuments({List<DocumentType>? types, String? title}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DocumentsScreen(types: types, title: title),
      ),
    );
  }

  Future<void> _showEditProfile(BuildContext context) async {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditProfileDialog(
        initialName: repo.ownerName,
        initialId: repo.walletId,
        onSave: (name, id) => repo.setProfile(ownerName: name, walletId: id),
      ),
    );
    if (saved == true && mounted) _snack(s.profileSaved);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    return Scaffold(
      backgroundColor: c.surface,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppMetrics.maxContentWidth),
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
                  _ProfileHeader(),
                  const SizedBox(height: AppMetrics.gutterMd),
                  _HeroCard(
                    walletVisible: _walletVisible,
                    onToggleWallet: () =>
                        setState(() => _walletVisible = !_walletVisible),
                    onCopy: _copyWalletId,
                    onEditPhoto: _pickPhoto,
                    onEditInfo: () => _showEditProfile(context),
                  ),
                  const SizedBox(height: AppMetrics.gutterLg),
                  _StatsRow(
                    total: repo.documents.length,
                    expired: repo.expired().length,
                  ),
                  const SizedBox(height: AppMetrics.gutterLg),
                  Text(
                    s.personalInfo,
                    style: AppText.headlineSmall.copyWith(color: c.onSurface),
                  ),
                  const SizedBox(height: AppMetrics.gutterSm),
                  for (final type in DocumentType.values) ...[
                    DocumentListTile(
                      icon: docStyleFor(type).icon,
                      color: docStyleFor(type).accent,
                      title: s.typeLabel(type.name),
                      subtitle: s.docsCount(repo.documentsOf([type]).length),
                      onTap: () => _openDocuments(
                        types: [type],
                        title: s.typeLabel(type.name),
                      ),
                    ),
                    const SizedBox(height: AppMetrics.gutterSm),
                  ],
                  const SizedBox(height: AppMetrics.gutterMd),
                  _DeveloperCard(isRtl: s.isRtl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.only(top: top + AppMetrics.gutterSm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.myProfile,
              style: AppText.headlineMedium.copyWith(color: c.onSurface),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppMetrics.gutterSm,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: c.primaryContainer,
              borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
            ),
            child: Text(
              'Awash Dev',
              style: AppText.labelSmall.copyWith(color: c.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.walletVisible,
    required this.onToggleWallet,
    required this.onCopy,
    required this.onEditPhoto,
    required this.onEditInfo,
  });

  final bool walletVisible;
  final VoidCallback onToggleWallet;
  final VoidCallback onCopy;
  final VoidCallback onEditPhoto;
  final VoidCallback onEditInfo;

  @override
  Widget build(BuildContext context) {
    final repo = RepositoryScope.of(context);
    final c = WalletColors.of(context);
    return Container(
      padding: const EdgeInsets.all(AppMetrics.gutterLg),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onEditPhoto,
                child: Container(
                  width: 72,
                  height: 72,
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
                      style: AppText.titleMedium.copyWith(color: Colors.white),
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
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                onPressed: onEditInfo,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.total, required this.expired});

  final int total;
  final int expired;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: AppStrings.of(context).allDocuments,
            value: '$total',
            color: c.primary,
          ),
        ),
        const SizedBox(width: AppMetrics.gutterSm),
        Expanded(
          child: _StatCard(
            label: s.expired,
            value: '$expired',
            color: c.error,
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
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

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
          Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
            ),
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          Text(
            value,
            style: AppText.headlineMedium.copyWith(color: c.onSurface),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppText.labelSmall.copyWith(color: c.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

// Reuse edit dialog from original.
class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.initialName,
    required this.initialId,
    required this.onSave,
  });

  final String initialName;
  final String initialId;
  final Future<void> Function(String ownerName, String walletId) onSave;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _idController;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _idController = TextEditingController(text: widget.initialId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    super.dispose();
  }

  Future<void> _save(String requiredError) async {
    final name = _nameController.text.trim();
    final id = _idController.text.trim();
    if (name.isEmpty || id.isEmpty) {
      setState(() => _error = requiredError);
      return;
    }
    setState(() => _saving = true);
    await widget.onSave(name, id);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final c = WalletColors.of(context);
    return AlertDialog(
      backgroundColor: c.surfaceContainerHigh,
      scrollable: true,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppMetrics.radiusSm),
            ),
            child: Icon(Icons.edit_outlined, size: 20, color: c.primary),
          ),
          const SizedBox(width: AppMetrics.gutterSm),
          Expanded(child: Text(s.editProfile)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.ownerNameLabel,
            style: AppText.labelMedium.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: AppMetrics.gutterXs),
          _DialogField(controller: _nameController),
          const SizedBox(height: AppMetrics.gutterMd),
          Text(
            s.walletIdField,
            style: AppText.labelMedium.copyWith(color: c.onSurfaceVariant),
          ),
          const SizedBox(height: AppMetrics.gutterXs),
          _DialogField(
            controller: _idController,
            keyboardType: TextInputType.number,
          ),
          if (_error != null) ...[
            const SizedBox(height: AppMetrics.gutterSm),
            Text(_error!, style: AppText.labelSmall.copyWith(color: c.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : () => _save(s.requiredField),
          child: Text(s.save),
        ),
      ],
    );
  }
}

class _DialogField extends StatelessWidget {
  const _DialogField({required this.controller, this.keyboardType});

  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final c = WalletColors.of(context);
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: AppText.bodyMedium,
      decoration: InputDecoration(
        filled: true,
        fillColor: c.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppMetrics.gutterMd,
          vertical: AppMetrics.gutterMd,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppMetrics.radiusMd),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  const _DeveloperCard({required this.isRtl});

  final bool isRtl;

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
          Text(
            isRtl ? 'المطور' : 'Developer',
            style: AppText.titleMedium.copyWith(color: c.onCard),
          ),
          const SizedBox(height: 4),
          Text(
            isRtl
                ? 'Awash Dev Solution PLC\nلإنشاء تطبيق مشابه أو متقدم، اتصل على 0987025788 أو زر portfolios.pro.et'
                : 'Awash Dev Solution PLC\nTo create a similar or advanced app, call 0987025788 or visit portfolios.pro.et',
            style: AppText.labelSmall.copyWith(color: c.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

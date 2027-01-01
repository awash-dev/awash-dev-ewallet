import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../models/document.dart';
import '../state/repository_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/document_actions.dart';
import '../widgets/document_card.dart';
import 'document_editor_screen.dart';

/// Sort mode for the documents list.
enum _SortMode { newest, expiry, name }

/// Lists documents as visual cards with an optional type filter and an add
/// button. Used by the Cards tab, the Travel tab and category pages.
class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({
    super.key,
    this.title,
    this.types,
    this.embedded = false,
  });

  final String? title;

  /// Document types to show. Null shows all types.
  final List<DocumentType>? types;

  /// True when shown inside a bottom-navigation tab (no back button).
  final bool embedded;

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  DocumentType? _filter;
  String _query = '';
  bool _grid = false;
  _SortMode _sort = _SortMode.newest;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final repo = RepositoryScope.of(context);
    final allowed = widget.types;
    final filterTypes = allowed ?? DocumentType.values;
    final results = repo.search(
      _query,
      types: _filter != null ? [_filter!] : allowed?.toSet(),
    );
    switch (_sort) {
      case _SortMode.newest:
        break;
      case _SortMode.expiry:
        results.sort(
          (a, b) => (a.expiryDateTime ?? DateTime(9999)).compareTo(
            b.expiryDateTime ?? DateTime(9999),
          ),
        );
      case _SortMode.name:
        results.sort(
          (a, b) =>
              a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
        );
    }
    final title =
        widget.title ?? (allowed == null ? s.cardsTitle : s.allDocuments);
    final c = WalletColors.of(context);
    final isWide = MediaQuery.sizeOf(context).width > 600;
    final useGrid = _grid || isWide;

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
                _CompactAppBar(
                  title: title,
                  embedded: widget.embedded,
                  query: _query,
                  onQueryChanged: (value) => setState(() => _query = value),
                  onAdd: _openEditor,
                  onScan: _scanCard,
                  onToggleLayout: () => setState(() => _grid = !_grid),
                  grid: useGrid,
                  sort: _sort,
                  onSort: (value) => setState(() => _sort = value),
                ),
                const SizedBox(height: AppMetrics.gutterSm),
                _FilterChips(
                  types: filterTypes,
                  selected: _filter,
                  onSelected: (t) => setState(() => _filter = t),
                ),
                const SizedBox(height: AppMetrics.gutterSm),
                Expanded(
                  child: results.isEmpty
                      ? SingleChildScrollView(
                          child: repo.isEmpty
                              ? WalletEmptyState(
                                  icon: Icons.add_card,
                                  title: s.emptyDocsTitle,
                                  description: s.emptyDocsDesc,
                                  action: _CompactButton(
                                    label: s.addDocument,
                                    onTap: _openEditor,
                                  ),
                                )
                              : WalletEmptyState(
                                  icon: Icons.search_off_rounded,
                                  title: s.noResultsTitle,
                                  description: s.noResultsDesc,
                                ),
                        )
                      : useGrid
                      ? GridView.builder(
                          padding: EdgeInsets.fromLTRB(
                            AppMetrics.pageMargin,
                            AppMetrics.gutterSm,
                            AppMetrics.pageMargin,
                            MediaQuery.paddingOf(context).bottom + 100,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: AppMetrics.gutterMd,
                                crossAxisSpacing: AppMetrics.gutterMd,
                                childAspectRatio: 1.6,
                              ),
                          itemCount: results.length,
                          itemBuilder: (context, index) {
                            final doc = results[index];
                            return WalletCard(
                              record: doc,
                              onTap: () => _openCard(doc),
                              onLongPress: () => _openDetails(doc),
                              width: double.infinity,
                            );
                          },
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            AppMetrics.pageMargin,
                            AppMetrics.gutterSm,
                            AppMetrics.pageMargin,
                            MediaQuery.paddingOf(context).bottom + 100,
                          ),
                          itemCount: results.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppMetrics.gutterMd),
                          itemBuilder: (context, index) {
                            final doc = results[index];
                            return WalletCard(
                              record: doc,
                              onTap: () => _openCard(doc),
                              onLongPress: () => _openDetails(doc),
                              width: double.infinity,
                              aspectRatio: 2.0,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openEditor() async {
    final filter = _filter;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => DocumentEditorScreen(
          initial: filter != null ? DocumentRecord(id: '', type: filter) : null,
        ),
      ),
    );
  }

  void _snack(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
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
      final filter = _filter;
      final initialType =
          filter ??
          (widget.types != null && widget.types!.isNotEmpty
              ? widget.types!.first
              : null);
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => DocumentEditorScreen(
            initialType: initialType,
            initialFrontBytes: bytes,
          ),
        ),
      );
    } catch (_) {
      if (mounted) _snack(s.pickImageFailed);
    }
  }

  Future<void> _openCard(DocumentRecord doc) async {
    final opened = await openDocumentImages(context, doc);
    if (!opened && mounted) {
      final s = AppStrings.of(context);
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.noImageStored)));
    }
  }

  Future<void> _openDetails(DocumentRecord doc) {
    return showDocumentActions(context, doc);
  }
}

class _CompactAppBar extends StatelessWidget {
  const _CompactAppBar({
    required this.title,
    required this.embedded,
    required this.query,
    required this.onQueryChanged,
    required this.onAdd,
    required this.onScan,
    required this.onToggleLayout,
    required this.grid,
    required this.sort,
    required this.onSort,
  });

  final String title;
  final bool embedded;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onAdd;
  final VoidCallback onScan;
  final VoidCallback onToggleLayout;
  final bool grid;
  final _SortMode sort;
  final ValueChanged<_SortMode> onSort;

  @override
  Widget build(BuildContext context) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (!embedded) ...[
                _BackButton(),
                const SizedBox(width: AppMetrics.gutterSm),
              ],
              Expanded(
                child: Text(
                  title,
                  style: AppText.headlineSmall.copyWith(color: c.onSurface),
                ),
              ),
              PopupMenuButton<_SortMode>(
                tooltip: AppStrings.of(context).sortBy,
                icon: const Icon(Icons.sort_rounded),
                initialValue: sort,
                onSelected: onSort,
                itemBuilder: (context) {
                  final s = AppStrings.of(context);
                  return [
                    PopupMenuItem(
                      value: _SortMode.newest,
                      child: Text(s.sortNewest),
                    ),
                    PopupMenuItem(
                      value: _SortMode.expiry,
                      child: Text(s.sortExpiry),
                    ),
                    PopupMenuItem(
                      value: _SortMode.name,
                      child: Text(s.sortName),
                    ),
                  ];
                },
              ),
              IconButton(
                icon: Icon(grid ? Icons.view_list : Icons.grid_view),
                tooltip: AppStrings.of(context).toggleView,
                onPressed: onToggleLayout,
              ),
              IconButton(
                icon: const Icon(Icons.document_scanner_outlined),
                tooltip: AppStrings.of(context).scanCard,
                onPressed: onScan,
              ),
              IconButton(
                icon: const Icon(Icons.add),
                tooltip: AppStrings.of(context).addDocument,
                onPressed: onAdd,
              ),
            ],
          ),
          const SizedBox(height: AppMetrics.gutterSm),
          TextField(
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: AppStrings.of(context).searchHint,
              prefixIcon: const Icon(Icons.search),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppStrings.of(context).back,
      icon: Icon(
        AppStrings.of(context).isRtl ? Icons.arrow_forward : Icons.arrow_back,
      ),
      onPressed: () => Navigator.of(context).pop(),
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

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.types,
    required this.selected,
    required this.onSelected,
  });

  final List<DocumentType> types;
  final DocumentType? selected;
  final ValueChanged<DocumentType?> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.symmetric(horizontal: AppMetrics.pageMargin),
      child: Row(
        children: [
          _Chip(
            label: s.allDocuments,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final type in types) ...[
            const SizedBox(width: AppMetrics.gutterSm),
            _Chip(
              label: s.typeLabel(type.name),
              selected: selected == type,
              onTap: () => onSelected(type),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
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
      color: selected ? c.primary : c.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppMetrics.radiusFull),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppMetrics.gutterMd,
            vertical: AppMetrics.gutterSm,
          ),
          child: Text(
            label,
            style: AppText.labelMedium.copyWith(
              color: selected ? c.onPrimary : c.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

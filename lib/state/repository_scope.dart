import 'package:material_ui/material_ui.dart';

import '../data/document_repository.dart';

/// Provides the [DocumentRepository] to the widget tree and rebuilds on change.
class RepositoryScope extends InheritedNotifier<DocumentRepository> {
  const RepositoryScope({
    super.key,
    required DocumentRepository repository,
    required super.child,
  }) : super(notifier: repository);

  static DocumentRepository of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RepositoryScope>();
    assert(scope != null, 'RepositoryScope not found in the widget tree');
    return scope!.notifier!;
  }
}

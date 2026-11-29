import 'package:flutter/widgets.dart';
import 'term_management_repository.dart';

class TermManagementRepositoryScope extends InheritedWidget {
  const TermManagementRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final TermManagementRepository repository;

  static TermManagementRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<TermManagementRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(TermManagementRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}

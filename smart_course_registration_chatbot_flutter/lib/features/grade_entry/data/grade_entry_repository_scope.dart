import 'package:flutter/widgets.dart';

import 'grade_entry_repository.dart';

class GradeEntryRepositoryScope extends InheritedWidget {
  const GradeEntryRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final GradeEntryRepository repository;

  static GradeEntryRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<GradeEntryRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(GradeEntryRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}

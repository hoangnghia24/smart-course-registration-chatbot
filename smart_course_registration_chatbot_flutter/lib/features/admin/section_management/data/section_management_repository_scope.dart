import 'package:flutter/widgets.dart';

import 'section_management_repository.dart';

class SectionManagementRepositoryScope extends InheritedWidget {
  const SectionManagementRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final SectionManagementRepository repository;

  static SectionManagementRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<SectionManagementRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(SectionManagementRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}

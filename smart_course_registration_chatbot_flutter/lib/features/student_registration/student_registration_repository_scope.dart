import 'package:flutter/widgets.dart';

import 'data/student_registration_repository.dart';

class StudentRegistrationRepositoryScope extends InheritedWidget {
  const StudentRegistrationRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final StudentRegistrationRepository repository;

  static StudentRegistrationRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<StudentRegistrationRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(StudentRegistrationRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}

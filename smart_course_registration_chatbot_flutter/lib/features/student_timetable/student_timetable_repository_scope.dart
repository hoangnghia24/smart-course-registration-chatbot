import 'package:flutter/widgets.dart';

import 'data/student_timetable_repository.dart';

class StudentTimetableRepositoryScope extends InheritedWidget {
  const StudentTimetableRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final StudentTimetableRepository repository;

  static StudentTimetableRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<StudentTimetableRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(StudentTimetableRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}

import 'package:flutter/widgets.dart';

import 'data/lecturer_timetable_repository.dart';

class LecturerTimetableRepositoryScope extends InheritedWidget {
  const LecturerTimetableRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });
  final LecturerTimetableRepository repository;

  static LecturerTimetableRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LecturerTimetableRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(LecturerTimetableRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}

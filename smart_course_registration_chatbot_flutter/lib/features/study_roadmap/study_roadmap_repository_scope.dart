import 'package:flutter/widgets.dart';

import 'data/study_roadmap_repository.dart';

/// Cung cấp [StudyRoadmapRepository] cho toàn bộ cây Widget bên dưới ứng dụng.
class StudyRoadmapRepositoryScope extends InheritedWidget {
  const StudyRoadmapRepositoryScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final StudyRoadmapRepository repository;

  static StudyRoadmapRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<StudyRoadmapRepositoryScope>()
      ?.repository;

  @override
  bool updateShouldNotify(StudyRoadmapRepositoryScope oldWidget) =>
      !identical(repository, oldWidget.repository);
}

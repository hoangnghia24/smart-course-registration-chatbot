import 'package:serverpod/serverpod.dart';

import '../../generated/protocol.dart';
import '../academic_progress_service.dart'
    show
        belongsToSpecialization,
        groupSpecialization,
        itemGroupIds,
        loadItemMemberships;
import 'curriculum_read_service.dart';

/// Read-only mapping of the assigned curriculum. The endpoint checks access.
class StudyRoadmapService {
  StudyRoadmapService._();

  /// Lo trinh cua phien ban [versionId]. Sinh vien chua co chuyen nganh
  /// ([specializationId] null) thay them mon rieng cua moi chuyen nganh, moi
  /// chuyen nganh mot nhom trong hoc ky.
  static Future<StudyRoadmapResponse?> getByVersion(
    Session session,
    int? versionId, {
    int? specializationId,
  }) async {
    final roadmap = await _build(session, versionId, specializationId);
    if (roadmap == null || specializationId != null) return roadmap;
    final specializations = await Specialization.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
      orderBy: (t) => t.id,
    );
    for (final specialization in specializations) {
      final own = await _build(session, versionId, specialization.id);
      _addSpecialization(roadmap, own!, specialization);
    }
    roadmap.semesters.sort(
      (a, b) => a.semesterNumber.compareTo(b.semesterNumber),
    );
    return roadmap;
  }

  /// Them vao [common] nhung mon chi co trong lo trinh [own] cua chuyen nganh.
  /// Khong dat `requiredCredits`: ung dung cong so nay cua moi nhom, trong khi
  /// sinh vien chi hoc mot chuyen nganh.
  static void _addSpecialization(
    StudyRoadmapResponse common,
    StudyRoadmapResponse own,
    Specialization specialization,
  ) {
    final bySemester = {
      for (final s in common.semesters) s.semesterNumber: s,
    };
    final title = 'Chuyên ngành ${specialization.name}';
    for (final semester in own.semesters) {
      final shared = bySemester[semester.semesterNumber];
      final sharedIds = {
        for (final c in shared?.requiredCourses ?? <StudyRoadmapCourse>[])
          c.courseId,
      };
      final required = [
        for (final c in semester.requiredCourses)
          if (!sharedIds.contains(c.courseId)) c,
      ];
      final groups = [
        if (required.isNotEmpty)
          StudyRoadmapElectiveGroup(
            groupName: '$title: học phần bắt buộc',
            selectionNote:
                'Bắt buộc nếu bạn học chuyên ngành ${specialization.name}.',
            courses: required,
          ),
        for (final group in semester.electiveGroups)
          if (_ownPart(group, shared) case final courses?)
            StudyRoadmapElectiveGroup(
              groupId: group.groupId,
              groupName: '$title: học phần tự chọn',
              minCourses: group.minCourses,
              selectionNote: [
                if (group.requiredCredits case final credits?)
                  'Chọn $credits tín chỉ nếu bạn học chuyên ngành '
                      '${specialization.name}.',
                ?group.selectionNote,
              ].join(' '),
              courses: courses,
            ),
      ];
      if (groups.isEmpty) continue;
      if (shared != null) {
        shared.electiveGroups.addAll(groups);
      } else {
        common.semesters.add(
          semester.copyWith(requiredCourses: [], electiveGroups: groups),
        );
      }
    }
  }

  /// Mon cua nhom [group] chua co trong hoc ky chung [shared]; null = nhom nay
  /// la nhom chung, khong co gi rieng cua chuyen nganh.
  static List<StudyRoadmapCourse>? _ownPart(
    StudyRoadmapElectiveGroup group,
    StudyRoadmapSemester? shared,
  ) {
    final same = (shared?.electiveGroups ?? <StudyRoadmapElectiveGroup>[])
        .where(
          (g) => g.groupId == group.groupId && g.groupName == group.groupName,
        )
        .firstOrNull;
    if (same == null) return group.courses;
    final sharedIds = {for (final c in same.courses) c.courseId};
    final courses = [
      for (final c in group.courses)
        if (!sharedIds.contains(c.courseId)) c,
    ];
    return courses.isEmpty ? null : courses;
  }

  static Future<StudyRoadmapResponse?> _build(
    Session session,
    int? versionId,
    int? specializationId,
  ) async {
    if (versionId == null) return null;
    final snapshot = await CurriculumReadService.getByVersion(
      session,
      versionId,
    );
    if (snapshot == null) {
      throw _invalid('Không tìm thấy chương trình đào tạo đã phân công.');
    }

    final curriculum = snapshot.curriculum;
    final version = snapshot.version;
    final faculty = curriculum.facultyId == null
        ? null
        : await Faculty.db.findById(session, curriculum.facultyId!);
    final specialization = specializationId == null
        ? null
        : await Specialization.db.findById(session, specializationId);
    if (curriculum.facultyId != null && faculty == null) {
      throw _invalid('Không tìm thấy khoa quản lý chương trình.');
    }
    if (specializationId != null &&
        (specialization == null ||
            specialization.curriculumVersionId != versionId)) {
      throw _invalid('Chuyên ngành không thuộc chương trình đào tạo đã gán.');
    }

    final groups = {for (final g in snapshot.groups) g.id!: g};
    // Check before walking ancestors, including legacy parentGroupId values
    // which have no database foreign key.
    for (final group in snapshot.groups) {
      final seen = <int>{};
      int? id = group.id;
      while (id != null) {
        if (!seen.add(id) || !groups.containsKey(id)) {
          throw _invalid('Cây nhóm học phần không hợp lệ.');
        }
        id = groups[id]!.parentGroupId;
      }
    }

    final memberships = await loadItemMemberships(session, snapshot.items);
    for (final item in snapshot.items) {
      if (itemGroupIds(
        item,
        memberships,
      ).any((id) => !groups.containsKey(id))) {
        throw _invalid('Học phần tham chiếu nhóm ngoài chương trình.');
      }
    }
    bool visibleGroup(int id) {
      final spec = groupSpecialization(id, groups);
      return spec == null || spec == specializationId;
    }

    final items =
        snapshot.items
            .where(
              (item) => belongsToSpecialization(
                item,
                memberships,
                groups,
                specializationId,
              ),
            )
            .toList()
          ..sort((a, b) {
            final order = _compareOrder(a.itemOrder, b.itemOrder);
            return order != 0
                ? order
                : snapshot.coursesById[a.courseId]!.code.compareTo(
                    snapshot.coursesById[b.courseId]!.code,
                  );
          });

    final slots = await CurriculumPlanSlot.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
      orderBy: (t) => t.slotOrder,
    );
    final semesters = <int, StudyRoadmapSemester>{};
    StudyRoadmapSemester semester(int number) {
      if (number <= 0) throw _invalid('Thứ tự học kỳ phải lớn hơn 0.');
      return semesters.putIfAbsent(
        number,
        () => StudyRoadmapSemester(
          semesterNumber: number,
          semesterTitle: 'Học kỳ $number',
          requiredCourses: [],
          electiveGroups: [],
        ),
      );
    }

    final storedSemesters = await CurriculumSemester.db.find(
      session,
      where: (t) => t.curriculumVersionId.equals(versionId),
    );
    for (final stored in storedSemesters) {
      final dto = semester(stored.semesterNumber);
      dto.semesterCode = stored.semesterCode;
      dto.semesterTitle = stored.semesterTitle ?? dto.semesterTitle;
    }

    final semesterGroups = <int, Set<int>>{};
    final unlinkedElectives = <CurriculumPlanSlot>[];
    for (final slot in slots) {
      if (slot.groupId != null && !groups.containsKey(slot.groupId)) {
        throw _invalid('Kế hoạch học kỳ tham chiếu nhóm ngoài chương trình.');
      }
      if (slot.slotType != null &&
          !{'COURSE', 'ELECTIVE'}.contains(slot.slotType)) {
        throw _invalid('Loại dòng kế hoạch không hợp lệ.');
      }
      if ((slot.slotType == 'COURSE' &&
              !snapshot.coursesById.containsKey(slot.courseId)) ||
          (slot.slotType == 'ELECTIVE' && slot.courseId != null)) {
        throw _invalid('Liên kết học phần của dòng kế hoạch không hợp lệ.');
      }
      if ((slot.specializationId != null &&
              slot.specializationId != specializationId) ||
          (slot.groupId != null && !visibleGroup(slot.groupId!))) {
        continue;
      }
      semester(slot.semester);
      if (slot.groupId != null) {
        semesterGroups.putIfAbsent(slot.semester, () => {}).add(slot.groupId!);
      } else if (slot.slotType == 'ELECTIVE') {
        unlinkedElectives.add(slot);
      }
      // Legacy rows without a known slotType preserve the semester only.
    }

    bool inGroup(CurriculumItem item, int groupId) {
      for (final memberId in itemGroupIds(item, memberships)) {
        if (!visibleGroup(memberId)) continue;
        int? id = memberId;
        while (id != null) {
          if (id == groupId) return true;
          id = groups[id]!.parentGroupId;
        }
      }
      return false;
    }

    for (final item in items.where((i) => i.isScheduled)) {
      semester(item.semester);
      if (item.isRequired) continue;
      final assignedGroups = semesterGroups.putIfAbsent(
        item.semester,
        () => {},
      );
      if (assignedGroups.any((id) => inGroup(item, id))) continue;
      final ids = itemGroupIds(item, memberships).where(visibleGroup).toSet();
      if (ids.isEmpty) {
        throw _invalid('Học phần tự chọn chưa được gán nhóm.');
      }
      assignedGroups.addAll(ids);
    }

    final courseIds = items.map((i) => i.courseId).toSet();
    // Only verified roadmap relations. F17 continues using app_prerequisite.
    final relations = courseIds.isEmpty
        ? <CurriculumCourseRelation>[]
        : await CurriculumCourseRelation.db.find(
            session,
            where: (t) =>
                t.courseId.inSet(courseIds) &
                t.curriculumVersionId.equals(versionId),
          );
    if (relations.any(
      (r) => !{'PREREQUISITE', 'PRIOR', 'EQUIVALENT'}.contains(r.relationType),
    )) {
      throw _invalid('Loại quan hệ học phần không hợp lệ.');
    }
    final referenceIds = relations.map((r) => r.relatedCourseId).toSet();
    final referenceCourses = referenceIds.isEmpty
        ? <Course>[]
        : await Course.db.find(
            session,
            where: (t) => t.id.inSet(referenceIds),
            orderBy: (t) => t.code,
          );
    if (referenceCourses.length != referenceIds.length) {
      throw _invalid(
        'Thiếu học phần được tham chiếu trong quan hệ học phần.',
      );
    }
    final referencesById = {for (final c in referenceCourses) c.id!: c};
    StudyRoadmapCourse courseDto(CurriculumItem item) {
      final course = snapshot.coursesById[item.courseId]!;
      List<StudyRoadmapCourseReference> references(String type) {
        final ordered =
            relations
                .where(
                  (r) => r.courseId == item.courseId && r.relationType == type,
                )
                .toList()
              ..sort((a, b) {
                final order = _compareOrder(a.displayOrder, b.displayOrder);
                return order != 0
                    ? order
                    : referencesById[a.relatedCourseId]!.code.compareTo(
                        referencesById[b.relatedCourseId]!.code,
                      );
              });
        return [
          for (final r in ordered)
            StudyRoadmapCourseReference(
              courseId: r.relatedCourseId,
              courseCode: referencesById[r.relatedCourseId]!.code,
              courseName: referencesById[r.relatedCourseId]!.name,
            ),
        ];
      }

      return StudyRoadmapCourse(
        courseId: course.id!,
        courseCode: course.code,
        courseName: item.courseName ?? course.name,
        credits: item.credits ?? course.credits,
        displayOrder: item.itemOrder,
        countsTowardDegree: item.countsTowardDegree,
        theoryPeriods: item.theoryPeriods,
        practicePeriods: item.practicePeriods,
        prerequisiteCourses: references('PREREQUISITE'),
        priorCourses: references('PRIOR'),
        equivalentCourses: references('EQUIVALENT'),
      );
    }

    for (final item in items.where((i) => i.isScheduled && i.isRequired)) {
      semesters[item.semester]!.requiredCourses.add(courseDto(item));
    }
    for (final entry in semesterGroups.entries) {
      final ordered = entry.value.map((id) => groups[id]!).toList()
        ..sort((a, b) {
          final order = a.groupOrder.compareTo(b.groupOrder);
          return order != 0 ? order : a.groupCode.compareTo(b.groupCode);
        });
      for (final group in ordered) {
        semesters[entry.key]!.electiveGroups.add(
          StudyRoadmapElectiveGroup(
            groupId: group.id,
            groupCode: group.groupCode,
            groupName: group.groupName,
            requiredCredits: group.requiredCredits,
            minCourses: group.minCourses,
            selectionNote: group.selectionNote,
            displayOrder: group.groupOrder,
            courses: [
              for (final item in items)
                if (!item.isRequired && inGroup(item, group.id!))
                  courseDto(item),
            ],
          ),
        );
      }
    }

    // An explicitly identified elective slot is official data even when the
    // source has not supplied a basket or its choices (e.g. a KTDL combo).
    for (final slot in unlinkedElectives) {
      semesters[slot.semester]!.electiveGroups.add(
        StudyRoadmapElectiveGroup(
          groupName: slot.label,
          requiredCredits: slot.credits,
          displayOrder: slot.slotOrder,
          courses: [],
        ),
      );
    }
    for (final s in semesters.values) {
      s.electiveGroups.sort(
        (a, b) => _compareOrder(a.displayOrder, b.displayOrder),
      );
    }

    return StudyRoadmapResponse(
      program: StudyRoadmapProgram(
        curriculumId: curriculum.id,
        curriculumCode: curriculum.code,
        curriculumName: curriculum.name,
        majorCode: curriculum.majorCode,
        majorName: curriculum.majorName,
        curriculumVersionId: version.id,
        facultyName: faculty?.name,
        totalCredits: version.totalCreditsRequired,
        specializationName: specialization?.name,
      ),
      semesters: semesters.values.toList()
        ..sort((a, b) => a.semesterNumber.compareTo(b.semesterNumber)),
    );
  }

  static int _compareOrder(int? a, int? b) {
    if (a == b) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  static AppException _invalid(String message) => AppException(
    code: 'STUDY_ROADMAP_DATA_INVALID',
    message: message,
  );
}

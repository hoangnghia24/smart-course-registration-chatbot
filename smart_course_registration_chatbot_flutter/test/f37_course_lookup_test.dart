import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_lookup_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_section_catalog.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/data/course_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/data/curriculum_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/curriculum_lookup_repository_scope.dart';

CurriculumCourse item(
  String code,
  bool required, {
  String? groupCode,
  String? groupName,
  int? groupOrder,
}) => CurriculumCourse(
  code: code,
  name: code,
  credits: 3,
  semester: 1,
  isRequired: required,
  groupCode: groupCode,
  groupName: groupName,
  groupOrder: groupOrder,
);

CurriculumDetails curriculum(List<CurriculumCourse> items) => CurriculumDetails(
  code: 'CT01',
  name: 'CTĐT thử nghiệm',
  majorCode: 'CNPM',
  versionCode: '2026',
  effectiveYear: 2026,
  versionStatus: 'ACTIVE',
  items: items,
);

CourseSectionDto section(int id, String code, {String status = 'OPEN'}) =>
    CourseSectionDto(
      id: id,
      sectionCode: 'LHP$id',
      courseId: code == 'MOPR' ? 10 : 11,
      courseCode: code,
      courseName: code == 'MOPR' ? 'Lập trình di động' : 'Môn khác',
      credits: 3,
      termId: 1,
      academicYear: '2026-2027',
      termName: 'Học kỳ 1',
      teachingPhase: 1,
      lecturerId: 7,
      lecturerCode: 'GV007',
      capacity: 40,
      minimumEnrollment: 10,
      reservedSeats: 0,
      currentEnrollment: 10,
      availableSeats: 30,
      autoAssignmentCapacity: 0,
      status: status,
      timetable: [],
    );

RegistrationContextDto context({bool open = true}) {
  final now = DateTime.utc(2026, 12, 2, 12);
  final start = now.subtract(const Duration(hours: 1));
  final end = now.add(const Duration(hours: 2));
  return RegistrationContextDto(
    status: open ? 'OPEN' : 'CLOSED',
    serverTime: now,
    roundNumber: open ? 1 : null,
    editablePhases: open ? const [1, 2] : null,
    windowStartAt: open ? start : null,
    windowEndAt: open ? end : null,
    term: open
        ? AcademicTerm(
            id: 1,
            academicYear: '2026-2027',
            termName: 'Học kỳ 1',
            status: 'ACTIVE',
            maxCreditsPerTerm: 25,
            startAt: DateTime(2026, 9),
            endAt: DateTime(2027, 1),
            phase1StartAt: DateTime.utc(2026, 9),
            phase1EndAt: DateTime.utc(2026, 10),
            phase2StartAt: DateTime.utc(2026, 11),
            phase2EndAt: DateTime.utc(2027, 1),
            round1SeniorStartAt: start,
            round1JuniorStartAt: start,
            round1EndAt: end,
          )
        : null,
  );
}

class FakeSections
    implements CourseLookupRepository, CourseSectionLookupRepository {
  List<CourseSectionDto> rows = [section(101, 'MOPR'), section(102, 'OOPR')];
  RegistrationContextDto registration = context();
  int sectionCalls = 0;
  int contextCalls = 0;
  int searchCalls = 0;
  Completer<List<CourseSectionDto>>? pending;

  @override
  Future<RegistrationContextDto> getRegistrationContext() async {
    contextCalls++;
    return registration;
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) {
    sectionCalls++;
    return pending?.future ?? Future.value(rows);
  }

  @override
  Future<CourseSectionDto> getSectionDetails(int sectionId) async =>
      rows.firstWhere((row) => row.id == sectionId);

  @override
  Future<List<CourseInfo>> lookup({
    required String query,
    required CourseLookupFilter filter,
  }) async {
    searchCalls++;
    throw StateError('F37 must not search the course catalog');
  }
}

class FakeCurriculum implements CurriculumLookupRepository {
  FakeCurriculum(this.details);
  CurriculumDetails? details;
  Object? error;
  int calls = 0;
  Completer<CurriculumDetails?>? pending;

  @override
  Future<CurriculumDetails?> getMyCurriculum() {
    calls++;
    if (error != null) return Future.error(error!);
    return pending?.future ?? Future.value(details);
  }
}

void main() {
  test('group choices follow API order, deduplicate, and reject conflicts', () {
    final groups = curriculumGroups([
      item('A', true, groupCode: 'LATE', groupName: 'Nhóm sau', groupOrder: 3),
      item(
        'B',
        false,
        groupCode: 'EARLY',
        groupName: 'Nhóm trước',
        groupOrder: 1,
      ),
      item(
        'C',
        true,
        groupCode: 'EARLY',
        groupName: 'Nhóm trước',
        groupOrder: 1,
      ),
      item('D', true, groupCode: 'CONFLICT', groupName: 'Tên 1'),
      item('E', true, groupCode: 'CONFLICT', groupName: 'Tên 2'),
      item('F', true, groupCode: 'MISSING'),
      item('G', true, groupName: 'Không có mã'),
    ]);
    expect(groups.map((group) => group.code), ['EARLY', 'LATE']);
    expect(groups.map((group) => group.name), ['Nhóm trước', 'Nhóm sau']);
  });

  test(
    'group combines with type, keyword and term without widening API rows',
    () {
      final rows = [
        section(101, 'MOPR'),
        section(102, 'OOPR'),
        section(103, 'OUT'),
      ];
      final items = [
        item('MOPR', true, groupCode: 'A', groupName: 'Nhóm A'),
        item('OOPR', false, groupCode: 'B', groupName: 'Nhóm B'),
      ];
      List<CourseInfo> result({
        required CourseLookupFilter filter,
        String query = '',
        int termId = 1,
      }) => coursesWithOpenSections(
        rows,
        termId: termId,
        query: query,
        filter: filter,
        groupCode: 'A',
        curriculumItems: items,
      );
      expect(result(filter: CourseLookupFilter.all).map((c) => c.code), [
        'MOPR',
      ]);
      expect(result(filter: CourseLookupFilter.mandatory), hasLength(1));
      expect(result(filter: CourseLookupFilter.elective), isEmpty);
      expect(
        result(filter: CourseLookupFilter.all, query: 'LHP101'),
        hasLength(1),
      );
      expect(result(filter: CourseLookupFilter.all, query: 'LHP102'), isEmpty);
      expect(result(filter: CourseLookupFilter.all, termId: 2), isEmpty);
    },
  );

  test(
    'joins by course code, deduplicates curriculum items, and keeps all classes',
    () {
      final rows = [
        section(101, 'MOPR'),
        section(102, 'MOPR'),
        section(103, 'OOPR'),
        section(104, 'MOPR', status: 'CLOSED'),
      ];
      final items = [
        item('MOPR', true, groupCode: 'CSN', groupName: 'Cơ sở ngành'),
        item('MOPR', true, groupCode: 'CSN', groupName: 'Cơ sở ngành'),
      ];
      final result = coursesWithOpenSections(
        rows,
        termId: 1,
        query: '',
        filter: CourseLookupFilter.all,
        curriculumItems: items,
      );
      expect(result, hasLength(1));
      expect(result.single.code, 'MOPR');
      expect(result.single.groupCode, 'CSN');
      expect(result.single.groupName, 'Cơ sở ngành');
    },
  );

  test(
    'conflicting metadata remains in all and is excluded from type filters',
    () {
      final items = [
        item('MOPR', true, groupCode: 'A'),
        item('MOPR', false, groupCode: 'B'),
      ];
      List<CourseInfo> filtered(CourseLookupFilter filter) =>
          coursesWithOpenSections(
            [section(101, 'MOPR')],
            termId: 1,
            query: '',
            filter: filter,
            curriculumItems: items,
          );
      expect(filtered(CourseLookupFilter.all).single.isRequired, isNull);
      expect(filtered(CourseLookupFilter.all).single.groupCode, isNull);
      expect(filtered(CourseLookupFilter.all).single.groupConflict, isTrue);
      expect(filtered(CourseLookupFilter.mandatory), isEmpty);
      expect(filtered(CourseLookupFilter.elective), isEmpty);
    },
  );

  Future<void> pumpF37(
    WidgetTester tester,
    FakeSections sections,
    FakeCurriculum plan, {
    String student = 'SV1',
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CourseLookupScreen(
          repository: sections,
          curriculumRepository: plan,
          isLiveData: true,
          studentCode: student,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'filters locally, shows groups, excludes outside curriculum and handles 320px',
    (tester) async {
      tester.view.physicalSize = const Size(320, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final sections = FakeSections()
        ..rows = [
          section(101, 'MOPR'),
          section(102, 'MOPR'),
          section(103, 'OOPR'),
          section(104, 'OUT'),
        ];
      final plan = FakeCurriculum(
        curriculum([
          item('MOPR', true, groupCode: 'CSN', groupName: 'Cơ sở ngành'),
          item('OOPR', false),
        ]),
      );
      await pumpF37(tester, sections, plan);
      expect(find.byKey(const ValueKey('course-card-OUT')), findsNothing);
      expect(find.text('2 lớp đang mở'), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-101')), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-102')), findsOneWidget);
      expect(find.text('Nhóm môn: CSN · Cơ sở ngành'), findsOneWidget);
      expect(find.text('Nhóm môn: Chưa phân nhóm'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('f37-groups-incomplete')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('f37-filter-mandatory')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
      expect(find.byKey(const ValueKey('course-card-OOPR')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('f37-filter-elective')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
      expect(find.byKey(const ValueKey('course-card-OOPR')), findsOneWidget);
      expect(sections.sectionCalls, 1);
      expect(plan.calls, 1);
      expect(sections.searchCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('uses the existing curriculum repository scope', (tester) async {
    final sections = FakeSections();
    final plan = FakeCurriculum(curriculum([item('MOPR', true)]));
    await tester.pumpWidget(
      CurriculumLookupRepositoryScope(
        repository: plan,
        child: MaterialApp(
          home: CourseLookupScreen(
            repository: sections,
            isLiveData: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f37-filter-bar')), findsOneWidget);
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(find.byKey(const ValueKey('course-card-OOPR')), findsNothing);
    expect(plan.calls, 1);
    expect(sections.sectionCalls, 1);
  });

  testWidgets('group choice combines locally and reset restores all courses', (
    tester,
  ) async {
    final sections = FakeSections();
    final plan = FakeCurriculum(
      curriculum([
        item('MOPR', true, groupCode: 'A', groupName: 'Nhóm A', groupOrder: 2),
        item('OOPR', false, groupCode: 'B', groupName: 'Nhóm B', groupOrder: 1),
      ]),
    );
    await pumpF37(tester, sections, plan);
    await tester.tap(find.byKey(const ValueKey('f37-group-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhóm A').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(find.byKey(const ValueKey('course-card-OOPR')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('f37-filter-elective')));
    await tester.pumpAndSettle();
    expect(
      find.text('Không có học phần phù hợp với từ khóa hoặc bộ lọc.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('f37-reset-filters')));
    await tester.tap(find.byKey(const ValueKey('f37-reset-filters')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(find.byKey(const ValueKey('course-card-OOPR')), findsOneWidget);
    expect(sections.sectionCalls, 1);
    expect(plan.calls, 1);
  });

  testWidgets('conflicting curriculum rows do not invent a type or group', (
    tester,
  ) async {
    final sections = FakeSections()..rows = [section(101, 'MOPR')];
    final plan = FakeCurriculum(
      curriculum([
        item('MOPR', true, groupCode: 'A', groupName: 'Nhóm A'),
        item('MOPR', false, groupCode: 'B', groupName: 'Nhóm B'),
      ]),
    );
    await pumpF37(tester, sections, plan);
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(find.text('Chưa xác định loại môn'), findsOneWidget);
    expect(find.text('Nhóm môn: Chưa xác định nhóm'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('f37-filter-mandatory')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('f37-filter-all')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(sections.sectionCalls, 1);
  });

  testWidgets(
    'distinguishes unassigned, empty curriculum, no open class and closed window',
    (tester) async {
      final sections = FakeSections();
      final plan = FakeCurriculum(null);
      await pumpF37(tester, sections, plan);
      expect(find.byKey(const ValueKey('f37-unassigned')), findsOneWidget);
      plan.details = curriculum([]);
      await tester.tap(find.text('Tải lại'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('f37-empty-curriculum')),
        findsOneWidget,
      );
      plan.details = curriculum([item('MOPR', true)]);
      sections.rows = [section(101, 'MOPR', status: 'CLOSED')];
      await tester.tap(find.text('Tải lại'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('course-empty')), findsOneWidget);
      sections.registration = context(open: false);
      await tester.tap(find.text('Tải lại'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('course-registration-closed')),
        findsOneWidget,
      );
    },
  );

  testWidgets('API error retries and account change discards old response', (
    tester,
  ) async {
    final oldSections = FakeSections();
    final oldPlan = FakeCurriculum(
      curriculum([
        item('MOPR', true, groupCode: 'OLD', groupName: 'Nhóm cũ'),
      ]),
    )..error = StateError('offline');
    await pumpF37(tester, oldSections, oldPlan);
    expect(
      find.byKey(const ValueKey('course-eligibility-error')),
      findsOneWidget,
    );
    oldPlan.error = null;
    await tester.tap(find.text('Tải lại'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('f37-group-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhóm cũ').last);
    await tester.pumpAndSettle();

    oldSections.pending = Completer<List<CourseSectionDto>>();
    await tester.ensureVisible(find.text('Tải lại lớp học phần'));
    await tester.tap(find.text('Tải lại lớp học phần'));
    await tester.pump();
    final nextSections = FakeSections()..rows = [section(201, 'OOPR')];
    final nextPlan = FakeCurriculum(
      curriculum([
        item('OOPR', false, groupCode: 'NEW', groupName: 'Nhóm mới'),
      ]),
    );
    await pumpF37(tester, nextSections, nextPlan, student: 'SV2');
    oldSections.pending!.complete([section(101, 'MOPR')]);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    expect(find.byKey(const ValueKey('course-card-OOPR')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('f37-group-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Nhóm cũ'), findsNothing);
    expect(find.text('Nhóm mới'), findsOneWidget);
  });
}

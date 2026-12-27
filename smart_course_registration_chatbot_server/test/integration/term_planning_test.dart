import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/audit_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/course_section_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/student_registration_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/teaching_schedule_rules.dart';
import 'package:smart_course_registration_chatbot_server/src/services/term_auto_assignment_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

Matcher _appError(String code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

void main() {
  withServerpod('Term planning', (sessionBuilder, _) {
    late Session s;
    late Session admin;
    late _World w;
    final sections = CourseSectionEndpoint();
    final terms = AcademicTermEndpoint();

    setUp(() async {
      s = sessionBuilder.build();
      w = await _World.create(s);
      admin = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              w.adminAuthId,
              <Scope>{},
            ),
          )
          .build();
    });

    TermSectionPlanItem item(
      Course course, {
      int count = 1,
      int phase = 1,
      int capacity = 40,
      int reserved = 0,
      int periods = 3,
      int online = 0,
      List<int>? lecturerIds,
    }) => TermSectionPlanItem(
      courseId: course.id!,
      sectionCount: count,
      teachingPhase: phase,
      sessionPeriods: periods,
      capacity: capacity,
      reservedSeats: reserved,
      minimumEnrollment: 1,
      onlineSectionCount: online,
      lecturerIds: lecturerIds ?? [w.seA.id!, w.seB.id!],
    );

    Future<TermSectionPlanResult> preview(
      List<TermSectionPlanItem> items, {
      bool autoSchedule = true,
    }) => sections.previewTermSections(
      admin,
      TermSectionPlanInput(
        termId: w.term.id!,
        autoSchedule: autoSchedule,
        items: items,
      ),
    );

    TermSectionDraftInput draft(
      List<PlannedSectionDto> rows, {
      bool accept = false,
    }) => TermSectionDraftInput(
      termId: w.term.id!,
      sections: rows,
      acceptWarnings: accept,
    );

    test('a course with one section fits every group of the cohort', () async {
      final students = await w.addStudents(s, 8);
      final result = await preview([
        item(w.math, count: 2, capacity: 4),
        item(w.lab, count: 1, capacity: 8, periods: 5),
        item(w.english, count: 2, capacity: 4),
      ]);
      expect(result.issues, isEmpty);
      List<WeeklySlot> slotsOf(Course c, {String? number}) => [
        for (final r in result.sections)
          if (r.courseId == c.id &&
              (number == null || r.planKey.endsWith('-$number')))
            ...r.timetable.map(timetableSlotDto),
      ];
      for (final number in ['1', '2']) {
        _expectNoOverlap([
          ...slotsOf(w.lab),
          ...slotsOf(w.math, number: number),
          ...slotsOf(w.english, number: number),
        ]);
      }
      await sections.createTermSections(admin, draft(result.sections));
      await sections.openSections(admin, w.term.id!, []);
      final assigned = await sections.confirmTermAutoAssignment(
        admin,
        w.term.id!,
      );
      expect(assigned.unassigned, isEmpty);
      expect(assigned.assignedEnrollments, students.length * 3);
    });

    group('suggestTermOffering', () {
      test('counts only on-track students who have not passed', () async {
        // 3 sinh vien K26 hoc ky 1: mot nguoi da dat mon.
        final students = await w.addStudents(s, 3);
        await w.addResult(s, students.first, w.math, 'PASSED');
        // K25 rot mon hoc ky 1 cua nam truoc: hoc lai, khong tinh.
        final older = await w.addStudents(s, 1, year: 2025);
        await w.addResult(s, older.single, w.math, 'FAILED');
        // Khong con hoc.
        await w.addStudents(s, 1, status: 'SUSPENDED');
        // Khoa chua nhap hoc: khong xac dinh duoc hoc ky ke hoach.
        await w.addStudents(s, 2, year: 2027);
        await w.addSection(s, w.math, 'M-01');
        await w.addSection(s, w.math, 'M-02', phase: 2);
        await w.addSection(s, w.math, 'M-03', status: 'CANCELLED');

        final result = await terms.suggestTermOffering(admin, w.term.id!);
        final byCode = {for (final i in result.items) i.code: i};
        final math = byCode[w.math.code]!;
        expect(math.expectedStudents, 2);
        expect(math.cohorts.single.admissionYear, 2026);
        expect(math.cohorts.single.plannedSemester, 1);
        expect(math.teachingPhase, 1);
        expect(math.phaseConflict, isFalse);
        expect(math.existingSectionCount, 2);
        expect(math.existingSectionCountPhase1, 1);
        expect(math.existingSectionCountPhase2, 1);
        expect(math.suggestedSessionPeriods, 3);
        expect(math.canOpenOnline, isTrue);

        final lab = byCode[w.lab.code]!;
        expect(lab.expectedStudents, 3);
        expect(lab.suggestedSessionPeriods, 5);
        expect(lab.canOpenOnline, isFalse);

        // Da chon mo nhung khong khoa nao hoc.
        final extra = byCode[w.extra.code]!;
        expect(extra.expectedStudents, 0);
        expect(extra.alreadyOffered, isTrue);
        expect(extra.canOpenOnline, isFalse); // Course.onlineAllowed = false
        expect(
          result.unresolvedCohorts
              .where((c) => c.curriculumVersionId == w.version.id)
              .single
              .admissionYear,
          2027,
        );
      });

      test('only students who passed the prerequisites count', () async {
        // physics (HK1) can dat w.extra truoc; chemistry hoc song song physics.
        final physics = await w.addCourse(s, 'PHYS');
        final chemistry = await w.addCourse(s, 'CHEM');
        await w.addItem(s, physics, phase: 2);
        await w.addItem(s, chemistry);
        Future<void> require(Course course, Course before) =>
            Prerequisite.db.insertRow(
              s,
              Prerequisite(
                courseId: course.id!,
                prerequisiteCourseId: before.id!,
                curriculumVersionId: w.version.id,
                relationType: 'PREREQUISITE',
              ),
            );
        await require(physics, w.extra);
        await require(chemistry, physics);
        final [passed, pending, _] = await w.addStudents(s, 3);

        Future<(int, int)> counts() async {
          final items = (await terms.suggestTermOffering(
            admin,
            w.term.id!,
          )).items;
          TermOfferingItemDto of(Course c) =>
              items.firstWhere((i) => i.courseId == c.id);
          // Dot day va khoa hoc van hien du chua ai du dieu kien.
          expect(of(physics).teachingPhase, 2);
          expect(of(physics).cohorts, hasLength(1));
          expect(of(w.math).expectedStudents, 3);
          return (of(physics).expectedStudents, of(chemistry).expectedStudents);
        }

        expect(await counts(), (0, 0));
        await w.addResult(s, passed, w.extra, 'PASSED');
        // Dang hoc mon tien quyet, chua co diem: chua tinh.
        await w.addResult(
          s,
          pending,
          w.extra,
          'PENDING',
          gradeStatus: 'NOT_ENTERED',
          status: 'ENROLLED',
        );
        expect(await counts(), (1, 1));
      });

      test('courses of one semester are assigned together', () async {
        // Ma mon va so lop deu xep ENGL truoc MATH: van phai xep MATH truoc.
        await Prerequisite.db.insertRow(
          s,
          Prerequisite(
            courseId: w.english.id!,
            prerequisiteCourseId: w.math.id!,
            curriculumVersionId: w.version.id,
            relationType: 'PREREQUISITE',
          ),
        );
        await w.addStudents(s, 2);
        await w.addSection(
          s,
          w.english,
          'E-01',
          slots: const [(day: 3, start: 1, end: 3)],
          status: 'OPEN',
        );
        AutoAssignmentRequest one(Course course) => AutoAssignmentRequest(
          termId: w.term.id!,
          courseId: course.id!,
          curriculumVersionId: w.version.id!,
          admissionYear: 2026,
          sectionIds: [],
        );
        // Chua co lop MATH nen ENGL chua xep duoc.
        final blocked = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(blocked.assignedEnrollments, 0);
        final alone = await sections.previewAutoAssignment(
          admin,
          one(w.english),
        );
        expect(alone.assignedStudents, 0);
        expect(alone.unassigned.first.reason, contains('cùng học kỳ trước'));

        await w.addSection(s, w.math, 'M-01', capacity: 1, status: 'OPEN');
        await w.addSection(
          s,
          w.math,
          'M-02',
          capacity: 1,
          slots: const [(day: 4, start: 1, end: 3)],
          status: 'OPEN',
        );
        final together = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(together.assignedEnrollments, 4);
        // Phan lop tung mon: MATH truoc roi ENGL.
        await sections.confirmAutoAssignment(admin, one(w.math));
        final english = await sections.confirmAutoAssignment(
          admin,
          one(w.english),
        );
        expect(english.assignedStudents, 2);
      });

      test('different phases must be resolved before previewing', () async {
        await w.addStudents(s, 2);
        final other = await w.addVersion(s, 'KTDL');
        await w.addItem(s, w.math, version: other, phase: 2);
        await w.addStudents(s, 3, version: other);
        final result = await terms.suggestTermOffering(admin, w.term.id!);
        final math = result.items.firstWhere((i) => i.code == w.math.code);
        expect(math.phaseConflict, isTrue);
        expect(math.teachingPhase, 2);
        expect(math.phaseOptions.map((o) => o.expectedStudents), [2, 3]);

        await expectLater(
          preview([item(w.math)]),
          _appError('PHASE_CONFLICT_UNRESOLVED'),
        );
        final split = await preview([
          item(w.math).copyWith(phaseConfirmed: true),
          item(w.math, phase: 2).copyWith(phaseConfirmed: true),
        ]);
        expect(split.sections.map((r) => r.teachingPhase), [1, 2]);
        expect(
          split.sections.map((r) => r.sectionCode),
          ['${w.math.code}-01', '${w.math.code}-02'],
        );
      });
    });

    test('from an empty term to every student assigned', () async {
      final students = await w.addStudents(s, 6);
      final plan = [
        item(w.math, count: 2, capacity: 4, reserved: 1),
        item(w.lab, count: 2, capacity: 4, reserved: 1, periods: 5),
        item(w.english, count: 2, capacity: 4, reserved: 1),
      ];
      final result = await preview(plan);
      expect(result.committed, isFalse);
      expect(result.issues, isEmpty);
      expect(result.incompleteSections, isEmpty);
      expect(await CourseSection.db.count(s, where: w.ofTerm), 0);
      // Lop thu i cua moi mon o cung luong khong trung gio.
      for (final stream in ['1', '2']) {
        final slots = [
          for (final r in result.sections)
            if (r.planKey.endsWith('-$stream'))
              ...r.timetable.map(timetableSlotDto),
        ];
        _expectNoOverlap(slots);
      }
      _expectNoSharedResource(result.sections);
      expect(
        result.lecturerWorkloads.map((l) => l.lecturerId),
        containsAll([w.seA.id, w.seB.id]),
      );
      expect(
        result.lecturerWorkloads
            .where((l) => l.lecturerId == w.seA.id)
            .single
            .phase1
            .totalPeriods,
        greaterThan(0),
      );

      final created = await sections.createTermSections(
        admin,
        draft(result.sections),
      );
      expect(created.committed, isTrue);
      expect(created.createdSectionIds, hasLength(6));
      final saved = await CourseSectionService.toDtos(
        s,
        await CourseSection.db.find(
          s,
          where: (t) => t.id.inSet(created.createdSectionIds.toSet()),
        ),
      );
      for (final r in result.sections) {
        final row = saved.firstWhere((x) => x.sectionCode == r.sectionCode);
        expect(row.status, 'DRAFT');
        expect(row.lecturerId, r.lecturerId);
        expect(
          row.timetable.map((t) => (t.dayOfWeek, t.startPeriod, t.room)),
          r.timetable.map((t) => (t.dayOfWeek, t.startPeriod, t.room)),
        );
      }

      // Bam tao lan hai: khong tao trung.
      final again = await sections.createTermSections(
        admin,
        draft(result.sections, accept: true),
      );
      expect(again.committed, isFalse);
      expect(
        again.issues.map((i) => i.code),
        contains('SECTION_CODE_EXISTS'),
      );
      expect(await CourseSection.db.count(s, where: w.ofTerm), 6);

      final opened = await sections.openSections(admin, w.term.id!, []);
      expect(opened.opened, hasLength(6));
      expect(opened.skipped, isEmpty);

      // Phan lop ca ky.
      final before = await sections.previewTermAutoAssignment(
        admin,
        w.term.id!,
      );
      expect(before.confirmed, isFalse);
      expect(before.assignedEnrollments, 18);
      expect(before.unassigned, isEmpty);
      expect((await w.reloadTerm(s)).autoAssignmentConfirmedAt, isNull);

      final confirmed = await sections.confirmTermAutoAssignment(
        admin,
        w.term.id!,
      );
      expect(confirmed.confirmed, isTrue);
      expect(confirmed.assignedEnrollments, 18);
      for (final course in confirmed.courses) {
        expect(course.expectedStudents, 6);
        for (final section in course.sections) {
          expect(section.assignedCount, 3);
          expect(section.remainingAutoCapacity, 0);
        }
      }
      for (final student in students) {
        final own = await Enrollment.db.find(
          s,
          where: (t) => t.studentId.equals(student.id!),
        );
        expect(own, hasLength(3));
        expect(
          own.every((e) => e.source == EnrollmentSource.autoAssigned),
          isTrue,
        );
        _expectNoOverlap([
          for (final e in own)
            ...saved
                .firstWhere((x) => x.id == e.sectionId)
                .timetable
                .map(timetableSlotDto),
        ]);
      }

      // Chay lai: chi dem, khong tao trung, khong bao "chua xep".
      final rerun = await sections.confirmTermAutoAssignment(
        admin,
        w.term.id!,
      );
      expect(rerun.assignedEnrollments, 0);
      expect(rerun.alreadyEnrolledEnrollments, 18);
      expect(rerun.unassigned, isEmpty);

      // Trang thai con nguyen khi Admin sua hoc ky.
      final confirmedAt = (await w.reloadTerm(s)).autoAssignmentConfirmedAt;
      expect(confirmedAt, isNotNull);
      await terms.updateTerm(admin, w.termInput());
      expect((await w.reloadTerm(s)).autoAssignmentConfirmedAt, confirmedAt);

      final logs = await AuditLog.db.find(
        s,
        where: (t) =>
            t.action.equals(AuditService.autoAssignmentConfirmed) |
            t.action.equals(AuditService.sectionOpened),
      );
      expect(
        logs.map((l) => l.details),
        containsAll([
          'Mở hàng loạt 6 lớp HK1 2026-2027 (bỏ qua 0)',
          'Phân lớp tự động HK1 2026-2027: xếp 18 lượt; '
              'chưa xếp 0 lượt của 0 sinh viên',
        ]),
      );
    });

    test('only assigning waits for the previous term grades', () async {
      final student = (await w.addStudents(s, 1)).single;
      final open = await w.addSection(s, w.math, 'M-01', status: 'OPEN');
      await w.addResult(s, student, w.extra, 'PASSED', gradeStatus: 'DRAFT');
      final pending = await CourseSection.db.findFirstRow(
        s,
        where: (t) => t.termId.equals(w.past.id!),
      );
      // Ky trong nam giua hai ky khong lam mat dieu kien.
      final gapStart = w.term.startAt.subtract(const Duration(days: 100));
      await AcademicTerm.db.insertRow(
        s,
        w.past.copyWith(
          id: null,
          termName: '${w.key}-gap',
          startAt: gapStart,
          endAt: gapStart.add(const Duration(days: 60)),
        ),
      );
      const code = 'PREVIOUS_GRADES_NOT_FINAL';
      final request = AutoAssignmentRequest(
        termId: w.term.id!,
        courseId: w.math.id!,
        curriculumVersionId: w.version.id!,
        admissionYear: 2026,
        sectionIds: [],
      );
      final batch = CourseSectionBatchInput(
        termId: w.term.id!,
        courseId: w.math.id!,
        teachingPhase: 1,
        lecturerIds: [w.seA.id!],
        count: 1,
        capacity: 40,
        minimumEnrollment: 1,
        reservedSeats: 0,
      );

      // Tao lop khong can cho diem ky truoc.
      await sections.createSection(
        admin,
        w.sectionInput(w.math, 'M-02', day: 3),
      );
      await sections.createSectionsBatch(admin, batch);
      expect(await CourseSection.db.count(s, where: w.ofTerm), 3);
      for (final call in [
        sections.previewAutoAssignment,
        sections.confirmAutoAssignment,
      ]) {
        await expectLater(call(admin, request), _appError(code));
      }
      for (final call in [
        sections.previewTermAutoAssignment,
        sections.confirmTermAutoAssignment,
      ]) {
        await expectLater(call(admin, w.term.id!), _appError(code));
      }
      // Ke hoach chi canh bao so lop co the thieu, chap nhan thi tao duoc.
      final plan = await preview([item(w.english)]);
      expect(plan.issues.single.code, code);
      expect(plan.issues.single.severity, 'WARNING');
      expect(plan.issues.single.message, contains(pending!.sectionCode));
      final warned = await sections.createTermSections(
        admin,
        draft(plan.sections),
      );
      expect(warned.committed, isFalse);
      final created = await sections.createTermSections(
        admin,
        draft(plan.sections, accept: true),
      );
      expect(created.committed, isTrue);
      expect(await CourseSection.db.count(s, where: w.ofTerm), 4);
      // Sua lop da co khong bi chan.
      await sections.updateSection(
        admin,
        w.sectionInput(w.math, 'M-01', status: 'OPEN').copyWith(id: open.id),
      );

      // Giang vien cong bo diem xong thi phan lop duoc.
      final grade = (await Enrollment.db.find(
        s,
        where: (t) => t.sectionId.equals(pending.id!),
      )).single;
      await Enrollment.db.updateRow(
        s,
        grade.copyWith(gradeStatus: 'PUBLISHED', publishedAt: w.past.endAt),
      );

      // Phan lop vao lop chinh thuc co hieu luc ngay, bo qua lop nhap.
      final result = await sections.confirmTermAutoAssignment(
        admin,
        w.term.id!,
      );
      expect(result.assignedEnrollments, 1);
      final enrolled = (await Enrollment.db.find(
        s,
        where: (t) => t.sectionId.equals(open.id!),
      )).single;
      expect(enrolled.status, 'ENROLLED');
      expect(result.skippedSections, hasLength(3));
      for (final skipped in result.skippedSections) {
        expect(skipped.reason, contains('bản nháp'));
      }
    });

    group('lecturers', () {
      test('busy everywhere: section kept in draft but not created', () async {
        await w.setDepartment(s, w.math, w.single);
        // Nguoi duy nhat ban ca tuan.
        await w.addSection(
          s,
          w.english,
          'BUSY',
          lecturer: w.alone,
          slots: [for (var d = 1; d <= 6; d++) (day: d, start: 1, end: 12)],
        );
        final result = await preview([
          item(w.math, lecturerIds: const []),
          item(w.lab, periods: 5),
        ]);
        final math = result.sections.first;
        expect(math.lecturerId, isNull);
        expect(math.lecturerSource, 'NONE');
        expect(math.timetable, isNotEmpty);
        final incomplete = result.incompleteSections.single;
        expect(incomplete.reasonCodes, ['NO_FREE_LECTURER']);
        expect(incomplete.missingLecturer, isTrue);
        expect(incomplete.missingSchedule, isFalse);
        expect(result.skippedPlanKeys, [math.planKey]);

        final options = await sections.getDraftLecturerOptions(
          admin,
          draft(result.sections),
          math.planKey,
        );
        expect(options.options, isEmpty);
        expect(options.busyLecturers.single.conflictSectionCode, 'BUSY');

        final refused = await sections.createTermSections(
          admin,
          draft(result.sections),
        );
        expect(refused.committed, isFalse);
        expect(refused.issues.map((i) => i.code), ['SECTION_SKIPPED']);
        await expectLater(
          sections.createTermSections(admin, draft([math], accept: true)),
          _appError('TERM_PLAN_EMPTY'),
        );
        final created = await sections.createTermSections(
          admin,
          draft(result.sections, accept: true),
        );
        expect(created.committed, isTrue);
        expect(created.createdSectionIds, hasLength(1));
        expect(created.skippedPlanKeys, [math.planKey]);
      });

      test('nobody in the department: NO_ELIGIBLE_LECTURER', () async {
        final empty = await Department.db.insertRow(
          s,
          Department(code: 'ATTT-T', name: 'An toàn thông tin'),
        );
        await w.setDepartment(s, w.math, empty);
        final result = await preview([item(w.math, lecturerIds: const [])]);
        expect(
          result.incompleteSections.single.reasonCodes,
          ['NO_ELIGIBLE_LECTURER'],
        );
      });

      test('options exclude the row itself and flag draft clashes', () async {
        final result = await preview([item(w.math, count: 2)]);
        final [first, second] = result.sections;
        // Hai lop khac luong nen cung gio, khac nguoi.
        expect(first.lecturerId, isNot(second.lecturerId));
        final options = await sections.getDraftLecturerOptions(
          admin,
          draft(result.sections),
          first.planKey,
        );
        expect(options.scheduleKnown, isTrue);
        expect(options.options.single.isCurrent, isTrue);
        expect(options.options.single.weeklyPeriodsBefore, 0);
        expect(options.options.single.weeklyPeriodsAfter, first.weeklyPeriods);
        expect(
          options.busyLecturers.single.conflictSectionCode,
          second.sectionCode,
        );

        // Doi sang nguoi dang ban: bi chan, khong ghi gi.
        final clash = await sections.createTermSections(
          admin,
          draft([first.copyWith(lecturerId: second.lecturerId), second]),
        );
        expect(clash.committed, isFalse);
        expect(
          clash.issues.map((i) => i.code).toSet(),
          {'LECTURER_TIMETABLE_CONFLICT'},
        );
        // Sai bo mon.
        final wrong = await sections.validateTermSections(
          admin,
          draft([first.copyWith(lecturerId: w.alone.id), second]),
        );
        expect(
          wrong.issues.single.code,
          'LECTURER_DEPARTMENT_MISMATCH',
        );
        // Bo trong.
        final blank = await sections.validateTermSections(
          admin,
          draft([first.copyWith(lecturerId: null), second]),
        );
        expect(
          blank.incompleteSections.single.reasonCodes,
          ['LECTURER_NOT_SELECTED'],
        );
      });

      test('manual lecturers are split in turn and never replaced', () async {
        final result = await preview([
          item(w.math, count: 2, lecturerIds: [w.seB.id!]),
        ]);
        expect(
          result.sections.map((r) => r.lecturerId).toSet(),
          {w.seB.id},
        );
        expect(
          result.sections.map((r) => r.lecturerSource).toSet(),
          {'MANUAL'},
        );
        _expectNoSharedResource(result.sections);
        await expectLater(
          preview([
            item(w.math, lecturerIds: [w.alone.id!]),
          ]),
          _appError('LECTURER_DEPARTMENT_MISMATCH'),
        );
      });

      test('no lecturer is chosen for the admin', () async {
        final result = await preview([
          item(w.math, count: 2, lecturerIds: const []),
        ]);
        for (final row in result.sections) {
          expect(row.lecturerId, isNull);
          expect(row.lecturerSource, 'NONE');
          expect(row.timetable, isNotEmpty);
        }
        expect(
          result.incompleteSections.map((i) => i.reasonCodes.single).toSet(),
          {'LECTURER_NOT_SELECTED'},
        );
        expect(result.skippedPlanKeys, hasLength(2));

        // Admin chon tung lop roi moi tao duoc.
        final [first, second] = result.sections;
        final chosen = await sections.validateTermSections(
          admin,
          draft([first.copyWith(lecturerId: w.seB.id), second]),
        );
        expect(chosen.sections.first.lecturerSource, 'MANUAL');
        expect(chosen.skippedPlanKeys, [second.planKey]);
        final created = await sections.createTermSections(
          admin,
          draft(chosen.sections, accept: true),
        );
        expect(created.createdSectionIds, hasLength(1));
      });

      test('automatic schedule off creates sections without slots', () async {
        final result = await preview([
          item(w.math, count: 2),
        ], autoSchedule: false);
        expect(result.sections.every((r) => r.timetable.isEmpty), isTrue);
        expect(result.sections.map((r) => r.lecturerId).toSet(), hasLength(2));
        expect(
          result.incompleteSections.first.reasonCodes,
          ['SCHEDULE_SKIPPED'],
        );
        final options = await sections.getDraftLecturerOptions(
          admin,
          draft(result.sections),
          result.sections.first.planKey,
        );
        expect(options.scheduleKnown, isFalse);
        expect(options.options, hasLength(2));
        final refused = await sections.createTermSections(
          admin,
          draft(result.sections),
        );
        expect(
          refused.issues.map((i) => i.code).toSet(),
          {'SCHEDULE_MISSING'},
        );
        expect(refused.committed, isFalse);
        final created = await sections.createTermSections(
          admin,
          draft(result.sections, accept: true),
        );
        expect(created.committed, isTrue);
        final opened = await sections.openSections(admin, w.term.id!, []);
        expect(opened.opened, isEmpty);
        expect(
          opened.skipped.map((x) => x.reasonCode).toSet(),
          {'SECTION_INCOMPLETE'},
        );
      });
    });

    group('rooms and online sections', () {
      test('no room: draft keeps slots, saved without schedule', () async {
        final result = await preview([item(w.math, capacity: 300)]);
        final row = result.sections.single;
        expect(row.timetable, isNotEmpty);
        expect(row.timetable.every((t) => t.room.isEmpty), isTrue);
        expect(row.lecturerId, isNotNull);
        expect(result.incompleteSections.single.reasonCodes, ['NO_FREE_ROOM']);

        final onsite = await sections.createTermSections(
          admin,
          draft([row], accept: true),
        );
        final id = onsite.createdSectionIds.single;
        expect(
          await TimetableSlot.db.count(
            s,
            where: (t) => t.courseSectionId.equals(id),
          ),
          0,
        );
        await expectLater(
          sections.openSection(admin, id),
          _appError('SECTION_INCOMPLETE'),
        );
      });

      test('switching to online keeps the slots and can open', () async {
        final result = await preview([item(w.math, capacity: 300)]);
        final online = result.sections.single.copyWith(deliveryMode: 'ONLINE');
        final valid = await sections.validateTermSections(
          admin,
          draft([online]),
        );
        expect(valid.issues, isEmpty);
        expect(valid.incompleteSections, isEmpty);
        final created = await sections.createTermSections(
          admin,
          draft([online]),
        );
        final opened = await sections.openSection(
          admin,
          created.createdSectionIds.single,
        );
        expect(opened.status, 'OPEN');
        expect(opened.deliveryMode, 'ONLINE');
        expect(opened.timetable.every((t) => t.room.isEmpty), isTrue);
      });

      test('practice and flagged courses are refused online', () async {
        for (final course in [w.lab, w.extra]) {
          await expectLater(
            preview([item(course, online: 1)]),
            _appError('ONLINE_NOT_ALLOWED'),
          );
          final row = (await preview([item(course)])).sections.single;
          final switched = await sections.createTermSections(
            admin,
            draft([row.copyWith(deliveryMode: 'ONLINE')]),
          );
          expect(switched.committed, isFalse);
          expect(
            switched.issues.map((i) => i.code),
            contains('ONLINE_NOT_ALLOWED'),
          );
          await expectLater(
            sections.createSection(
              admin,
              w.sectionInput(course, 'ON-${course.id}', mode: 'ONLINE'),
            ),
            _appError('ONLINE_NOT_ALLOWED'),
          );
          final raw = await w.addSection(
            s,
            course,
            'RAW-${course.id}',
            mode: 'ONLINE',
            room: '',
          );
          await expectLater(
            sections.openSection(admin, raw.id!),
            _appError('ONLINE_NOT_ALLOWED'),
          );
        }
      });

      test('opening checks the room on all three paths', () async {
        await Room.db.insert(s, [
          Room(code: 'TINY', capacity: 5),
          Room(code: 'OLD', capacity: 100, isActive: false),
        ]);
        for (final (room, code) in [
          ('', 'ROOM_NOT_AVAILABLE'),
          ('NOWHERE', 'ROOM_NOT_AVAILABLE'),
          ('OLD', 'ROOM_NOT_AVAILABLE'),
          ('TINY', 'ROOM_CAPACITY_EXCEEDED'),
        ]) {
          final raw = await w.addSection(
            s,
            w.math,
            'ROOM-$room',
            room: room,
            capacity: 40,
          );
          await expectLater(
            sections.openSection(admin, raw.id!),
            _appError(code),
          );
          final bulk = await sections.openSections(admin, w.term.id!, [
            raw.id!,
          ]);
          expect(bulk.skipped.single.reasonCode, code);
          if (room.isNotEmpty) {
            await expectLater(
              sections.createSection(
                admin,
                w.sectionInput(
                  w.math,
                  'SAVE-$room',
                  room: room,
                  day: 5,
                  status: 'OPEN',
                ),
              ),
              _appError(code),
            );
          }
        }
      });

      test('a room cannot be double booked, also when reformatted', () async {
        await sections.createSection(
          admin,
          w.sectionInput(w.math, 'R-01', room: 'a1 - 101'),
        );
        await expectLater(
          sections.createSection(
            admin,
            w.sectionInput(w.math, 'R-02', room: 'A1-101', by: w.seB),
          ),
          _appError('ROOM_CONFLICT'),
        );
        // Dot khac thi duoc.
        await sections.createSection(
          admin,
          w.sectionInput(w.math, 'R-03', room: 'A1-101', phase: 2),
        );
        // Lop truc tuyen van bi chan khi giang vien trung gio.
        await expectLater(
          sections.createSection(
            admin,
            w.sectionInput(w.math, 'R-04', mode: 'ONLINE'),
          ),
          _appError('LECTURER_TIMETABLE_CONFLICT'),
        );
      });

      test('an old client does not change the delivery mode', () async {
        final online = await sections.createSection(
          admin,
          w.sectionInput(w.math, 'MODE', mode: 'ONLINE'),
        );
        final updated = await sections.updateSection(
          admin,
          w.sectionInput(w.math, 'MODE').copyWith(id: online.id, capacity: 41),
        );
        expect(updated.deliveryMode, 'ONLINE');
        expect(updated.timetable.single.room, isEmpty);
        // Chuyen ve truc tiep thi phai co phong.
        await expectLater(
          sections.updateSection(
            admin,
            w
                .sectionInput(w.math, 'MODE', mode: 'ONSITE', room: ' ')
                .copyWith(id: online.id),
          ),
          _appError('INVALID_ROOM'),
        );
      });

      test('data changed after the preview blocks creation', () async {
        final result = await preview([item(w.math)]);
        final row = result.sections.single;
        final slot = row.timetable.first;
        await w.addSection(
          s,
          w.english,
          'LATE',
          lecturer: w.alone,
          room: slot.room,
          slots: [timetableSlotDto(slot)],
        );
        final blocked = await sections.createTermSections(
          admin,
          draft([row], accept: true),
        );
        expect(blocked.committed, isFalse);
        expect(blocked.issues.single.code, 'ROOM_CONFLICT');
        expect(blocked.issues.single.severity, 'BLOCKING');
        expect(await CourseSection.db.count(s, where: w.ofTerm), 1);
      });

      test('no active room at all stops the automatic schedule', () async {
        await Room.db.updateWhere(
          s,
          columnValues: (t) => [t.isActive(false)],
          where: (t) => t.isActive.equals(true),
        );
        await expectLater(
          preview([item(w.math)]),
          _appError('NO_ACTIVE_ROOM'),
        );
        expect((await preview([item(w.math, online: 1)])).issues, isEmpty);
        expect(await sections.getRooms(admin), isEmpty);
      });

      test('openSections rejects sections of another term', () async {
        await expectLater(
          sections.openSections(admin, w.term.id!, [999999999]),
          _appError('SECTION_NOT_FOUND'),
        );
      });
    });

    group('term auto assignment', () {
      test('reports every reason and counts students once', () async {
        final students = await w.addStudents(s, 3);
        // math: 2 cho; lab: trung gio voi math; english: khong co lop.
        await w.addSection(s, w.math, 'M-01', capacity: 2, status: 'OPEN');
        await w.addSection(
          s,
          w.lab,
          'L-01',
          lecturer: w.seB,
          room: 'A1-102',
          status: 'OPEN',
        );
        await w.addSection(s, w.english, 'E-01', room: 'NOWHERE');
        final result = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(result.totalStudents, 3);
        // Sinh vien 1, 2 vao math (lab trung gio); nguoi 3 het cho math nen
        // vao lab.
        expect(result.assignedEnrollments, 3);
        expect(result.unassignedStudents, 3);
        expect(result.unassignedEnrollments, result.unassigned.length);
        expect(
          result.assignedEnrollments + result.unassignedEnrollments,
          students.length * 3,
        );
        for (final c in result.courses) {
          expect(
            c.assignedStudents +
                c.alreadyEnrolledStudents +
                c.unassignedStudents,
            c.expectedStudents,
          );
        }
        final reasons = {for (final u in result.unassigned) u.reasonCode};
        expect(
          reasons,
          {'NO_SECTION', 'SCHEDULE_CONFLICT', 'NO_AUTO_SEAT'},
        );
        expect(result.skippedSections.single.sectionCode, 'E-01');
        expect(result.unassigned.first.studentName, isNotNull);
      });

      test('respects reserved seats, prerequisites and 28 credits', () async {
        await w.addStudents(s, 2);
        await w.addSection(
          s,
          w.math,
          'M-01',
          capacity: 3,
          reserved: 2,
          status: 'OPEN',
        );
        await Prerequisite.db.insertRow(
          s,
          Prerequisite(
            courseId: w.lab.id!,
            prerequisiteCourseId: w.extra.id!,
          ),
        );
        await Course.db.updateRow(s, w.english.copyWith(credits: 12));
        final heavy = await w.addCourse(s, 'HEAVY', credits: 12);
        final heavier = await w.addCourse(s, 'HEAVY2', credits: 12);
        for (final (i, c) in [w.english, heavy, heavier].indexed) {
          if (c != w.english) await w.addItem(s, c);
          await w.addSection(
            s,
            c,
            'H-$i',
            slots: [(day: 3 + i, start: 1, end: 3)],
            status: 'OPEN',
          );
        }
        final result = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        final reasons = <String, int>{};
        for (final u in result.unassigned) {
          reasons[u.reasonCode] = (reasons[u.reasonCode] ?? 0) + 1;
        }
        expect(reasons['PREREQUISITE_NOT_MET'], 2);
        expect(reasons['CREDIT_LIMIT'], greaterThanOrEqualTo(2));
        final math = result.courses.firstWhere((c) => c.courseId == w.math.id);
        expect(math.sections.single.assignedCount, lessThanOrEqualTo(1));
        expect(math.sections.single.autoAssignmentCapacity, 1);
      });

      /// Lop thu i cua moi mon hoc cung thu, khac gio giua ba mon.
      Future<Map<int, int>> addStreams(int count, {int capacity = 40}) async {
        final streams = <int, int>{};
        for (var i = 1; i <= count; i++) {
          for (final (j, c) in [w.math, w.lab, w.english].indexed) {
            final section = await w.addSection(
              s,
              c,
              '${c.name}-0$i',
              capacity: capacity,
              slots: [(day: 1 + i, start: 1 + 3 * j, end: 3 + 3 * j)],
              status: 'OPEN',
            );
            streams[section.id!] = i;
          }
        }
        return streams;
      }

      Future<List<Enrollment>> enrollmentsOf(Student student) =>
          Enrollment.db.find(
            s,
            where: (t) =>
                t.studentId.equals(student.id!) & t.status.equals('ENROLLED'),
          );

      test('every student of a group has the same classes', () async {
        final students = await w.addStudents(s, 7);
        final streams = await addStreams(3, capacity: 4);
        // Sinh vien thu 3 chua dat mon hoc truoc cua LAB.
        for (final student in students) {
          if (student != students[2]) {
            await w.addResult(s, student, w.extra, 'PASSED');
          }
        }
        await Prerequisite.db.insertRow(
          s,
          Prerequisite(
            courseId: w.lab.id!,
            prerequisiteCourseId: w.extra.id!,
          ),
        );
        final result = await sections.confirmTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(result.assignedEnrollments, 20);
        expect(
          result.unassigned.map((u) => (u.studentId, u.reasonCode)),
          [(students[2].id, 'PREREQUISITE_NOT_MET')],
        );
        // 7 nguoi, moi lop 4 cho: hai nhom theo thu tu ma sinh vien.
        final groups = <int>[];
        for (final (i, student) in students.indexed) {
          final own = await enrollmentsOf(student);
          expect(own, hasLength(i == 2 ? 2 : 3));
          groups.add({for (final e in own) streams[e.sectionId]!}.single);
        }
        expect(groups, [1, 1, 1, 1, 2, 2, 2]);
      });

      test('a small cohort is kept in one group', () async {
        final first = await w.addStudents(s, 6);
        final other = await w.addVersion(s, 'KTDL');
        for (final c in [w.math, w.lab, w.english]) {
          await w.addItem(s, c, version: other);
        }
        final second = await w.addStudents(s, 3, version: other);
        final streams = await addStreams(3, capacity: 5);
        await sections.confirmTermAutoAssignment(admin, w.term.id!);
        Future<Set<int>> streamsOf(List<Student> students) async => {
          for (final student in students)
            for (final e in await enrollmentsOf(student)) streams[e.sectionId]!,
        };
        expect(await streamsOf(first), {1, 2});
        expect(await streamsOf(second), {3});
      });

      test('a later run keeps the groups, also course by course', () async {
        final students = await w.addStudents(s, 6);
        final streams = <int, int>{};
        Future<void> open(Course c, int i, int start) async {
          final section = await w.addSection(
            s,
            c,
            '${c.name}-0$i',
            capacity: 3,
            slots: [(day: 1 + i, start: start, end: start + 2)],
            status: 'OPEN',
          );
          streams[section.id!] = i;
        }

        for (final i in [1, 2]) {
          await open(w.math, i, 1);
        }
        await sections.confirmTermAutoAssignment(admin, w.term.id!);
        for (final i in [1, 2]) {
          await open(w.lab, i, 4);
        }
        final again = await sections.confirmTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(again.assignedEnrollments, 6);
        for (final i in [1, 2]) {
          await open(w.english, i, 7);
        }
        final english = await sections.confirmAutoAssignment(
          admin,
          AutoAssignmentRequest(
            termId: w.term.id!,
            courseId: w.english.id!,
            curriculumVersionId: w.version.id!,
            admissionYear: 2026,
            sectionIds: [],
          ),
        );
        expect(english.assignedStudents, 6);
        for (final student in students) {
          final own = await enrollmentsOf(student);
          expect(own, hasLength(3));
          expect({for (final e in own) streams[e.sectionId]}, hasLength(1));
        }
      });

      test('a clash inside the timetable is reported for the whole group, '
          'nobody gets a mixed timetable', () async {
        await w.addStudents(s, 4);
        // LAB trung gio voi MATH; ENGL xep duoc.
        await w.addSection(s, w.math, 'M-01', status: 'OPEN');
        await w.addSection(
          s,
          w.lab,
          'L-01',
          lecturer: w.seB,
          room: 'A1-102',
          status: 'OPEN',
        );
        await w.addSection(
          s,
          w.english,
          'E-01',
          slots: const [(day: 4, start: 1, end: 3)],
          status: 'OPEN',
        );
        final result = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(result.assignedEnrollments, 8);
        expect(
          {for (final u in result.unassigned) (u.courseId, u.reasonCode)},
          hasLength(1),
        );
        expect(result.unassigned.first.reasonCode, 'SCHEDULE_CONFLICT');
      });

      test('the graduation thesis needs the project and 125 credits', () async {
        final project = await w.addCourse(s, 'TLCN', credits: 5);
        final thesis = await w.addCourse(s, 'KLTN', credits: 10);
        final bulk = await w.addCourse(s, 'BULK', credits: 120);
        await Course.db.updateRow(
          s,
          project.copyWith(name: 'Tiểu luận chuyên ngành CNPM'),
        );
        await Course.db.updateRow(
          s,
          thesis.copyWith(name: 'Khóa luận tốt nghiệp'),
        );
        for (final c in [project, thesis, bulk]) {
          await w.addItem(s, c);
        }
        final students = await w.addStudents(s, 3);
        // 1: du ca hai; 2: thieu tieu luan; 3: chi co 5 tin chi.
        await w.addResult(s, students[0], project, 'PASSED');
        await w.addResult(s, students[0], bulk, 'PASSED');
        await w.addResult(s, students[1], bulk, 'PASSED');
        await w.addResult(s, students[2], project, 'PASSED');
        await w.addSection(s, thesis, 'KL-01', status: 'OPEN');
        final result = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        final row = result.courses.firstWhere((c) => c.courseId == thesis.id);
        expect(row.assignedStudents, 1);
        final reasons = {
          for (final u in result.unassigned)
            if (u.courseId == thesis.id) u.studentId: u,
        };
        expect(reasons.keys, {students[1].id, students[2].id});
        expect(
          reasons.values.map((u) => u.reasonCode).toSet(),
          {'PREREQUISITE_NOT_MET'},
        );
        expect(
          reasons[students[1].id]!.reason,
          allOf(contains('tiểu luận chuyên ngành'), contains('120/125')),
        );
        expect(
          reasons[students[2].id]!.reason,
          allOf(contains('5/125'), isNot(contains('tiểu luận'))),
        );
        final suggestion = await terms.suggestTermOffering(admin, w.term.id!);
        expect(
          suggestion.items
              .firstWhere((i) => i.courseId == thesis.id)
              .expectedStudents,
          1,
        );
        final single = await sections.previewAutoAssignment(
          admin,
          AutoAssignmentRequest(
            termId: w.term.id!,
            courseId: thesis.id!,
            curriculumVersionId: w.version.id!,
            admissionYear: 2026,
            sectionIds: [],
          ),
        );
        expect(single.assignments.single.studentId, students[0].id);
      });

      test('does not assign a retake and closes when round 1 opens', () async {
        final older = await w.addStudents(s, 1, year: 2025);
        await w.addResult(s, older.single, w.math, 'FAILED');
        await w.addSection(s, w.math, 'M-01', status: 'OPEN');
        final result = await sections.confirmTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(result.assignedEnrollments, 0);
        // Xac nhan khong co luot moi van tinh la da xac nhan.
        expect((await w.reloadTerm(s)).autoAssignmentConfirmedAt, isNotNull);

        await AcademicTerm.db.updateRow(
          s,
          w.term.copyWith(
            round1SeniorStartAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            ),
          ),
        );
        await expectLater(
          sections.confirmTermAutoAssignment(admin, w.term.id!),
          _appError('AUTO_ASSIGNMENT_CLOSED'),
        );
        expect((await w.reloadTerm(s)).autoAssignmentConfirmedAt, isNull);
        await sections.previewTermAutoAssignment(admin, w.term.id!);
      });

      test('one-course API picks semester and sections itself', () async {
        await w.addStudents(s, 2);
        await w.addSection(s, w.math, 'M-01', status: 'OPEN');
        await w.addSection(s, w.math, 'M-02', slots: const []);
        await w.addSection(s, w.math, 'M-03', room: 'NOWHERE');
        final request = AutoAssignmentRequest(
          termId: w.term.id!,
          courseId: w.math.id!,
          curriculumVersionId: w.version.id!,
          admissionYear: 2026,
          sectionIds: [],
        );
        final result = await sections.confirmAutoAssignment(admin, request);
        expect(result.assignedStudents, 2);
        expect(
          result.skippedSections.map((x) => x.sectionCode).toSet(),
          {'M-02', 'M-03'},
        );
        expect((await w.reloadTerm(s)).autoAssignmentConfirmedAt, isNull);
        await expectLater(
          sections.previewAutoAssignment(
            admin,
            request.copyWith(plannedSemester: 3),
          ),
          _appError('INVALID_AUTO_ASSIGNMENT_REQUEST'),
        );
      });
    });

    group('who is assigned automatically (R2, R3, R8)', () {
      AutoAssignmentRequest requestFor(Course course) => AutoAssignmentRequest(
        termId: w.term.id!,
        courseId: course.id!,
        curriculumVersionId: w.version.id!,
        admissionYear: 2026,
        sectionIds: [],
      );

      Future<int> expectedIn(Course course) async =>
          (await terms.suggestTermOffering(admin, w.term.id!)).items
              .where((i) => i.courseId == course.id)
              .firstOrNull
              ?.expectedStudents ??
          0;

      Future<Set<int>> enrolledIn(CourseSection section) async => {
        for (final e in await Enrollment.db.find(
          s,
          where: (t) => t.sectionId.equals(section.id!),
        ))
          e.studentId,
      };

      test('a failed course of the current planned semester is a retake in '
          'all three flows', () async {
        // Tat ca deu la K26, math van thuoc hoc ky ke hoach hien tai.
        final [fresh, passed, failed, recovered, newcomer, cancelled] = await w
            .addStudents(s, 6);
        await w.addResult(s, passed, w.math, 'PASSED');
        await w.addResult(s, failed, w.math, 'FAILED');
        await w.addResult(s, recovered, w.math, 'FAILED');
        await w.addResult(s, recovered, w.math, 'PASSED');
        // Luot hoc da huy khong phai ket qua chinh thuc.
        await w.addResult(s, cancelled, w.math, 'FAILED', status: 'CANCELLED');
        final firstTimers = {fresh.id, newcomer.id, cancelled.id};

        // 1. Goi y mo lop.
        expect(await expectedIn(w.math), 3);
        expect(await expectedIn(w.english), 6);

        final math = await w.addSection(s, w.math, 'M-01', status: 'OPEN');
        final english = await w.addSection(
          s,
          w.english,
          'E-01',
          slots: const [(day: 3, start: 1, end: 3)],
          status: 'OPEN',
        );

        // 2. Phan lop tung mon.
        final one = await sections.previewAutoAssignment(
          admin,
          requestFor(w.math),
        );
        expect(one.totalStudents, 6);
        expect(one.eligibleStudents, 3);
        expect({for (final a in one.assignments) a.studentId}, firstTimers);
        final reasons = {
          for (final u in one.unassigned) u.studentId: u.reason,
        };
        expect(reasons, {
          passed.id: 'Sinh viên đã học đạt môn này.',
          recovered.id: 'Sinh viên đã học đạt môn này.',
          failed.id: 'Sinh viên thuộc diện học lại môn này, cần tự đăng ký.',
        });

        // 3. Phan lop ca ky: xem truoc va xac nhan xet cung sinh vien.
        final before = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        final after = await sections.confirmTermAutoAssignment(
          admin,
          w.term.id!,
        );
        for (final result in [before, after]) {
          final row = result.courses.firstWhere(
            (c) => c.courseId == w.math.id,
          );
          expect(row.expectedStudents, 3);
          expect(row.assignedStudents, 3);
          expect(
            result.unassigned.where((u) => u.courseId == w.math.id),
            isEmpty,
          );
        }
        expect(await enrolledIn(math), firstTimers);
        // Hoc lai mot mon khong lam mat cac mon khac cua sinh vien.
        expect(await enrolledIn(english), contains(failed.id));
      });

      test(
        'one-course confirmation skips the retake like the preview',
        () async {
          final [fresh, failed] = await w.addStudents(s, 2);
          await w.addResult(s, failed, w.math, 'FAILED');
          final math = await w.addSection(s, w.math, 'M-01', status: 'OPEN');
          final request = requestFor(w.math);
          final before = await sections.previewAutoAssignment(admin, request);
          final after = await sections.confirmAutoAssignment(admin, request);
          expect(
            after.assignments.map((a) => a.studentId),
            before.assignments.map((a) => a.studentId),
          );
          expect(
            after.unassigned.map((u) => (u.studentId, u.reason)),
            before.unassigned.map((u) => (u.studentId, u.reason)),
          );
          expect(await enrolledIn(math), {fresh.id});
        },
      );

      test('a course needed only by retakes has no planned demand', () async {
        final [failed] = await w.addStudents(s, 1);
        await w.addResult(s, failed, w.math, 'FAILED');
        final result = await terms.suggestTermOffering(admin, w.term.id!);
        final math = result.items.firstWhere((i) => i.courseId == w.math.id);
        expect(math.expectedStudents, 0);
        expect(math.cohorts, isEmpty);
      });

      test('courses that are elective, unscheduled or outside the degree are '
          'refused in all three flows', () async {
        await w.addStudents(s, 2);
        final cases = [
          (
            await w.addCourse(s, 'ELEC'),
            (CurriculumItem i) => i.copyWith(isRequired: false),
            'Không tự động phân lớp môn tự chọn.',
          ),
          (
            await w.addCourse(s, 'NOSC'),
            (CurriculumItem i) => i.copyWith(isScheduled: false),
            'Môn không xếp lịch học nên không phân lớp tự động.',
          ),
          (
            await w.addCourse(s, 'NODG'),
            (CurriculumItem i) => i.copyWith(countsTowardDegree: false),
            'Môn không tính vào tốt nghiệp nên không phân lớp tự động.',
          ),
        ];
        for (final (course, change, reason) in cases) {
          await w.addItem(s, course);
          final item = (await CurriculumItem.db.findFirstRow(
            s,
            where: (t) => t.courseId.equals(course.id!),
          ))!;
          await CurriculumItem.db.updateRow(s, change(item));
          await w.addSection(s, course, 'S-${course.id}', status: 'OPEN');
          final one = await sections.previewAutoAssignment(
            admin,
            requestFor(course),
          );
          expect(one.eligibleStudents, 0);
          expect({for (final u in one.unassigned) u.reason}, {reason});
          expect(await expectedIn(course), 0);
        }
        final whole = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        final ids = {for (final (course, _, _) in cases) course.id};
        expect(whole.courses.where((c) => ids.contains(c.courseId)), isEmpty);
      });

      test('a specialization course only takes its own students', () async {
        Future<Specialization> specialization(String code) =>
            Specialization.db.insertRow(
              s,
              Specialization(
                curriculumVersionId: w.version.id!,
                code: code,
                name: code,
                startSemester: 1,
              ),
            );
        final own = await specialization('CNPM');
        final other = await specialization('HTTT');
        final group = await CurriculumGroup.db.insertRow(
          s,
          CurriculumGroup(
            curriculumVersionId: w.version.id!,
            groupCode: 'SPEC',
            groupName: 'Chuyên ngành',
            groupOrder: 1,
            specializationId: own.id,
          ),
        );
        final course = await w.addCourse(s, 'SPEC');
        await w.addItem(s, course);
        final item = (await CurriculumItem.db.findFirstRow(
          s,
          where: (t) => t.courseId.equals(course.id!),
        ))!;
        await CurriculumItem.db.updateRow(s, item.copyWith(groupId: group.id));
        final [inside, outside, undecided] = await w.addStudents(s, 3);
        await Student.db.updateRow(
          s,
          inside.copyWith(specializationId: own.id),
        );
        await Student.db.updateRow(
          s,
          outside.copyWith(specializationId: other.id),
        );
        final section = await w.addSection(s, course, 'S-01', status: 'OPEN');

        expect(await expectedIn(course), 1);
        final whole = await sections.previewTermAutoAssignment(
          admin,
          w.term.id!,
        );
        expect(
          whole.courses
              .firstWhere((c) => c.courseId == course.id)
              .expectedStudents,
          1,
        );
        final one = await sections.confirmAutoAssignment(
          admin,
          requestFor(course),
        );
        expect(
          {for (final u in one.unassigned) u.studentId: u.reason},
          {
            for (final x in [outside, undecided])
              x.id: 'Môn không thuộc chuyên ngành của sinh viên.',
          },
        );
        expect(await enrolledIn(section), {inside.id});
      });
    });

    test('updating a course without onlineAllowed keeps the flag', () async {
      final courses = CourseEndpoint();
      final dto = await courses.getCourseById(admin, w.extra.id!);
      expect(dto.onlineAllowed, isFalse);
      final kept = await courses.updateCourse(
        admin,
        dto.copyWith(name: 'Tên mới', onlineAllowed: null),
      );
      expect(kept.onlineAllowed, isFalse);
      final allowed = await courses.updateCourse(
        admin,
        kept.copyWith(onlineAllowed: true),
      );
      expect(allowed.onlineAllowed, isTrue);
    });

    test('every new endpoint requires an admin', () async {
      final student = (await w.addStudents(s, 1)).single;
      final session = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              student.studentCode,
              <Scope>{},
            ),
          )
          .build();
      final id = w.term.id!;
      final empty = draft([]);
      for (final call in <Future<Object?> Function()>[
        () => terms.suggestTermOffering(session, id),
        () => sections.getRooms(session),
        () => sections.openSections(session, id, []),
        () => sections.previewTermAutoAssignment(session, id),
        () => sections.confirmTermAutoAssignment(session, id),
        () => sections.validateTermSections(session, empty),
        () => sections.createTermSections(session, empty),
        () => sections.getDraftLecturerOptions(session, empty, 'x'),
        () => sections.previewTermSections(
          session,
          TermSectionPlanInput(termId: id, items: []),
        ),
      ]) {
        await expectLater(call(), _appError('FORBIDDEN'));
      }
    });
  });

  // Can nhieu ket noi that de khoa dong co tac dung.
  withServerpod('Term planning concurrency', (builder, _) {
    Future<String> attempt(Future<void> Function() action) async {
      try {
        await action();
        return 'OK';
      } on AppException catch (e) {
        return e.code;
      }
    }

    test('two drafts in one room: only the first one opens', () async {
      final s = builder.build();
      final w = await _World.create(s);
      final (a, b) = (builder.build(), builder.build());
      try {
        final one = await w.addSection(s, w.math, 'C-01');
        final two = await w.addSection(s, w.math, 'C-02', lecturer: w.seB);
        final results = await Future.wait([
          attempt(() => CourseSectionService.changeStatus(a, one.id!, 'OPEN')),
          attempt(
            () =>
                CourseSectionService.openSections(b, w.term.id!, [
                  two.id!,
                ]).then((r) {
                  if (r.skipped.isNotEmpty) {
                    throw AppException(
                      code: r.skipped.single.reasonCode,
                      message: '',
                    );
                  }
                }),
          ),
        ]);
        expect(results, unorderedEquals(['OK', 'ROOM_CONFLICT']));
      } finally {
        await a.close();
        await b.close();
        await w.cleanup(s);
      }
    });

    test('registering during the confirmation never overfills', () async {
      final s = builder.build();
      final w = await _World.create(s);
      final (a, b) = (builder.build(), builder.build());
      try {
        // Hoc vuot tu dang ky vao cho cuoi trong luc Admin xac nhan. Dot
        // dang ky mo cho nam 1 truoc nam 3+ la du lieu rieng cua test nay.
        final planned = (await w.addStudents(s, 1)).single;
        final other = (await w.addStudents(s, 1, year: 2025)).single;
        final now = DateTime.now().toUtc();
        await AcademicTerm.db.updateRow(
          s,
          w.term.copyWith(
            round1JuniorStartAt: now.subtract(const Duration(days: 1)),
          ),
        );
        final last = await w.addSection(
          s,
          w.math,
          'C-01',
          capacity: 1,
          status: 'OPEN',
        );
        final results = await Future.wait([
          attempt(
            () => TermAutoAssignmentService.confirm(a, w.term.id!),
          ),
          attempt(
            () => StudentRegistrationService.register(b, other.id!, last.id!),
          ),
        ]);
        expect(results.first, 'OK');
        expect(results.last, isIn(['OK', 'SECTION_FULL']));
        final enrolled = await Enrollment.db.find(
          s,
          where: (t) => t.sectionId.equals(last.id!),
        );
        expect(enrolled, hasLength(1));
        expect({planned.id, other.id}, contains(enrolled.single.studentId));
      } finally {
        await a.close();
        await b.close();
        await w.cleanup(s);
      }
    });
  }, rollbackDatabase: RollbackDatabase.disabled);
}

void _expectNoOverlap(List<WeeklySlot> slots) {
  for (var i = 0; i < slots.length; i++) {
    for (var j = i + 1; j < slots.length; j++) {
      expect(weeklySlotsOverlap(slots[i], slots[j]), isFalse);
    }
  }
}

/// Khong hai lop nao cung phong hoac cung giang vien vao mot gio.
void _expectNoSharedResource(List<PlannedSectionDto> rows) {
  final rooms = <String, List<WeeklySlot>>{};
  final lecturers = <int, List<WeeklySlot>>{};
  for (final r in rows) {
    for (final t in r.timetable) {
      final slot = timetableSlotDto(t);
      rooms.putIfAbsent('${r.teachingPhase}-${t.room}', () => []).add(slot);
      lecturers
          .putIfAbsent(r.lecturerId! * 10 + r.teachingPhase, () => [])
          .add(slot);
    }
  }
  rooms.values.forEach(_expectNoOverlap);
  lecturers.values.forEach(_expectNoOverlap);
}

/// Mot CTDT hieu luc 2023 voi ba mon hoc ky 1: math (ly thuyet), lab (co thuc
/// hanh), english; mon extra khong thuoc CTDT va chi duoc hoc truc tiep.
class _World {
  late final String key;
  late final String adminAuthId;
  late final Department department;
  late final Department single;
  late final Lecturer seA;
  late final Lecturer seB;

  /// Nguoi duy nhat cua bo mon [single].
  late final Lecturer alone;
  late final Curriculum curriculum;
  late final CurriculumVersion version;
  late final Course math;
  late final Course lab;
  late final Course english;
  late final Course extra;
  late final AcademicTerm term;
  late final AcademicTerm past;
  var _students = 0;

  WhereExpressionBuilder<CourseSectionTable> get ofTerm =>
      (t) => t.termId.equals(term.id!);

  static Future<_World> create(Session s) async {
    final w = _World()
      ..key = 'TP${DateTime.now().microsecondsSinceEpoch}'
      ..adminAuthId = 'admin-${DateTime.now().microsecondsSinceEpoch}';
    await w._account(s, w.adminAuthId, AccountRole.admin);
    w.department = await Department.db.insertRow(
      s,
      Department(code: '${w.key}-A', name: 'Công nghệ phần mềm'),
    );
    w.single = await Department.db.insertRow(
      s,
      Department(code: '${w.key}-B', name: 'Hệ thống thông tin'),
    );
    w.seA = await w._lecturer(s, 'GV1', w.department);
    w.seB = await w._lecturer(s, 'GV2', w.department);
    w.alone = await w._lecturer(s, 'GV3', w.single);
    w.curriculum = await Curriculum.db.insertRow(
      s,
      Curriculum(
        code: '${w.key}-CNTT',
        name: 'CNTT',
        majorCode: 'IT',
        status: 'ACTIVE',
      ),
    );
    w.version = await w._version(s, w.curriculum);
    final now = DateTime.now().toUtc();
    AcademicTerm term(String name, DateTime start, String status) =>
        AcademicTerm(
          academicYear: '2026-2027',
          termName: name,
          status: status,
          maxCreditsPerTerm: 28,
          startAt: start,
          endAt: start.add(const Duration(days: 150)),
          phase1StartAt: start,
          phase1EndAt: start.add(const Duration(days: 70)),
          phase2StartAt: start.add(const Duration(days: 71)),
          phase2EndAt: start.add(const Duration(days: 141)),
          round1SeniorStartAt: now.add(const Duration(days: 10)),
          round1JuniorStartAt: now.add(const Duration(days: 11)),
          round1EndAt: now.add(const Duration(days: 20)),
          round2SeniorStartAt: now.add(const Duration(days: 21)),
          round2JuniorStartAt: now.add(const Duration(days: 22)),
          round2EndAt: now.add(const Duration(days: 25)),
        );
    w.term = await AcademicTerm.db.insertRow(
      s,
      term('HK1', now.add(const Duration(days: 30)), 'PLANNED'),
    );
    w.past = await AcademicTerm.db.insertRow(
      s,
      term(
        '${w.key}-past',
        now.subtract(const Duration(days: 400)),
        'COMPLETED',
      ),
    );
    w.math = await w.addCourse(s, 'MATH');
    w.lab = await w.addCourse(s, 'LAB');
    w.english = await w.addCourse(s, 'ENGL');
    w.extra = await w.addCourse(s, 'XTRA', onlineAllowed: false);
    await w.addItem(s, w.math);
    await w.addItem(s, w.lab, practiceCredits: 1);
    await w.addItem(s, w.english);
    await Room.db.insert(s, [
      Room(code: 'A1-101', capacity: 60),
      Room(code: 'A1-102', capacity: 60),
      Room(code: 'A1-103', capacity: 60),
    ]);
    return w;
  }

  Future<UserAccount> _account(Session s, String id, AccountRole role) =>
      UserAccount.db.insertRow(
        s,
        UserAccount(
          authUserId: id,
          schoolEmail: '${id.toLowerCase()}@example.edu.vn',
          name: 'Người dùng $id',
          role: role,
          status: AccountStatus.active,
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
        ),
      );

  Future<Lecturer> _lecturer(Session s, String code, Department d) async {
    final account = await _account(s, '$key-$code', AccountRole.lecturer);
    return Lecturer.db.insertRow(
      s,
      Lecturer(
        userAccountId: account.id!,
        lecturerCode: '$key-$code',
        teachingStatus: LecturerStatus.active,
        departmentId: d.id,
      ),
    );
  }

  Future<CurriculumVersion> _version(Session s, Curriculum c) =>
      CurriculumVersion.db.insertRow(
        s,
        CurriculumVersion(
          curriculumId: c.id!,
          versionCode: c.code,
          effectiveYear: 2023,
          status: 'PUBLISHED',
        ),
      );

  Future<CurriculumVersion> addVersion(Session s, String code) async =>
      _version(
        s,
        await Curriculum.db.insertRow(
          s,
          Curriculum(
            code: '$key-$code',
            name: code,
            majorCode: 'IT',
            status: 'ACTIVE',
          ),
        ),
      );

  /// Mon moi, thuoc [department] va da chon mo trong hoc ky.
  Future<Course> addCourse(
    Session s,
    String code, {
    int credits = 3,
    bool onlineAllowed = true,
  }) async {
    final course = await Course.db.insertRow(
      s,
      Course(
        code: '$code${key.substring(key.length - 8)}',
        name: code,
        credits: credits,
        isActive: true,
        onlineAllowed: onlineAllowed,
      ),
    );
    await CourseDepartment.db.insertRow(
      s,
      CourseDepartment(courseId: course.id!, departmentId: department.id!),
    );
    await AcademicTermCourse.db.insertRow(
      s,
      AcademicTermCourse(termId: term.id!, courseId: course.id!),
    );
    return course;
  }

  Future<void> setDepartment(Session s, Course c, Department d) async {
    await CourseDepartment.db.deleteWhere(
      s,
      where: (t) => t.courseId.equals(c.id!),
    );
    await CourseDepartment.db.insertRow(
      s,
      CourseDepartment(courseId: c.id!, departmentId: d.id!),
    );
  }

  Future<void> addItem(
    Session s,
    Course course, {
    CurriculumVersion? version,
    int phase = 1,
    int practiceCredits = 0,
  }) => CurriculumItem.db.insertRow(
    s,
    CurriculumItem(
      curriculumVersionId: (version ?? this.version).id!,
      courseId: course.id!,
      semester: 1,
      isRequired: true,
      credits: course.credits,
      practiceCredits: practiceCredits,
      teachingPhase: phase,
    ),
  );

  Future<List<Student>> addStudents(
    Session s,
    int count, {
    int year = 2026,
    String status = 'STUDYING',
    CurriculumVersion? version,
  }) async => [
    for (var i = 0; i < count; i++) await _student(s, year, status, version),
  ];

  Future<Student> _student(
    Session s,
    int year,
    String status,
    CurriculumVersion? version,
  ) async {
    final code = '$key-S${++_students}';
    final account = await _account(s, code, AccountRole.student);
    return Student.db.insertRow(
      s,
      Student(
        userAccountId: account.id!,
        studentCode: code,
        curriculumVersionId: (version ?? this.version).id,
        academicStatus: status,
        admissionYear: year,
      ),
    );
  }

  Future<CourseSection> addSection(
    Session s,
    Course course,
    String code, {
    int phase = 1,
    int capacity = 40,
    int reserved = 0,
    String status = 'DRAFT',
    String mode = 'ONSITE',
    String room = 'A1-101',
    Lecturer? lecturer,
    AcademicTerm? inTerm,
    List<WeeklySlot> slots = const [(day: 2, start: 1, end: 3)],
  }) async {
    final section = await CourseSection.db.insertRow(
      s,
      CourseSection(
        courseId: course.id!,
        termId: (inTerm ?? term).id!,
        teachingPhase: phase,
        lecturerId: (lecturer ?? seA).id!,
        sectionCode: code,
        capacity: capacity,
        minimumEnrollment: 1,
        reservedSeats: reserved,
        deliveryMode: mode,
        status: status,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    if (slots.isNotEmpty) {
      await TimetableSlot.db.insert(s, [
        for (final slot in slots)
          TimetableSlot(
            courseSectionId: section.id!,
            dayOfWeek: slot.day,
            startPeriod: slot.start,
            endPeriod: slot.end,
            room: room,
          ),
      ]);
    }
    return section;
  }

  Future<void> addResult(
    Session s,
    Student student,
    Course course,
    String result, {
    String gradeStatus = 'PUBLISHED',
    String status = 'COMPLETED',
  }) async {
    final section = await addSection(
      s,
      course,
      'PAST-${student.id}-${course.id}-$result',
      inTerm: past,
      status: 'COMPLETED',
      slots: const [],
    );
    await Enrollment.db.insertRow(
      s,
      Enrollment(
        studentId: student.id!,
        sectionId: section.id!,
        enrollmentType: 'REGULAR',
        status: status,
        registrationOrigin: RegistrationOrigin.initial,
        registeredAt: past.startAt,
        score: result == 'PASSED' ? 8 : 3,
        gradeStatus: gradeStatus,
        resultStatus: result,
        publishedAt: gradeStatus == 'PUBLISHED' ? past.endAt : null,
      ),
    );
  }

  CourseSectionInput sectionInput(
    Course course,
    String code, {
    int day = 2,
    int phase = 1,
    String? mode,
    String room = 'A1-101',
    String status = 'DRAFT',
    Lecturer? by,
  }) => CourseSectionInput(
    courseId: course.id!,
    termId: term.id!,
    teachingPhase: phase,
    lecturerId: (by ?? seA).id!,
    sectionCode: code,
    capacity: 40,
    minimumEnrollment: 1,
    reservedSeats: 0,
    status: status,
    deliveryMode: mode,
    timetable: [
      TimetableSlotDto(
        dayOfWeek: day,
        startPeriod: 1,
        endPeriod: 3,
        room: room,
      ),
    ],
  );

  AcademicTermInput termInput() => AcademicTermInput(
    id: term.id,
    academicYear: term.academicYear,
    termName: term.termName,
    status: 'ACTIVE',
    maxCreditsPerTerm: 28,
    startAt: term.startAt,
    endAt: term.endAt,
    phase1StartAt: term.phase1StartAt!,
    phase1EndAt: term.phase1EndAt!,
    phase2StartAt: term.phase2StartAt!,
    phase2EndAt: term.phase2EndAt!,
    round1SeniorStartAt: term.round1SeniorStartAt!,
    round1JuniorStartAt: term.round1JuniorStartAt!,
    round1EndAt: term.round1EndAt!,
    round2SeniorStartAt: term.round2SeniorStartAt!,
    round2JuniorStartAt: term.round2JuniorStartAt!,
    round2EndAt: term.round2EndAt!,
  );

  Future<AcademicTerm> reloadTerm(Session s) async =>
      (await AcademicTerm.db.findById(s, term.id!))!;

  /// Xoa du lieu da commit (chi dung cho nhom test tat rollback).
  Future<void> cleanup(Session s) async {
    final prefix = '$key%';
    for (final sql in [
      'DELETE FROM app_enrollment WHERE "sectionId" IN (SELECT id FROM '
          'app_course_section WHERE "termId" IN (@term, @past))',
      'DELETE FROM app_timetable_slot WHERE "courseSectionId" IN (SELECT id '
          'FROM app_course_section WHERE "termId" IN (@term, @past))',
      'DELETE FROM app_course_section WHERE "termId" IN (@term, @past)',
      'DELETE FROM app_academic_term_course WHERE "termId" IN (@term, @past)',
      'DELETE FROM app_academic_term WHERE id IN (@term, @past)',
      'DELETE FROM app_student WHERE "studentCode" LIKE @prefix',
      'DELETE FROM app_curriculum_item WHERE "curriculumVersionId" = @version',
      'DELETE FROM app_curriculum_version WHERE id = @version',
      'DELETE FROM app_curriculum WHERE id = @curriculum',
      'DELETE FROM app_course WHERE id IN (@math, @lab, @english, @extra)',
      'DELETE FROM app_lecturer WHERE "lecturerCode" LIKE @prefix',
      'DELETE FROM app_department WHERE code LIKE @prefix',
      'DELETE FROM app_user_account WHERE "authUserId" LIKE @prefix '
          'OR "authUserId" = @admin',
      "DELETE FROM app_room WHERE code IN ('A1-101', 'A1-102', 'A1-103')",
    ]) {
      final all = {
        'term': term.id!,
        'past': past.id!,
        'prefix': prefix,
        'version': version.id!,
        'curriculum': curriculum.id!,
        'math': math.id!,
        'lab': lab.id!,
        'english': english.id!,
        'extra': extra.id!,
        'admin': adminAuthId,
      };
      await s.db.unsafeExecute(
        sql,
        parameters: QueryParameters.named({
          for (final MapEntry(:key, :value) in all.entries)
            if (RegExp('@$key\\b').hasMatch(sql)) key: value,
        }),
      );
    }
  }
}

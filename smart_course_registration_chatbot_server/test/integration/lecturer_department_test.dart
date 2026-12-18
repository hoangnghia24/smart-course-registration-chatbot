import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/department_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/lecturer_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/audit_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Lecturer department rule', (sessionBuilder, endpoints) {
    late Session setup;
    late Session admin;
    late CourseSectionEndpoint sections;
    late DepartmentEndpoint departments;
    late Department cnpm;
    late Department ttnt;
    late Lecturer seA; // CNPM
    late Lecturer seB; // CNPM
    late Lecturer ai; // TTNT
    late Lecturer none; // chua co bo mon
    late Course testing; // CNPM
    late Course mobile; // CNPM + TTNT
    late Course general; // khong gan bo mon
    late AcademicTerm term;

    Matcher appError(String code) =>
        throwsA(isA<AppException>().having((e) => e.code, 'code', code));

    CourseSectionInput input(
      Course course,
      Lecturer lecturer,
      String code, {
      int day = 2,
    }) => CourseSectionInput(
      courseId: course.id!,
      termId: term.id!,
      teachingPhase: 1,
      lecturerId: lecturer.id!,
      sectionCode: code,
      capacity: 40,
      minimumEnrollment: 1,
      reservedSeats: 0,
      timetable: [
        TimetableSlotDto(
          dayOfWeek: day,
          startPeriod: 1,
          endPeriod: 3,
          room: 'A101',
        ),
      ],
    );

    CourseSectionBatchInput batch(
      Course course, {
      int count = 3,
      List<int> lecturerIds = const [],
    }) => CourseSectionBatchInput(
      termId: term.id!,
      courseId: course.id!,
      teachingPhase: 1,
      count: count,
      lecturerIds: lecturerIds,
      capacity: 50,
      minimumEnrollment: 10,
      reservedSeats: 0,
    );

    setUp(() async {
      setup = sessionBuilder.build();
      await _account(setup, 'admin-dept', AccountRole.admin);
      admin = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              'admin-dept',
              <Scope>{},
            ),
          )
          .build();
      cnpm = await Department.db.insertRow(
        setup,
        Department(code: 'CNPM', name: 'Công nghệ phần mềm'),
      );
      ttnt = await Department.db.insertRow(
        setup,
        Department(code: 'TTNT', name: 'Trí tuệ nhân tạo'),
      );
      seA = await _lecturer(setup, 'GV-SE-A', cnpm);
      seB = await _lecturer(setup, 'GV-SE-B', cnpm);
      ai = await _lecturer(setup, 'GV-AI', ttnt);
      none = await _lecturer(setup, 'GV-NONE', null);
      testing = await _course(setup, 'SOTE01', 'Kiểm thử phần mềm');
      mobile = await _course(setup, 'MOPR01', 'Lập trình di động');
      general = await _course(setup, 'MATH01', 'Toán cao cấp');
      sections = CourseSectionEndpoint();
      departments = DepartmentEndpoint();
      await departments.setCourseDepartments(admin, testing.id!, [cnpm.id!]);
      await departments.setCourseDepartments(admin, mobile.id!, [
        cnpm.id!,
        ttnt.id!,
      ]);
      term = await AcademicTermEndpoint().createTerm(
        admin,
        _termInput().copyWith(
          courseIds: [testing.id!, mobile.id!, general.id!],
        ),
      );
    });

    test(
      'createSection only accepts lecturers of the course departments',
      () async {
        await expectLater(
          sections.createSection(admin, input(testing, ai, 'SOTE01-01')),
          appError('LECTURER_DEPARTMENT_MISMATCH'),
        );
        await expectLater(
          sections.createSection(admin, input(testing, none, 'SOTE01-01')),
          appError('LECTURER_DEPARTMENT_MISMATCH'),
        );
        final ok = await sections.createSection(
          admin,
          input(testing, seA, 'SOTE01-01'),
        );
        expect(ok.lecturerId, seA.id);
        // Mon thuoc 2 bo mon: ca giang vien CNPM va TTNT deu duoc.
        await sections.createSection(admin, input(mobile, ai, 'MOPR01-01'));
        await sections.createSection(
          admin,
          input(mobile, seB, 'MOPR01-02', day: 3),
        );
        // Mon khong gan bo mon: giang vien nao cung duoc, ke ca chua co bo mon.
        await sections.createSection(admin, input(general, none, 'MATH01-01'));
        await sections.createSection(
          admin,
          input(general, ai, 'MATH01-02', day: 4),
        );
      },
    );

    test(
      'updateSection checks the rule only when lecturer or course changes',
      () async {
        // Lop cu phan cong truoc khi co quy tac (sai bo mon).
        final legacy = await CourseSection.db.insertRow(
          setup,
          CourseSection(
            courseId: testing.id!,
            termId: term.id!,
            teachingPhase: 1,
            lecturerId: ai.id!,
            sectionCode: 'SOTE01-01',
            capacity: 30,
            minimumEnrollment: 1,
            status: 'DRAFT',
            createdAt: DateTime.now().toUtc(),
          ),
        );
        final updated = await sections.updateSection(
          admin,
          input(testing, ai, 'SOTE01-01').copyWith(id: legacy.id, capacity: 45),
        );
        expect(updated.capacity, 45);

        await expectLater(
          sections.updateSection(
            admin,
            input(testing, none, 'SOTE01-01').copyWith(id: legacy.id),
          ),
          appError('LECTURER_DEPARTMENT_MISMATCH'),
        );
        final fixed = await sections.updateSection(
          admin,
          input(testing, seA, 'SOTE01-01').copyWith(id: legacy.id),
        );
        expect(fixed.lecturerId, seA.id);
      },
    );

    test(
      'batch rejects a lecturer of another department and creates nothing',
      () async {
        await expectLater(
          sections.createSectionsBatch(
            admin,
            batch(testing, lecturerIds: [seA.id!, ai.id!]),
          ),
          appError('LECTURER_DEPARTMENT_MISMATCH'),
        );
        expect(await CourseSection.db.count(setup), 0);
      },
    );

    test(
      'batch without lecturers picks same-department lecturers, least loaded first',
      () async {
        // seA da co 1 lop trong hoc ky.
        await sections.createSection(admin, input(mobile, seA, 'MOPR01-01'));
        final created = await sections.createSectionsBatch(
          admin,
          batch(testing, count: 3),
        );
        final ids = created.map((s) => s.lecturerId).toList();
        expect(ids.toSet(), {seA.id, seB.id});
        // Moi lop giao cho nguoi it lop nhat: seB (0) -> seB (1, uu tien thu tu)
        // -> seA; cuoi cung ca hai deu 2 lop trong hoc ky.
        expect(ids, [seB.id, seB.id, seA.id]);
        expect(ids, isNot(contains(ai.id)));
      },
    );

    test(
      'batch reports when no lecturer belongs to the course department',
      () async {
        final ds = await Department.db.insertRow(
          setup,
          Department(code: 'KTDL', name: 'Kỹ thuật dữ liệu'),
        );
        await departments.setCourseDepartments(admin, general.id!, [ds.id!]);
        await expectLater(
          sections.createSectionsBatch(admin, batch(general)),
          appError('NO_ELIGIBLE_LECTURER'),
        );
      },
    );

    test(
      'eligible lecturers are filtered and ordered by department and load',
      () async {
        await sections.createSection(admin, input(general, seA, 'MATH01-01'));

        final forTesting = await departments.getEligibleLecturers(
          admin,
          testing.id!,
          term.id!,
        );
        expect(forTesting.map((l) => l.lecturerCode), ['GV-SE-B', 'GV-SE-A']);
        expect(forTesting.every((l) => l.matchesCourseDepartment), isTrue);
        expect(forTesting.last.sectionCountInTerm, 1);

        // Chi xet giang vien cua test nay: file test khac (tat rollback) co the
        // dang co giang vien da commit trong cung database.
        final ours = {'GV-SE-A', 'GV-SE-B', 'GV-AI', 'GV-NONE'};
        final forGeneral = (await departments.getEligibleLecturers(
          admin,
          general.id!,
          term.id!,
        )).where((l) => ours.contains(l.lecturerCode)).toList();
        expect(forGeneral, hasLength(4));
        expect(forGeneral.any((l) => l.matchesCourseDepartment), isFalse);
        expect(forGeneral.last.lecturerCode, 'GV-SE-A');
      },
    );

    test('admin manages departments of lecturers and courses', () async {
      final moved = await departments.setLecturerDepartment(
        admin,
        none.id!,
        ttnt.id!,
      );
      expect(moved.departmentCode, 'TTNT');
      expect(moved.departmentName, 'Trí tuệ nhân tạo');

      final cleared = await departments.setCourseDepartments(
        admin,
        testing.id!,
        [],
      );
      expect(cleared, isEmpty);
      final mobileDepartments = await departments.getCourseDepartments(
        admin,
        mobile.id!,
      );
      expect(mobileDepartments.map((d) => d.code), ['CNPM', 'TTNT']);

      final list = await departments.getDepartments(admin);
      final byCode = {for (final d in list) d.code: d};
      expect(byCode['CNPM']!.lecturerCount, 2);
      expect(byCode['TTNT']!.lecturerCount, 2);
      expect(byCode['CNPM']!.courseCount, 1);

      final page = await LecturerEndpoint().getLecturersPage(
        admin,
        'GV-SE-A',
        1,
        20,
      );
      expect(page.items.single.departmentCode, 'CNPM');

      final logs = await AuditLog.db.find(
        setup,
        where: (t) => t.action.inSet({
          AuditService.lecturerDepartmentSet,
          AuditService.courseDepartmentsSet,
        }),
      );
      // 2 lan gan mon trong setUp + 1 giang vien + 1 lan xoa bo mon cua mon.
      expect(logs, hasLength(4));

      await expectLater(
        departments.setLecturerDepartment(admin, none.id!, 999999),
        appError('DEPARTMENT_NOT_FOUND'),
      );
      await expectLater(
        departments.setCourseDepartments(admin, testing.id!, [999999]),
        appError('DEPARTMENT_NOT_FOUND'),
      );
    });

    test('department endpoints require admin', () async {
      final lecturerSession = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              'GV-SE-A',
              <Scope>{},
            ),
          )
          .build();
      await expectLater(
        departments.getDepartments(lecturerSession),
        throwsA(isA<AppException>()),
      );
      await expectLater(
        departments.setLecturerDepartment(lecturerSession, seA.id!, null),
        throwsA(isA<AppException>()),
      );
    });
  });
}

Future<Lecturer> _lecturer(
  Session session,
  String code,
  Department? department,
) async {
  final account = await _account(session, code, AccountRole.lecturer);
  return Lecturer.db.insertRow(
    session,
    Lecturer(
      userAccountId: account.id!,
      lecturerCode: code,
      teachingStatus: LecturerStatus.active,
      departmentId: department?.id,
    ),
  );
}

Future<Course> _course(Session session, String code, String name) =>
    Course.db.insertRow(
      session,
      Course(code: code, name: name, credits: 3, isActive: true),
    );

AcademicTermInput _termInput() => AcademicTermInput(
  academicYear: '2026-2027',
  termName: 'HK1-DEPT',
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2026, 9, 1),
  endAt: DateTime.utc(2027, 1, 31),
  phase1StartAt: DateTime.utc(2026, 9, 1),
  phase1EndAt: DateTime.utc(2026, 10, 31),
  phase2StartAt: DateTime.utc(2026, 11, 1),
  phase2EndAt: DateTime.utc(2027, 1, 31),
  round1SeniorStartAt: DateTime.utc(2026, 8, 1),
  round1JuniorStartAt: DateTime.utc(2026, 8, 1),
  round1EndAt: DateTime.utc(2026, 8, 15),
  round2SeniorStartAt: DateTime.utc(2026, 8, 16),
  round2JuniorStartAt: DateTime.utc(2026, 8, 16),
  round2EndAt: DateTime.utc(2026, 8, 31),
);

Future<UserAccount> _account(
  Session session,
  String authId,
  AccountRole role,
) => UserAccount.db.insertRow(
  session,
  UserAccount(
    authUserId: authId,
    schoolEmail: '${authId.toLowerCase()}@example.edu.vn',
    name: authId,
    role: role,
    status: AccountStatus.active,
    createdAt: DateTime.now().toUtc(),
    updatedAt: DateTime.now().toUtc(),
  ),
);

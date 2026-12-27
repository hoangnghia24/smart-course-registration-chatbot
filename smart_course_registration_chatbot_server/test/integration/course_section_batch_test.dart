import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/audit_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Course section batch creation', (sessionBuilder, endpoints) {
    late Session setup;
    late Session adminSession;
    late CourseSectionEndpoint sectionEndpoint;
    late Course course;
    late Lecturer lecturerA;
    late Lecturer lecturerB;
    late AcademicTerm term;

    CourseSectionBatchInput batch({
      int count = 3,
      List<int>? lecturerIds,
      String? prefix,
      int capacity = 40,
      int minimum = 10,
      int reserved = 4,
      int phase = 1,
      int? courseId,
      String? deliveryMode,
    }) => CourseSectionBatchInput(
      termId: term.id!,
      courseId: courseId ?? course.id!,
      teachingPhase: phase,
      count: count,
      lecturerIds: lecturerIds ?? [lecturerA.id!],
      capacity: capacity,
      minimumEnrollment: minimum,
      reservedSeats: reserved,
      sectionCodePrefix: prefix,
      deliveryMode: deliveryMode,
    );

    Matcher appError(String code) =>
        throwsA(isA<AppException>().having((e) => e.code, 'code', code));

    setUp(() async {
      setup = sessionBuilder.build();
      await _account(setup, 'admin-batch', AccountRole.admin);
      // R19: chi mo duoc lop co phong nam trong danh sach phong.
      await Room.db.insertRow(setup, Room(code: 'A101', capacity: 500));
      adminSession = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              'admin-batch',
              <Scope>{},
            ),
          )
          .build();
      lecturerA = await _lecturer(setup, 'GV-B-01');
      lecturerB = await _lecturer(setup, 'GV-B-02');
      course = await Course.db.insertRow(
        setup,
        Course(
          code: 'cs201',
          name: 'Cấu trúc dữ liệu',
          credits: 3,
          isActive: true,
        ),
      );
      sectionEndpoint = CourseSectionEndpoint();
      term = await AcademicTermEndpoint().createTerm(
        adminSession,
        _termInput().copyWith(courseIds: [course.id!]),
      );
    });

    test('creates DRAFT sections without timetable, codes and lecturers '
        'assigned in order', () async {
      final created = await sectionEndpoint.createSectionsBatch(
        adminSession,
        batch(lecturerIds: [lecturerA.id!, lecturerB.id!]),
      );
      expect(created.map((s) => s.sectionCode), [
        'CS201-01',
        'CS201-02',
        'CS201-03',
      ]);
      expect(created.map((s) => s.lecturerId), [
        lecturerA.id,
        lecturerB.id,
        lecturerA.id,
      ]);
      for (final s in created) {
        expect(s.status, 'DRAFT');
        expect(s.timetable, isEmpty);
        expect(s.capacity, 40);
        expect(s.minimumEnrollment, 10);
        expect(s.reservedSeats, 4);
        expect(s.currentEnrollment, 0);
        expect(s.teachingPhase, 1);
      }
      final logs = await AuditLog.db.find(
        setup,
        where: (t) => t.action.equals(AuditService.sectionCreated),
      );
      expect(logs, hasLength(1));
      expect(logs.single.details, contains('CS201-01 - CS201-03'));
    });

    test(
      'continues numbering after existing codes and skips used ones',
      () async {
        await sectionEndpoint.createSection(
          adminSession,
          _sectionInput(course, term, lecturerA, 'CS201-02'),
        );
        final created = await sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(count: 2),
        );
        expect(created.map((s) => s.sectionCode), ['CS201-03', 'CS201-04']);

        final custom = await sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(count: 2, prefix: ' clc '),
        );
        expect(custom.map((s) => s.sectionCode), ['CLC-01', 'CLC-02']);
      },
    );

    test('each created section can then be edited and opened', () async {
      final created = await sectionEndpoint.createSectionsBatch(
        adminSession,
        batch(count: 2),
      );
      final second = created[1];
      final updated = await sectionEndpoint.updateSection(
        adminSession,
        _sectionInput(
          course,
          term,
          lecturerB,
          second.sectionCode,
          day: 4,
        ).copyWith(id: second.id, capacity: 60),
      );
      expect(updated.lecturerId, lecturerB.id);
      expect(updated.capacity, 60);
      expect(updated.timetable.single.dayOfWeek, 4);

      final opened = await sectionEndpoint.openSection(adminSession, second.id);
      expect(opened.status, 'OPEN');
      // Lop chua co lich van khong mo duoc.
      await expectLater(
        sectionEndpoint.openSection(adminSession, created[0].id),
        appError('SECTION_INCOMPLETE'),
      );
    });

    test('creates ONLINE sections that open without a room', () async {
      final created = await sectionEndpoint.createSectionsBatch(
        adminSession,
        batch(count: 2, deliveryMode: 'online'),
      );
      expect(created.map((s) => s.deliveryMode), ['ONLINE', 'ONLINE']);
      final updated = await sectionEndpoint.updateSection(
        adminSession,
        _sectionInput(
          course,
          term,
          lecturerA,
          created[0].sectionCode,
          day: 4,
        ).copyWith(id: created[0].id),
      );
      expect(updated.deliveryMode, 'ONLINE');
      expect(updated.timetable.single.room, isEmpty);
      final opened = await sectionEndpoint.openSection(
        adminSession,
        created[0].id,
      );
      expect(opened.status, 'OPEN');

      final onsite = await sectionEndpoint.createSectionsBatch(
        adminSession,
        batch(count: 1),
      );
      expect(onsite.single.deliveryMode, 'ONSITE');
    });

    test('rejects invalid input', () async {
      await expectLater(
        sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(deliveryMode: 'HYBRID'),
        ),
        appError('INVALID_DELIVERY_MODE'),
      );
      await expectLater(
        sectionEndpoint.createSectionsBatch(adminSession, batch(count: 0)),
        appError('INVALID_BATCH_COUNT'),
      );
      await expectLater(
        sectionEndpoint.createSectionsBatch(adminSession, batch(count: 51)),
        appError('INVALID_BATCH_COUNT'),
      );
      await expectLater(
        sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(lecturerIds: [0]),
        ),
        appError('LECTURER_NOT_AVAILABLE'),
      );
      // Admin phai tu chon giang vien, he thong khong tu phan cong.
      await expectLater(
        sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(lecturerIds: []),
        ),
        appError('LECTURER_REQUIRED'),
      );
      expect(await CourseSection.db.count(setup), 0);
      await expectLater(
        sectionEndpoint.createSectionsBatch(adminSession, batch(phase: 3)),
        appError('INVALID_TEACHING_PHASE'),
      );
      await expectLater(
        sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(capacity: 10, minimum: 11),
        ),
        appError('INVALID_CAPACITY'),
      );
      await expectLater(
        sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(prefix: 'X' * 41),
        ),
        appError('INVALID_SECTION_CODE'),
      );
    });

    test('creates nothing when one lecturer is unavailable', () async {
      final onLeave = await _lecturer(
        setup,
        'GV-B-03',
        status: LecturerStatus.onLeave,
      );
      await expectLater(
        sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(lecturerIds: [lecturerA.id!, onLeave.id!]),
        ),
        appError('LECTURER_NOT_AVAILABLE'),
      );
      expect(await CourseSection.db.count(setup), 0);
    });

    test('rejects a course not offered in the term or inactive', () async {
      final other = await Course.db.insertRow(
        setup,
        Course(code: 'CS999', name: 'Chưa mở', credits: 3, isActive: true),
      );
      await expectLater(
        sectionEndpoint.createSectionsBatch(
          adminSession,
          batch(courseId: other.id),
        ),
        throwsA(isA<AppException>()),
      );
      await Course.db.updateRow(setup, course.copyWith(isActive: false));
      await expectLater(
        sectionEndpoint.createSectionsBatch(adminSession, batch()),
        appError('COURSE_INACTIVE'),
      );
      expect(await CourseSection.db.count(setup), 0);
    });

    test('requires admin', () async {
      final lecturerSession = sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              'GV-B-01',
              <Scope>{},
            ),
          )
          .build();
      await expectLater(
        sectionEndpoint.createSectionsBatch(lecturerSession, batch()),
        throwsA(isA<AppException>()),
      );
      expect(await CourseSection.db.count(setup), 0);
    });
  });
}

Future<Lecturer> _lecturer(
  Session session,
  String code, {
  LecturerStatus status = LecturerStatus.active,
}) async {
  final account = await _account(session, code, AccountRole.lecturer);
  return Lecturer.db.insertRow(
    session,
    Lecturer(
      userAccountId: account.id!,
      lecturerCode: code,
      teachingStatus: status,
    ),
  );
}

AcademicTermInput _termInput() => AcademicTermInput(
  academicYear: '2026-2027',
  termName: 'HK1-BATCH',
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

CourseSectionInput _sectionInput(
  Course course,
  AcademicTerm term,
  Lecturer lecturer,
  String code, {
  int day = 2,
}) => CourseSectionInput(
  courseId: course.id!,
  termId: term.id!,
  teachingPhase: 1,
  lecturerId: lecturer.id!,
  sectionCode: code,
  capacity: 30,
  minimumEnrollment: 1,
  reservedSeats: 5,
  timetable: [
    TimetableSlotDto(
      dayOfWeek: day,
      startPeriod: 1,
      endPeriod: 3,
      room: 'A101',
    ),
  ],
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
    role: role,
    status: AccountStatus.active,
    createdAt: DateTime.now().toUtc(),
    updatedAt: DateTime.now().toUtc(),
  ),
);

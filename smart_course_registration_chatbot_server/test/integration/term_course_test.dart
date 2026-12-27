import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/term_course_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// F10 - Mon hoc du kien mo theo hoc ky (TC01-TC15 trong contract F10).
void main() {
  final terms = AcademicTermEndpoint();
  final sections = CourseSectionEndpoint();

  withServerpod('F10 term courses', (sessionBuilder, _) {
    late Session setup;
    late Session admin;
    late Session student;
    late _Data d;

    setUp(() async {
      setup = sessionBuilder.build();
      d = await _Data.create(setup, 'f10');
      admin = _as(sessionBuilder, d.adminAuthId);
      student = _as(sessionBuilder, d.studentAuthId);
    });

    Future<List<int>> savedIds(int termId) async => (await terms.getTermCourses(
      admin,
      termId,
    )).map((c) => c.courseId).toList();

    test('TC01/TC02 tao hoc ky voi 3 mon va doc lai dung 3 mon', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC01').copyWith(courseIds: d.ids(0, 3)),
      );
      expect(
        await AcademicTermCourse.db.count(
          setup,
          where: (t) => t.termId.equals(term.id!),
        ),
        3,
      );
      final courses = await terms.getTermCourses(admin, term.id!);
      expect(courses.map((c) => c.courseId), d.ids(0, 3));
      final first = courses.first;
      expect(first.code, d.courses[0].code);
      expect(first.name, d.courses[0].name);
      expect(first.credits, d.courses[0].credits);
      expect(first.isActive, isTrue);
      expect(first.hasSections, isFalse);
    });

    test('TC03/TC04 them 2 mon roi bo 1 mon chua co lop', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC03').copyWith(courseIds: d.ids(0, 3)),
      );
      final five = await terms.saveTermCourses(admin, term.id!, d.ids(0, 5));
      expect(five, hasLength(5));
      expect(await savedIds(term.id!), d.ids(0, 5));

      final four = await terms.saveTermCourses(admin, term.id!, d.ids(1, 5));
      expect(four.map((c) => c.courseId), d.ids(1, 5));
      expect(await savedIds(term.id!), d.ids(1, 5));
    });

    test('TC05 khong bo chon duoc mon da co lop, ke ca lop da huy', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC05').copyWith(courseIds: d.ids(0, 2)),
      );
      final created = await sections.createSection(
        admin,
        _sectionInput(d.courses[0], term, d.lecturer, 'TC05-01'),
      );
      final listed = await terms.getTermCourses(admin, term.id!);
      expect(listed.first.hasSections, isTrue);
      expect(listed.last.hasSections, isFalse);

      await expectLater(
        terms.saveTermCourses(admin, term.id!, [d.courses[1].id!]),
        _throwsCode('COURSE_HAS_SECTIONS'),
      );
      await expectLater(
        terms.saveTermCourses(admin, term.id!, []),
        _throwsCode('COURSE_HAS_SECTIONS'),
      );

      final row = (await CourseSection.db.findById(setup, created.id))!;
      await CourseSection.db.updateRow(
        setup,
        row.copyWith(status: 'CANCELLED'),
      );
      await expectLater(
        terms.saveTermCourses(admin, term.id!, [d.courses[1].id!]),
        _throwsCode('COURSE_HAS_SECTIONS'),
      );
      expect(await savedIds(term.id!), d.ids(0, 2));
    });

    test('TC06 tu choi chon moi mon ngung hoat dong, giu mon da luu', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC06').copyWith(courseIds: d.ids(0, 2)),
      );
      await expectLater(
        terms.saveTermCourses(admin, term.id!, [
          ...d.ids(0, 2),
          d.inactive.id!,
        ]),
        _throwsCode('COURSE_INACTIVE'),
      );
      expect(await savedIds(term.id!), d.ids(0, 2));

      // Mon da luu roi moi ngung hoat dong: van tra ve va van giu duoc.
      await Course.db.updateRow(
        setup,
        d.courses[0].copyWith(isActive: false),
      );
      final kept = await terms.saveTermCourses(admin, term.id!, d.ids(0, 3));
      expect(kept.map((c) => c.courseId), d.ids(0, 3));
      expect(kept.first.isActive, isFalse);
    });

    test('TC07 courseIds trung duoc chuan hoa', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC07').copyWith(
          courseIds: [d.courses[0].id!, d.courses[0].id!, d.courses[1].id!],
        ),
      );
      await terms.saveTermCourses(admin, term.id!, [
        d.courses[1].id!,
        d.courses[1].id!,
        d.courses[0].id!,
      ]);
      expect(
        await AcademicTermCourse.db.count(
          setup,
          where: (t) => t.termId.equals(term.id!),
        ),
        2,
      );
    });

    test('TC08 nguoi dung khong phai Admin bi tu choi', () async {
      final term = await terms.createTerm(admin, _termInput('TC08'));
      await expectLater(
        terms.saveTermCourses(student, term.id!, d.ids(0, 1)),
        _throwsCode('FORBIDDEN'),
      );
      await expectLater(
        terms.getTermCourses(student, term.id!),
        _throwsCode('FORBIDDEN'),
      );
      await expectLater(
        terms.updateTerm(
          student,
          _termInput('TC08').copyWith(id: term.id, courseIds: d.ids(0, 1)),
        ),
        _throwsCode('FORBIDDEN'),
      );
      expect(await savedIds(term.id!), isEmpty);
    });

    test('TC09/TC10 updateTerm: null giu nguyen, [] xoa het', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC09').copyWith(courseIds: d.ids(0, 3)),
      );
      await terms.updateTerm(
        admin,
        _termInput('TC09').copyWith(id: term.id, status: 'ACTIVE'),
      );
      expect(await savedIds(term.id!), d.ids(0, 3));

      await terms.updateTerm(
        admin,
        _termInput('TC09').copyWith(id: term.id, courseIds: d.ids(2, 4)),
      );
      expect(await savedIds(term.id!), d.ids(2, 4));

      await terms.updateTerm(
        admin,
        _termInput('TC09').copyWith(id: term.id, courseIds: []),
      );
      expect(await savedIds(term.id!), isEmpty);
      expect(
        await terms.saveTermCourses(admin, term.id!, d.ids(0, 1)),
        hasLength(1),
      );
      expect(await terms.saveTermCourses(admin, term.id!, []), isEmpty);
    });

    test('client cu tao hoc ky khong gui courseIds: danh sach rong', () async {
      final term = await terms.createTerm(admin, _termInput('OLD'));
      expect(await savedIds(term.id!), isEmpty);
    });

    test('TC11 chon mon khong tao lop hoc phan', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC11').copyWith(courseIds: d.ids(0, 5)),
      );
      await terms.saveTermCourses(admin, term.id!, d.ids(0, 3));
      expect(
        await CourseSection.db.count(
          setup,
          where: (t) => t.termId.equals(term.id!),
        ),
        0,
      );
    });

    test('TC12 F11 chi tao/chuyen lop cho mon da chon trong hoc ky', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC12').copyWith(courseIds: d.ids(0, 1)),
      );
      await expectLater(
        sections.createSection(
          admin,
          _sectionInput(d.courses[1], term, d.lecturer, 'TC12-01'),
        ),
        _throwsCode('COURSE_NOT_OFFERED_IN_TERM'),
      );
      final created = await sections.createSection(
        admin,
        _sectionInput(d.courses[0], term, d.lecturer, 'TC12-02'),
      );

      // Doi sang mon chua duoc chon -> tu choi.
      await expectLater(
        sections.updateSection(
          admin,
          _sectionInput(
            d.courses[1],
            term,
            d.lecturer,
            'TC12-02',
          ).copyWith(id: created.id),
        ),
        _throwsCode('COURSE_NOT_OFFERED_IN_TERM'),
      );

      // Chuyen sang hoc ky khac chua chon mon -> tu choi.
      final other = await terms.createTerm(
        admin,
        _termInput('TC12-B', year: 2027),
      );
      await expectLater(
        sections.updateSection(
          admin,
          _sectionInput(
            d.courses[0],
            other,
            d.lecturer,
            'TC12-02',
          ).copyWith(id: created.id),
        ),
        _throwsCode('COURSE_NOT_OFFERED_IN_TERM'),
      );

      // Lop cu: cap nhat thong tin khac van duoc, ke ca khi mon da ngung.
      await Course.db.updateRow(
        setup,
        d.courses[0].copyWith(isActive: false),
      );
      final updated = await sections.updateSection(
        admin,
        _sectionInput(
          d.courses[0],
          term,
          d.lecturer,
          'TC12-02',
          capacity: 40,
        ).copyWith(id: created.id),
      );
      expect(updated.capacity, 40);

      // Tao lop moi cho mon ngung hoat dong -> COURSE_INACTIVE.
      await expectLater(
        sections.createSection(
          admin,
          _sectionInput(d.courses[0], term, d.lecturer, 'TC12-03', day: 4),
        ),
        _throwsCode('COURSE_INACTIVE'),
      );
    });

    test('TC13 backfill tu lop cu, giu nguyen lop va khong trung', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('TC13').copyWith(courseIds: d.ids(0, 1)),
      );
      final now = DateTime.now().toUtc();
      final legacy = <CourseSection>[];
      for (final (i, status) in ['COMPLETED', 'CANCELLED', 'OPEN'].indexed) {
        legacy.add(
          await CourseSection.db.insertRow(
            setup,
            CourseSection(
              courseId: d.courses[i == 2 ? 0 : 1].id!,
              termId: term.id!,
              teachingPhase: 1,
              lecturerId: d.lecturer.id!,
              sectionCode: 'TC13-$i',
              capacity: 30,
              reservedSeats: 0,
              status: status,
              createdAt: now,
            ),
          ),
        );
      }
      await TermCourseService.backfillFromSections(setup);
      await TermCourseService.backfillFromSections(setup);

      expect(await savedIds(term.id!), d.ids(0, 2));
      expect(
        await AcademicTermCourse.db.count(
          setup,
          where: (t) => t.termId.equals(term.id!),
        ),
        2,
      );
      final after = await CourseSection.db.find(
        setup,
        where: (t) => t.termId.equals(term.id!),
        orderBy: (t) => t.id,
      );
      expect(
        after.map((s) => (s.id, s.courseId, s.status)),
        legacy.map((s) => (s.id, s.courseId, s.status)),
      );
    });

    test('ma loi va rollback nguyen tu', () async {
      await expectLater(
        terms.getTermCourses(admin, 999999),
        _throwsCode('TERM_NOT_FOUND'),
      );
      await expectLater(
        terms.saveTermCourses(admin, 999999, []),
        _throwsCode('TERM_NOT_FOUND'),
      );
      final term = await terms.createTerm(
        admin,
        _termInput('ERR').copyWith(courseIds: d.ids(0, 2)),
      );
      await expectLater(
        terms.saveTermCourses(admin, term.id!, [...d.ids(2, 4), 999999]),
        _throwsCode('COURSE_NOT_FOUND'),
      );
      await expectLater(
        terms.saveTermCourses(admin, term.id!, [0]),
        _throwsCode('INVALID_COURSE_IDS'),
      );
      expect(await savedIds(term.id!), d.ids(0, 2));

      // updateTerm: danh sach mon loi -> thong tin hoc ky cung khong doi.
      await expectLater(
        terms.updateTerm(
          admin,
          _termInput('ERR').copyWith(
            id: term.id,
            status: 'ACTIVE',
            courseIds: [d.inactive.id!],
          ),
        ),
        _throwsCode('COURSE_INACTIVE'),
      );
      expect((await terms.getTermDetails(admin, term.id!)).status, 'PLANNED');

      // createTerm: danh sach mon loi -> khong tao hoc ky.
      await expectLater(
        terms.createTerm(
          admin,
          _termInput('ERR-NEW', year: 2027).copyWith(courseIds: [999999]),
        ),
        _throwsCode('COURSE_NOT_FOUND'),
      );
      expect(
        await AcademicTerm.db.count(
          setup,
          where: (t) => t.termName.equals('ERR-NEW'),
        ),
        0,
      );
    });

    test('ghi nhat ky TERM_COURSES_UPDATED voi mon them/bo', () async {
      final term = await terms.createTerm(
        admin,
        _termInput('AUDIT').copyWith(courseIds: d.ids(0, 2)),
      );
      await terms.saveTermCourses(admin, term.id!, d.ids(1, 3));
      // Khong thay doi -> khong ghi them.
      await terms.saveTermCourses(admin, term.id!, d.ids(1, 3));
      final logs = await AuditLog.db.find(
        setup,
        where: (t) => t.action.equals('TERM_COURSES_UPDATED'),
        orderBy: (t) => t.id,
      );
      expect(logs, hasLength(2));
      expect(logs.first.actorUserAccountId, d.adminAccount.id);
      expect(logs.last.details, contains('thêm [${d.courses[2].code}]'));
      expect(logs.last.details, contains('bỏ chọn [${d.courses[0].code}]'));
    });
  });

  // TC14/TC15 can transaction dong thoi that: tat rollback va tu don du lieu.
  withServerpod('F10 term courses concurrency', (sessionBuilder, _) {
    test(
      'TC14 hai Admin luu dong thoi: ket qua la mot trong hai tap',
      () async {
        final setup = sessionBuilder.build();
        final d = await _Data.create(setup, 'f10c14');
        try {
          final term = await terms.createTerm(
            _as(sessionBuilder, d.adminAuthId),
            _termInput('C14-${d.tag}'),
          );
          for (var round = 0; round < 5; round++) {
            final a = _as(sessionBuilder, d.adminAuthId);
            final b = _as(sessionBuilder, d.adminAuthId);
            try {
              await Future.wait([
                terms.saveTermCourses(a, term.id!, d.ids(0, 3)),
                terms.saveTermCourses(b, term.id!, d.ids(2, 5)),
              ]);
            } finally {
              await a.close();
              await b.close();
            }
            final links = await AcademicTermCourse.db.find(
              setup,
              where: (t) => t.termId.equals(term.id!),
            );
            final ids = links.map((l) => l.courseId).toList()..sort();
            expect(ids, anyOf([equals(d.ids(0, 3)), equals(d.ids(2, 5))]));
          }
        } finally {
          await d.cleanup(setup);
          await setup.close();
        }
      },
    );

    test(
      'TC15 bo mon va tao lop dong thoi: chi ket qua hop le duoc commit',
      () async {
        final setup = sessionBuilder.build();
        final d = await _Data.create(setup, 'f10c15');
        try {
          final outcomes = <String>{};
          for (var round = 0; round < 6; round++) {
            final term = await terms.createTerm(
              _as(sessionBuilder, d.adminAuthId),
              _termInput(
                'C15-${d.tag}-$round',
                year: 2026 + round,
              ).copyWith(courseIds: d.ids(0, 2)),
            );
            final a = _as(sessionBuilder, d.adminAuthId);
            final b = _as(sessionBuilder, d.adminAuthId);
            Future<String> run(Future<Object?> Function() action) async {
              try {
                await action();
                return 'OK';
              } on AppException catch (e) {
                return e.code;
              }
            }

            // A bo mon courses[0] khoi hoc ky, B tao lop cho chinh mon do.
            final results = await Future.wait([
              run(
                () => terms.saveTermCourses(a, term.id!, [d.courses[1].id!]),
              ),
              run(
                () => sections.createSection(
                  b,
                  _sectionInput(
                    d.courses[0],
                    term,
                    d.lecturer,
                    'C15-$round',
                    day: 2 + round % 5,
                  ),
                ),
              ),
            ]);
            await a.close();
            await b.close();
            final removeResult = results[0];
            final createResult = results[1];
            outcomes.add('$removeResult/$createResult');

            final offered = await AcademicTermCourse.db.count(
              setup,
              where: (t) =>
                  t.termId.equals(term.id!) &
                  t.courseId.equals(d.courses[0].id!),
            );
            final created = await CourseSection.db.count(
              setup,
              where: (t) =>
                  t.termId.equals(term.id!) &
                  t.courseId.equals(d.courses[0].id!),
            );
            // Bat bien: moi lop deu thuoc mot mon da chon trong hoc ky.
            expect(created == 0 || offered == 1, isTrue);
            expect([
              'OK/COURSE_NOT_OFFERED_IN_TERM',
              'COURSE_HAS_SECTIONS/OK',
            ], contains('$removeResult/$createResult'));
          }
          // Khong bao gio ca hai cung thanh cong.
          expect(outcomes, isNot(contains('OK/OK')));
        } finally {
          await d.cleanup(setup);
          await setup.close();
        }
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}

Session _as(TestSessionBuilder builder, String authId) => builder
    .copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        authId,
        <Scope>{},
      ),
    )
    .build();

Matcher _throwsCode(String code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

/// Du lieu dung chung: Admin, sinh vien, giang vien, 5 mon hoat dong va
/// 1 mon ngung hoat dong. Ma duoc gan [tag] de khong dung du lieu khac.
class _Data {
  _Data._(
    this.tag,
    this.adminAccount,
    this.studentAccount,
    this.lecturerAccount,
    this.lecturer,
    this.courses,
    this.inactive,
  );

  final String tag;
  final UserAccount adminAccount;
  final UserAccount studentAccount;
  final UserAccount lecturerAccount;
  final Lecturer lecturer;
  final List<Course> courses;
  final Course inactive;

  String get adminAuthId => adminAccount.authUserId;
  String get studentAuthId => studentAccount.authUserId;

  /// ID cua courses[from..to), da sap xep theo ma mon.
  List<int> ids(int from, int to) =>
      courses.sublist(from, to).map((c) => c.id!).toList();

  static Future<_Data> create(Session s, String prefix) async {
    final tag = '$prefix-${DateTime.now().microsecondsSinceEpoch}';
    final admin = await _account(s, '$tag-admin', AccountRole.admin);
    final student = await _account(s, '$tag-student', AccountRole.student);
    final lecturerAccount = await _account(
      s,
      '$tag-lecturer',
      AccountRole.lecturer,
    );
    final lecturer = await Lecturer.db.insertRow(
      s,
      Lecturer(
        userAccountId: lecturerAccount.id!,
        lecturerCode: 'GV-$tag',
        teachingStatus: LecturerStatus.active,
      ),
    );
    final courses = <Course>[
      for (var i = 0; i < 5; i++)
        await Course.db.insertRow(
          s,
          Course(
            code: '$tag-C$i',
            name: 'Môn $i',
            credits: 3,
            isActive: true,
          ),
        ),
    ];
    final inactive = await Course.db.insertRow(
      s,
      Course(code: '$tag-OFF', name: 'Môn ngừng', credits: 2, isActive: false),
    );
    return _Data._(
      tag,
      admin,
      student,
      lecturerAccount,
      lecturer,
      courses,
      inactive,
    );
  }

  /// Chi dung cho nhom tat rollback.
  Future<void> cleanup(Session s) async {
    final courseIds = {...courses.map((c) => c.id!), inactive.id!};
    final sectionIds = (await CourseSection.db.find(
      s,
      where: (t) => t.lecturerId.equals(lecturer.id!),
    )).map((e) => e.id!).toSet();
    if (sectionIds.isNotEmpty) {
      await TimetableSlot.db.deleteWhere(
        s,
        where: (t) => t.courseSectionId.inSet(sectionIds),
      );
      await CourseSection.db.deleteWhere(
        s,
        where: (t) => t.id.inSet(sectionIds),
      );
    }
    final termIds = (await AcademicTermCourse.db.find(
      s,
      where: (t) => t.courseId.inSet(courseIds),
    )).map((e) => e.termId).toSet();
    await AcademicTermCourse.db.deleteWhere(
      s,
      where: (t) => t.courseId.inSet(courseIds),
    );
    final createdTerms = await AcademicTerm.db.find(
      s,
      where: (t) => t.termName.like('%$tag%'),
    );
    termIds.addAll(createdTerms.map((t) => t.id!));
    if (termIds.isNotEmpty) {
      await AcademicTerm.db.deleteWhere(s, where: (t) => t.id.inSet(termIds));
    }
    await Course.db.deleteWhere(s, where: (t) => t.id.inSet(courseIds));
    await Lecturer.db.deleteRow(s, lecturer);
    final accountIds = {
      adminAccount.id!,
      studentAccount.id!,
      lecturerAccount.id!,
    };
    await AuditLog.db.deleteWhere(
      s,
      where: (t) => t.actorUserAccountId.inSet(accountIds),
    );
    await UserAccount.db.deleteWhere(s, where: (t) => t.id.inSet(accountIds));
  }
}

Future<UserAccount> _account(
  Session session,
  String authId,
  AccountRole role,
) => UserAccount.db.insertRow(
  session,
  UserAccount(
    authUserId: authId,
    schoolEmail: '$authId@example.edu.vn',
    role: role,
    status: AccountStatus.active,
    createdAt: DateTime.now().toUtc(),
    updatedAt: DateTime.now().toUtc(),
  ),
);

/// Cac hoc ky khong duoc trung thoi gian: hoc ky thu hai dung [year] khac.
AcademicTermInput _termInput(String name, {int year = 2026}) =>
    AcademicTermInput(
      academicYear: '$year-${year + 1}',
      termName: name,
      status: 'PLANNED',
      maxCreditsPerTerm: 28,
      startAt: DateTime.utc(year, 9, 1),
      endAt: DateTime.utc(year + 1, 1, 31),
      phase1StartAt: DateTime.utc(year, 9, 1),
      phase1EndAt: DateTime.utc(year, 10, 31),
      phase2StartAt: DateTime.utc(year, 11, 1),
      phase2EndAt: DateTime.utc(year + 1, 1, 31),
      round1SeniorStartAt: DateTime.utc(year, 8, 1),
      round1JuniorStartAt: DateTime.utc(year, 8, 1),
      round1EndAt: DateTime.utc(year, 8, 15),
      round2SeniorStartAt: DateTime.utc(year, 8, 16),
      round2JuniorStartAt: DateTime.utc(year, 8, 16),
      round2EndAt: DateTime.utc(year, 8, 31),
    );

CourseSectionInput _sectionInput(
  Course course,
  AcademicTerm term,
  Lecturer lecturer,
  String code, {
  int day = 2,
  int capacity = 30,
}) => CourseSectionInput(
  courseId: course.id!,
  termId: term.id!,
  teachingPhase: 1,
  lecturerId: lecturer.id!,
  sectionCode: code,
  capacity: capacity,
  minimumEnrollment: 1,
  reservedSeats: 5,
  timetable: [
    TimetableSlotDto(dayOfWeek: day, startPeriod: 1, endPeriod: 3, room: 'A1'),
  ],
);

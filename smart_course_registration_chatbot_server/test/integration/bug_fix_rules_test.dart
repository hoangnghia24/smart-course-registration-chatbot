import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_term_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/audit_log_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/student_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/prerequisite_rules.dart';
import 'package:smart_course_registration_chatbot_server/src/services/student_question_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// Các lỗi máy chủ trong docs/bao-cao-kiem-thu: Lxx ở BAO-CAO-KIEM-THU.md,
/// Nxx ở BAO-CAO-KIEM-THU-2026-12-23.md.
void main() {
  withServerpod('Bug report fixes', (builder, _) {
    final terms = AcademicTermEndpoint();
    final sections = CourseSectionEndpoint();
    late Session db, admin, teacher;
    late Lecturer lecturer;
    late Course course;
    late AcademicTerm term;

    Session signIn(String id) => builder
        .copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            id,
            <Scope>{},
          ),
        )
        .build();

    Future<UserAccount> account(String id, AccountRole role) =>
        UserAccount.db.insertRow(
          db,
          UserAccount(
            authUserId: id,
            schoolEmail: '$id@test.edu.vn',
            role: role,
            status: AccountStatus.active,
            createdAt: DateTime.now().toUtc(),
            updatedAt: DateTime.now().toUtc(),
          ),
        );

    Future<Course> addCourse(String code) => Course.db.insertRow(
      db,
      Course(code: code, name: 'Môn $code', credits: 3, isActive: true),
    );

    Future<Student> addStudent(String code, {int? versionId}) async {
      final user = await account('sv-$code', AccountRole.student);
      return Student.db.insertRow(
        db,
        Student(
          userAccountId: user.id!,
          studentCode: code,
          curriculumVersionId: versionId,
          academicStatus: 'STUDYING',
          admissionYear: 2024,
        ),
      );
    }

    Future<Enrollment> enroll(
      Student student,
      int sectionId, {
      String status = 'ENROLLED',
    }) => Enrollment.db.insertRow(
      db,
      Enrollment(
        studentId: student.id!,
        sectionId: sectionId,
        enrollmentType: 'REGULAR',
        status: status,
        registrationOrigin: RegistrationOrigin.initial,
        registeredAt: DateTime.now().toUtc(),
        gradeStatus: 'NOT_ENTERED',
        resultStatus: 'PENDING',
      ),
    );

    Future<CourseSectionDto> addSection(
      String code, {
      Course? of,
      int day = 2,
      int start = 1,
    }) => sections.createSection(
      admin,
      _section(of ?? course, term, lecturer, code, day: day, start: start),
    );

    Matcher fails(String code, [String text = '']) => throwsA(
      isA<AppException>()
          .having((e) => e.code, 'code', code)
          .having((e) => e.message, 'message', contains(text)),
    );

    setUp(() async {
      db = builder.build();
      await account('fix-admin', AccountRole.admin);
      final user = await account('fix-teacher', AccountRole.lecturer);
      admin = signIn('fix-admin');
      teacher = signIn('fix-teacher');
      lecturer = await Lecturer.db.insertRow(
        db,
        Lecturer(
          userAccountId: user.id!,
          lecturerCode: 'GV-FIX',
          teachingStatus: LecturerStatus.active,
        ),
      );
      for (final room in ['A101', 'B202']) {
        await Room.db.insertRow(db, Room(code: room, capacity: 500));
      }
      course = await addCourse('FIX101');
      term = await terms.createTerm(
        admin,
        _term(2026).copyWith(courseIds: [course.id!]),
      );
    });

    test(
      'L01: a course outside the curriculum keeps its prerequisites',
      () async {
        final advanced = await addCourse('FIX201');
        final base26 = await addCourse('FIX202');
        final free = await addCourse('FIX203');
        Future<int> version(
          int year,
          List<Course> items, {
          String status = 'PUBLISHED',
        }) async {
          final code = 'FIX-$year-$status';
          final curriculum = await Curriculum.db.insertRow(
            db,
            Curriculum(
              code: code,
              name: code,
              majorCode: code,
              status: 'ACTIVE',
            ),
          );
          final row = await CurriculumVersion.db.insertRow(
            db,
            CurriculumVersion(
              curriculumId: curriculum.id!,
              versionCode: code,
              effectiveYear: year,
              status: status,
            ),
          );
          for (final item in items) {
            await CurriculumItem.db.insertRow(
              db,
              CurriculumItem(
                curriculumVersionId: row.id!,
                courseId: item.id!,
                semester: 1,
                isRequired: true,
              ),
            );
          }
          return row.id!;
        }

        Future<void> require(int versionId, Course before) =>
            Prerequisite.db.insertRow(
              db,
              Prerequisite(
                courseId: advanced.id!,
                prerequisiteCourseId: before.id!,
                curriculumVersionId: versionId,
                relationType: 'PREREQUISITE',
              ),
            );

        final own = await version(2023, [free]);
        final near = await version(2024, [advanced, course]);
        final far = await version(2026, [advanced, base26]);
        final draft = await version(2022, [advanced, free], status: 'DRAFT');
        await require(near, course);
        await require(far, base26);
        await require(draft, free);

        Future<List<int>> before(int versionId) async => [
          for (final p in await blockingPrerequisites(
            db,
            courseIds: {advanced.id!, free.id!},
            curriculumVersionId: versionId,
          ))
            p.prerequisiteCourseId,
        ];
        // Ngoài CTĐT: lấy CTĐT đã công bố có năm gần nhất.
        expect(await before(own), [course.id]);
        // Trong CTĐT: chỉ dùng danh sách của chính CTĐT đó.
        expect(await before(far), [base26.id]);

        // Sinh viên không đăng ký được khi chưa học môn tiên quyết.
        await terms.saveTermCourses(admin, term.id!, [
          course.id!,
          advanced.id!,
        ]);
        final now = DateTime.now().toUtc();
        await AcademicTerm.db.updateRow(
          db,
          (await AcademicTerm.db.findById(db, term.id!))!.copyWith(
            round1SeniorStartAt: now.subtract(const Duration(days: 1)),
            round1JuniorStartAt: now.subtract(const Duration(days: 1)),
            round1EndAt: now.add(const Duration(days: 1)),
          ),
        );
        final section = await addSection('FIX201_01', of: advanced);
        await sections.openSection(admin, section.id);
        await addStudent('24110001', versionId: own);
        await expectLater(
          StudentEndpoint().registerSection(signIn('sv-24110001'), section.id),
          fails('PREREQUISITE_NOT_MET'),
        );
      },
    );

    test('L02: capacity cannot drop below the enrolled students', () async {
      final section = await addSection('FIX101_01');
      for (final code in ['24110001', '24110002', '24110003']) {
        await enroll(await addStudent(code), section.id);
      }
      CourseSectionInput capacity(int value) => _section(
        course,
        term,
        lecturer,
        'FIX101_01',
        capacity: value,
      ).copyWith(id: section.id);
      await expectLater(
        sections.updateSection(admin, capacity(2)),
        fails('INVALID_CAPACITY', '3 sinh viên'),
      );
      expect(
        (await CourseSection.db.findById(db, section.id))!.capacity,
        30,
      );
      expect((await sections.updateSection(admin, capacity(3))).capacity, 3);
    });

    test('L03: a new timetable cannot clash with the students', () async {
      final other = await addCourse('FIX102');
      await terms.saveTermCourses(admin, term.id!, [course.id!, other.id!]);
      final section = await addSection('FIX101_01');
      final second = await addSection('FIX102_01', of: other, day: 3);
      final busy = await addStudent('24110001');
      await enroll(busy, section.id);
      await enroll(await addStudent('24110002'), section.id);
      await enroll(busy, second.id);

      // Khác giảng viên và phòng: chỉ còn sinh viên bị trùng.
      final user = await account('fix-teacher-2', AccountRole.lecturer);
      final lecturer2 = await Lecturer.db.insertRow(
        db,
        Lecturer(
          userAccountId: user.id!,
          lecturerCode: 'GV-FIX-2',
          teachingStatus: LecturerStatus.active,
        ),
      );
      CourseSectionInput move(int day) => _section(
        course,
        term,
        lecturer2,
        'FIX101_01',
        day: day,
        room: 'B202',
      ).copyWith(id: section.id);
      await expectLater(
        sections.updateSection(admin, move(3)),
        fails('STUDENT_TIMETABLE_CONFLICT', '24110001 (lớp FIX102_01)'),
      );
      final slots = await TimetableSlot.db.find(
        db,
        where: (t) => t.courseSectionId.equals(section.id),
      );
      expect(slots.single.dayOfWeek, 2);
      expect(
        (await sections.updateSection(
          admin,
          move(4),
        )).timetable.single.dayOfWeek,
        4,
      );
    });

    test('L04: periods after 12 are rejected', () async {
      await expectLater(
        addSection('FIX101_01', start: 11),
        fails('INVALID_TIMETABLE', '12 tiết'),
      );
      expect(
        (await addSection('FIX101_01', start: 10)).timetable.single.endPeriod,
        12,
      );
    });

    test('L05: only one term is ACTIVE', () async {
      await terms.updateTerm(
        admin,
        _term(2026).copyWith(id: term.id, status: 'ACTIVE'),
      );
      final next = await terms.createTerm(admin, _term(2027));
      await expectLater(
        terms.updateTerm(
          admin,
          _term(2027).copyWith(id: next.id, status: 'ACTIVE'),
        ),
        fails('INVALID_TERM_STATUS', 'HK1 2026-2027'),
      );
      await expectLater(
        terms.createTerm(admin, _term(2028).copyWith(status: 'ACTIVE')),
        fails('INVALID_TERM_STATUS'),
      );
      // Đóng học kỳ cũ rồi mới mở học kỳ mới.
      await terms.updateTerm(
        admin,
        _term(2026).copyWith(id: term.id, status: 'CLOSED'),
      );
      expect(
        (await terms.updateTerm(
          admin,
          _term(2027).copyWith(id: next.id, status: 'ACTIVE'),
        )).status,
        'ACTIVE',
      );
    });

    test('L06: terms do not overlap and the school year is valid', () async {
      await expectLater(
        terms.createTerm(admin, _term(2026).copyWith(termName: 'HK2')),
        fails('TERM_DATES_OVERLAP', '01/09/2026'),
      );
      for (final year in ['2026', '2026-2028', '2027-2026', 'abc']) {
        await expectLater(
          terms.createTerm(admin, _term(2027).copyWith(academicYear: year)),
          fails('INVALID_TERM', 'YYYY-YYYY'),
          reason: year,
        );
      }
      expect(await AcademicTerm.db.count(db), 1);
    });

    test('L10: the timetable of a finished term is kept', () async {
      final section = await addSection('FIX101_01');
      final cancelled = await addSection('FIX101_02', day: 3);
      final student = await addStudent('24110001');
      await sections.openSection(admin, section.id);
      await enroll(student, section.id, status: 'COMPLETED');
      await enroll(student, cancelled.id, status: 'CANCELLED');
      final timetable = await StudentEndpoint().getMyTimetable(
        signIn('sv-24110001'),
        term.id!,
      );
      expect(timetable.single.section.id, section.id);
      // Client chỉ vẽ buổi học có trạng thái này.
      expect(timetable.single.status, 'ENROLLED');
      expect(timetable.single.section.timetable, hasLength(1));
    });

    test('L15: audit log uses labelled codes and Vietnam time', () async {
      final section = await addSection('FIX101_01');
      final adminId = (await UserAccount.db.findFirstRow(
        db,
        where: (t) => t.authUserId.equals('fix-admin'),
      ))!.id!;
      await AuditLog.db.insertRow(
        db,
        AuditLog(
          actorUserAccountId: adminId,
          action: 'GRADE_WINDOW_SET',
          details: 'cũ',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      await sections.setGradeEntryWindow(
        admin,
        section.id,
        DateTime.utc(2026, 12, 31, 17),
        DateTime.utc(2027, 1, 10, 16, 59),
      );
      final page = await AuditLogEndpoint().getLogs(
        admin,
        action: 'GRADE_WINDOW_UPDATED',
      );
      expect(page.total, 2);
      expect(page.items.map((l) => l.action).toSet(), {'GRADE_WINDOW_UPDATED'});
      expect(
        page.items.first.details,
        allOf(contains('01/01/2027 00:00'), contains('10/01/2027 23:59')),
      );
    });

    test('L17: grade entry cannot start before the term', () async {
      final section = await addSection('FIX101_01');
      await expectLater(
        sections.setGradeEntryWindow(
          admin,
          section.id,
          DateTime.utc(2026, 8, 30),
          DateTime.utc(2027, 1, 10),
        ),
        fails('INVALID_GRADE_WINDOW', '01/09/2026'),
      );
      // 00:00 ngày 01/09 giờ Việt Nam là 17:00 UTC ngày 31/08.
      await sections.setGradeEntryWindow(
        admin,
        section.id,
        DateTime.utc(2026, 8, 31, 17),
        DateTime.utc(2027, 1, 10),
      );
    });

    test('grade files saved by openpyxl can be read', () async {
      final section = await addSection('CS101-01');
      await enroll(await addStudent('23110001'), section.id);
      final preview = await sections.validateGradeFile(
        teacher,
        section.id,
        await File('test/fixtures/grades_openpyxl.xlsx').readAsBytes(),
      );
      expect(preview.errors.map((e) => e.message), isEmpty);
      expect(preview.rows.single.totalScore, 8.5);
    });

    /// CTĐT 2024 đã công bố với các môn ở học kỳ [semester].
    Future<int> publishedVersion(
      List<Course> items, {
      int semester = 1,
    }) async {
      final curriculum = await Curriculum.db.insertRow(
        db,
        Curriculum(
          code: 'FIX-CTDT',
          name: 'FIX-CTDT',
          majorCode: 'FIX-CTDT',
          status: 'ACTIVE',
        ),
      );
      final version = await CurriculumVersion.db.insertRow(
        db,
        CurriculumVersion(
          curriculumId: curriculum.id!,
          versionCode: 'FIX-2024',
          effectiveYear: 2024,
          status: 'PUBLISHED',
        ),
      );
      for (final item in items) {
        await CurriculumItem.db.insertRow(
          db,
          CurriculumItem(
            curriculumVersionId: version.id!,
            courseId: item.id!,
            semester: semester,
            isRequired: true,
          ),
        );
      }
      return version.id!;
    }

    Future<void> openRegistration() async {
      final now = DateTime.now().toUtc();
      await AcademicTerm.db.updateRow(
        db,
        (await AcademicTerm.db.findById(db, term.id!))!.copyWith(
          round1SeniorStartAt: now.subtract(const Duration(days: 1)),
          round1JuniorStartAt: now.subtract(const Duration(days: 1)),
          round1EndAt: now.add(const Duration(days: 1)),
        ),
      );
    }

    CourseSectionInput sectionInput(int id, String status) => _section(
      course,
      term,
      lecturer,
      'FIX101_01',
    ).copyWith(id: id, status: status);

    test('N01: a cancelled class with students is not reopened', () async {
      final section = await addSection('FIX101_01');
      final student = await addStudent('24110001');
      final enrollment = await enroll(student, section.id);
      await sections.openSection(admin, section.id);
      await sections.cancelSection(admin, section.id, reason: 'Ít SV');

      for (final status in ['OPEN', 'CLOSED', 'DRAFT']) {
        await expectLater(
          sections.updateSection(admin, sectionInput(section.id, status)),
          fails('INVALID_SECTION_STATUS', '1 đăng ký'),
        );
      }
      await expectLater(
        sections.openSection(admin, section.id),
        fails('INVALID_SECTION_STATUS'),
      );
      // Sửa thông tin lớp đã hủy vẫn được, trạng thái và lý do giữ nguyên.
      final edited = await sections.updateSection(
        admin,
        sectionInput(section.id, 'CANCELLED').copyWith(capacity: 25),
      );
      expect((edited.status, edited.cancelReason), ('CANCELLED', 'Ít SV'));
      expect(
        (await Enrollment.db.findById(db, enrollment.id!))!.status,
        'SECTION_CANCELLED',
      );
    });

    test('N01: a cancelled class without students can be reopened', () async {
      final section = await addSection('FIX101_01');
      await sections.cancelSection(admin, section.id, reason: 'Nhầm');
      final open = await sections.openSection(admin, section.id);
      expect((open.status, open.cancelReason), ('OPEN', null));
    });

    test('N01: a class with students cannot go back to draft', () async {
      final section = await addSection('FIX101_01');
      final row = await enroll(await addStudent('24110001'), section.id);
      await sections.openSection(admin, section.id);
      await expectLater(
        sections.updateSection(admin, sectionInput(section.id, 'DRAFT')),
        fails('INVALID_SECTION_STATUS', '1 sinh viên'),
      );
      // Sinh viên tự hủy thì lớp trống, về nháp được.
      await Enrollment.db.updateRow(db, row.copyWith(status: 'CANCELLED'));
      final draft = await sections.updateSection(
        admin,
        sectionInput(section.id, 'DRAFT'),
      );
      expect(draft.status, 'DRAFT');
    });

    test('N05: hidden courses offer no class to register', () async {
      final section = await addSection('FIX101_01');
      await sections.openSection(admin, section.id);
      await openRegistration();
      await addStudent('26110001', versionId: await publishedVersion([course]));
      final me = signIn('sv-26110001');
      Future<List<CourseSectionDto>> offered() async =>
          (await StudentEndpoint().getRegistrationPlan(
            me,
            term.id!,
          )).courses.single.sections;

      expect(await offered(), hasLength(1));
      await CourseEndpoint().deleteCourse(admin, course.id!);
      expect(await offered(), isEmpty);
      expect(await sections.getAvailableSections(me), isEmpty);
      // Kích hoạt lại thì lớp hiện lại.
      await CourseEndpoint().updateCourse(
        admin,
        CourseDto(
          id: course.id,
          code: course.code,
          name: course.name,
          credits: course.credits,
          isActive: true,
        ),
      );
      expect(await offered(), hasLength(1));
    });

    test(
      'N06: free seats exclude the reserved ones for on-plan students',
      () async {
        final section = await addSection('FIX101_01');
        await sections.updateSection(
          admin,
          sectionInput(section.id, 'OPEN').copyWith(
            capacity: 3,
            reservedSeats: 2,
          ),
        );
        await openRegistration();
        final versionId = await publishedVersion([course]);
        // Năm nhập học 2026: môn ở học kỳ 1 là đúng kế hoạch của HK1 2026-2027.
        Future<Session> joined(String code, int year) async {
          final student = await addStudent(code, versionId: versionId);
          await Student.db.updateRow(db, student.copyWith(admissionYear: year));
          return signIn('sv-$code');
        }

        final onPlan = await joined('26110001', 2026);
        final late = await joined('25110001', 2025);
        Future<int> seats(Session me) async =>
            (await StudentEndpoint().getRegistrationPlan(
              me,
              term.id!,
            )).courses.single.sections.single.availableSeats;

        expect(await seats(onPlan), 1);
        expect(await seats(late), 3);
        await enroll(await addStudent('26110002'), section.id);
        expect(await seats(onPlan), 0);
        expect(await seats(late), 2);
        expect(
          (await sections.getAvailableSections(onPlan)).single.availableSeats,
          0,
        );
        await expectLater(
          StudentEndpoint().registerSection(onPlan, section.id),
          fails('PLANNED_SEATS_FULL'),
        );
        await StudentEndpoint().registerSection(late, section.id);
        // Admin vẫn thấy tổng số chỗ trống.
        final detail = await sections.getSectionDetails(admin, section.id);
        expect(detail.availableSeats, 1);
      },
    );

    test('N08: grade windows of a term come in one request', () async {
      final first = await addSection('FIX101_01');
      final second = await addSection('FIX101_02', day: 3);
      final graded = await enroll(await addStudent('24110001'), second.id);
      await Enrollment.db.updateRow(
        db,
        graded.copyWith(submittedAt: DateTime.now().toUtc()),
      );
      for (final section in [first, second]) {
        await CourseSection.db.updateRow(
          db,
          (await CourseSection.db.findById(db, section.id))!.copyWith(
            gradeEntryStartAt: DateTime.utc(2025, 1, 1),
            gradeEntryEndAt: DateTime.utc(2025, 2, 1),
          ),
        );
      }
      final all = await sections.getTermGradeWindowStatuses(admin, term.id!);
      expect(all.map((w) => w.sectionId), [first.id, second.id]);
      expect(all.map((w) => w.canExtend), [true, true]);
      for (final item in all) {
        final one = await sections.getGradeWindowStatus(admin, item.sectionId);
        expect((item.state, item.canExtend), (one.state, one.canExtend));
      }
      await expectLater(
        sections.getTermGradeWindowStatuses(teacher, term.id!),
        throwsA(isA<AppException>()),
      );
    });

    test('N09: course codes have only plain letters and digits', () async {
      final courses = CourseEndpoint();
      CourseDto dto(String code, {int? id}) => CourseDto(
        id: id,
        code: code,
        name: 'Môn thử',
        credits: 3,
        isActive: true,
      );
      for (final code in ['TÉT990099', 'AB @#1', 'AB-1']) {
        await expectLater(
          courses.createCourse(admin, dto(code)),
          fails('INVALID_COURSE_CODE'),
        );
      }
      expect(
        (await courses.createCourse(admin, dto(' new101 '))).code,
        'NEW101',
      );
      // Môn cũ có mã sai định dạng vẫn sửa được thông tin khác.
      final old = await addCourse('CŨ 1');
      final edited = await courses.updateCourse(admin, dto('CŨ 1', id: old.id));
      expect(edited.name, 'Môn thử');
      await expectLater(
        courses.updateCourse(admin, dto('MỚI1', id: old.id)),
        fails('INVALID_COURSE_CODE'),
      );
    });

    test('N04: specialization courses come from the curriculum', () async {
      final ai = await addCourse('FIX301');
      final web = await addCourse('FIX302');
      final option = await addCourse('FIX303');
      // Môn trùng tên với chuyên ngành.
      await Course.db.insertRow(
        db,
        Course(
          code: 'FIX304',
          name: 'Công nghệ phần mềm',
          credits: 3,
          isActive: true,
        ),
      );
      final versionId = await publishedVersion([course]);
      final specs = <Specialization>[];
      for (final (code, name) in [
        ('TTNT', 'Trí tuệ nhân tạo'),
        ('CNPM', 'Công nghệ phần mềm'),
      ]) {
        specs.add(
          await Specialization.db.insertRow(
            db,
            Specialization(
              curriculumVersionId: versionId,
              startSemester: 6,
              code: code,
              name: name,
            ),
          ),
        );
      }
      var order = 0;
      Future<int> group(String name, {int? parent, int? spec}) async =>
          (await CurriculumGroup.db.insertRow(
            db,
            CurriculumGroup(
              curriculumVersionId: versionId,
              groupCode: 'G${++order}',
              groupName: name,
              groupOrder: order,
              groupType: 'REQUIRED',
              parentGroupId: parent,
              specializationId: spec,
            ),
          )).id!;
      Future<void> put(Course item, int groupId, {bool required = true}) =>
          CurriculumItem.db.insertRow(
            db,
            CurriculumItem(
              curriculumVersionId: versionId,
              courseId: item.id!,
              semester: 6,
              isRequired: required,
              groupId: groupId,
            ),
          );
      final root = await group('Kiến thức chuyên ngành (lý thuyết)');
      final aiGroup = await group('TTNT', parent: root, spec: specs[0].id);
      final webGroup = await group('CNPM', parent: root, spec: specs[1].id);
      await put(ai, aiGroup);
      await put(option, aiGroup, required: false);
      await put(web, webGroup);

      const question = 'Gợi ý môn chuyên ngành cho mình';
      final student = await addStudent('24110001', versionId: versionId);
      final undecided = await StudentQuestionService.answer(
        db,
        student,
        question,
      );
      expect(undecided, contains('chưa chọn chuyên ngành'));
      expect(undecided, contains('Trí tuệ nhân tạo'));
      expect(undecided, isNot(contains('FIX30')));

      final mine = await StudentQuestionService.answer(
        db,
        student.copyWith(specializationId: specs[0].id),
        question,
      );
      expect(mine, contains('Môn FIX301 (FIX301): 3 tín chỉ, học kỳ 6'));
      expect(mine, contains('Tự chọn:\n- Môn FIX303'));
      expect(mine, isNot(contains('FIX302')));
      expect(mine, isNot(contains('FIX101')));

      final other = await StudentQuestionService.answer(
        db,
        student.copyWith(specializationId: specs[0].id),
        'Chuyên ngành công nghệ phần mềm có những môn nào?',
      );
      expect(other, contains('FIX302'));
      expect(other, isNot(contains('FIX301')));
    });

    test('D07: draft classes stay out of the student timetable', () async {
      final section = await addSection('FIX101_01');
      await enroll(await addStudent('24110001'), section.id);
      Future<int> shown() async => (await StudentEndpoint().getMyTimetable(
        signIn('sv-24110001'),
        term.id!,
      )).length;
      expect(await shown(), 0);
      await sections.openSection(admin, section.id);
      expect(await shown(), 1);
    });

    test('D01: courses of one semester can be studied together', () async {
      final advanced = await addCourse('FIX201');
      final versionId = await publishedVersion([course, advanced]);
      await Prerequisite.db.insertRow(
        db,
        Prerequisite(
          courseId: advanced.id!,
          prerequisiteCourseId: course.id!,
          curriculumVersionId: versionId,
          relationType: 'PREREQUISITE',
        ),
      );
      await terms.saveTermCourses(admin, term.id!, [course.id!, advanced.id!]);
      await openRegistration();
      final before = await addSection('FIX101_01');
      final other = await addSection('FIX101_02', day: 4);
      final after = await addSection('FIX201_01', of: advanced, day: 3);
      for (final section in [before, other, after]) {
        await sections.openSection(admin, section.id);
      }
      await addStudent('24110001', versionId: versionId);
      final me = signIn('sv-24110001');
      final student = StudentEndpoint();

      await expectLater(
        student.registerSection(me, after.id),
        fails('PREREQUISITE_NOT_MET', 'Được học song song: hãy đăng ký Môn'),
      );
      final first = await student.registerSection(me, before.id);
      final second = await student.registerSection(me, after.id);
      // Đổi lớp môn học trước vẫn được; hủy thì phải hủy môn sau trước.
      final moved = await student.switchSection(
        me,
        first.enrollmentId,
        other.id,
      );
      await expectLater(
        student.cancelRegistration(me, moved.enrollmentId),
        fails('PARALLEL_COURSE_REGISTERED', 'Hãy hủy Môn FIX201 (FIX201)'),
      );
      await student.cancelRegistration(me, second.enrollmentId);
      await student.cancelRegistration(me, moved.enrollmentId);

      // CTĐT xếp khác học kỳ thì phải đạt trước.
      final item = (await CurriculumItem.db.findFirstRow(
        db,
        where: (t) => t.courseId.equals(advanced.id!),
      ))!;
      await CurriculumItem.db.updateRow(db, item.copyWith(semester: 2));
      await student.registerSection(me, before.id);
      await expectLater(
        student.registerSection(me, after.id),
        fails('PREREQUISITE_NOT_MET', 'Môn FIX101 (FIX101).'),
      );
    });

    test('a missing prerequisite is named', () async {
      final advanced = await addCourse('FIX201');
      final versionId = await publishedVersion([course, advanced]);
      await Prerequisite.db.insertRow(
        db,
        Prerequisite(
          courseId: advanced.id!,
          prerequisiteCourseId: course.id!,
          curriculumVersionId: versionId,
          relationType: 'PREREQUISITE',
        ),
      );
      await terms.saveTermCourses(admin, term.id!, [course.id!, advanced.id!]);
      await openRegistration();
      final section = await addSection('FIX201_01', of: advanced);
      await sections.openSection(admin, section.id);
      await addStudent('24110001', versionId: versionId);
      await expectLater(
        StudentEndpoint().registerSection(signIn('sv-24110001'), section.id),
        fails('PREREQUISITE_NOT_MET', 'Môn FIX101 (FIX101)'),
      );
    });
  });
}

AcademicTermInput _term(int year) => AcademicTermInput(
  academicYear: '$year-${year + 1}',
  termName: 'HK1',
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

CourseSectionInput _section(
  Course course,
  AcademicTerm term,
  Lecturer lecturer,
  String code, {
  int day = 2,
  int start = 1,
  int capacity = 30,
  String room = 'A101',
}) => CourseSectionInput(
  courseId: course.id!,
  termId: term.id!,
  teachingPhase: 1,
  lecturerId: lecturer.id!,
  sectionCode: code,
  capacity: capacity,
  minimumEnrollment: 1,
  reservedSeats: 0,
  timetable: [
    TimetableSlotDto(
      dayOfWeek: day,
      startPeriod: start,
      endPeriod: start + 2,
      room: room,
    ),
  ],
);

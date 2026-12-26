import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/student_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_section_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/student_question_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/student_registration_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_advisory_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_progress_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/auto_assignment_service.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/academic_endpoint.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'test_tools/contract_examples.dart';

void main() {
  withServerpod('Registration plan and eligibility', (builder, endpoints) {
    late Session session;
    late Session studentSession;
    late _Fixture f;
    setUp(() async {
      session = builder.build();
      f = await _Fixture.create(session);
      studentSession = builder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              f.authId,
              <Scope>{},
            ),
          )
          .build();
    });
    test(
      'roadmap relations do not change F17 registration conditions',
      () async {
        final prerequisite = await f.addCourse(session, 'ROADMAP-RELATED', 1);
        final endpoint = StudentEndpoint();
        final before = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        for (final type in ['PREREQUISITE', 'PRIOR', 'EQUIVALENT']) {
          await CurriculumCourseRelation.db.insertRow(
            session,
            CurriculumCourseRelation(
              curriculumVersionId: f.version.id!,
              courseId: f.course.id!,
              relatedCourseId: prerequisite.id!,
              relationType: type,
            ),
          );
        }
        final after = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        expect(after.toJson(), before.toJson());
        expect(after.eligible, isTrue);
        await Prerequisite.db.insertRow(
          session,
          Prerequisite(
            courseId: f.course.id!,
            prerequisiteCourseId: prerequisite.id!,
            curriculumVersionId: f.version.id,
          ),
        );
        final blocked = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        expect(blocked.eligible, isFalse);
        expect(
          blocked.checks.firstWhere((c) => c.code == 'PREREQUISITE').errorCode,
          'PREREQUISITE_NOT_MET',
        );
        await expectLater(
          endpoint.registerSection(studentSession, f.section.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'PREREQUISITE_NOT_MET',
            ),
          ),
        );
        await f.result(session, 'PASSED', course: prerequisite);
        expect(
          (await endpoint.checkRegistrationEligibility(
            studentSession,
            f.section.id!,
          )).eligible,
          isTrue,
        );
      },
    );

    test(
      'graduation thesis: needs the specialty project and 125 credits',
      () async {
        final project = await f.addCourse(session, 'TLCN', 7);
        final bulk = await f.addCourse(session, 'BULK', 1);
        await Course.db.updateRow(
          session,
          project.copyWith(name: 'Tiểu luận chuyên ngành HTTT', credits: 5),
        );
        await Course.db.updateRow(session, bulk.copyWith(credits: 119));
        await Course.db.updateRow(
          session,
          f.course.copyWith(name: 'Khóa luận tốt nghiệp'),
        );
        final endpoint = StudentEndpoint();
        Future<RegistrationConditionDto> condition() async =>
            (await endpoint.checkRegistrationEligibility(
              studentSession,
              f.section.id!,
            )).checks.firstWhere((c) => c.code == 'PREREQUISITE');
        Future<String?> ask() => StudentQuestionService.answer(
          session,
          f.student,
          'Điều kiện làm khóa luận là gì?',
        );

        final none = await condition();
        expect(none.errorCode, 'PREREQUISITE_NOT_MET');
        expect(
          none.message,
          'Chưa đủ điều kiện đăng ký khóa luận tốt nghiệp: chưa hoàn thành '
          'tiểu luận chuyên ngành, mới đạt 0/125 tín chỉ yêu cầu.',
        );

        // 124 tín chỉ, đã có tiểu luận: vẫn thiếu 1 tín chỉ.
        await f.result(session, 'PASSED', course: project);
        await f.result(session, 'PASSED', course: bulk);
        expect((await condition()).message, contains('124/125'));
        await expectLater(
          endpoint.registerSection(studentSession, f.section.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'PREREQUISITE_NOT_MET',
            ),
          ),
        );
        expect(
          await ask(),
          allOf(contains('đã đạt 124 tín chỉ'), contains('chưa đủ điều kiện')),
        );

        await Course.db.updateRow(session, bulk.copyWith(credits: 120));
        expect((await condition()).status, 'PASSED');
        expect(await ask(), contains('Bạn đã đủ điều kiện'));
        final done = await endpoint.registerSection(
          studentSession,
          f.section.id!,
        );
        expect(done.section.id, f.section.id);
      },
    );

    test(
      'outside curriculum: search by scope/query/page then register and cancel',
      () async {
        Future<CourseSection> outsideSection(String code) async {
          final course = await Course.db.insertRow(
            session,
            Course(
              code: '${f.authId}-$code',
              name: 'Điện tử $code',
              credits: 3,
              isActive: true,
            ),
          );
          final section = await f.addSection(session, code, course: course);
          // Không trùng lịch với lớp TARGET (thứ 2, tiết 1-3).
          await TimetableSlot.db.updateRow(
            session,
            (await TimetableSlot.db.findFirstRow(
              session,
              where: (t) => t.courseSectionId.equals(section.id!),
            ))!.copyWith(dayOfWeek: code == 'OUT-A' ? 3 : 4),
          );
          return section;
        }

        final a = await outsideSection('OUT-A');
        final b = await outsideSection('OUT-B');
        final endpoint = CourseSectionEndpoint();

        final outside = await endpoint.searchAvailableSections(
          studentSession,
          termId: f.term.id!,
          query: '  ĐIỆN TỬ ',
        );
        expect(outside.items.map((i) => i.section.id), [a.id, b.id]);
        expect(outside.items.every((i) => !i.isInCurriculum), isTrue);
        expect(outside.items.every((i) => i.canAttemptRegistration), isTrue);
        expect(outside.totalItems, 2);
        expect(outside.hasMore, isFalse);

        final page1 = await endpoint.searchAvailableSections(
          studentSession,
          termId: f.term.id!,
          query: '',
          pageSize: 1,
        );
        final page2 = await endpoint.searchAvailableSections(
          studentSession,
          termId: f.term.id!,
          query: '',
          page: 2,
          pageSize: 1,
        );
        expect(page1.hasMore, isTrue);
        expect(page2.hasMore, isFalse);
        expect(
          [page1.items.single.section.id, page2.items.single.section.id],
          [
            a.id,
            b.id,
          ],
        );

        final inside = await endpoint.searchAvailableSections(
          studentSession,
          termId: f.term.id!,
          query: f.course.code,
          scope: 'IN_CURRICULUM',
        );
        expect(inside.items.single.section.id, f.section.id);
        expect(inside.items.single.isInCurriculum, isTrue);

        final student = StudentEndpoint();
        final check = await student.checkRegistrationEligibility(
          studentSession,
          a.id!,
        );
        expect(check.eligible, isTrue);
        final enrollment = await student.registerSection(
          studentSession,
          a.id!,
        );
        expect(
          (await student.getMyTimetable(
            studentSession,
            f.term.id!,
          )).map((e) => e.section.id),
          contains(a.id),
        );

        final full = await endpoint.searchAvailableSections(
          studentSession,
          termId: f.term.id!,
          query: 'OUT-A',
        );
        expect(full.items.single.canAttemptRegistration, isFalse);
        expect(full.items.single.reasonCode, 'SECTION_FULL');

        await student.cancelRegistration(
          studentSession,
          enrollment.enrollmentId,
        );
        await expectLater(
          endpoint.searchAvailableSections(
            studentSession,
            termId: f.term.id!,
            query: '',
            scope: 'BAD',
          ),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'INVALID_SCOPE'),
          ),
        );
      },
    );

    test('courses of another specialization can be found, registered and '
        're-registered', () async {
      final endpoint = CourseSectionEndpoint();
      final student = StudentEndpoint();
      final specializations = [
        for (final code in ['A', 'B'])
          await Specialization.db.insertRow(
            session,
            Specialization(
              curriculumVersionId: f.version.id!,
              code: code,
              name: 'Chuyên ngành $code',
              startSemester: 1,
            ),
          ),
      ];
      await Student.db.updateRow(
        session,
        f.student.copyWith(specializationId: specializations[0].id),
      );
      final group = await CurriculumGroup.db.insertRow(
        session,
        CurriculumGroup(
          curriculumVersionId: f.version.id!,
          groupCode: 'SPEC-B',
          groupName: 'Chuyên ngành B',
          groupOrder: 1,
          specializationId: specializations[1].id,
        ),
      );
      final course = await f.addCourse(session, 'Khai phá dữ liệu', 1);
      final item = (await CurriculumItem.db.findFirstRow(
        session,
        where: (t) => t.courseId.equals(course.id!),
      ))!;
      await CurriculumItem.db.updateRow(
        session,
        item.copyWith(groupId: group.id),
      );
      final section = await f.addSection(session, 'SPEC-B', course: course);

      Future<List<int>> search(String scope) async => [
        for (final i in (await endpoint.searchAvailableSections(
          studentSession,
          termId: f.term.id!,
          query: 'khai pha du lieu',
          scope: scope,
        )).items)
          i.section.id,
      ];
      expect(await search('IN_CURRICULUM'), isEmpty);
      for (var i = 0; i < 2; i++) {
        expect(await search('OUTSIDE_CURRICULUM'), [section.id]);
        final enrollment = await student.registerSection(
          studentSession,
          section.id!,
        );
        await student.cancelRegistration(
          studentSession,
          enrollment.enrollmentId,
        );
      }

      // Sinh viên đúng chuyên ngành thấy môn này trong kế hoạch.
      await Student.db.updateRow(
        session,
        f.student.copyWith(specializationId: specializations[1].id),
      );
      expect(await search('IN_CURRICULUM'), [section.id]);
      expect(await search('OUTSIDE_CURRICULUM'), isEmpty);
    });

    test('graded students stay on the roster and keep their seat', () async {
      final other = await Student.db.insertRow(
        session,
        Student(
          userAccountId: f.otherAccount.id!,
          studentCode: '${f.authId}-graded',
          curriculumVersionId: f.version.id!,
          academicStatus: 'STUDYING',
        ),
      );
      await Enrollment.db.insertRow(
        session,
        _enrollment(other.id!, f.section.id!, 'COMPLETED').copyWith(
          gradeStatus: 'PUBLISHED',
          resultStatus: 'PASSED',
          publishedAt: DateTime.now().toUtc(),
          score: 8,
        ),
      );
      final admin = await UserAccount.db.insertRow(
        session,
        f.account.copyWith(
          id: null,
          authUserId: '${f.authId}-admin',
          schoolEmail: '${f.authId}-admin@test.edu.vn',
          role: AccountRole.admin,
        ),
      );
      final adminSession = builder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              admin.authUserId,
              <Scope>{},
            ),
          )
          .build();
      final endpoint = CourseSectionEndpoint();
      final roster = await endpoint.getRegisteredStudents(
        adminSession,
        f.section.id!,
      );
      expect(roster.single.studentCode, other.studentCode);
      expect(roster.single.status, 'COMPLETED');

      // Tìm lớp trên toàn bộ danh sách, theo mã lớp.
      final page = await endpoint.getSections(
        adminSession,
        query: f.section.sectionCode.toLowerCase(),
        pageSize: 1,
      );
      expect(page.total, 1);
      expect(page.items.single.currentEnrollment, 1);
      expect(page.items.single.availableSeats, 0);
      expect(
        (await endpoint.getSections(adminSession, query: 'khong-co')).total,
        0,
      );

      await expectLater(
        StudentEndpoint().registerSection(studentSession, f.section.id!),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'SECTION_FULL'),
        ),
      );
    });

    test('chatbot answers factual questions from the database', () async {
      Future<String?> ask(String question) =>
          StudentQuestionService.answer(session, f.student, question);
      final web = await f.addCourse(session, 'Lập trình Web thử', 2);
      final oop = await f.addCourse(session, 'Hướng đối tượng thử', 1);
      await Prerequisite.db.insertRow(
        session,
        Prerequisite(
          courseId: web.id!,
          prerequisiteCourseId: oop.id!,
          curriculumVersionId: f.version.id,
        ),
      );
      final first = await f.addSection(session, 'WEB-1', course: web);
      final second = await f.addSection(session, 'WEB-2', course: web);
      await CourseSection.db.updateRow(session, second.copyWith(capacity: 7));

      // Dữ liệu tư vấn đầy đủ của sinh viên, gồm lớp đang mở và giảng viên.
      final context = await AcademicAdvisoryService.getStudentAcademicContext(
        session,
        f.student,
      );
      expect(context!.availableSections, hasLength(2));

      for (final q in [
        'Môn học trước của Lập trình Web thử là gì?',
        'mon hoc truoc cua lap trinh web thu la gi',
      ]) {
        final answer = (await ask(q))!;
        expect(answer, contains(oop.code));
        expect(answer, contains('bạn chưa đạt'));
      }

      // Số chỗ của từng lớp, không gộp.
      final open = (await ask('Lập trình Web thử còn lớp nào?'))!;
      expect(open, contains('${first.sectionCode}: Thứ 3 tiết 1–3'));
      expect(open, contains('còn 1 chỗ'));
      expect(open, contains('còn 7 chỗ'));
      expect(open, isNot(contains('còn 8 chỗ')));

      final blocked = (await ask(
        'Tại sao tôi không đăng ký được Lập trình Web thử?',
      ))!;
      expect(blocked, contains('chưa đạt môn học trước'));
      expect(blocked, contains(oop.code));
      await f.result(session, 'PASSED', course: oop);
      expect(
        await ask('Tôi có đăng ký được Lập trình Web thử không?'),
        contains('đủ điều kiện'),
      );

      expect(
        await ask('Tôi đang đăng ký những môn nào?'),
        contains('chưa đăng ký học phần nào'),
      );
      final student = StudentEndpoint();
      await student.registerSection(studentSession, first.id!);
      expect(
        await ask('Các môn tôi đã đăng ký'),
        allOf(contains(first.sectionCode), contains('3 tín chỉ')),
      );
      await CourseSection.db.updateRow(
        session,
        first.copyWith(status: 'CANCELLED'),
      );
      await Enrollment.db.updateWhere(
        session,
        columnValues: (t) => [t.status('SECTION_CANCELLED')],
        where: (t) => t.sectionId.equals(first.id!),
      );
      expect(
        await ask('Các môn tôi đã đăng ký'),
        contains('Lớp đã bị nhà trường hủy'),
      );

      // Câu hỏi tư vấn vẫn để LLM trả lời.
      expect(await ask('Tôi nên học Lập trình Web thử không?'), isNull);
    });

    test(
      'unassigned student cannot register and gets no invented curriculum',
      () async {
        await Student.db.updateRow(
          session,
          f.student.copyWith(curriculumVersionId: null),
        );
        final before = await Enrollment.db.count(session);
        final endpoint = StudentEndpoint();
        expect(await endpoint.getMyStudyRoadmap(studentSession), isNull);
        expect(await endpoint.getMyCurriculum(studentSession), isNull);
        final result = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        expect(result.eligible, isFalse);
        expect(
          result.checks
              .firstWhere((c) => c.code == 'CURRICULUM_MEMBERSHIP')
              .errorCode,
          'COURSE_NOT_IN_CURRICULUM',
        );
        await expectLater(
          endpoint.registerSection(studentSession, f.section.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'COURSE_NOT_IN_CURRICULUM',
            ),
          ),
        );
        expect(await Enrollment.db.count(session), before);
      },
    );

    test('F27 reuses section checks and keeps F24 eligible-only', () async {
      final before = await Enrollment.db.count(session);
      final advisory = await endpoints.student.getRegistrationAdvisory(
        builder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            f.authId,
            <Scope>{},
          ),
        ),
        f.term.id!,
      );
      expect(advisory.termId, f.term.id);
      await saveContractExample('registration_advisory_eligible', advisory);
      final item = advisory.items.single;
      expect(item.eligible, isTrue);
      expect(item.eligibilityStatus, 'ELIGIBLE');
      expect(item.isPriority, isTrue);
      expect(item.priorityRank, 1);
      expect(item.reasonCode, 'REQUIRED_CURRICULUM');
      expect(item.sections.single.id, f.section.id);
      final direct = await StudentEndpoint().checkRegistrationEligibility(
        studentSession,
        f.section.id!,
      );
      expect(item.sectionChecks!.single.result.toJson(), direct.toJson());
      expect(
        item.checks!.map((c) => c.toJson()),
        direct.checks.map((c) => c.toJson()),
      );
      expect(
        item.evidence!.map((e) => e.code),
        containsAll([
          'CURRICULUM_REQUIREMENT',
          'ACADEMIC_STATUS',
          'CREDIT_LIMIT',
        ]),
      );
      final f24 = await StudentEndpoint().getRegistrationRecommendations(
        studentSession,
        f.term.id!,
      );
      expect(f24.single.toJson(), item.toJson());
      expect(await Enrollment.db.count(session), before);
    });

    test(
      'F27 explains unmet prerequisite without treating priority as eligibility',
      () async {
        final prerequisite = await f.addCourse(session, 'PREREQUISITE', 1);
        await Prerequisite.db.insertRow(
          session,
          Prerequisite(
            courseId: f.course.id!,
            prerequisiteCourseId: prerequisite.id!,
            curriculumVersionId: f.version.id,
          ),
        );
        final endpoint = StudentEndpoint();
        var advice = await endpoint.getRegistrationAdvisory(
          studentSession,
          f.term.id!,
        );
        var item = advice.items.firstWhere((c) => c.courseId == f.course.id);
        await saveContractExample('registration_advisory_blocked', advice);
        expect(item.eligible, isFalse);
        expect(item.eligibilityStatus, 'INELIGIBLE');
        expect(item.isPriority, isTrue);
        expect(
          item.checks!.firstWhere((c) => c.code == 'PREREQUISITE').errorCode,
          'PREREQUISITE_NOT_MET',
        );
        expect(item.sections, isEmpty);
        expect(
          await endpoint.getRegistrationRecommendations(
            studentSession,
            f.term.id!,
          ),
          isEmpty,
        );
        await f.result(session, 'PASSED', course: prerequisite);
        advice = await endpoint.getRegistrationAdvisory(
          studentSession,
          f.term.id!,
        );
        item = advice.items.firstWhere((c) => c.courseId == f.course.id);
        expect(item.eligible, isTrue);
        expect(
          item.checks!.firstWhere((c) => c.code == 'PREREQUISITE').status,
          'PASSED',
        );
        expect(
          (await endpoint.getRegistrationRecommendations(
            studentSession,
            f.term.id!,
          )).single.courseId,
          f.course.id,
        );
      },
    );

    test(
      'F27 separates required/elective retakes and excludes other curricula',
      () async {
        await f.result(session, 'FAILED');
        final elective = await f.addCourse(session, 'ELECTIVE', 1);
        final curriculumItem = (await CurriculumItem.db.findFirstRow(
          session,
          where: (t) =>
              t.curriculumVersionId.equals(f.version.id!) &
              t.courseId.equals(elective.id!),
        ))!;
        await CurriculumItem.db.updateRow(
          session,
          curriculumItem.copyWith(isRequired: false),
        );
        await f.result(session, 'FAILED', course: elective);
        await f.addSection(session, 'ELECTIVE', course: elective);
        final noSection = await f.addCourse(session, 'NO-SECTION', 2);
        final outside = await Course.db.insertRow(
          session,
          Course(
            code: '${f.authId}-OUTSIDE',
            name: 'Outside',
            credits: 3,
            isActive: true,
          ),
        );
        await f.addSection(session, 'OUTSIDE', course: outside);
        final advice = await StudentEndpoint().getRegistrationAdvisory(
          studentSession,
          f.term.id!,
        );
        final required = advice.items.firstWhere(
          (c) => c.courseId == f.course.id,
        );
        final optional = advice.items.firstWhere(
          (c) => c.courseId == elective.id,
        );
        final unopened = advice.items.firstWhere(
          (c) => c.courseId == noSection.id,
        );
        expect(required.reasonCode, 'RETAKE_REQUIRED');
        expect(required.priorityRank, 1);
        expect(optional.reasonCode, 'ELECTIVE_RETAKE_OPTION');
        expect(optional.eligible, isTrue);
        expect(optional.isPriority, isFalse);
        expect(optional.priorityRank, isNull);
        expect(unopened.eligible, isFalse);
        expect(unopened.checks!.single.errorCode, 'NO_OPEN_SECTIONS');
        expect(
          advice.items.map((c) => c.courseId),
          isNot(contains(outside.id)),
        );
      },
    );

    test(
      'F27 reports missing schedule as UNKNOWN and aggregates whole sections',
      () async {
        await TimetableSlot.db.deleteWhere(
          session,
          where: (t) => t.courseSectionId.equals(f.section.id!),
        );
        final endpoint = StudentEndpoint();
        var item = (await endpoint.getRegistrationAdvisory(
          studentSession,
          f.term.id!,
        )).items.single;
        expect(item.eligible, isNull);
        expect(item.eligibilityStatus, 'UNKNOWN');
        expect(
          item.checks!
              .firstWhere((c) => c.code == 'TIMETABLE_CONFLICT')
              .errorCode,
          'SECTION_INCOMPLETE',
        );
        expect(
          await endpoint.getRegistrationRecommendations(
            studentSession,
            f.term.id!,
          ),
          isEmpty,
        );
        await CourseSection.db.updateRow(
          session,
          f.section.copyWith(capacity: 0),
        );
        item = (await endpoint.getRegistrationAdvisory(
          studentSession,
          f.term.id!,
        )).items.single;
        expect(item.eligible, isFalse);
        expect(item.eligibilityStatus, 'INELIGIBLE');
        final valid = await f.addSection(session, 'VALID-ALTERNATIVE');
        item = (await endpoint.getRegistrationAdvisory(
          studentSession,
          f.term.id!,
        )).items.single;
        expect(item.eligible, isTrue);
        expect(item.sections.single.id, valid.id);
        expect(item.sectionChecks!.length, 2);
        expect(item.checks!.every((c) => c.status == 'PASSED'), isTrue);
        await CourseSection.db.updateRow(session, valid.copyWith(capacity: 0));
        await expectLater(
          endpoint.registerSection(studentSession, valid.id!),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'SECTION_FULL'),
          ),
        );
      },
    );

    test(
      'F27 explains closed registration without changing F24 errors',
      () async {
        await AcademicTerm.db.updateRow(
          session,
          f.term.copyWith(
            round1EndAt: DateTime.now().toUtc().subtract(
              const Duration(minutes: 1),
            ),
          ),
        );
        final endpoint = StudentEndpoint();
        final item = (await endpoint.getRegistrationAdvisory(
          studentSession,
          f.term.id!,
        )).items.single;
        expect(item.eligible, isFalse);
        expect(item.checks!.first.errorCode, 'REGISTRATION_CLOSED');
        await expectLater(
          endpoint.getRegistrationRecommendations(studentSession, f.term.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
      },
    );

    test(
      'progress exposes zero FINALIZED components without changing official results',
      () async {
        final academic = AcademicEndpoint();
        expect(
          (await academic.getMyProgress(
            studentSession,
          ))!.courses.single.totalScore,
          isNull,
        );
        final grade = await f.result(session, 'FAILED');
        final submittedAt = DateTime.now().toUtc();
        await Enrollment.db.updateRow(
          session,
          grade.copyWith(
            gradeStatus: 'FINALIZED',
            resultStatus: 'PENDING',
            publishedAt: null,
            processScore: 0,
            finalExamScore: 0,
            score: 0,
            submittedAt: submittedAt,
          ),
        );
        final progress = (await endpoints.academic.getMyProgress(
          builder.copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              f.authId,
              <Scope>{},
            ),
          ),
        ))!;
        final item = progress.courses.single;
        expect(item.processScore, 0);
        expect(item.finalExamScore, 0);
        expect(item.totalScore, 0);
        expect(item.gradeStatus, 'FINALIZED');
        expect(item.submittedAt, submittedAt);
        await saveContractExample('academic_progress_finalized_zero', progress);
        expect(item.score, 0);
        expect(item.status, 'IN_PROGRESS');
        expect(progress.gpa, isNull);
        expect(progress.earnedCredits, 0);
      },
    );

    test('progress hides draft, unsubmitted and unpublished grades', () async {
      final grade = await f.result(session, 'PASSED');
      for (final status in ['NOT_ENTERED', 'DRAFT', 'FINALIZED', 'PUBLISHED']) {
        await Enrollment.db.updateRow(
          session,
          grade.copyWith(
            gradeStatus: status,
            publishedAt: null,
            submittedAt: null,
            processScore: 9,
            finalExamScore: 9,
          ),
        );
        final item = (await AcademicEndpoint().getMyProgress(
          studentSession,
        ))!.courses.single;
        expect([
          item.processScore,
          item.finalExamScore,
          item.totalScore,
          item.gradeStatus,
          item.submittedAt,
        ], everyElement(isNull));
      }
    });

    test('retake keeps both terms and uses the newer term score', () async {
      final firstTerm = await AcademicTerm.db.updateRow(
        session,
        f.pastTerm.copyWith(
          academicYear: '2025-2026',
          termName: 'HK1',
          startAt: DateTime.utc(2025, 9),
          endAt: DateTime.utc(2026, 1),
        ),
      );
      final secondTerm = await AcademicTerm.db.updateRow(
        session,
        f.term.copyWith(
          academicYear: '2026-2027',
          termName: 'HK2',
          startAt: DateTime.utc(2026, 2),
          endAt: DateTime.utc(2026, 6),
        ),
      );
      final failed = await f.result(session, 'FAILED');
      await Enrollment.db.updateRow(
        session,
        failed.copyWith(
          processScore: 4,
          finalExamScore: 2,
          score: 3,
          submittedAt: DateTime.utc(2026, 1, 10),
        ),
      );
      final endpoint = AcademicEndpoint();
      var progress = (await endpoint.getMyProgress(studentSession))!;
      var course = progress.courses.single;
      expect(course.attempts!.single.termId, firstTerm.id);
      expect(course.attempts!.single.termName, 'HK1');
      expect(course.attempts!.single.totalScore, 3);
      expect(course.score, 3);

      final retake = await Enrollment.db.insertRow(
        session,
        _enrollment(f.student.id!, f.section.id!, 'ENROLLED'),
      );
      progress = (await endpoint.getMyProgress(studentSession))!;
      course = progress.courses.single;
      expect(course.attempts!.single.totalScore, 3);
      expect(course.score, 3);

      final submitted = DateTime.utc(2026, 6, 10);
      await Enrollment.db.updateRow(
        session,
        retake.copyWith(
          status: 'COMPLETED',
          gradeStatus: 'FINALIZED',
          processScore: 6,
          finalExamScore: 8,
          score: 7,
          submittedAt: submitted,
        ),
      );
      progress = (await endpoint.getMyProgress(studentSession))!;
      course = progress.courses.single;
      expect(course.attempts!.map((a) => a.termId), [
        secondTerm.id,
        firstTerm.id,
      ]);
      expect(course.attempts!.map((a) => a.totalScore), [7, 3]);
      expect(course.attempts!.first.processScore, 6);
      expect(course.attempts!.first.finalExamScore, 8);
      expect(course.attempts!.first.resultStatus, 'PENDING');
      expect(course.attempts!.last.resultStatus, 'FAILED');
      expect(course.score, 7);
      expect(course.scoreStatus, 'AVAILABLE');
      // Mon chua dat khong tinh vao GPA tich luy.
      expect(progress.gpa, isNull);
      expect(progress.gpa4, isNull);
      expect(progress.gpaStatus, 'NO_DATA');
      expect(progress.earnedCredits, 0);

      await Enrollment.db.updateRow(
        session,
        retake.copyWith(
          status: 'COMPLETED',
          gradeStatus: 'PUBLISHED',
          processScore: 6,
          finalExamScore: 8,
          score: 7,
          submittedAt: submitted,
          publishedAt: submitted,
          resultStatus: 'PASSED',
        ),
      );
      progress = (await endpoint.getMyProgress(studentSession))!;
      course = progress.courses.single;
      expect(course.attempts!.map((a) => a.totalScore), [7, 3]);
      expect(course.attempts!.map((a) => a.resultStatus), ['PASSED', 'FAILED']);
      expect(course.score, 7);
      expect(progress.gpa, 7);
      expect(progress.gpa4, 3);
      expect(progress.earnedCredits, 3);
      await saveContractExample('academic_progress_retake_two_terms', progress);

      // Sua diem cua ky cu sau ky moi khong doi thu tu hoc ky.
      await Enrollment.db.updateRow(
        session,
        failed.copyWith(
          processScore: 4,
          finalExamScore: 2,
          score: 3,
          submittedAt: DateTime.utc(2027, 1),
        ),
      );
      course = (await endpoint.getMyProgress(studentSession))!.courses.single;
      expect(course.score, 7);
      expect(course.attempts!.map((a) => a.termId), [
        secondTerm.id,
        firstTerm.id,
      ]);

      // Huy luot hoc moi chi xoa luot do khoi lich su xem diem.
      await Enrollment.db.updateRow(
        session,
        retake.copyWith(status: 'CANCELLED'),
      );
      course = (await endpoint.getMyProgress(studentSession))!.courses.single;
      expect(course.attempts!.single.totalScore, 3);
      expect(course.score, 3);
    });

    test(
      'latest submitted components stay together; GPA keeps official policy',
      () async {
        final now = DateTime.now().toUtc();
        final old = await f.result(session, 'PASSED');
        await Enrollment.db.updateRow(
          session,
          old.copyWith(
            processScore: 7,
            finalExamScore: 9,
            submittedAt: now.subtract(const Duration(days: 2)),
          ),
        );
        final latest = await f.result(session, 'FAILED');
        await Enrollment.db.updateRow(
          session,
          latest.copyWith(
            processScore: 0,
            finalExamScore: null,
            score: 2,
            submittedAt: now.subtract(const Duration(days: 1)),
          ),
        );
        final draft = await f.result(session, 'PASSED');
        await Enrollment.db.updateRow(
          session,
          draft.copyWith(
            gradeStatus: 'DRAFT',
            publishedAt: null,
            processScore: 10,
            finalExamScore: 10,
            submittedAt: now,
          ),
        );
        var progress = (await AcademicEndpoint().getMyProgress(
          studentSession,
        ))!;
        var item = progress.courses.single;
        expect(item.processScore, 0);
        expect(item.finalExamScore, isNull); // Khong lay 9 cua luot truoc.
        expect(item.totalScore, 2);
        expect(item.gradeStatus, 'PUBLISHED');
        expect(item.score, 2);
        expect(item.scoreStatus, 'AVAILABLE');
        expect(progress.gpa, 8);
        expect(progress.gpa4, 3.5);
        expect(progress.earnedCredits, 3);
        await Enrollment.db.updateRow(
          session,
          draft.copyWith(
            gradeStatus: 'FINALIZED',
            publishedAt: null,
            processScore: 1,
            finalExamScore: 2,
            score: 1.5,
            submittedAt: now,
          ),
        );
        progress = (await AcademicEndpoint().getMyProgress(studentSession))!;
        item = progress.courses.single;
        expect(
          [item.processScore, item.finalExamScore, item.totalScore],
          [1, 2, 1.5],
        );
        expect(item.gradeStatus, 'FINALIZED');
        expect(item.score, 1.5);
        expect(progress.gpa, 8);
        expect(progress.earnedCredits, 3);
        await Enrollment.db.updateRow(
          session,
          draft.copyWith(status: 'CANCELLED'),
        );
        expect(
          (await AcademicEndpoint().getMyProgress(
            studentSession,
          ))!.courses.single.totalScore,
          2,
        );
      },
    );

    test('P1 student APIs enforce ownership and reject other roles', () async {
      await f.result(session, 'PASSED');
      await Student.db.insertRow(
        session,
        Student(
          userAccountId: f.otherAccount.id!,
          studentCode: '${f.authId}-other',
          curriculumVersionId: f.version.id!,
          academicStatus: 'STUDYING',
        ),
      );
      final other = builder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              f.otherAccount.authUserId,
              <Scope>{},
            ),
          )
          .build();
      final own = (await AcademicEndpoint().getMyProgress(other))!;
      expect(own.courses.single.totalScore, isNull);
      expect(own.courses.single.score, isNull);
      expect(own.courses.single.attempts, isEmpty);
      expect(
        (await StudentEndpoint().getRegistrationAdvisory(
          other,
          f.term.id!,
        )).items.single.eligible,
        isTrue,
      );
      for (final role in [AccountRole.admin, AccountRole.lecturer]) {
        await UserAccount.db.updateRow(session, f.account.copyWith(role: role));
        await expectLater(
          AcademicEndpoint().getMyProgress(studentSession),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN'),
          ),
        );
        await expectLater(
          StudentEndpoint().getRegistrationAdvisory(studentSession, f.term.id!),
          throwsA(
            isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN'),
          ),
        );
      }
      await expectLater(
        StudentEndpoint().getRegistrationAdvisory(session, f.term.id!),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'AUTH_REQUIRED'),
        ),
      );
    });

    test('F14 returns all checks, credits, and performs no write', () async {
      final before = await Enrollment.db.count(session);
      final result = await endpoints.student.checkRegistrationEligibility(
        builder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            f.authId,
            <Scope>{},
          ),
        ),
        f.section.id!,
      );
      expect(result.eligible, isTrue);
      expect(result.registeredCredits, 0);
      expect(result.requestedCredits, 3);
      expect(result.projectedCredits, 3);
      expect(result.maxAllowedCredits, 28);
      expect(result.checks.map((c) => c.code), [
        'REGISTRATION_PERIOD',
        'STUDENT_STATUS',
        'CURRICULUM_MEMBERSHIP',
        'COURSE_STATUS',
        'SECTION_STATUS',
        'ACADEMIC_RESULT',
        'PREREQUISITE',
        'DUPLICATE_ENROLLMENT',
        'CREDIT_LIMIT',
        'TIMETABLE_CONFLICT',
        'SECTION_CAPACITY',
      ]);
      expect(await Enrollment.db.count(session), before);
    });
    test(
      'context and F17 follow the sole open term; F18 remains independent',
      () async {
        final endpoint = StudentEndpoint();
        final now = DateTime.now().toUtc();
        var context = await endpoint.getRegistrationContext(studentSession);
        expect(context.status, 'OPEN');
        expect(context.term?.id, f.term.id);
        expect(context.roundNumber, 1);
        expect(context.editablePhases, [1, 2]);
        expect(context.windowStartAt, f.term.round1SeniorStartAt);
        expect(context.serverTime.isUtc, isTrue);
        final enrollment = await endpoint.registerSection(
          studentSession,
          f.section.id!,
        );
        await f.result(session, 'PASSED');
        expect(
          (await endpoint.getMyRegistrations(
            studentSession,
          )).single.enrollmentId,
          enrollment.enrollmentId,
        );
        await expectLater(
          endpoint.getMyRegistrations(studentSession, termId: f.pastTerm.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        await expectLater(
          CourseSectionEndpoint().getAvailableSections(
            studentSession,
            termId: f.pastTerm.id!,
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        await expectLater(
          endpoint.getRegistrationPlan(studentSession, f.pastTerm.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );

        final adjustment = await AcademicTerm.db.updateRow(
          session,
          f.term.copyWith(
            round1EndAt: now.subtract(const Duration(hours: 1)),
            round2SeniorStartAt: now.subtract(const Duration(minutes: 1)),
            round2JuniorStartAt: now.subtract(const Duration(minutes: 1)),
            round2EndAt: now.add(const Duration(minutes: 1)),
          ),
        );
        context = await endpoint.getRegistrationContext(studentSession);
        expect(context.status, 'OPEN');
        expect(context.roundNumber, 2);
        expect(context.editablePhases, [2]);
        expect(context.windowStartAt, adjustment.round2SeniorStartAt);

        await AcademicTerm.db.updateRow(
          session,
          adjustment.copyWith(
            round2EndAt: now.subtract(const Duration(seconds: 1)),
          ),
        );
        context = await endpoint.getRegistrationContext(studentSession);
        expect(context.status, 'CLOSED');
        expect(context.term, isNull);
        await expectLater(
          CourseSectionEndpoint().getAvailableSections(studentSession),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        await expectLater(
          endpoint.getMyRegistrations(studentSession),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        await expectLater(
          endpoint.getRegistrationPlan(studentSession, f.term.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        final expiredCheck = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        expect(expiredCheck.checks.first.errorCode, 'REGISTRATION_CLOSED');
        await expectLater(
          endpoint.registerSection(studentSession, f.section.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        await expectLater(
          endpoint.cancelRegistration(studentSession, enrollment.enrollmentId),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'REGISTRATION_CLOSED',
            ),
          ),
        );
        expect(
          (await endpoint.getMyTimetable(
            studentSession,
            f.term.id!,
          )).single.enrollmentId,
          enrollment.enrollmentId,
        );
      },
    );
    test('multiple open terms block reads, preflight and writes', () async {
      final endpoint = StudentEndpoint();
      await AcademicTerm.db.insertRow(
        session,
        f.term.copyWith(id: null, termName: '${f.authId}-other-open'),
      );
      expect(
        (await endpoint.getRegistrationContext(studentSession)).status,
        'MULTIPLE_OPEN_TERMS',
      );
      final check = await endpoint.checkRegistrationEligibility(
        studentSession,
        f.section.id!,
      );
      expect(check.eligible, isFalse);
      expect(check.checks.first.errorCode, 'MULTIPLE_OPEN_TERMS');
      for (final operation in [
        () => endpoint.registerSection(studentSession, f.section.id!),
        () => endpoint.getRegistrationPlan(studentSession, f.term.id!),
        () => endpoint.getMyRegistrations(studentSession),
      ]) {
        await expectLater(
          operation(),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'MULTIPLE_OPEN_TERMS',
            ),
          ),
        );
      }
      expect(await Enrollment.db.count(session), 0);
    });
    test('F14 and F15 reject current or unpublished coursework', () async {
      final endpoint = StudentEndpoint();
      final history = await f.result(session, 'FAILED');
      for (final pending in [
        history.copyWith(gradeStatus: 'DRAFT', publishedAt: null),
        history.copyWith(
          status: 'ENROLLED',
          gradeStatus: 'NOT_ENTERED',
          publishedAt: null,
        ),
      ]) {
        await Enrollment.db.updateRow(session, pending);
        final check = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        final academic = check.checks.firstWhere(
          (c) => c.code == 'ACADEMIC_RESULT',
        );
        expect(academic.status, 'FAILED');
        expect(academic.errorCode, 'COURSE_IN_PROGRESS');
        await expectLater(
          endpoint.registerSection(studentSession, f.section.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'COURSE_IN_PROGRESS',
            ),
          ),
        );
      }
    });
    test(
      'IMPROVEMENT registers and switches without altering published result',
      () async {
        final old = await f.result(session, 'PASSED');
        final endpoint = StudentEndpoint();
        final regular = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        expect(
          regular.checks
              .firstWhere((c) => c.code == 'ACADEMIC_RESULT')
              .errorCode,
          'COURSE_ALREADY_PASSED',
        );
        final preflight = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
          enrollmentType: 'IMPROVEMENT',
        );
        expect(preflight.eligible, isTrue);
        final registered = await endpoint.registerSection(
          studentSession,
          f.section.id!,
          enrollmentType: 'IMPROVEMENT',
        );
        expect(registered.enrollmentType, 'IMPROVEMENT');
        final second = await f.addSection(session, 'SECOND');
        final switched = await endpoint.switchSection(
          studentSession,
          registered.enrollmentId,
          second.id!,
        );
        expect(switched.enrollmentType, 'IMPROVEMENT');
        expect(switched.section.id, second.id);
        final history = await Enrollment.db.findById(session, old.id!);
        expect(history!.toJson(), old.toJson());
        final duplicate = await endpoint.checkRegistrationEligibility(
          studentSession,
          second.id!,
          enrollmentType: 'IMPROVEMENT',
        );
        expect(duplicate.registeredCredits, 3);
        expect(duplicate.projectedCredits, 6);
        expect(
          duplicate.checks.firstWhere((c) => c.code == 'CREDIT_LIMIT').status,
          'PASSED',
        );
        expect(
          (await endpoint.getMyTimetable(
            studentSession,
            f.term.id!,
          )).single.enrollmentId,
          switched.enrollmentId,
        );
      },
    );
    test(
      'IMPROVEMENT requires a recognized pass; unpublished and failed do not qualify',
      () async {
        final endpoint = StudentEndpoint();
        for (final result in ['FAILED', 'PASSED']) {
          final history = await f.result(session, result);
          if (result == 'PASSED') {
            await Enrollment.db.updateRow(
              session,
              history.copyWith(gradeStatus: 'DRAFT', publishedAt: null),
            );
          }
          final check = await endpoint.checkRegistrationEligibility(
            studentSession,
            f.section.id!,
            enrollmentType: 'IMPROVEMENT',
          );
          expect(check.eligible, isFalse);
          expect(
            check.checks
                .firstWhere((c) => c.code == 'ACADEMIC_RESULT')
                .errorCode,
            result == 'PASSED'
                ? 'COURSE_IN_PROGRESS'
                : 'IMPROVEMENT_REQUIRES_PASSED_COURSE',
          );
          await expectLater(
            endpoint.registerSection(
              studentSession,
              f.section.id!,
              enrollmentType: 'IMPROVEMENT',
            ),
            throwsA(
              isA<AppException>().having(
                (e) => e.code,
                'code',
                result == 'PASSED'
                    ? 'COURSE_IN_PROGRESS'
                    : 'IMPROVEMENT_REQUIRES_PASSED_COURSE',
              ),
            ),
          );
        }
      },
    );
    test(
      'F14 reports independent failures and register uses the same error',
      () async {
        await Student.db.updateRow(
          session,
          f.student.copyWith(academicStatus: 'SUSPENDED'),
        );
        await CourseSection.db.updateRow(
          session,
          f.section.copyWith(status: 'CLOSED', capacity: 0),
        );
        final endpoint = StudentEndpoint();
        final check = await endpoint.checkRegistrationEligibility(
          studentSession,
          f.section.id!,
        );
        expect(check.eligible, isFalse);
        expect(
          check.checks.where((c) => c.status == 'FAILED').map((c) => c.code),
          containsAll(['STUDENT_STATUS', 'SECTION_STATUS', 'SECTION_CAPACITY']),
        );
        await expectLater(
          endpoint.registerSection(studentSession, f.section.id!),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'STUDENT_INACTIVE',
            ),
          ),
        );
        await expectLater(
          endpoint.checkRegistrationEligibility(
            studentSession,
            f.section.id!,
            enrollmentType: 'OTHER',
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'INVALID_ENROLLMENT_TYPE',
            ),
          ),
        );
      },
    );
    test(
      'plan contains all five categories, empty sections, and in-progress exclusion',
      () async {
        await f.result(session, 'PASSED');
        final failed = await f.addCourse(session, 'FAILED', 2);
        await f.result(session, 'FAILED', course: failed);
        final planned = await f.addCourse(session, 'PLANNED', 3);
        final makeUp = await f.addCourse(session, 'MAKEUP', 1);
        final advanced = await f.addCourse(session, 'ADVANCED', 5);
        final current = await f.addCourse(session, 'CURRENT', 1);
        final section = await f.addSection(session, 'CURRENT', course: current);
        await Enrollment.db.insertRow(
          session,
          _enrollment(f.student.id!, section.id!, 'ENROLLED'),
        );
        await Student.db.updateRow(
          session,
          f.student.copyWith(admissionYear: 2025),
        );
        await AcademicTerm.db.updateRow(
          session,
          f.term.copyWith(academicYear: '2026-2027', termName: 'Học kỳ 1'),
        );
        final plan = await StudentEndpoint().getRegistrationPlan(
          studentSession,
          f.term.id!,
        );
        expect(plan.plannedSemester, 3);
        expect(plan.registrationOpen, isTrue);
        expect(plan.registeredCredits, 3);
        final byId = {for (final c in plan.courses) c.courseId: c};
        expect(byId[planned.id]!.isInCurrentPlan, isTrue);
        expect(byId[makeUp.id]!.isInCurrentPlan, isFalse);
        expect(byId[current.id]!.isInCurrentPlan, isFalse);
        expect(byId[f.course.id]!.registrationCategory, 'IMPROVEMENT');
        expect(byId[failed.id]!.registrationCategory, 'RETAKE');
        expect(byId[planned.id]!.registrationCategory, 'PLANNED');
        expect(byId[makeUp.id]!.registrationCategory, 'MAKE_UP');
        expect(byId[advanced.id]!.registrationCategory, 'ADVANCED');
        expect(byId[advanced.id]!.sections, isEmpty);
        expect(byId[current.id]!.registrationCategory, isNull);
        expect(byId[current.id]!.status, 'IN_PROGRESS');
        await Student.db.updateRow(
          session,
          f.student.copyWith(admissionYear: null),
        );
        final unresolved = await StudentEndpoint().getRegistrationPlan(
          studentSession,
          f.term.id!,
        );
        expect(unresolved.planResolutionStatus, 'UNRESOLVED');
        expect(
          unresolved.courses.every((c) => c.isInCurrentPlan == null),
          isTrue,
        );
        expect(unresolved.planResolutionMessage, isNotEmpty);
        expect(
          unresolved.courses
              .firstWhere((c) => c.courseId == planned.id)
              .reasonCode,
          'PLANNED_SEMESTER_UNRESOLVED',
        );
      },
    );
    test(
      'IMPROVEMENT still checks prerequisite, timetable, capacity and credit limit',
      () async {
        await f.result(session, 'PASSED');
        // Mon dang hoc 26 tin chi + mon cai thien 3 tin chi = 29 > 28.
        final prereq = await Course.db.updateRow(
          session,
          (await f.addCourse(session, 'PRE', 2)).copyWith(credits: 26),
        );
        await Prerequisite.db.insertRow(
          session,
          Prerequisite(
            courseId: f.course.id!,
            prerequisiteCourseId: prereq.id!,
          ),
        );
        final other = await f.addSection(session, 'OTHER', course: prereq);
        await Enrollment.db.insertRow(
          session,
          _enrollment(f.student.id!, other.id!, 'ENROLLED'),
        );
        await CourseSection.db.updateRow(
          session,
          f.section.copyWith(capacity: 0),
        );
        final check = await StudentEndpoint().checkRegistrationEligibility(
          studentSession,
          f.section.id!,
          enrollmentType: 'IMPROVEMENT',
        );
        expect(
          check.checks.where((c) => c.status == 'FAILED').map((c) => c.code),
          containsAll([
            'PREREQUISITE',
            'CREDIT_LIMIT',
            'TIMETABLE_CONFLICT',
            'SECTION_CAPACITY',
          ]),
        );
      },
    );
  });

  withServerpod('Registration audit regressions', (builder, _) {
    late Session s;
    late Session studentSession;
    late _Fixture f;
    setUp(() async {
      s = builder.build();
      f = await _Fixture.create(s);
      await Room.db.insert(s, [
        Room(code: 'A', capacity: 100),
        Room(code: 'B', capacity: 100),
      ]);
      studentSession = builder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              f.authId,
              <Scope>{},
            ),
          )
          .build();
    });
    test(
      'data migration normalizes only legacy student ACTIVE and is idempotent',
      () async {
        await Student.db.updateRow(
          s,
          f.student.copyWith(academicStatus: 'ACTIVE'),
        );
        final suspended = await Student.db.insertRow(
          s,
          f.student.copyWith(
            id: null,
            userAccountId: f.otherAccount.id!,
            studentCode: '${f.authId}-suspended',
            academicStatus: 'SUSPENDED',
          ),
        );
        // The test framework owns the transaction; run the actual migration body.
        final sql = File('scripts/normalize_student_academic_status.sql')
            .readAsStringSync()
            .replaceAll(RegExp(r'^(BEGIN|COMMIT);\s*$', multiLine: true), '');
        await s.db.unsafeExecute(sql);
        await s.db.unsafeExecute(sql);
        expect(
          (await Student.db.findById(s, f.student.id!))!.academicStatus,
          'STUDYING',
        );
        expect(
          (await Student.db.findById(s, suspended.id!))!.academicStatus,
          'SUSPENDED',
        );
        expect(
          (await AcademicTerm.db.findById(s, f.term.id!))!.status,
          'ACTIVE',
        );
      },
    );
    test(
      'F23 preserves pass and counts credits once during and after improvement',
      () async {
        final original = await f.result(s, 'PASSED');
        final improvement = await StudentEndpoint().registerSection(
          studentSession,
          f.section.id!,
          enrollmentType: 'IMPROVEMENT',
        );
        var progress = await AcademicProgressService.getProgress(s, f.student);
        expect(progress!.earnedCredits, 3);
        expect(progress.courses.single.status, 'PASSED');
        final current = (await Enrollment.db.findById(
          s,
          improvement.enrollmentId,
        ))!;
        await Enrollment.db.updateRow(
          s,
          current.copyWith(
            status: 'COMPLETED',
            gradeStatus: 'PUBLISHED',
            publishedAt: DateTime.now().toUtc(),
            resultStatus: 'PASSED',
            score: 9,
          ),
        );
        progress = await AcademicProgressService.getProgress(s, f.student);
        expect(progress!.earnedCredits, 3);
        expect(progress.courses.single.status, 'PASSED');
        expect(progress.courses.single.scoreStatus, 'AVAILABLE');
        await f.result(s, 'FAILED');
        progress = await AcademicProgressService.getProgress(s, f.student);
        expect(progress!.earnedCredits, 3);
        expect(progress.courses.single.status, 'PASSED');
        expect(progress.courses.single.scoreStatus, 'AVAILABLE');
        expect(
          (await Enrollment.db.findById(s, original.id!))!.toJson(),
          original.toJson(),
        );
        final next = await f.addCourse(s, 'NEXT', 2);
        await Prerequisite.db.insertRow(
          s,
          Prerequisite(courseId: next.id!, prerequisiteCourseId: f.course.id!),
        );
        final target = await f.addSection(s, 'NEXT', course: next);
        final eligibility = await StudentEndpoint()
            .checkRegistrationEligibility(studentSession, target.id!);
        expect(
          eligibility.checks.firstWhere((c) => c.code == 'PREREQUISITE').status,
          'PASSED',
        );
      },
    );
    test(
      'cancelled and unpublished failed results never produce RETAKE',
      () async {
        final cancelled = await f.result(s, 'FAILED');
        await Enrollment.db.updateRow(
          s,
          cancelled.copyWith(status: 'CANCELLED'),
        );
        var plan = await StudentEndpoint().getRegistrationPlan(
          studentSession,
          f.term.id!,
        );
        expect(plan.courses.single.status, 'NOT_STARTED');
        expect(plan.courses.single.registrationCategory, isNull);
        final unpublished = await f.result(s, 'FAILED');
        await Enrollment.db.updateRow(
          s,
          unpublished.copyWith(publishedAt: null),
        );
        plan = await StudentEndpoint().getRegistrationPlan(
          studentSession,
          f.term.id!,
        );
        expect(plan.courses.single.status, 'IN_PROGRESS');
        expect(plan.courses.single.registrationCategory, isNull);
      },
    );
    test('failed improvement switch leaves old enrollment active', () async {
      await f.result(s, 'PASSED');
      final endpoint = StudentEndpoint();
      final old = await endpoint.registerSection(
        studentSession,
        f.section.id!,
        enrollmentType: 'IMPROVEMENT',
      );
      final target = await f.addSection(s, 'FULL');
      await CourseSection.db.updateRow(s, target.copyWith(capacity: 0));
      await expectLater(
        endpoint.switchSection(studentSession, old.enrollmentId, target.id!),
        throwsA(
          isA<AppException>().having((e) => e.code, 'code', 'SECTION_FULL'),
        ),
      );
      expect(
        (await Enrollment.db.findById(s, old.enrollmentId))!.status,
        'ENROLLED',
      );
      expect(
        (await endpoint.getMyTimetable(
          studentSession,
          f.term.id!,
        )).single.enrollmentId,
        old.enrollmentId,
      );
    });
    test(
      'student session cannot read or mutate another student enrollment',
      () async {
        final other = await Student.db.insertRow(
          s,
          f.student.copyWith(
            id: null,
            userAccountId: f.otherAccount.id!,
            studentCode: '${f.authId}-other',
          ),
        );
        final enrollment = await Enrollment.db.insertRow(
          s,
          _enrollment(other.id!, f.section.id!, 'ENROLLED'),
        );
        final endpoint = StudentEndpoint();
        expect(await endpoint.getMyRegistrations(studentSession), isEmpty);
        expect(
          await endpoint.getMyTimetable(studentSession, f.term.id!),
          isEmpty,
        );
        expect(
          (await AcademicEndpoint().getMyProgress(
            studentSession,
          ))!.earnedCredits,
          0,
        );
        final otherSection = await f.addSection(s, 'OTHER-CLASS');
        for (final operation in [
          () => endpoint.cancelRegistration(studentSession, enrollment.id!),
          () => endpoint.switchSection(
            studentSession,
            enrollment.id!,
            otherSection.id!,
          ),
        ]) {
          await expectLater(
            operation(),
            throwsA(
              isA<AppException>().having(
                (e) => e.code,
                'code',
                'ENROLLMENT_NOT_FOUND',
              ),
            ),
          );
        }
        expect(
          (await Enrollment.db.findById(s, enrollment.id!))!.status,
          'ENROLLED',
        );
      },
    );
    test(
      'auto assignment validates actual term, cohort and STUDYING and is idempotent',
      () async {
        final term = await AcademicTerm.db.updateRow(
          s,
          f.term.copyWith(academicYear: '2026-2027'),
        );
        final request = AutoAssignmentRequest(
          termId: term.id!,
          courseId: f.course.id!,
          curriculumVersionId: f.version.id!,
          admissionYear: 2026,
          plannedSemester: 1,
          sectionIds: [f.section.id!],
        );
        expect(
          (await AutoAssignmentService.preview(s, request)).assignedStudents,
          1,
        );
        await expectLater(
          AutoAssignmentService.preview(
            s,
            request.copyWith(plannedSemester: 2),
          ),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'INVALID_AUTO_ASSIGNMENT_REQUEST',
            ),
          ),
        );
        await AcademicTerm.db.updateRow(s, term.copyWith(termName: 'HE'));
        await expectLater(
          AutoAssignmentService.preview(s, request),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'PLANNED_SEMESTER_UNRESOLVED',
            ),
          ),
        );
        await AcademicTerm.db.updateRow(s, term);
        await Student.db.updateRow(
          s,
          f.student.copyWith(academicStatus: 'SUSPENDED'),
        );
        expect(
          (await AutoAssignmentService.preview(s, request)).eligibleStudents,
          0,
        );
        await Student.db.updateRow(s, f.student);
        // Đợt 1 đã mở: không được phân lớp tự động nữa.
        await expectLater(
          AutoAssignmentService.confirm(s, request),
          throwsA(
            isA<AppException>().having(
              (e) => e.code,
              'code',
              'AUTO_ASSIGNMENT_CLOSED',
            ),
          ),
        );
        await AcademicTerm.db.updateRow(
          s,
          term.copyWith(
            round1SeniorStartAt: DateTime.now().toUtc().add(
              const Duration(days: 1),
            ),
          ),
        );
        await AutoAssignmentService.confirm(s, request);
        await AutoAssignmentService.confirm(s, request);
        await AcademicTerm.db.updateRow(s, term);
        final enrollment = (await StudentEndpoint().getMyRegistrations(
          studentSession,
        )).single;
        expect(enrollment.source, EnrollmentSource.autoAssigned);
        // Existing policy allows student changes during the registration window.
        final target = await f.addSection(s, 'AUTO-SWITCH');
        final switched = await StudentEndpoint().switchSection(
          studentSession,
          enrollment.enrollmentId,
          target.id!,
        );
        expect(switched.enrollmentType, 'REGULAR');
        expect(switched.source, EnrollmentSource.selfRegistered);
        expect(
          (await Enrollment.db.findById(s, enrollment.enrollmentId))!.source,
          EnrollmentSource.autoAssigned,
        );
        await StudentEndpoint().cancelRegistration(
          studentSession,
          switched.enrollmentId,
        );
        expect(
          await StudentEndpoint().getMyTimetable(studentSession, term.id!),
          isEmpty,
        );
      },
    );
    test('auto assignment and plan agree on Học kỳ 2', () async {
      final term = await AcademicTerm.db.updateRow(
        s,
        f.term.copyWith(academicYear: '2026-2027', termName: 'Học kỳ 2'),
      );
      final secondCourse = await f.addCourse(s, 'SECOND-SEMESTER', 2);
      final section = await f.addSection(
        s,
        'SECOND-SEMESTER',
        course: secondCourse,
        room: 'B',
      );
      final plan = await StudentEndpoint().getRegistrationPlan(
        studentSession,
        term.id!,
      );
      expect(plan.plannedSemester, 2);
      expect(
        plan.courses
            .firstWhere((c) => c.courseId == secondCourse.id)
            .registrationCategory,
        'PLANNED',
      );
      final request = AutoAssignmentRequest(
        termId: term.id!,
        courseId: secondCourse.id!,
        curriculumVersionId: f.version.id!,
        admissionYear: 2026,
        plannedSemester: 2,
        sectionIds: [section.id!],
      );
      expect(
        (await AutoAssignmentService.preview(s, request)).assignedStudents,
        1,
      );
    });
    test(
      'auto assignment ignores cancelled/unpublished pass and excludes recognized passed course',
      () async {
        await AcademicTerm.db.updateRow(
          s,
          f.term.copyWith(academicYear: '2026-2027'),
        );
        final request = AutoAssignmentRequest(
          termId: f.term.id!,
          courseId: f.course.id!,
          curriculumVersionId: f.version.id!,
          admissionYear: 2026,
          plannedSemester: 1,
          sectionIds: [f.section.id!],
        );
        final cancelled = await f.result(s, 'PASSED');
        await Enrollment.db.updateRow(
          s,
          cancelled.copyWith(status: 'CANCELLED'),
        );
        final unpublished = await f.result(s, 'PASSED');
        await Enrollment.db.updateRow(
          s,
          unpublished.copyWith(publishedAt: null),
        );
        expect(
          (await AutoAssignmentService.preview(s, request)).assignedStudents,
          1,
        );
        await f.result(s, 'PASSED');
        expect(
          (await AutoAssignmentService.preview(s, request)).assignedStudents,
          0,
        );
      },
    );
  });

  // Separate committed sessions are essential: rollback-backed tests share a
  // transaction and cannot prove FOR UPDATE protects the final seat.
  withServerpod('Last seat concurrency', (builder, _) {
    for (final scenario in ['DUPLICATE', 'CREDITS', 'TIMETABLE']) {
      test('concurrent requests from same student respect $scenario', () async {
        final setup = builder.build();
        final f = await _Fixture.create(setup);
        final a = builder.build();
        final b = builder.build();
        try {
          var target = f.section;
          if (scenario != 'DUPLICATE') {
            var course = await f.addCourse(setup, 'SECOND', 1);
            if (scenario == 'CREDITS') {
              // 3 + 26 = 29 > 28: chi mot trong hai yeu cau duoc chap nhan.
              course = await Course.db.updateRow(
                setup,
                course.copyWith(credits: 26),
              );
            }
            target = await f.addSection(setup, 'SECOND', course: course);
            if (scenario == 'CREDITS') {
              final slot = (await TimetableSlot.db.find(
                setup,
                where: (t) => t.courseSectionId.equals(target.id!),
              )).single;
              await TimetableSlot.db.updateRow(
                setup,
                slot.copyWith(dayOfWeek: 3),
              );
            }
          }
          Future<String> attempt(Session s, int section) async {
            try {
              await StudentRegistrationService.register(
                s,
                f.student.id!,
                section,
              );
              return 'OK';
            } on AppException catch (e) {
              return e.code;
            }
          }

          final results = await Future.wait([
            attempt(a, f.section.id!),
            attempt(b, target.id!),
          ]);
          final expected = switch (scenario) {
            'DUPLICATE' => 'COURSE_IN_PROGRESS',
            'CREDITS' => 'CREDIT_LIMIT_EXCEEDED',
            _ => 'TIMETABLE_CONFLICT',
          };
          expect(results, containsAll(['OK', expected]));
          expect(
            await Enrollment.db.count(
              setup,
              where: (t) =>
                  t.studentId.equals(f.student.id!) &
                  t.status.equals('ENROLLED'),
            ),
            1,
          );
        } finally {
          await a.close();
          await b.close();
          await f.cleanup(setup);
        }
      });
    }
    test(
      'exactly one of two concurrent students gets the final seat',
      () async {
        final setup = builder.build();
        final f = await _Fixture.create(setup);
        try {
          final second = await Student.db.insertRow(
            setup,
            f.student.copyWith(
              id: null,
              userAccountId: f.otherAccount.id!,
              studentCode: '${f.authId}-2',
            ),
          );
          final a = builder.build();
          final b = builder.build();
          try {
            Future<String> attempt(Session session, int student) async {
              try {
                await StudentRegistrationService.register(
                  session,
                  student,
                  f.section.id!,
                );
                return 'OK';
              } on AppException catch (e) {
                return e.code;
              }
            }

            final results = await Future.wait([
              attempt(a, f.student.id!),
              attempt(b, second.id!),
            ]);
            expect(results.where((r) => r == 'OK'), hasLength(1));
            expect(results.where((r) => r == 'SECTION_FULL'), hasLength(1));
            expect(
              await Enrollment.db.count(
                setup,
                where: (t) =>
                    t.sectionId.equals(f.section.id!) &
                    t.status.equals('ENROLLED'),
              ),
              1,
            );
          } finally {
            await a.close();
            await b.close();
          }
        } finally {
          await f.cleanup(setup);
        }
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);

  withServerpod('Registration rounds', (builder, _) {
    late Session s;
    late Session studentSession;
    late _Fixture f;
    final now = DateTime.now().toUtc();
    setUp(() async {
      s = builder.build();
      f = await _Fixture.create(s);
      studentSession = builder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              f.authId,
              <Scope>{},
            ),
          )
          .build();
    });

    Matcher appError(String code) =>
        throwsA(isA<AppException>().having((e) => e.code, 'code', code));

    test('year 1-2 waits while year 3+ is already registering', () async {
      // Năm 1 trong năm học 2030-2031.
      await Student.db.updateRow(s, f.student.copyWith(admissionYear: 2030));
      final term = await AcademicTerm.db.updateRow(
        s,
        f.term.copyWith(
          academicYear: '2030-2031',
          termName: '${f.authId}-HK1',
          round1SeniorStartAt: now.subtract(const Duration(hours: 1)),
          round1JuniorStartAt: now.add(const Duration(hours: 1)),
        ),
      );
      final endpoint = StudentEndpoint();
      final context = await endpoint.getRegistrationContext(studentSession);
      expect(context.status, 'NOT_YET_OPEN');
      expect(context.roundNumber, 1);
      expect(context.studyYear, 1);
      expect(context.windowStartAt, term.round1JuniorStartAt);
      await expectLater(
        endpoint.registerSection(studentSession, f.section.id!),
        appError('REGISTRATION_NOT_YET_OPEN'),
      );

      // Năm 5 đăng ký cùng giờ với năm 3, 4.
      await Student.db.updateRow(s, f.student.copyWith(admissionYear: 2026));
      final open = await endpoint.getRegistrationContext(studentSession);
      expect(open.status, 'OPEN');
      expect(open.studyYear, 5);
      expect(open.windowStartAt, term.round1SeniorStartAt);
    });

    test('round 2 locks phase 1 courses but round 1 may edit them', () async {
      final endpoint = StudentEndpoint();
      final enrollment = await endpoint.registerSection(
        studentSession,
        f.section.id!,
      );
      expect(enrollment.registrationOrigin, RegistrationOrigin.round_1);

      await AcademicTerm.db.updateRow(
        s,
        f.term.copyWith(
          round1EndAt: now.subtract(const Duration(hours: 2)),
          round2SeniorStartAt: now.subtract(const Duration(hours: 1)),
          round2JuniorStartAt: now.subtract(const Duration(hours: 1)),
          round2EndAt: now.add(const Duration(hours: 1)),
        ),
      );
      final context = await endpoint.getRegistrationContext(studentSession);
      expect(context.roundNumber, 2);
      expect(context.editablePhases, [2]);
      await expectLater(
        endpoint.cancelRegistration(studentSession, enrollment.enrollmentId),
        appError('PHASE_LOCKED'),
      );
      final other = await f.addSection(s, 'OTHER-PHASE1');
      await expectLater(
        endpoint.switchSection(
          studentSession,
          enrollment.enrollmentId,
          other.id!,
        ),
        appError('PHASE_LOCKED'),
      );
      expect(
        await CourseSectionEndpoint().getAvailableSections(studentSession),
        isEmpty,
      );
    });

    test('planned students cannot take reserved seats', () async {
      // Khóa 2030, HK1 năm 2030-2031 => học kỳ kế hoạch 1 (môn của fixture).
      await Student.db.updateRow(s, f.student.copyWith(admissionYear: 2030));
      await AcademicTerm.db.updateRow(
        s,
        f.term.copyWith(academicYear: '2030-2031', termName: 'HK 1'),
      );
      await CourseSection.db.updateRow(
        s,
        f.section.copyWith(capacity: 1, reservedSeats: 1),
      );
      await expectLater(
        StudentEndpoint().registerSection(studentSession, f.section.id!),
        appError('PLANNED_SEATS_FULL'),
      );

      // Học lại (đã rớt) được dùng chỗ giữ lại.
      await f.result(s, 'FAILED');
      final retake = await StudentEndpoint().registerSection(
        studentSession,
        f.section.id!,
      );
      expect(retake.status, 'ENROLLED');
    });
  });
}

Enrollment _enrollment(int student, int section, String status) => Enrollment(
  studentId: student,
  sectionId: section,
  enrollmentType: 'REGULAR',
  status: status,
  registrationOrigin: RegistrationOrigin.initial,
  registeredAt: DateTime.now().toUtc(),
  gradeStatus: 'NOT_ENTERED',
  resultStatus: 'PENDING',
);

class _Fixture {
  final String authId;
  final UserAccount account, otherAccount;
  final Lecturer lecturer;
  final Curriculum curriculum;
  final CurriculumVersion version;
  final Student student;
  final Course course;
  final AcademicTerm term, pastTerm;
  late CourseSection section;
  _Fixture(
    this.authId,
    this.account,
    this.otherAccount,
    this.lecturer,
    this.curriculum,
    this.version,
    this.student,
    this.course,
    this.term,
    this.pastTerm,
  );

  static Future<_Fixture> create(Session s) async {
    final key = 'reg-${DateTime.now().microsecondsSinceEpoch}';
    final now = DateTime.now().toUtc();
    Future<UserAccount> account(String id, AccountRole role) =>
        UserAccount.db.insertRow(
          s,
          UserAccount(
            authUserId: id,
            schoolEmail: '$id@test.edu.vn',
            role: role,
            status: AccountStatus.active,
            createdAt: now,
            updatedAt: now,
          ),
        );
    final a = await account(key, AccountRole.student);
    final b = await account('$key-other', AccountRole.student);
    final l = await Lecturer.db.insertRow(
      s,
      Lecturer(
        userAccountId: b.id!,
        lecturerCode: key,
        teachingStatus: LecturerStatus.active,
      ),
    );
    final c = await Curriculum.db.insertRow(
      s,
      Curriculum(code: key, name: key, majorCode: 'IT', status: 'ACTIVE'),
    );
    final v = await CurriculumVersion.db.insertRow(
      s,
      CurriculumVersion(
        curriculumId: c.id!,
        versionCode: key,
        effectiveYear: 2023,
        status: 'PUBLISHED',
      ),
    );
    final student = await Student.db.insertRow(
      s,
      Student(
        userAccountId: a.id!,
        studentCode: key,
        curriculumVersionId: v.id!,
        academicStatus: 'STUDYING',
        admissionYear: 2026,
      ),
    );
    final course = await Course.db.insertRow(
      s,
      Course(code: key, name: key, credits: 3, isActive: true),
    );
    await CurriculumItem.db.insertRow(
      s,
      CurriculumItem(
        curriculumVersionId: v.id!,
        courseId: course.id!,
        semester: 1,
        isRequired: true,
      ),
    );
    final term = await AcademicTerm.db.insertRow(
      s,
      AcademicTerm(
        academicYear: '2026-2027',
        termName: key,
        status: 'ACTIVE',
        maxCreditsPerTerm: 28,
        startAt: now,
        endAt: now.add(const Duration(days: 90)),
        phase1StartAt: now,
        phase1EndAt: now.add(const Duration(days: 45)),
        round1SeniorStartAt: now.subtract(const Duration(days: 1)),
        round1JuniorStartAt: now.subtract(const Duration(days: 1)),
        round1EndAt: now.add(const Duration(days: 1)),
      ),
    );
    // Unique academicYear avoids conflicting with the existing integration fixtures.
    final actual = await AcademicTerm.db.updateRow(
      s,
      term.copyWith(academicYear: '$key-year', termName: 'HK1'),
    );
    final past = await AcademicTerm.db.insertRow(
      s,
      actual.copyWith(id: null, termName: '$key-past', status: 'COMPLETED'),
    );
    final f = _Fixture(key, a, b, l, c, v, student, course, actual, past);
    f.section = await f.addSection(s, 'TARGET');
    return f;
  }

  Future<Course> addCourse(Session s, String code, int semester) async {
    final c = await Course.db.insertRow(
      s,
      Course(code: '$authId-$code', name: code, credits: 3, isActive: true),
    );
    await CurriculumItem.db.insertRow(
      s,
      CurriculumItem(
        curriculumVersionId: version.id!,
        courseId: c.id!,
        semester: semester,
        isRequired: true,
      ),
    );
    return c;
  }

  Future<CourseSection> addSection(
    Session s,
    String code, {
    Course? course,
    AcademicTerm? inTerm,
    String room = 'A',
  }) async {
    final section = await CourseSection.db.insertRow(
      s,
      CourseSection(
        courseId: (course ?? this.course).id!,
        termId: (inTerm ?? term).id!,
        teachingPhase: 1,
        lecturerId: lecturer.id!,
        sectionCode: '$authId-$code',
        capacity: 1,
        reservedSeats: 0,
        status: 'OPEN',
        createdAt: DateTime.now().toUtc(),
      ),
    );
    await TimetableSlot.db.insertRow(
      s,
      TimetableSlot(
        courseSectionId: section.id!,
        dayOfWeek: 2,
        startPeriod: 1,
        endPeriod: 3,
        room: room,
      ),
    );
    return section;
  }

  Future<Enrollment> result(Session s, String result, {Course? course}) async {
    final section = await addSection(
      s,
      '$result-${DateTime.now().microsecondsSinceEpoch}',
      course: course,
      inTerm: pastTerm,
    );
    return Enrollment.db.insertRow(
      s,
      _enrollment(student.id!, section.id!, 'COMPLETED').copyWith(
        gradeStatus: 'PUBLISHED',
        resultStatus: result,
        publishedAt: DateTime.now().toUtc(),
        score: result == 'PASSED' ? 8 : 3,
      ),
    );
  }

  Future<void> cleanup(Session s) async {
    final items = await CurriculumItem.db.find(
      s,
      where: (t) => t.curriculumVersionId.equals(version.id!),
    );
    final courseIds = items.map((e) => e.courseId).toSet();
    final sections = await CourseSection.db.find(
      s,
      where: (t) => t.lecturerId.equals(lecturer.id!),
    );
    final ids = sections.map((e) => e.id!).toSet();
    await Enrollment.db.deleteWhere(s, where: (t) => t.sectionId.inSet(ids));
    await TimetableSlot.db.deleteWhere(
      s,
      where: (t) => t.courseSectionId.inSet(ids),
    );
    await CourseSection.db.deleteWhere(s, where: (t) => t.id.inSet(ids));
    await Student.db.deleteWhere(
      s,
      where: (t) => t.curriculumVersionId.equals(version.id!),
    );
    await CurriculumItem.db.deleteWhere(
      s,
      where: (t) => t.curriculumVersionId.equals(version.id!),
    );
    await CurriculumVersion.db.deleteRow(s, version);
    await Curriculum.db.deleteRow(s, curriculum);
    await Prerequisite.db.deleteWhere(
      s,
      where: (t) =>
          t.courseId.inSet(courseIds) | t.prerequisiteCourseId.inSet(courseIds),
    );
    await Course.db.deleteWhere(s, where: (t) => t.id.inSet(courseIds));
    await AcademicTerm.db.deleteRow(s, pastTerm);
    await AcademicTerm.db.deleteRow(s, term);
    await Lecturer.db.deleteRow(s, lecturer);
    await UserAccount.db.deleteRow(s, account);
    await UserAccount.db.deleteRow(s, otherAccount);
  }
}

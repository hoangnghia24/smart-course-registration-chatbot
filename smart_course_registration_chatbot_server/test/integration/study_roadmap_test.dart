import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/curriculum/study_roadmap_service.dart';
import 'package:smart_course_registration_chatbot_server/src/services/curriculum/curriculum_admin_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Student study roadmap V1.1', (builder, endpoints) {
    late Session session;
    late TestSessionBuilder studentBuilder;
    late Curriculum curriculum;
    late CurriculumVersion version;
    late UserAccount account;
    late Student student;
    late String key;

    Future<UserAccount> addAccount(String code, AccountRole role) =>
        UserAccount.db.insertRow(
          session,
          UserAccount(
            authUserId: '$key-$code',
            schoolEmail: '$key-$code@test.edu.vn',
            role: role,
            status: AccountStatus.active,
            createdAt: DateTime.now().toUtc(),
            updatedAt: DateTime.now().toUtc(),
          ),
        );

    TestSessionBuilder asUser(UserAccount user) => builder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(
        user.authUserId,
        <Scope>{},
      ),
    );

    Future<CurriculumGroup> group(
      String code, {
      int order = 1,
      int? credits,
      int? minCourses,
      int? parentId,
      int? specializationId,
    }) => CurriculumGroup.db.insertRow(
      session,
      CurriculumGroup(
        curriculumVersionId: version.id!,
        groupCode: code,
        groupName: 'Nhóm $code',
        groupOrder: order,
        groupType: 'ELECTIVE',
        requiredCredits: credits,
        minCourses: minCourses,
        parentGroupId: parentId,
        specializationId: specializationId,
      ),
    );

    Future<CurriculumItem> item(
      String code, {
      int semester = 1,
      bool required = true,
      int? groupId,
      int? order,
      bool scheduled = true,
    }) async {
      final course = await Course.db.insertRow(
        session,
        Course(
          code: '$key-$code',
          name: 'Môn $code',
          credits: 3,
          isActive: true,
        ),
      );
      return CurriculumItem.db.insertRow(
        session,
        CurriculumItem(
          curriculumVersionId: version.id!,
          courseId: course.id!,
          semester: semester,
          isRequired: required,
          groupId: groupId,
          itemOrder: order,
          isScheduled: scheduled,
        ),
      );
    }

    Future<CurriculumPlanSlot> slot(int semester, {int? groupId}) =>
        CurriculumPlanSlot.db.insertRow(
          session,
          CurriculumPlanSlot(
            curriculumVersionId: version.id!,
            semester: semester,
            label: 'Dòng kế hoạch',
            credits: 3,
            groupId: groupId,
            slotOrder: 1,
          ),
        );

    Future<StudyRoadmapResponse> roadmap() async =>
        (await endpoints.student.getMyStudyRoadmap(studentBuilder))!;

    Matcher appError(String code) => throwsA(
      isA<AppException>().having((e) => e.code, 'code', code),
    );

    setUp(() async {
      session = builder.build();
      key = 'roadmap-${DateTime.now().microsecondsSinceEpoch}';
      curriculum = await Curriculum.db.insertRow(
        session,
        Curriculum(
          code: key,
          name: 'Công nghệ thông tin',
          majorCode: '7480201',
          status: 'ACTIVE',
        ),
      );
      version = await CurriculumVersion.db.insertRow(
        session,
        CurriculumVersion(
          curriculumId: curriculum.id!,
          versionCode: '2026',
          effectiveYear: 2026,
          status: 'PUBLISHED',
          totalCreditsRequired: 150,
        ),
      );
      account = await addAccount('student', AccountRole.student);
      student = await Student.db.insertRow(
        session,
        Student(
          userAccountId: account.id!,
          studentCode: key,
          curriculumVersionId: version.id!,
          academicStatus: 'STUDYING',
        ),
      );
      studentBuilder = asUser(account);
    });

    test(
      'RPC returns the assigned program, faculty and specialization',
      () async {
        final faculty = await Faculty.db.insertRow(
          session,
          Faculty(
            code: key,
            name: 'Khoa CNTT',
          ),
        );
        await Curriculum.db.updateRow(
          session,
          curriculum.copyWith(facultyId: faculty.id),
        );
        final spec = await Specialization.db.insertRow(
          session,
          Specialization(
            curriculumVersionId: version.id!,
            code: 'CNPM',
            name: 'Công nghệ phần mềm',
            startSemester: 5,
          ),
        );
        await Student.db.updateRow(
          session,
          student.copyWith(specializationId: spec.id),
        );
        final c = await item('FIRST');
        final result = await roadmap();
        final p = result.program;
        expect(p.curriculumId, curriculum.id);
        expect(p.curriculumCode, curriculum.code);
        expect(p.curriculumName, curriculum.name);
        expect(p.majorCode, curriculum.majorCode);
        expect(p.majorName, isNull);
        expect(p.curriculumVersionId, version.id);
        expect(p.curriculumVersionCode, isNull);
        expect(p.effectiveYear, isNull);
        expect(p.totalCredits, 150);
        expect(p.facultyName, faculty.name);
        expect(p.specializationName, spec.name);
        expect(
          result.semesters.single.requiredCourses.single.courseId,
          c.courseId,
        );
      },
    );

    test(
      'a student follows one curriculum and never sees its version',
      () async {
        final spec = await Specialization.db.insertRow(
          session,
          Specialization(
            curriculumVersionId: version.id!,
            code: 'CNPM',
            name: 'Công nghệ phần mềm',
            startSemester: 5,
          ),
        );
        await Student.db.updateRow(
          session,
          student.copyWith(specializationId: spec.id),
        );
        await item('FIRST');

        final details = await endpoints.student.getMyCurriculum(
          studentBuilder,
        );
        expect(details!.items, hasLength(1));
        expect(details.version.versionCode, isEmpty);
        expect(details.version.effectiveYear, 0);

        final next = await CurriculumVersion.db.insertRow(
          session,
          version.copyWith(id: null, versionCode: 'NEXT', effectiveYear: 2027),
        );
        await CurriculumAdminService.changeStudentVersion(
          session,
          actorId: (await addAccount('ADM', AccountRole.admin)).id!,
          studentCode: student.studentCode,
          versionId: next.id!,
          reason: 'Đổi chương trình đào tạo',
        );
        final moved = await Student.db.findById(session, student.id!);
        expect(moved!.curriculumVersionId, next.id);
        expect(moved.specializationId, isNull);
      },
    );

    test(
      'unassigned student returns null through the RPC',
      () async {
        await Student.db.updateRow(
          session,
          student.copyWith(curriculumVersionId: null),
        );
        expect(
          await endpoints.student.getMyStudyRoadmap(studentBuilder),
          isNull,
        );
        expect(await StudyRoadmapService.getByVersion(session, null), isNull);
      },
    );

    test(
      'assigned program without semester data returns an empty list',
      () async {
        final result = await roadmap();
        expect(result.program.curriculumVersionId, version.id);
        expect(result.semesters, isEmpty);
      },
    );

    test('existing plan slot preserves a semester with no courses', () async {
      await slot(4);
      final s = (await roadmap()).semesters.single;
      expect(s.semesterNumber, 4);
      expect(s.semesterCode, isNull);
      expect(s.semesterTitle, 'Học kỳ 4');
      expect(s.requiredCourses, isEmpty);
      expect(s.electiveGroups, isEmpty);
    });

    test('stored empty semester returns its official code and title', () async {
      await CurriculumSemester.db.insertRow(
        session,
        CurriculumSemester(
          curriculumVersionId: version.id!,
          semesterNumber: 7,
          semesterCode: 'HK07',
          semesterTitle: 'Học kỳ chuyên ngành',
        ),
      );
      final s = (await roadmap()).semesters.single;
      expect(s.semesterNumber, 7);
      expect(s.semesterCode, 'HK07');
      expect(s.semesterTitle, 'Học kỳ chuyên ngành');
      expect(s.requiredCourses, isEmpty);
      expect(s.electiveGroups, isEmpty);
    });

    test(
      'stored periods and major name are returned without conversion',
      () async {
        await Curriculum.db.updateRow(
          session,
          curriculum.copyWith(majorName: 'Tên ngành chính thức'),
        );
        final c = await item('PERIODS');
        await CurriculumItem.db.updateRow(
          session,
          c.copyWith(
            theoryPeriods: 30,
            practicePeriods: 45,
            theoryCredits: 2,
            practiceCredits: 1,
          ),
        );
        final result = await roadmap();
        expect(result.program.majorName, 'Tên ngành chính thức');
        expect(
          result.semesters.single.requiredCourses.single.theoryPeriods,
          30,
        );
        expect(
          result.semesters.single.requiredCourses.single.practicePeriods,
          45,
        );
      },
    );

    test(
      'explicit elective slot without a basket retains its real label and quota',
      () async {
        final s = await slot(6);
        await CurriculumPlanSlot.db.updateRow(
          session,
          s.copyWith(
            slotType: 'ELECTIVE',
            label: 'Tự chọn theo combo',
            credits: 6,
          ),
        );
        final group = (await roadmap()).semesters.single.electiveGroups.single;
        expect(group.groupId, isNull);
        expect(group.groupCode, isNull);
        expect(group.groupName, 'Tự chọn theo combo');
        expect(group.requiredCredits, 6);
        expect(group.courses, isEmpty);
      },
    );

    test(
      'required and elective courses stay separate; group quota is not a sum',
      () async {
        final g = await group('E', credits: 3, minCourses: 1);
        await CurriculumGroup.db.updateRow(
          session,
          g.copyWith(selectionNote: 'Chọn 1 môn'),
        );
        final r = await item('REQUIRED', order: 1);
        final a = await item('E-A', required: false, groupId: g.id, order: 2);
        final b = await item('E-B', required: false, groupId: g.id, order: 3);
        final result = await roadmap();
        final s = result.semesters.single;
        expect(s.requiredCourses.map((c) => c.courseId), [r.courseId]);
        final e = s.electiveGroups.single;
        expect(e.groupId, g.id);
        expect(e.groupCode, g.groupCode);
        expect(e.groupName, g.groupName);
        expect(e.requiredCredits, 3);
        expect(e.minCourses, 1);
        expect(e.selectionNote, 'Chọn 1 môn');
        expect(e.displayOrder, g.groupOrder);
        expect(e.courses.map((c) => c.courseId), [a.courseId, b.courseId]);
        expect(result.program.totalCredits, 150);
      },
    );

    test('empty elective group retains the official quota', () async {
      final g = await group('EMPTY', credits: 6);
      await slot(5, groupId: g.id);
      final e = (await roadmap()).semesters.single.electiveGroups.single;
      expect(e.requiredCredits, 6);
      expect(e.courses, isEmpty);
    });

    test(
      'missing optional fields stay null, credits never become periods',
      () async {
        await CurriculumVersion.db.updateRow(
          session,
          version.copyWith(totalCreditsRequired: null),
        );
        final g = await group('OPTIONAL');
        final c = await item('NULLS', required: false, groupId: g.id);
        await CurriculumItem.db.updateRow(
          session,
          c.copyWith(
            credits: 4,
            theoryCredits: 3,
            practiceCredits: 1,
            courseName: 'Tên trong chương trình',
          ),
        );
        final result = await roadmap();
        expect(result.program.facultyName, isNull);
        expect(result.program.specializationName, isNull);
        expect(result.program.totalCredits, isNull);
        final e = result.semesters.single.electiveGroups.single;
        expect(e.requiredCredits, isNull);
        expect(e.minCourses, isNull);
        expect(e.selectionNote, isNull);
        final dto = e.courses.single;
        expect(dto.credits, 4);
        expect(dto.courseName, 'Tên trong chương trình');
        expect(dto.theoryPeriods, isNull);
        expect(dto.practicePeriods, isNull);
        expect(dto.displayOrder, isNull);
        expect(dto.prerequisiteCourses, isEmpty);
        expect(dto.priorCourses, isEmpty);
        expect(dto.equivalentCourses, isEmpty);
      },
    );

    test('orders semesters, groups and courses by stored order', () async {
      final later = await group('Z', order: 2);
      final earlier = await group('A', order: 1);
      final last = await item('LAST', semester: 8, order: 1);
      await item('E2', semester: 3, required: false, groupId: later.id);
      final b = await item(
        'B',
        semester: 3,
        required: false,
        groupId: earlier.id,
        order: 2,
      );
      final a = await item(
        'A',
        semester: 3,
        required: false,
        groupId: earlier.id,
        order: 1,
      );
      final r2 = await item('R2', semester: 3, order: 2);
      final r1 = await item('R1', semester: 3, order: 1);
      final nullOrder = await item('R0', semester: 3);
      final semesters = (await roadmap()).semesters;
      expect(semesters.map((s) => s.semesterNumber), [3, 8]);
      expect(semesters.first.requiredCourses.map((c) => c.courseId), [
        r1.courseId,
        r2.courseId,
        nullOrder.courseId,
      ]);
      expect(semesters.last.requiredCourses.single.courseId, last.courseId);
      expect(semesters.first.electiveGroups.map((g) => g.groupId), [
        earlier.id,
        later.id,
      ]);
      expect(
        semesters.first.electiveGroups.first.courses.map((c) => c.courseId),
        [a.courseId, b.courseId],
      );
    });

    test(
      'keeps verified relationships independent from legacy F17 data and other versions',
      () async {
        final target = await item('TARGET');
        final global = await item('GLOBAL');
        final local = await item('LOCAL');
        final prior = await item('PRIOR');
        final equivalent = await item('EQUIVALENT');
        final coreq = await item('COREQ');
        final outside = await item('OUTSIDE');
        final other = await CurriculumVersion.db.insertRow(
          session,
          version.copyWith(
            id: null,
            versionCode: 'OTHER',
          ),
        );
        for (final (source, scope, type) in [
          (global, version.id, 'PREREQUISITE'),
          (local, version.id, 'PREREQUISITE'),
          (prior, version.id, 'PRIOR'),
          (equivalent, version.id, 'EQUIVALENT'),
          (outside, other.id, 'PREREQUISITE'),
        ]) {
          await CurriculumCourseRelation.db.insertRow(
            session,
            CurriculumCourseRelation(
              courseId: target.courseId,
              relatedCourseId: source.courseId,
              curriculumVersionId: scope!,
              relationType: type,
            ),
          );
        }
        for (final type in ['PREREQUISITE', 'COREQUISITE']) {
          await Prerequisite.db.insertRow(
            session,
            Prerequisite(
              courseId: target.courseId,
              prerequisiteCourseId: coreq.courseId,
              relationType: type,
            ),
          );
        }
        final c = (await roadmap()).semesters.single.requiredCourses.firstWhere(
          (c) => c.courseId == target.courseId,
        );
        expect(c.prerequisiteCourses.map((r) => r.courseId), [
          global.courseId,
          local.courseId,
        ]);
        expect(c.prerequisiteCourses.first.courseCode, '$key-GLOBAL');
        expect(c.prerequisiteCourses.first.courseName, 'Môn GLOBAL');
        expect(c.priorCourses.map((r) => r.courseId), [prior.courseId]);
        expect(c.equivalentCourses.map((r) => r.courseId), [
          equivalent.courseId,
        ]);
        // Equivalence is not silently made bidirectional.
        final reverse = (await roadmap()).semesters.single.requiredCourses
            .firstWhere((c) => c.courseId == equivalent.courseId);
        expect(reverse.equivalentCourses, isEmpty);
      },
    );

    test(
      'same course pair can have three separate verified relationship types',
      () async {
        final target = await item('TARGET');
        final related = await item('RELATED');
        for (final type in ['PREREQUISITE', 'PRIOR', 'EQUIVALENT']) {
          await CurriculumCourseRelation.db.insertRow(
            session,
            CurriculumCourseRelation(
              curriculumVersionId: version.id!,
              courseId: target.courseId,
              relatedCourseId: related.courseId,
              relationType: type,
            ),
          );
        }
        final course = (await roadmap()).semesters.single.requiredCourses
            .firstWhere((c) => c.courseId == target.courseId);
        expect(course.prerequisiteCourses.single.courseId, related.courseId);
        expect(course.priorCourses.single.courseId, related.courseId);
        expect(course.equivalentCourses.single.courseId, related.courseId);
      },
    );

    test(
      'version copy preserves semester metadata, periods, plan links and relations',
      () async {
        final c = await item('COURSE');
        final other = await item('RELATED');
        await CurriculumItem.db.updateRow(
          session,
          c.copyWith(theoryPeriods: 30, practicePeriods: 45),
        );
        await CurriculumSemester.db.insertRow(
          session,
          CurriculumSemester(
            curriculumVersionId: version.id!,
            semesterNumber: 1,
            semesterCode: 'HK01',
            semesterTitle: 'Học kỳ đầu',
          ),
        );
        final plan = await slot(1);
        await CurriculumPlanSlot.db.updateRow(
          session,
          plan.copyWith(slotType: 'COURSE', courseId: c.courseId),
        );
        await CurriculumCourseRelation.db.insertRow(
          session,
          CurriculumCourseRelation(
            curriculumVersionId: version.id!,
            courseId: c.courseId,
            relatedCourseId: other.courseId,
            relationType: 'PRIOR',
            sourcePage: 5,
          ),
        );
        final admin = await addAccount('admin-copy', AccountRole.admin);
        final copy = await CurriculumAdminService.createDraftVersion(
          session,
          actorId: admin.id!,
          curriculumId: curriculum.id!,
          versionCode: 'COPY',
          effectiveYear: 2027,
          copyFromVersionId: version.id,
        );
        final result = (await StudyRoadmapService.getByVersion(
          session,
          copy.summary.id,
        ))!;
        expect(result.semesters.single.semesterCode, 'HK01');
        final course = result.semesters.single.requiredCourses.firstWhere(
          (r) => r.courseId == c.courseId,
        );
        expect(course.theoryPeriods, 30);
        expect(course.practicePeriods, 45);
        expect(course.priorCourses.single.courseId, other.courseId);
        final copiedSlot = (await CurriculumPlanSlot.db.find(
          session,
          where: (t) => t.curriculumVersionId.equals(copy.summary.id),
        )).single;
        expect(copiedSlot.courseId, c.courseId);
        expect(copiedSlot.slotType, 'COURSE');
      },
    );

    test(
      'does not create semesters from estimated unscheduled items',
      () async {
        await item('ESTIMATED', semester: 99, scheduled: false);
        expect((await roadmap()).semesters, isEmpty);
      },
    );

    test(
      'plan uses unscheduled choices, child groups and additional memberships',
      () async {
        final root = await group('ROOT', credits: 6);
        final child = await group('CHILD', parentId: root.id);
        final another = await group('ANOTHER');
        final a = await item(
          'A',
          semester: 99,
          required: false,
          groupId: child.id,
          scheduled: false,
          order: 1,
        );
        final b = await item(
          'B',
          semester: 99,
          required: false,
          groupId: another.id,
          scheduled: false,
          order: 2,
        );
        await CurriculumItemMembership.db.insertRow(
          session,
          CurriculumItemMembership(
            curriculumItemId: b.id!,
            groupId: child.id!,
          ),
        );
        await slot(5, groupId: root.id);
        await slot(5, groupId: root.id);
        final s = (await roadmap()).semesters.single;
        expect(s.semesterNumber, 5);
        expect(s.electiveGroups.single.courses.map((c) => c.courseId), [
          a.courseId,
          b.courseId,
        ]);
        expect(s.electiveGroups.single.requiredCredits, 6);
      },
    );

    test('shows only common and assigned specialization groups', () async {
      final specs = <Specialization>[];
      for (final code in ['A', 'B']) {
        specs.add(
          await Specialization.db.insertRow(
            session,
            Specialization(
              curriculumVersionId: version.id!,
              code: code,
              name: code,
              startSemester: 5,
            ),
          ),
        );
      }
      final ownGroup = await group('OWN', specializationId: specs.first.id);
      final otherGroup = await group('OTHER', specializationId: specs.last.id);
      final ownChild = await group('OWN_CHILD', parentId: ownGroup.id);
      final common = await item('COMMON');
      final shared = await item(
        'SHARED',
        semester: 5,
        required: false,
        groupId: otherGroup.id,
        scheduled: false,
      );
      await CurriculumItemMembership.db.insertRow(
        session,
        CurriculumItemMembership(
          curriculumItemId: shared.id!,
          groupId: ownChild.id!,
        ),
      );
      await slot(5, groupId: ownGroup.id);
      await slot(6, groupId: otherGroup.id);
      // D05: chua co chuyen nganh thi thay mon cua moi chuyen nganh, theo nhom.
      final all = await roadmap();
      expect(all.semesters.map((s) => s.semesterNumber), [1, 5, 6]);
      expect(
        all.semesters.first.requiredCourses.single.courseId,
        common.courseId,
      );
      expect(all.semesters.first.electiveGroups, isEmpty);
      for (final (semester, name) in [(5, 'A'), (6, 'B')]) {
        final own = all.semesters.firstWhere(
          (s) => s.semesterNumber == semester,
        );
        expect(own.requiredCourses, isEmpty);
        expect(
          own.electiveGroups.single.groupName,
          'Chuyên ngành $name: học phần tự chọn',
        );
        expect(
          own.electiveGroups.single.courses.single.courseId,
          shared.courseId,
        );
      }
      await Student.db.updateRow(
        session,
        student.copyWith(specializationId: specs.first.id),
      );
      final result = await roadmap();
      expect(result.semesters.map((s) => s.semesterNumber), [1, 5]);
      expect(
        result.semesters.last.electiveGroups.single.courses.single.courseId,
        shared.courseId,
      );
    });

    test(
      'two students see only their own assigned version, never the newest',
      () async {
        await item('OWN');
        final newer = await CurriculumVersion.db.insertRow(
          session,
          version.copyWith(
            id: null,
            versionCode: '2027',
            effectiveYear: 2027,
          ),
        );
        final otherAccount = await addAccount('other', AccountRole.student);
        await Student.db.insertRow(
          session,
          student.copyWith(
            id: null,
            userAccountId: otherAccount.id!,
            studentCode: '$key-other',
            curriculumVersionId: newer.id!,
          ),
        );
        final ownResult = await roadmap();
        final otherResult = (await endpoints.student.getMyStudyRoadmap(
          asUser(otherAccount),
        ))!;
        expect(ownResult.program.curriculumVersionId, version.id);
        expect(ownResult.semesters.single.requiredCourses, hasLength(1));
        expect(otherResult.program.curriculumVersionId, newer.id);
        expect(otherResult.semesters, isEmpty);
      },
    );

    for (final role in [AccountRole.admin, AccountRole.lecturer]) {
      test('rejects role $role', () async {
        final user = await addAccount(role.name, role);
        await expectLater(
          endpoints.student.getMyStudyRoadmap(asUser(user)),
          appError('FORBIDDEN'),
        );
      });
    }

    test(
      'rejects unauthenticated sessions using the Serverpod auth gate',
      () async {
        await expectLater(
          endpoints.student.getMyStudyRoadmap(builder),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      },
    );

    test('distinguishes missing student profile from no assignment', () async {
      final user = await addAccount('missing', AccountRole.student);
      await expectLater(
        endpoints.student.getMyStudyRoadmap(asUser(user)),
        appError('STUDENT_NOT_FOUND'),
      );
    });

    test(
      'rejects inactive accounts using the existing account guard',
      () async {
        await UserAccount.db.updateRow(
          session,
          account.copyWith(status: AccountStatus.inactive),
        );
        await expectLater(roadmap(), appError('ACCOUNT_INACTIVE'));
      },
    );

    test('missing/invalid version is a business error, never null', () async {
      await expectLater(
        StudyRoadmapService.getByVersion(session, -1),
        appError('INVALID_VERSION_ID'),
      );
      await expectLater(
        StudyRoadmapService.getByVersion(session, 999999999),
        appError('STUDY_ROADMAP_DATA_INVALID'),
      );
    });

    test(
      'rejects electives without groups and invalid semester numbers',
      () async {
        final c = await item('ORPHAN', required: false);
        await expectLater(roadmap(), appError('STUDY_ROADMAP_DATA_INVALID'));
        await CurriculumItem.db.updateRow(
          session,
          c.copyWith(isRequired: true, semester: 0),
        );
        await expectLater(roadmap(), appError('STUDY_ROADMAP_DATA_INVALID'));
      },
    );

    test('rejects broken/cyclic group hierarchy', () async {
      final g = await group('BROKEN', parentId: 999999999);
      await expectLater(roadmap(), appError('STUDY_ROADMAP_DATA_INVALID'));
      await CurriculumGroup.db.updateRow(
        session,
        g.copyWith(parentGroupId: g.id),
      );
      await expectLater(roadmap(), appError('STUDY_ROADMAP_DATA_INVALID'));
    });

    test('rejects cross-version memberships and specialization', () async {
      final other = await CurriculumVersion.db.insertRow(
        session,
        version.copyWith(
          id: null,
          versionCode: 'OTHER',
        ),
      );
      final foreignGroup = await CurriculumGroup.db.insertRow(
        session,
        CurriculumGroup(
          curriculumVersionId: other.id!,
          groupCode: 'FOREIGN',
          groupName: 'Foreign',
          groupOrder: 1,
        ),
      );
      final c = await item('OWN');
      final membership = await CurriculumItemMembership.db.insertRow(
        session,
        CurriculumItemMembership(
          curriculumItemId: c.id!,
          groupId: foreignGroup.id!,
        ),
      );
      await expectLater(roadmap(), appError('STUDY_ROADMAP_DATA_INVALID'));
      await CurriculumItemMembership.db.deleteRow(session, membership);
      final spec = await Specialization.db.insertRow(
        session,
        Specialization(
          curriculumVersionId: other.id!,
          code: 'FOREIGN',
          name: 'Foreign',
          startSemester: 5,
        ),
      );
      await Student.db.updateRow(
        session,
        student.copyWith(specializationId: spec.id),
      );
      await expectLater(roadmap(), appError('STUDY_ROADMAP_DATA_INVALID'));
    });

    test(
      'repeated RPC calls do not create enrollment or change any application table',
      () async {
        final g = await group('E', credits: 3);
        await item('R');
        await item('E', required: false, groupId: g.id);
        Future<Map<String, Object?>> snapshot() async {
          final tables = await session.db.unsafeQuery(
            "SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND starts_with(tablename, 'app_') ORDER BY tablename",
          );
          final result = <String, Object?>{};
          for (final row in tables) {
            final name = row[0] as String;
            final rows = await session.db.unsafeQuery(
              'SELECT COALESCE(jsonb_agg(to_jsonb(t) ORDER BY id), \'[]\'::jsonb)::text FROM "$name" t',
            );
            result[name] = rows.single[0];
          }
          return result;
        }

        final before = await snapshot();
        final enrollments = await Enrollment.db.count(session);
        final first = await roadmap();
        final second = await roadmap();
        expect(first.toJson(), second.toJson());
        expect(await Enrollment.db.count(session), enrollments);
        expect(await snapshot(), before);
      },
    );
  });
}

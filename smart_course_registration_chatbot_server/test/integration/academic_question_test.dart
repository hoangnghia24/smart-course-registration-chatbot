import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/academic_question_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Academic questions', (builder, _) {
    late Session db;
    late Lecturer lecturer;
    late int versionId;
    late Specialization cnpm, ttnt;
    late Course intro, database, option, project;
    late AcademicTerm term;
    var order = 0;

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

    Future<Course> addCourse(String code, String name) => Course.db.insertRow(
      db,
      Course(code: code, name: name, credits: 3, isActive: true),
    );

    Future<int> group(
      String name, {
      int? parent,
      int? spec,
      String type = 'REQUIRED',
      int? credits,
    }) async => (await CurriculumGroup.db.insertRow(
      db,
      CurriculumGroup(
        curriculumVersionId: versionId,
        groupCode: 'G${++order}',
        groupName: name,
        groupOrder: order,
        groupType: type,
        parentGroupId: parent,
        specializationId: spec,
        requiredCredits: credits,
        minCourses: credits == null ? null : 1,
      ),
    )).id!;

    Future<void> put(
      Course course,
      int groupId,
      int semester, {
      bool required = true,
    }) => CurriculumItem.db.insertRow(
      db,
      CurriculumItem(
        curriculumVersionId: versionId,
        courseId: course.id!,
        semester: semester,
        isRequired: required,
        groupId: groupId,
      ),
    );

    Future<Student> addStudent(String code, {int? specializationId}) async =>
        Student.db.insertRow(
          db,
          Student(
            userAccountId: (await account('sv-$code', AccountRole.student)).id!,
            studentCode: code,
            curriculumVersionId: versionId,
            specializationId: specializationId,
            academicStatus: 'STUDYING',
            admissionYear: 2024,
          ),
        );

    Future<void> grade(Student student, Course course, double score) async {
      final section = await CourseSection.db.insertRow(
        db,
        CourseSection(
          courseId: course.id!,
          termId: term.id!,
          teachingPhase: 1,
          lecturerId: lecturer.id!,
          sectionCode: '${course.code}-${student.studentCode}',
          capacity: 40,
          status: 'OPEN',
          createdAt: DateTime.now().toUtc(),
        ),
      );
      await Enrollment.db.insertRow(
        db,
        Enrollment(
          studentId: student.id!,
          sectionId: section.id!,
          enrollmentType: 'REGULAR',
          status: 'COMPLETED',
          registrationOrigin: RegistrationOrigin.initial,
          registeredAt: DateTime.now().toUtc(),
          score: score,
          gradeStatus: 'PUBLISHED',
          resultStatus: score >= 5 ? 'PASSED' : 'FAILED',
          publishedAt: DateTime.now().toUtc(),
        ),
      );
    }

    Future<String> ask(Student student, String question) async =>
        (await AcademicQuestionService.answer(db, student, question))!;

    setUp(() async {
      db = builder.build();
      order = 0;
      lecturer = await Lecturer.db.insertRow(
        db,
        Lecturer(
          userAccountId: (await account(
            'aq-teacher',
            AccountRole.lecturer,
          )).id!,
          lecturerCode: 'GV-AQ',
          teachingStatus: LecturerStatus.active,
        ),
      );
      term = await AcademicTerm.db.insertRow(
        db,
        AcademicTerm(
          academicYear: '2024-2025',
          termName: 'HK1',
          status: 'CLOSED',
          maxCreditsPerTerm: 28,
          startAt: DateTime.utc(2024, 8, 20),
          endAt: DateTime.utc(2025, 1, 15),
        ),
      );
      final curriculum = await Curriculum.db.insertRow(
        db,
        Curriculum(
          code: 'AQ',
          name: 'Công nghệ thông tin',
          majorCode: 'AQ',
          status: 'ACTIVE',
        ),
      );
      versionId = (await CurriculumVersion.db.insertRow(
        db,
        CurriculumVersion(
          curriculumId: curriculum.id!,
          versionCode: 'AQ-PHIENBAN',
          effectiveYear: 2023,
          status: 'PUBLISHED',
        ),
      )).id!;
      Future<Specialization> spec(String code, String name) =>
          Specialization.db.insertRow(
            db,
            Specialization(
              curriculumVersionId: versionId,
              startSemester: 5,
              code: code,
              name: name,
            ),
          );
      cnpm = await spec('CNPM', 'Công nghệ phần mềm');
      ttnt = await spec('TTNT', 'Trí tuệ nhân tạo');

      intro = await addCourse('AQ101', 'Nhập môn lập trình');
      database = await addCourse('AQ102', 'Cơ sở dữ liệu');
      option = await addCourse('AQ103', 'Kinh tế học');
      project = await addCourse('AQ301', 'Quản lý dự án');
      final learning = await addCourse('AQ302', 'Học máy');
      final base = await group('Kiến thức cơ sở');
      final elective = await group('Tự chọn', type: 'ELECTIVE', credits: 3);
      final special = await group('Kiến thức chuyên ngành');
      await put(intro, base, 1);
      await put(database, base, 4);
      await put(option, elective, 3, required: false);
      await put(
        project,
        await group('CNPM', parent: special, spec: cnpm.id),
        6,
      );
      await put(
        learning,
        await group('TTNT', parent: special, spec: ttnt.id),
        6,
      );
      await Prerequisite.db.insertRow(
        db,
        Prerequisite(
          courseId: project.id!,
          prerequisiteCourseId: database.id!,
          curriculumVersionId: versionId,
          relationType: 'PREREQUISITE',
        ),
      );
    });

    test('courses needed before a specialization', () async {
      final student = await addStudent('24990001');
      await grade(student, intro, 8);
      final answer = await ask(
        student,
        'Tôi cần học những môn gì để vào chuyên ngành công nghệ phần mềm?',
      );
      expect(answer, contains('không nêu môn nào'));
      expect(answer, contains('2 môn bắt buộc (6 tín chỉ) của học kỳ 1 đến 5'));
      expect(answer, contains('Bạn đã đạt 1 môn, còn 1 môn:'));
      expect(answer, contains('Tự chọn: đã đạt 0/3 tín chỉ'));
      expect(answer, contains('Môn nền của chuyên ngành Công nghệ phần mềm'));
      expect('Cơ sở dữ liệu (AQ102)'.allMatches(answer), hasLength(2));
      expect(answer, contains('1 môn bắt buộc (3 tín chỉ): Quản lý dự án.'));
      expect(answer, isNot(contains('Học máy')));
      expect(answer, isNot(contains('AQ-PHIENBAN')));

      final open = await ask(
        student,
        'Tôi cần học bao nhiêu môn để có thể vào chuyên ngành?',
      );
      expect(open, contains('Công nghệ phần mềm, Trí tuệ nhân tạo'));
      expect(open, isNot(contains('Môn nền')));
    });

    test('a student who already has a specialization is told so', () async {
      final student = await addStudent('24990002', specializationId: ttnt.id);
      final answer = await ask(
        student,
        'Điều kiện vào chuyên ngành Công nghệ phần mềm là gì?',
      );
      expect(answer, contains('Bạn đang thuộc chuyên ngành Trí tuệ nhân tạo'));
      expect(answer, contains('Quản lý dự án'));
    });

    test('the GPA answer never invents a threshold', () async {
      final student = await addStudent('24990003');
      await grade(student, intro, 8);
      const question =
          'Tôi cần bao nhiêu điểm trung bình để vào chuyên ngành '
          'công nghệ phần mềm?';
      for (var i = 0; i < 4; i++) {
        final peer = await addStudent(
          '2399000$i',
          specializationId: cnpm.id,
        );
        await grade(peer, intro, 6.0 + i);
        // Môn chưa đạt không kéo số tham khảo xuống.
        await grade(peer, database, 2);
      }
      final few = await ask(student, question);
      expect(few, contains('không công bố mức điểm trung bình tối thiểu'));
      expect(few, contains('8.00/10'));
      // Dưới 5 người thì không đưa số tham khảo.
      expect(few, isNot(contains('tham khảo')));

      await grade(
        await addStudent('23990009', specializationId: cnpm.id),
        intro,
        10,
      );
      final enough = await ask(student, question);
      expect(enough, contains('Công nghệ phần mềm: 8.00 (5 sinh viên)'));
      expect(enough, contains('không phải điểm chuẩn'));
    });

    test('term and year averages with their classification', () async {
      final student = await addStudent('24990004');
      expect(
        await ask(student, 'Xếp loại học lực của tôi'),
        contains('chưa có kết quả'),
      );
      await grade(student, intro, 9);
      await grade(student, database, 4);
      final answer = await ask(
        student,
        'Điểm trung bình học kỳ 1 của tôi là bao nhiêu?',
      );
      expect(answer, contains('Năm học 2024-2025: điểm trung bình 6.50'));
      expect(answer, contains('- HK1: điểm trung bình 6.50'));
      // Môn 4 điểm chưa đạt: có trong điểm học kỳ, không có trong GPA tích lũy.
      expect(answer, contains('GPA tích lũy: 9.00/10'));
      expect(answer, contains('không tính vào GPA tích lũy'));
      expect(answer, contains('loại '));
    });
  });
}

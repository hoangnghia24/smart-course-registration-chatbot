import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/registration_plan_rules.dart';
import 'package:smart_course_registration_chatbot_server/src/services/student_registration_service.dart';
import 'package:test/test.dart';

void main() {
  test(
    'eligibility requires every mandatory check and handles evaluation states',
    () {
      final checks = StudentRegistrationService.requiredConditionCodes
          .map(
            (code) => RegistrationConditionDto(
              code: code,
              title: code,
              status: 'PASSED',
              isBlocking: true,
              message: 'OK',
            ),
          )
          .toList();
      expect(StudentRegistrationService.isEligible([]), isFalse);
      expect(
        StudentRegistrationService.isEligible(checks.skip(1).toList()),
        isFalse,
      );
      expect(StudentRegistrationService.isEligible(checks), isTrue);
      checks.last.status = 'NOT_EVALUATED';
      expect(StudentRegistrationService.isEligible(checks), isFalse);
      checks.last.status = 'FAILED';
      expect(StudentRegistrationService.isEligible(checks), isFalse);
      checks.last.status = 'NOT_APPLICABLE';
      expect(StudentRegistrationService.isEligible(checks), isTrue);
    },
  );
  final version = CurriculumVersion(
    id: 1,
    curriculumId: 1,
    versionCode: '2023',
    effectiveYear: 2023,
    status: 'PUBLISHED',
  );
  Student student(int? year) => Student(
    userAccountId: 1,
    studentCode: 'SV',
    curriculumVersionId: 1,
    academicStatus: 'STUDYING',
    admissionYear: year,
  );
  final term = AcademicTerm(
    academicYear: '2026-2027',
    termName: 'HK1',
    status: 'PLANNED',
    maxCreditsPerTerm: 28,
    startAt: DateTime.utc(2026, 9),
    endAt: DateTime.utc(2027, 1),
  );

  test(
    'same actual term gives different planned semesters for two cohorts',
    () {
      expect(resolvePlannedSemester(student(2026), version, term), 1);
      expect(resolvePlannedSemester(student(2023), version, term), 7);
      expect(
        resolvePlannedSemester(
          student(2023),
          version,
          term.copyWith(termName: 'HK2'),
        ),
        8,
      );
    },
  );
  test('missing/incompatible data and summer terms remain unresolved', () {
    expect(resolvePlannedSemester(student(null), version, term), isNull);
    expect(resolvePlannedSemester(student(2026), null, term), isNull);
    expect(resolvePlannedSemester(student(2022), version, term), isNull);
    expect(
      resolvePlannedSemester(
        student(2026),
        version,
        term.copyWith(termName: 'HE'),
      ),
      isNull,
    );
    expect(
      resolvePlannedSemester(
        student(2026),
        version,
        term.copyWith(academicYear: '2025-2026'),
      ),
      isNull,
    );
    expect(
      resolvePlannedSemester(student(2026), version.copyWith(id: 2), term),
      isNull,
    );
  });
  test(
    'recognizes existing regular term names and semesters beyond curriculum',
    () {
      for (final name in ['HK1', 'Học kỳ 1', 'DEV-HK1']) {
        expect(
          resolvePlannedSemester(
            student(2026),
            version,
            term.copyWith(termName: name),
          ),
          1,
        );
      }
      for (final name in ['HK2', 'Học kỳ 2', 'DEV-HK2']) {
        expect(
          resolvePlannedSemester(
            student(2026),
            version,
            term.copyWith(termName: name),
          ),
          2,
        );
      }
      expect(
        resolvePlannedSemester(
          student(2022),
          version.copyWith(effectiveYear: 2022),
          term.copyWith(termName: 'HK1'),
        ),
        9,
      );
      expect(registrationCategory('NOT_STARTED', 8, 9), 'MAKE_UP');
      expect(
        resolvePlannedSemester(
          student(2026),
          version,
          term.copyWith(termName: 'Học kỳ hè'),
        ),
        isNull,
      );
      expect(
        resolvePlannedSemester(
          student(2026),
          version,
          term.copyWith(academicYear: '2026/2027'),
        ),
        isNull,
      );
    },
  );
  test(
    'all five categories follow academic result before planned semester',
    () {
      expect(registrationCategory('PASSED', 1, 3), 'IMPROVEMENT');
      expect(registrationCategory('FAILED', 5, 3), 'RETAKE');
      expect(registrationCategory('NOT_STARTED', 3, 3), 'PLANNED');
      expect(registrationCategory('NOT_STARTED', 1, 3), 'MAKE_UP');
      expect(registrationCategory('NOT_STARTED', 5, 3), 'ADVANCED');
      expect(registrationCategory('IN_PROGRESS', 1, 3), isNull);
      expect(
        registrationCategory('PASSED', 1, 3, improvementAllowed: false),
        isNull,
      );
    },
  );
  test('unresolved plan never guesses a category for unstudied courses', () {
    for (final semester in [1, 3, 5]) {
      expect(registrationCategory('NOT_STARTED', semester, null), isNull);
    }
    expect(registrationCategory('PASSED', 1, null), 'IMPROVEMENT');
    expect(registrationCategory('FAILED', 1, null), 'RETAKE');
  });
}

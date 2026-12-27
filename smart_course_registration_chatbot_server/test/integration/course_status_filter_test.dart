import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/course_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Course status filter', (sessionBuilder, endpoints) {
    late Session setup;
    final courses = CourseEndpoint();

    Future<Session> signIn(String id, AccountRole role) async {
      await UserAccount.db.insertRow(
        setup,
        UserAccount(
          authUserId: id,
          schoolEmail: '$id@example.edu.vn',
          name: id,
          role: role,
          status: AccountStatus.active,
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      return sessionBuilder
          .copyWith(
            authentication: AuthenticationOverride.authenticationInfo(
              id,
              <Scope>{},
            ),
          )
          .build();
    }

    List<String> codes(List<CourseDto> rows) => [for (final r in rows) r.code];

    setUp(() async {
      setup = sessionBuilder.build();
      for (final (code, active) in [
        ('FLT01', true),
        ('FLT02', true),
        ('FLT03', false),
        ('FLT04', true),
        ('FLT05', false),
      ]) {
        await Course.db.insertRow(
          setup,
          Course(code: code, name: 'Môn $code', credits: 3, isActive: active),
        );
      }
    });

    test('admin filters the whole catalogue, not a single page', () async {
      final admin = await signIn('admin-filter', AccountRole.admin);
      expect(
        codes(await courses.getCoursesPage(admin, 1, 2, isActive: false)),
        ['FLT03', 'FLT05'],
      );
      expect(
        codes(await courses.getCoursesPage(admin, 2, 2, isActive: true)),
        ['FLT04'],
      );
      expect(codes(await courses.getCoursesPage(admin, 1, 50)), hasLength(5));
      expect(
        codes(
          await courses.searchCourses(admin, 'flt', 1, 50, isActive: false),
        ),
        ['FLT03', 'FLT05'],
      );
      expect(await courses.searchCourses(admin, 'flt', 1, 50), hasLength(5));
    });

    test('search ignores case and Vietnamese accents', () async {
      final admin = await signIn('admin-accent', AccountRole.admin);
      for (final query in ['mon flt0', 'MÔN FLT0', 'môn  flt0']) {
        expect(await courses.searchCourses(admin, query, 1, 50), hasLength(5));
      }
      expect(codes(await courses.searchCourses(admin, 'mon flt', 2, 2)), [
        'FLT03',
        'FLT04',
      ]);
    });

    test('students cannot see hidden courses through the filter', () async {
      final student = await signIn('student-filter', AccountRole.student);
      expect(
        codes(
          await courses.searchCourses(student, 'flt', 1, 50, isActive: false),
        ),
        ['FLT01', 'FLT02', 'FLT04'],
      );
    });
  });
}

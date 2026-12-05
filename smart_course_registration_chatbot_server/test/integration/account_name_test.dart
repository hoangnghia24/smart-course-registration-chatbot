import 'package:serverpod/serverpod.dart';
import 'package:smart_course_registration_chatbot_server/src/endpoints/account_endpoint.dart';
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('AccountEndpoint.me name', (builder, _) {
    test('returns names for student, lecturer, and admin', () async {
      final session = builder.build();
      final now = DateTime.now().toUtc();
      final suffix = now.microsecondsSinceEpoch.toString();
      final curriculum = await Curriculum.db.insertRow(
        session,
        Curriculum(
          code: 'NAME-$suffix',
          name: 'Name test',
          majorCode: 'TEST',
          status: 'ACTIVE',
        ),
      );
      final version = await CurriculumVersion.db.insertRow(
        session,
        CurriculumVersion(
          curriculumId: curriculum.id!,
          versionCode: 'NAME-$suffix',
          effectiveYear: 2026,
          status: 'PUBLISHED',
        ),
      );

      for (final role in AccountRole.values) {
        final authId = 'name-$role-$suffix';
        final name = 'Tên $role';
        final account = await UserAccount.db.insertRow(
          session,
          UserAccount(
            authUserId: authId,
            schoolEmail: '$authId@example.edu',
            name: name,
            role: role,
            status: AccountStatus.active,
            createdAt: now,
            updatedAt: now,
          ),
        );
        if (role == AccountRole.student) {
          await Student.db.insertRow(
            session,
            Student(
              userAccountId: account.id!,
              studentCode: 'SV-$suffix',
              curriculumVersionId: version.id!,
              academicStatus: 'STUDYING',
            ),
          );
        } else if (role == AccountRole.lecturer) {
          await Lecturer.db.insertRow(
            session,
            Lecturer(
              userAccountId: account.id!,
              lecturerCode: 'GV-$suffix',
              teachingStatus: LecturerStatus.active,
            ),
          );
        }

        final authenticatedSession = builder
            .copyWith(
              authentication: AuthenticationOverride.authenticationInfo(
                authId,
                <Scope>{},
              ),
            )
            .build();
        final currentUser = await AccountEndpoint().me(authenticatedSession);
        expect(currentUser.name, name);
        expect(currentUser.toJson()['name'], name);
      }
    });
  });
}

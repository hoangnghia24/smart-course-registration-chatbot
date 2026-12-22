import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_view_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/lecturer_grade_screens.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/lecturer_section_grade_view.dart';

CourseSectionDto section(int id) => CourseSectionDto(
  id: id,
  sectionCode: 'CS_$id',
  courseId: id,
  courseCode: 'CS$id',
  courseName: 'Lập trình $id',
  credits: 3,
  termId: 1,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 9,
  lecturerCode: 'GV09',
  lecturerName: 'Giảng viên A',
  capacity: 40,
  minimumEnrollment: 0,
  reservedSeats: 0,
  currentEnrollment: 2,
  availableSeats: 38,
  autoAssignmentCapacity: 40,
  status: 'COMPLETED',
  timetable: [],
);

SectionGradeRowDto row(String code, double? score) => SectionGradeRowDto(
  enrollmentId: int.parse(code),
  studentId: int.parse(code),
  studentCode: code,
  studentName: 'Sinh viên $code',
  processScore: score,
  finalExamScore: score,
  score: score,
  letterGrade: score == null ? null : 'F',
  gradePoint4: score == null ? null : 0,
  gradeStatus: score == null ? 'NOT_ENTERED' : 'PUBLISHED',
  resultStatus: score == null ? 'PENDING' : 'FAILED',
  submittedAt: score == null ? null : DateTime.utc(2026, 12, 1),
  publishedAt: score == null ? null : DateTime.utc(2026, 12, 2),
);

SectionGradeSheetDto sheet(int id, {List<SectionGradeRowDto>? rows}) =>
    SectionGradeSheetDto(
      sectionId: id,
      sectionCode: 'CS_$id',
      courseCode: 'CS$id',
      courseName: 'Lập trình $id',
      credits: 3,
      termId: 1,
      gradeState: rows == null ? 'NO_STUDENTS' : 'PARTIAL',
      publishedAt: rows == null ? null : DateTime.utc(2026, 12, 2),
      rows: rows ?? [],
    );

class FakeGradeRepository implements GradeEntryRepository {
  FakeGradeRepository(this.load);
  final Future<SectionGradeSheetDto> Function(int) load;
  @override
  bool get supportsF19Api => true;
  final ids = <int>[];
  int rosterCalls = 0;
  int statusCalls = 0;
  int uploads = 0;

  @override
  Future<SectionGradeSheetDto> sectionGrades(int sectionId) {
    ids.add(sectionId);
    return load(sectionId);
  }

  @override
  Future<List<RegisteredStudentDto>> students(int sectionId) async {
    rosterCalls++;
    return [];
  }

  @override
  Future<GradeWindowStatus> status(int sectionId) async {
    statusCalls++;
    return GradeWindowStatus(
      sectionId: sectionId,
      state: 'expired',
      serverNow: DateTime.utc(2026, 12, 10),
      canUpload: false,
      canExtend: false,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> pumpView(
  WidgetTester tester,
  FakeGradeRepository repository, {
  int sectionId = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: LecturerSectionGradeView(
            repository: repository,
            sectionId: sectionId,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

String cellText(DataTable table, int row, int column) =>
    (table.rows[row].cells[column].child as Text).data!;

void main() {
  testWidgets(
    'maps Backend DTO exactly, including zero, null and grade state',
    (tester) async {
      final pending = Completer<SectionGradeSheetDto>();
      final repository = FakeGradeRepository((id) => pending.future);
      await pumpView(tester, repository);
      expect(
        find.byKey(const ValueKey('lecturer-grade-loading')),
        findsOneWidget,
      );
      pending.complete(sheet(1, rows: [row('1', 0), row('2', null)]));
      await tester.pumpAndSettle();
      expect(repository.ids, [1]);
      expect(find.textContaining('Đã nhập một phần'), findsOneWidget);
      final table = tester.widget<DataTable>(
        find.byKey(const ValueKey('lecturer-grade-table')),
      );
      expect(table.rows, hasLength(2));
      expect(cellText(table, 0, 2), '0.0');
      expect(cellText(table, 0, 4), '0.0');
      expect(cellText(table, 0, 5), 'F');
      expect(cellText(table, 0, 6), '0.0');
      expect(cellText(table, 1, 2), '—');
      expect(cellText(table, 1, 4), '—');
      expect(cellText(table, 1, 5), '—');
      expect(cellText(table, 1, 6), '—');
      expect(cellText(table, 0, 7), 'Đã công bố');
      expect(cellText(table, 1, 7), 'Chưa nhập');
      expect(cellText(table, 0, 8), 'Không đạt');
      expect(cellText(table, 1, 8), 'Chưa có kết quả');
      expect(cellText(table, 1, 9), '—');
    },
  );

  testWidgets('error, retry, empty and mismatched section response', (
    tester,
  ) async {
    var calls = 0;
    final repository = FakeGradeRepository((id) async {
      calls++;
      if (calls == 1) throw StateError('offline');
      if (calls == 2) return sheet(2);
      return sheet(1);
    });
    await pumpView(tester, repository);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lecturer-grade-error')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lecturer-grade-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lecturer-grade-error')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lecturer-grade-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lecturer-grade-empty')), findsOneWidget);
    expect(repository.ids, [1, 1, 1]);
  });

  testWidgets('late response from a previous section is ignored', (
    tester,
  ) async {
    final old = Completer<SectionGradeSheetDto>();
    final repository = FakeGradeRepository(
      (id) =>
          id == 1 ? old.future : Future.value(sheet(2, rows: [row('3', 8)])),
    );
    await pumpView(tester, repository);
    await pumpView(tester, repository, sectionId: 2);
    await tester.pumpAndSettle();
    var table = tester.widget<DataTable>(
      find.byKey(const ValueKey('lecturer-grade-table')),
    );
    expect(cellText(table, 0, 0), '3');
    old.complete(sheet(1, rows: [row('4', 9)]));
    await tester.pump();
    table = tester.widget<DataTable>(
      find.byKey(const ValueKey('lecturer-grade-table')),
    );
    expect(cellText(table, 0, 0), '3');
  });

  testWidgets('expired F19 roster still opens read-only F21 grade view', (
    tester,
  ) async {
    final repository = FakeGradeRepository(
      (id) async => sheet(id, rows: [row('1', 0)]),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: LecturerRosterScreen(repository: repository, section: section(1)),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.rosterCalls, 1);
    expect(repository.statusCalls, 1);
    expect(repository.ids, isEmpty);
    expect(find.text('Tải bảng điểm Excel lên'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('lecturer-grade-expand')),
    );
    await tester.tap(find.text('Bảng điểm lớp'));
    await tester.pumpAndSettle();
    expect(repository.ids, [1]);
    expect(find.byKey(const ValueKey('lecturer-grade-table')), findsOneWidget);
    expect(repository.uploads, 0);
  });

  testWidgets('student role guard blocks Lecturer grade view', (tester) async {
    final repository = FakeGradeRepository((id) async => sheet(id));
    await tester.pumpWidget(
      F01AuthScope(
        currentRole: F01Role.student,
        authenticatedUser: const F01User(
          accountId: 7,
          role: F01Role.student,
          status: 'active',
        ),
        isServerMode: true,
        child: MaterialApp(
          home: F01RoleGuard(
            allowedRoles: const {F01Role.lecturer},
            child: LecturerRosterScreen(
              repository: repository,
              section: section(1),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('f01-role-guard-blocked')),
      findsOneWidget,
    );
    expect(repository.rosterCalls, 0);
    expect(repository.ids, isEmpty);
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/admin_grade_screens.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/admin_grade_sheet_tab.dart';

AcademicTerm term() => AcademicTerm(
  id: 1,
  academicYear: '2026-2027',
  termName: 'HK1',
  status: 'ACTIVE',
  maxCreditsPerTerm: 24,
  startAt: DateTime.utc(2026, 9),
  endAt: DateTime.utc(2027, 1),
);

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
  lecturerId: 1,
  lecturerCode: 'GV01',
  lecturerName: 'Giảng viên A',
  capacity: 40,
  minimumEnrollment: 0,
  reservedSeats: 0,
  currentEnrollment: 2,
  availableSeats: 38,
  autoAssignmentCapacity: 40,
  status: 'IN_PROGRESS',
  timetable: [],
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
      rows: rows ?? [],
    );

SectionGradeRowDto row(String code, String name, double? score) =>
    SectionGradeRowDto(
      enrollmentId: int.parse(code),
      studentId: int.parse(code),
      studentCode: code,
      studentName: name,
      processScore: score,
      finalExamScore: score,
      score: score,
      gradeStatus: score == null ? 'NOT_ENTERED' : 'PUBLISHED',
      resultStatus: score == null ? 'PENDING' : 'PASSED',
    );

class FakeRepository implements GradeEntryRepository {
  List<CourseSectionDto> sections = [section(1), section(2)];
  final responses = <int, Future<SectionGradeSheetDto>>{};
  bool failTerms = false;
  int termsCalls = 0;
  int sheetCalls = 0;
  int sectionCalls = 0;

  @override
  bool get supportsF19Api => false;
  @override
  Future<List<AcademicTerm>> gradeTerms() async {
    termsCalls++;
    if (failTerms) throw StateError('offline');
    return [term()];
  }

  @override
  Future<List<CourseSectionDto>> gradeSections(int termId) async {
    sectionCalls++;
    return sections;
  }

  @override
  Future<SectionGradeSheetDto> sectionGrades(int sectionId) {
    sheetCalls++;
    return responses[sectionId] ?? Future.value(sheet(sectionId));
  }

  @override
  Future<List<CourseSectionDto>> adminSections() async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> chooseTermAndSection(WidgetTester tester, int sectionId) async {
  await tester.tap(find.byKey(const ValueKey('grade-term-standalone')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('HK1 · 2026-2027').last);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('grade-section-1-')));
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining('CS_$sectionId · CS$sectionId').last);
  await tester.pumpAndSettle();
}

void main() {
  test('DTO score and status mapping preserves null and zero', () {
    final dto = sheet(1, rows: [row('1', 'An', null), row('2', 'Bình', 0)]);
    expect(formatGradeScore(dto.rows.first.score), '—');
    expect(formatGradeScore(dto.rows.last.score), '0.0');
    expect(gradeRowStatusLabel(dto.rows.first.gradeStatus), 'Chưa nhập');
    expect(gradeRowStatusLabel(dto.rows.last.gradeStatus), 'Đã công bố');
    expect(gradeSheetStateLabel(dto.gradeState), 'Đã nhập một phần');
  });

  testWidgets('admin tab filters terms, sections, students and only reads', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepository();
    repo.responses[1] = Future.value(
      sheet(
        1,
        rows: [
          row('1', 'Nguyễn An', null),
          row('2', 'Trần Bình', 0),
        ],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: AdminGradeSectionsScreen(repository: repo)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Bảng điểm lớp'));
    await tester.tap(find.text('Bảng điểm lớp'));
    await tester.pumpAndSettle();
    await chooseTermAndSection(tester, 1);
    await tester.tap(find.text('Xem bảng điểm'));
    await tester.pumpAndSettle();
    expect(find.text('Giảng viên: Giảng viên A'), findsOneWidget);
    expect(find.text('Sĩ số: 2'), findsOneWidget);
    expect(find.text('Nguyễn An'), findsOneWidget);
    expect(find.text('Trần Bình'), findsOneWidget);
    expect(find.text('0.0'), findsWidgets);
    expect(find.text('—'), findsWidgets);
    expect(find.text('Chưa nhập'), findsOneWidget);
    expect(find.text('Đã công bố'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.enterText(
      find.byKey(const ValueKey('grade-student-query-1')),
      'Trần',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn An'), findsNothing);
    expect(find.text('Trần Bình'), findsOneWidget);
    expect(repo.sheetCalls, 1);
  });

  testWidgets('empty, error, retry and late section response', (tester) async {
    final repo = FakeRepository()..failTerms = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdminGradeSheetTab(repository: repo),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('offline'), findsOneWidget);
    repo.failTerms = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await chooseTermAndSection(tester, 1);
    final late = Completer<SectionGradeSheetDto>();
    repo.responses[1] = late.future;
    await tester.tap(find.text('Xem bảng điểm'));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('grade-section-1-')));
    await tester.pump();
    await tester.tap(find.textContaining('CS_2 · CS2').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem bảng điểm'));
    await tester.pumpAndSettle();
    expect(find.text('Lớp chưa có sinh viên ghi danh.'), findsOneWidget);
    late.complete(sheet(1, rows: [row('1', 'Nguyễn An', 9)]));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn An'), findsNothing);
    expect(find.text('Mã lớp: CS_2'), findsOneWidget);
  });

  testWidgets('account switch clears sensitive sheet on mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = FakeRepository();
    repo.responses[1] = Future.value(
      sheet(1, rows: [row('1', 'Nguyễn An', 8)]),
    );
    Widget app(int account) => F01AuthScope(
      currentRole: F01Role.admin,
      authenticatedUser: F01User(
        accountId: account,
        role: F01Role.admin,
        status: 'ACTIVE',
      ),
      isServerMode: true,
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdminGradeSheetTab(repository: repo),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('HK1 · 2026-2027').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('CS_1 · CS1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem bảng điểm'));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn An'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(app(2));
    await tester.pumpAndSettle();
    expect(find.text('Nguyễn An'), findsNothing);
    expect(repo.termsCalls, 2);
  });
}

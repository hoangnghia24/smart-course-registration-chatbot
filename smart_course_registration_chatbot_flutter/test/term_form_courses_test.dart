import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/serverpod_term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_term_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_form_screen.dart';

class _CourseFakeTermRepo implements TermManagementRepository {
  List<AdminTermCourse> catalog = [];
  Map<int, List<AdminTermCourse>> termCourses = {};
  AdminAcademicTerm? storedTerm;
  AdminAcademicTerm? lastCreated;
  AdminAcademicTerm? lastUpdated;
  bool failCatalog = false;
  int catalogCalls = 0;

  @override
  bool get supportsTermCoursePersistence => false;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async =>
      storedTerm == null ? const [] : [storedTerm!];

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async => storedTerm!;

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async =>
      List<AdminTermCourse>.from(termCourses[termId] ?? const []);

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    catalogCalls++;
    if (failCatalog) throw StateError('offline catalog');
    final q = query.trim().toLowerCase();
    final filtered = catalog
        .where(
          (c) =>
              c.isActive &&
              (q.isEmpty ||
                  c.code.toLowerCase().contains(q) ||
                  c.name.toLowerCase().contains(q)),
        )
        .toList();
    final start = (page - 1) * pageSize;
    if (start >= filtered.length) return const [];
    final end = (start + pageSize).clamp(0, filtered.length);
    return filtered.sublist(start, end);
  }

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term) async {
    lastCreated = term;
    return term;
  }

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term) async {
    lastUpdated = term;
    return term;
  }
}

AdminAcademicTerm _sampleTerm() => AdminAcademicTerm(
  id: 1,
  academicYear: '2027–2028',
  termName: 'Học kỳ 1',
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2027, 9, 1),
  endAt: DateTime.utc(2028, 1, 15),
  phase1StartAt: DateTime.utc(2027, 9, 1),
  phase1EndAt: DateTime.utc(2027, 11, 1),
  phase2StartAt: DateTime.utc(2027, 11, 2),
  phase2EndAt: DateTime.utc(2028, 1, 15),
  registrationStartAt: DateTime.utc(2027, 8, 10),
  registrationEndAt: DateTime.utc(2027, 8, 20),
  adjustmentStartAt: DateTime.utc(2027, 8, 21),
  adjustmentEndAt: DateTime.utc(2027, 8, 28),
);

void main() {
  test('ServerpodTermManagementRepository maps courses from develop CourseEndpoint and filters active', () async {
    AcademicTermInput? capturedInput;
    final repo = ServerpodTermManagementRepository.fromRpc(
      getTerms: () async => const [],
      getTermDetails: (_) async => throw UnimplementedError(),
      createTerm: (input) async {
        capturedInput = input;
        return AcademicTerm(
          id: 9,
          academicYear: input.academicYear,
          termName: input.termName,
          status: input.status,
          maxCreditsPerTerm: 28,
          startAt: input.startAt,
          endAt: input.endAt,
          phase1StartAt: input.phase1StartAt,
          phase1EndAt: input.phase1EndAt,
          phase2StartAt: input.phase2StartAt,
          phase2EndAt: input.phase2EndAt,
          registrationStartAt: input.registrationStartAt,
          registrationEndAt: input.registrationEndAt,
          adjustmentStartAt: input.adjustmentStartAt,
          adjustmentEndAt: input.adjustmentEndAt,
        );
      },
      updateTerm: (_) async => throw UnimplementedError(),
      getCoursesPage: (page, pageSize) async => [
        CourseDto(
          id: 11,
          code: 'CS101',
          name: 'Nhập môn lập trình',
          credits: 3,
          isActive: true,
        ),
        CourseDto(
          id: 99,
          code: 'OLD999',
          name: 'Môn ngừng mở',
          credits: 2,
          isActive: false,
        ),
      ],
      searchCourses: (query, page, pageSize) async => [
        CourseDto(
          id: 12,
          code: 'CS102',
          name: 'Cấu trúc dữ liệu',
          credits: 3,
          isActive: true,
        ),
      ],
    );

    expect(repo.supportsTermCoursePersistence, isFalse);
    expect(await repo.getTermCourses(9), isEmpty);

    final pageCatalog = await repo.searchTermCourseCatalog(query: '', page: 1);
    expect(pageCatalog.map((e) => e.courseId).toList(), [11]);

    final searchCatalog = await repo.searchTermCourseCatalog(
      query: 'CS102',
      page: 1,
    );
    expect(searchCatalog.single.courseId, 12);

    await repo.createTerm(
      AdminAcademicTerm(
        academicYear: '2027-2028',
        termName: 'HK1',
        status: 'PLANNED',
        maxCreditsPerTerm: 28,
        startAt: DateTime.utc(2027, 9, 1),
        endAt: DateTime.utc(2028, 1, 15),
        phase1StartAt: DateTime.utc(2027, 9, 1),
        phase1EndAt: DateTime.utc(2027, 11, 1),
        phase2StartAt: DateTime.utc(2027, 11, 2),
        phase2EndAt: DateTime.utc(2028, 1, 15),
        registrationStartAt: DateTime.utc(2027, 8, 10),
        registrationEndAt: DateTime.utc(2027, 8, 20),
        adjustmentStartAt: DateTime.utc(2027, 8, 21),
        adjustmentEndAt: DateTime.utc(2027, 8, 28),
      ),
    );
    expect(capturedInput?.termName, 'HK1');
  });

  testWidgets('preserves selected courses across search and pagination, blocks locked uncheck, and retries catalog error', (tester) async {
    final repo = _CourseFakeTermRepo()
      ..storedTerm = _sampleTerm()
      ..catalog = List.generate(
        25,
        (i) => AdminTermCourse(
          courseId: i + 1,
          code: 'CS${(101 + i).toString()}',
          name: 'Môn học ${i + 1}',
          credits: 3,
        ),
      )
      ..termCourses[1] = const [
        AdminTermCourse(
          courseId: 1,
          code: 'CS101',
          name: 'Môn học 1',
          credits: 3,
          hasSections: true,
        ),
      ];

    await tester.pumpWidget(
      MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đã chọn: 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('f10-selected-chip-1')), findsOneWidget);

    // Try unchecking locked course CS101 -> blocked with warning
    final chip1 = find.byKey(const ValueKey('f10-selected-chip-1'));
    await tester.scrollUntilVisible(
      chip1,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(chip1);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f10-course-warning')), findsOneWidget);
    expect(find.text('Đã chọn: 1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Load page 2 via pagination button and select course #22
    final loadMore = find.byKey(const ValueKey('f10-catalog-load-more'));
    await tester.scrollUntilVisible(
      loadMore,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(loadMore);
    await tester.pumpAndSettle();
    await tester.tap(loadMore);
    await tester.pumpAndSettle();

    final check22 = find.byKey(const ValueKey('f10-course-check-22'));
    await tester.scrollUntilVisible(
      check22,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(check22);
    await tester.pumpAndSettle();
    await tester.tap(check22);
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn: 2'), findsOneWidget);

    // Search for CS103 -> selection of 1 and 22 is preserved, select 3 too
    final searchField = find.byKey(const ValueKey('f10-course-search'));
    await tester.scrollUntilVisible(
      searchField,
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(searchField);
    await tester.pumpAndSettle();
    await tester.enterText(searchField, 'CS103');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn: 2'), findsOneWidget);
    final check3 = find.byKey(const ValueKey('f10-course-check-3'));
    await tester.scrollUntilVisible(
      check3,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(check3);
    await tester.pumpAndSettle();
    await tester.tap(check3);
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn: 3'), findsOneWidget);

    // Toggling checkboxes did not call updateTerm yet (draft only)
    expect(repo.lastUpdated, isNull);

    // Save -> sends [1, 22, 3]
    await tester.tap(find.byKey(const ValueKey('f10-save')));
    await tester.pumpAndSettle();
    expect(repo.lastUpdated?.courseIds?.toSet(), {1, 22, 3});
  });

  testWidgets('shows catalog error with retry and unsaved-changes dialog on discard', (tester) async {
    final repo = _CourseFakeTermRepo()
      ..failCatalog = true
      ..catalog = const [
        AdminTermCourse(
          courseId: 5,
          code: 'SE101',
          name: 'Công nghệ phần mềm',
          credits: 3,
        ),
      ];

    await tester.pumpWidget(
      MaterialApp(home: TermFormScreen(repository: repo)),
    );
    await tester.pumpAndSettle();

    final retryBtn = find.byKey(const ValueKey('f10-catalog-retry'));
    await tester.scrollUntilVisible(
      retryBtn,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(retryBtn, findsOneWidget);

    repo.failCatalog = false;
    await tester.tap(retryBtn);
    await tester.pumpAndSettle();

    expect(find.text('SE101'), findsOneWidget);

    // Select SE101 (marks form dirty), then tap Hủy -> shows discard dialog
    final check5 = find.byKey(const ValueKey('f10-course-check-5'));
    await tester.scrollUntilVisible(
      check5,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(check5);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('Thay đổi chưa được lưu'), findsOneWidget);
  });
}

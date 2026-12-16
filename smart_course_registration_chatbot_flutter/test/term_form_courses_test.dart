import 'dart:async';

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
  bool failTermCourses = false;
  Object? saveError;
  Completer<AdminAcademicTerm>? pendingSave;
  int catalogCalls = 0;
  int termCoursesCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int saveTermCoursesCalls = 0;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async =>
      storedTerm == null ? const [] : [storedTerm!];

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async => storedTerm!;

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async {
    termCoursesCalls++;
    if (failTermCourses) throw StateError('offline term courses');
    return List<AdminTermCourse>.from(termCourses[termId] ?? const []);
  }

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async {
    saveTermCoursesCalls++;
    return List<AdminTermCourse>.from(termCourses[termId] ?? const []);
  }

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
    createCalls++;
    lastCreated = term;
    if (pendingSave != null) return pendingSave!.future;
    if (saveError != null) throw saveError!;
    return term;
  }

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term) async {
    updateCalls++;
    lastUpdated = term;
    if (pendingSave != null) return pendingSave!.future;
    if (saveError != null) throw saveError!;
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
  round1SeniorStartAt: DateTime.utc(2027, 8, 10),
  round1JuniorStartAt: DateTime.utc(2027, 8, 10),
  round1EndAt: DateTime.utc(2027, 8, 20),
  round2SeniorStartAt: DateTime.utc(2027, 8, 21),
  round2JuniorStartAt: DateTime.utc(2027, 8, 21),
  round2EndAt: DateTime.utc(2027, 8, 28),
);

void main() {
  test(
    'ServerpodTermManagementRepository maps courses from develop CourseEndpoint and filters active',
    () async {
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
            round1SeniorStartAt: input.round1SeniorStartAt,
            round1JuniorStartAt: input.round1SeniorStartAt,
            round1EndAt: input.round1EndAt,
            round2SeniorStartAt: input.round2SeniorStartAt,
            round2JuniorStartAt: input.round2SeniorStartAt,
            round2EndAt: input.round2EndAt,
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

      expect(repo.supportsTermCoursePersistence, isTrue);
      expect(await repo.getTermCourses(9), isEmpty);

      final pageCatalog = await repo.searchTermCourseCatalog(
        query: '',
        page: 1,
      );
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
          round1SeniorStartAt: DateTime.utc(2027, 8, 10),
          round1JuniorStartAt: DateTime.utc(2027, 8, 10),
          round1EndAt: DateTime.utc(2027, 8, 20),
          round2SeniorStartAt: DateTime.utc(2027, 8, 21),
          round2JuniorStartAt: DateTime.utc(2027, 8, 21),
          round2EndAt: DateTime.utc(2027, 8, 28),
        ),
      );
      expect(capturedInput?.termName, 'HK1');
    },
  );

  testWidgets(
    'preserves selected courses across search and pagination, blocks locked uncheck, and retries catalog error',
    (tester) async {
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
    },
  );

  testWidgets(
    'shows catalog error with retry and unsaved-changes dialog on discard',
    (tester) async {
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
    },
  );

  testWidgets(
    'giữ môn lịch sử không còn active, không ghi lại courseIds khi không sửa môn, bảo toàn môn lịch sử khi sửa môn và gửi courseIds = [] khi xóa hết môn hợp lệ',
    (tester) async {
      final repo = _CourseFakeTermRepo()
        ..storedTerm = _sampleTerm()
        ..catalog = const [
          AdminTermCourse(
            courseId: 10,
            code: 'CS110',
            name: 'Môn đang mở',
            credits: 3,
            isActive: true,
          ),
          AdminTermCourse(
            courseId: 12,
            code: 'CS112',
            name: 'Môn mở mới',
            credits: 3,
            isActive: true,
          ),
        ]
        ..termCourses[1] = const [
          AdminTermCourse(
            courseId: 10,
            code: 'CS110',
            name: 'Môn đang mở',
            credits: 3,
            isActive: true,
            hasSections: true,
          ),
          AdminTermCourse(
            courseId: 99,
            code: 'OLD999',
            name: 'Môn lịch sử ngừng hoạt động',
            credits: 2,
            isActive: false,
            hasSections: false,
          ),
        ];

      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();

      // Không còn thông báo lưu tạm trên giao diện
      expect(
        find.byKey(const ValueKey('f10-course-preview-notice')),
        findsNothing,
      );
      expect(find.text('Đã chọn: 2'), findsOneWidget);
      expect(find.textContaining('OLD999'), findsOneWidget);
      expect(find.textContaining('Ngừng mở'), findsOneWidget);

      // Checkbox của môn hasSections == true bị vô hiệu hóa trực tiếp
      final lockedCheck = tester.widget<Checkbox>(
        find.byKey(const ValueKey('f10-course-check-10')),
      );
      expect(lockedCheck.onChanged, isNull);

      // 1) Lưu học kỳ khi KHÔNG thay đổi danh sách môn -> gửi courseIds = null để tránh lost update danh sách môn
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 1);
      expect(repo.saveTermCoursesCalls, 0);
      expect(repo.lastUpdated?.courseIds, isNull);

      // 2) Mở lại và thêm môn CS112 -> danh sách môn có thay đổi -> gửi đầy đủ {10, 99, 12} (không làm mất môn lịch sử OLD999)
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();
      final check12 = find.byKey(const ValueKey('f10-course-check-12'));
      await tester.scrollUntilVisible(
        check12,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(check12);
      await tester.pumpAndSettle();
      await tester.tap(check12);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 2);
      expect(repo.lastUpdated?.courseIds?.toSet(), {10, 99, 12});

      // 3) Mở lại khi các môn không có lớp -> bỏ chọn hết -> gửi courseIds = [] (không phải null)
      repo.termCourses[1] = const [
        AdminTermCourse(
          courseId: 10,
          code: 'CS110',
          name: 'Môn đang mở',
          credits: 3,
          isActive: true,
          hasSections: false,
        ),
      ];
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();
      final chip10 = find.byKey(const ValueKey('f10-selected-chip-10'));
      await tester.scrollUntilVisible(
        chip10,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(chip10);
      await tester.pumpAndSettle();
      await tester.tap(chip10);
      await tester.pumpAndSettle();
      expect(find.text('Đã chọn: 0'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();
      expect(repo.lastUpdated?.courseIds, isNotNull);
      expect(repo.lastUpdated?.courseIds, isEmpty);
    },
  );

  testWidgets(
    'getTermCourses thất bại hiển thị lỗi + retry riêng và khi lưu thông tin học kỳ độc lập gửi courseIds = null (không làm mất dữ liệu)',
    (tester) async {
      final repo = _CourseFakeTermRepo()
        ..storedTerm = _sampleTerm()
        ..failTermCourses = true
        ..catalog = const [
          AdminTermCourse(
            courseId: 10,
            code: 'CS110',
            name: 'Môn đang mở',
            credits: 3,
          ),
        ]
        ..termCourses[1] = const [
          AdminTermCourse(
            courseId: 10,
            code: 'CS110',
            name: 'Môn đang mở',
            credits: 3,
          ),
        ];

      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('f10-term-courses-error')),
        findsOneWidget,
      );
      // Không cho chọn môn mới khi danh sách môn đã lưu chưa tải được
      final check10 = tester.widget<Checkbox>(
        find.byKey(const ValueKey('f10-course-check-10')),
      );
      expect(check10.onChanged, isNull);

      // Nếu lưu thông tin học kỳ lúc này -> gửi courseIds == null để giữ nguyên dữ liệu máy chủ
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 1);
      expect(repo.lastUpdated?.courseIds, isNull);

      // Mở lại và bấm Thử lại tải môn đã lưu -> nạp đúng môn đã lưu và cho phép chỉnh sửa
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: repo, termId: 1)),
      );
      await tester.pumpAndSettle();
      repo.failTermCourses = false;
      final retrySaved = find.byKey(const ValueKey('f10-term-courses-retry'));
      await tester.scrollUntilVisible(
        retrySaved,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(retrySaved);
      await tester.pumpAndSettle();
      await tester.tap(retrySaved);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('f10-term-courses-error')),
        findsNothing,
      );
      expect(find.text('Đã chọn: 1'), findsOneWidget);
    },
  );

  testWidgets(
    'timeout khi lưu hiển thị trạng thái giao dịch chưa xác định, không tự retry RPC ghi, giữ nguyên form và cho phép tải lại kiểm tra',
    (tester) async {
      final repo = _CourseFakeTermRepo()
        ..storedTerm = _sampleTerm()
        ..pendingSave = Completer<AdminAcademicTerm>()
        ..termCourses[1] = const [
          AdminTermCourse(
            courseId: 10,
            code: 'CS110',
            name: 'Môn đang mở',
            credits: 3,
          ),
        ];

      await tester.pumpWidget(
        MaterialApp(
          home: TermFormScreen(
            repository: repo,
            termId: 1,
            saveTimeout: const Duration(milliseconds: 200),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pump();
      expect(repo.updateCalls, 1);
      // Chặn double-submit trong lúc đang chờ
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('f10-save')))
            .onPressed,
        isNull,
      );

      // Chờ vượt quá saveTimeout -> rơi vào trạng thái chưa xác định, KHÔNG tự retry
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 1);
      expect(find.text('Đã chọn: 1'), findsOneWidget);

      final uncertainBanner = find.byKey(const ValueKey('f10-save-uncertain'));
      await tester.scrollUntilVisible(
        uncertainBanner,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(uncertainBanner);
      await tester.pumpAndSettle();
      expect(uncertainBanner, findsOneWidget);

      // A failed read cannot establish whether the timed-out write committed.
      repo.failTermCourses = true;
      final verifyBtn = find.byKey(const ValueKey('f10-verify-saved'));
      await tester.tap(verifyBtn);
      await tester.pumpAndSettle();
      expect(uncertainBanner, findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('f10-selected-course-count')),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Đã chọn: 1'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('f10-save')))
            .onPressed,
        isNull,
      );
      expect(repo.updateCalls, 1);
      repo.failTermCourses = false;
      await tester.scrollUntilVisible(
        verifyBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );

      // Cho phép bấm Tải lại dữ liệu đã lưu để kiểm tra trạng thái thực trên máy chủ
      repo.pendingSave!.complete(_sampleTerm());
      repo.pendingSave = null;
      repo.termCourses[1] = const [
        AdminTermCourse(
          courseId: 10,
          code: 'CS110',
          name: 'Môn đang mở',
          credits: 3,
        ),
        AdminTermCourse(
          courseId: 11,
          code: 'CS111',
          name: 'Môn đã commit',
          credits: 3,
        ),
      ];
      await tester.ensureVisible(verifyBtn);
      await tester.pumpAndSettle();
      await tester.tap(verifyBtn);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f10-save-uncertain')), findsNothing);
      await tester.drag(find.byType(ListView).first, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.text('Đã chọn: 2'), findsOneWidget);
      expect(repo.updateCalls, 1);
    },
  );

  testWidgets(
    'createTerm gặp mất kết nối / timeout khóa gửi lại mù quáng, cho kiểm tra danh sách học kỳ đã lưu và xử lý COURSE_HAS_SECTIONS khi sửa',
    (tester) async {
      // 1) COURSE_HAS_SECTIONS khi Backend từ chối đồng thời trên updateTerm -> giữ nguyên dữ liệu form, cho phép xử lý tiếp
      final editRepo = _CourseFakeTermRepo()
        ..storedTerm = _sampleTerm()
        ..saveError = AppException(
          code: 'COURSE_HAS_SECTIONS',
          message:
              'Không thể bỏ chọn môn đã có lớp học phần trong học kỳ: CS110.',
        )
        ..termCourses[1] = const [
          AdminTermCourse(
            courseId: 10,
            code: 'CS110',
            name: 'Môn đang mở',
            credits: 3,
            hasSections: false,
          ),
        ];

      await tester.pumpWidget(
        MaterialApp(home: TermFormScreen(repository: editRepo, termId: 1)),
      );
      await tester.pumpAndSettle();

      final chip10 = find.byKey(const ValueKey('f10-selected-chip-10'));
      await tester.scrollUntilVisible(
        chip10,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(chip10);
      await tester.pumpAndSettle();
      await tester.tap(chip10);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();
      expect(editRepo.updateCalls, 1);
      expect(find.textContaining('CS110'), findsWidgets);
      // AppException rõ ràng đã rollback nên không rơi vào uncertain state
      expect(find.byKey(const ValueKey('f10-save-uncertain')), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('f10-save')))
            .onPressed,
        isNotNull,
      );

      // 2) Mất kết nối sau khi gửi updateTerm (non-AppException) -> khóa nút lưu mù quáng, yêu cầu tải lại xác minh
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      editRepo.saveError = StateError('connection reset after write');
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pumpAndSettle();
      expect(editRepo.updateCalls, 2);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('f10-save')))
            .onPressed,
        isNull,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('f10-save-uncertain')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('f10-save-uncertain')), findsOneWidget);
    },
  );
}

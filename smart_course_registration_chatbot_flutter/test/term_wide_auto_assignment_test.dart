import 'dart:async';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/auto_assignment_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_term_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_detail_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_unassigned_excel_exporter.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_wide_auto_assignment_view.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

class _FakeTermRepo implements TermManagementRepository {
  _FakeTermRepo({required this.term, List<AdminTermCourse>? termCourses})
    : termCourses = List<AdminTermCourse>.from(termCourses ?? const []);

  AdminAcademicTerm term;
  List<AdminTermCourse> termCourses;
  int getTermDetailsCalls = 0;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async => [term];

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async {
    getTermDetailsCalls++;
    return term;
  }

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm t) async => t;

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm t) async {
    term = t;
    return t;
  }

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async =>
      List<AdminTermCourse>.from(termCourses);

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async => termCourses;

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async => termCourses;
}

class _FakeSectionRepo extends SectionManagementRepository {
  int? lastQueryCourseId;
  int? lastQueryTermId;

  @override
  Future<AdminSectionPage> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    lastQueryTermId = termId;
    lastQueryCourseId = courseId;
    return AdminSectionPage(
      items: const [],
      total: 0,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> openSection(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> closeSection(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> cancelSection(int sectionId, {String? reason}) =>
      throw UnimplementedError();

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => const [];

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      const [];

  @override
  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  }) async => const [];

  @override
  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  }) async => const [];
}

class _FakePhase2AutoAssignRepo implements AutoAssignmentRepository {
  _FakePhase2AutoAssignRepo({
    required this.previewResult,
    required this.confirmResult,
  });

  TermAutoAssignmentResult previewResult;
  TermAutoAssignmentResult confirmResult;

  Object? previewError;
  Object? confirmError;
  Completer<TermAutoAssignmentResult>? pendingPreview;
  Completer<TermAutoAssignmentResult>? pendingConfirm;

  final List<int> previewTermIds = [];
  final List<int> confirmTermIds = [];

  @override
  Future<List<AdminCurriculumDto>> listCurriculums() async => const [];

  @override
  Future<AdminCurriculumVersionSummaryDto?> previewVersionForAdmission(
    String curriculumCode,
    int admissionYear,
  ) async => null;

  @override
  Future<AdminCurriculumVersionDetailDto> getVersion(int versionId) =>
      throw UnimplementedError();

  @override
  Future<AutoAssignmentResult> previewAutoAssignment(
    AutoAssignmentRequest request,
  ) => throw UnimplementedError();

  @override
  Future<AutoAssignmentResult> confirmAutoAssignment(
    AutoAssignmentRequest request,
  ) => throw UnimplementedError();

  @override
  Future<TermAutoAssignmentResult> previewTermAutoAssignment(int termId) async {
    previewTermIds.add(termId);
    if (pendingPreview != null) return pendingPreview!.future;
    if (previewError != null) throw previewError!;
    return previewResult;
  }

  @override
  Future<TermAutoAssignmentResult> confirmTermAutoAssignment(int termId) async {
    confirmTermIds.add(termId);
    if (pendingConfirm != null) return pendingConfirm!.future;
    if (confirmError != null) throw confirmError!;
    return confirmResult;
  }
}

AdminAcademicTerm _sampleTerm({
  int id = 10,
  DateTime? round1SeniorStartAt,
  DateTime? autoAssignmentConfirmedAt,
}) => AdminAcademicTerm(
  id: id,
  academicYear: '2026-2027',
  termName: 'Học kỳ 1',
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2026, 8, 17),
  endAt: DateTime.utc(2027, 1, 15),
  phase1StartAt: DateTime.utc(2026, 8, 17),
  phase1EndAt: DateTime.utc(2026, 10, 25),
  phase2StartAt: DateTime.utc(2026, 10, 26),
  phase2EndAt: DateTime.utc(2027, 1, 15),
  round1SeniorStartAt: round1SeniorStartAt ?? DateTime.utc(2026, 8, 11, 0, 0),
  round1JuniorStartAt: DateTime.utc(2026, 8, 12, 0, 0),
  round1EndAt: DateTime.utc(2026, 8, 15, 16, 59),
  round2SeniorStartAt: DateTime.utc(2026, 8, 18, 0, 0),
  round2JuniorStartAt: DateTime.utc(2026, 8, 19, 0, 0),
  round2EndAt: DateTime.utc(2026, 8, 22, 16, 59),
  autoAssignmentConfirmedAt: autoAssignmentConfirmedAt,
);

TermAutoAssignmentResult _sampleTermResult({bool confirmed = false}) =>
    TermAutoAssignmentResult(
      termId: 10,
      confirmed: confirmed,
      totalStudents: 150,
      assignedEnrollments: 620,
      alreadyEnrolledEnrollments: 18,
      unassignedEnrollments: 3,
      unassignedStudents: 2,
      courses: [
        TermAutoAssignmentCourseRow(
          courseId: 101,
          courseCode: 'IT101',
          courseName: 'Nhập môn CNTT',
          expectedStudents: 80,
          assignedStudents: 76,
          alreadyEnrolledStudents: 2,
          unassignedStudents: 2,
          sections: [
            AutoAssignmentSectionResult(
              sectionId: 1,
              sectionCode: 'IT101-01',
              assignedCount: 40,
              currentEnrollment: 0,
              autoAssignmentCapacity: 40,
              remainingAutoCapacity: 0,
              availableSeats: 5,
            ),
            AutoAssignmentSectionResult(
              sectionId: 2,
              sectionCode: 'IT101-02',
              assignedCount: 36,
              currentEnrollment: 2,
              autoAssignmentCapacity: 40,
              remainingAutoCapacity: 2,
              availableSeats: 7,
            ),
          ],
        ),
        TermAutoAssignmentCourseRow(
          courseId: 102,
          courseCode: 'IT102',
          courseName: 'Cấu trúc dữ liệu',
          expectedStudents: 70,
          assignedStudents: 69,
          alreadyEnrolledStudents: 0,
          unassignedStudents: 1,
          sections: [
            AutoAssignmentSectionResult(
              sectionId: 3,
              sectionCode: 'IT102-01',
              assignedCount: 69,
              currentEnrollment: 0,
              autoAssignmentCapacity: 70,
              remainingAutoCapacity: 1,
              availableSeats: 6,
            ),
          ],
        ),
      ],
      unassigned: [
        TermAutoAssignmentUnassigned(
          studentId: 1,
          studentCode: '26110001',
          studentName: 'Nguyễn Văn A',
          courseId: 101,
          courseCode: 'IT101',
          reasonCode: 'NO_AUTO_SEAT',
          reason: 'Các lớp của môn đã hết chỗ phân lớp tự động.',
        ),
        TermAutoAssignmentUnassigned(
          studentId: 1,
          studentCode: '26110001',
          studentName: 'Nguyễn Văn A',
          courseId: 102,
          courseCode: 'IT102',
          reasonCode: 'SCHEDULE_CONFLICT',
          reason: 'Trùng lịch với lớp IT101-01.',
        ),
        TermAutoAssignmentUnassigned(
          studentId: 2,
          studentCode: '26110002',
          studentName: 'Trần Thị B',
          courseId: 101,
          courseCode: 'IT101',
          reasonCode: 'PREREQUISITE_NOT_MET',
          reason: 'Chưa đạt học phần tiên quyết.',
        ),
      ],
      skippedSections: [
        AutoAssignmentSkippedSection(
          sectionId: 9,
          sectionCode: 'IT101-03',
          reason: 'Lớp chưa có lịch học.',
        ),
      ],
    );

Widget _wrapAdmin(Widget child) {
  const user = F01User(
    accountId: 1,
    role: F01Role.admin,
    status: 'ACTIVE',
    name: 'Admin Test',
  );
  return F01AuthScope(
    currentRole: F01Role.admin,
    authenticatedUser: user,
    isServerMode: true,
    child: MaterialApp(home: child),
  );
}

void main() {
  group('Phase 2 Repository RPC Mapping', () {
    test(
      'ServerpodAutoAssignmentRepository.fromRpc map đúng previewTermAutoAssignment & confirmTermAutoAssignment',
      () async {
        int? capturedPreviewTermId;
        int? capturedConfirmTermId;
        final samplePreview = _sampleTermResult(confirmed: false);
        final sampleConfirm = _sampleTermResult(confirmed: true);

        final repo = ServerpodAutoAssignmentRepository.fromRpc(
          listCurriculums: () async => const [],
          previewVersionForAdmission: (_, _) async => null,
          getVersion: (_) => throw UnimplementedError(),
          previewAutoAssignment: (_) => throw UnimplementedError(),
          confirmAutoAssignment: (_) => throw UnimplementedError(),
          previewTermAutoAssignment: (termId) async {
            capturedPreviewTermId = termId;
            return samplePreview;
          },
          confirmTermAutoAssignment: (termId) async {
            capturedConfirmTermId = termId;
            return sampleConfirm;
          },
        );

        final p = await repo.previewTermAutoAssignment(10);
        final c = await repo.confirmTermAutoAssignment(10);

        expect(capturedPreviewTermId, 10);
        expect(capturedConfirmTermId, 10);
        expect(p.confirmed, isFalse);
        expect(p.assignedEnrollments, 620);
        expect(p.unassignedEnrollments, 3);
        expect(p.unassignedStudents, 2);
        expect(c.confirmed, isTrue);

        expect(
          () => repo.previewTermAutoAssignment(0),
          throwsArgumentError,
        );
        expect(
          () => repo.confirmTermAutoAssignment(-1),
          throwsArgumentError,
        );
      },
    );
  });

  group('Phase 2 Step 4 Term-wide Auto-Assignment UI', () {
    testWidgets(
      'mặc định ở chế độ cả kỳ, hiển thị phân biệt lượt vs SV, mở rộng theo môn, lọc chưa phân lớp, skippedSections và điều hướng về Bước 3',
      (tester) async {
        final termRepo = _FakeTermRepo(
          term: _sampleTerm(),
          termCourses: const [
            AdminTermCourse(
              courseId: 101,
              code: 'IT101',
              name: 'Nhập môn CNTT',
              credits: 3,
            ),
            AdminTermCourse(
              courseId: 102,
              code: 'IT102',
              name: 'Cấu trúc dữ liệu',
              credits: 4,
            ),
          ],
        );
        final sectionRepo = _FakeSectionRepo();
        final autoRepo = _FakePhase2AutoAssignRepo(
          previewResult: _sampleTermResult(confirmed: false),
          confirmResult: _sampleTermResult(confirmed: true),
        );

        await tester.pumpWidget(
          _wrapAdmin(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              sectionRepository: sectionRepo,
              autoAssignmentRepository: autoRepo,
              initialStep: 3,
              nowProvider: () => DateTime.utc(2026, 8, 1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Mặc định là chế độ cả học kỳ (không hiện bộ chọn CTĐT/khóa/môn)
        expect(find.text('Phân lớp tự động cho cả học kỳ'), findsOneWidget);
        expect(find.byKey(const ValueKey('f10-aa-curriculum')), findsNothing);

        // Chạy xem trước cả kỳ chỉ truyền termId=10
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-preview')));
        await tester.pumpAndSettle();
        expect(autoRepo.previewTermIds, [10]);

        // Phân biệt rõ tổng SV, số lượt xếp, số lượt đã có lớp, và 3 lượt (2 SV) chưa phân được
        expect(find.text('150 SV'), findsOneWidget);
        expect(find.text('620 lượt'), findsOneWidget);
        expect(find.text('18 lượt'), findsOneWidget);
        expect(find.text('3 lượt (2 SV)'), findsOneWidget);

        // Hiển thị riêng skippedSections (cuộn xuống trong ListView)
        final skippedFinder = find.byKey(
          const ValueKey('f10-aa-term-skipped-sections'),
        );
        await tester.scrollUntilVisible(
          skippedFinder,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(skippedFinder, findsOneWidget);
        expect(
          find.textContaining('IT101-03: Lớp chưa có lịch học.'),
          findsOneWidget,
        );

        // Mở rộng môn IT101 xem danh sách lớp & đánh dấu đầy chỗ phân lớp
        final courseTile = find.byKey(const ValueKey('f10-aa-term-course-101'));
        await tester.scrollUntilVisible(
          courseTile,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(courseTile);
        await tester.pumpAndSettle();
        await tester.tap(courseTile);
        await tester.pumpAndSettle();
        expect(find.text('IT101-01'), findsOneWidget);
        expect(find.text('Đầy chỗ phân lớp'), findsOneWidget);
        expect(find.text('IT101-02'), findsOneWidget);

        // Chuyển sang tab Chưa phân lớp và lọc theo lý do NO_AUTO_SEAT
        final unassignedTab = find.byKey(
          const ValueKey('f10-aa-term-tab-unassigned'),
        );
        await tester.scrollUntilVisible(
          unassignedTab,
          -200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(unassignedTab);
        await tester.pumpAndSettle();
        await tester.tap(unassignedTab);
        await tester.pumpAndSettle();

        expect(find.text('26110001 · Nguyễn Văn A'), findsNWidgets(2));
        expect(find.text('26110002 · Trần Thị B'), findsOneWidget);

        final filterDropdown = find.byKey(
          const ValueKey('f10-aa-term-reason-filter'),
        );
        await tester.scrollUntilVisible(
          filterDropdown,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(filterDropdown);
        await tester.pumpAndSettle();
        await tester.tap(filterDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Hết chỗ phân lớp').last);
        await tester.pumpAndSettle();

        expect(find.text('26110001 · Nguyễn Văn A'), findsOneWidget);
        expect(find.text('26110002 · Trần Thị B'), findsNothing);

        // Bấm "Mở thêm lớp" -> nhảy về Bước 3 lọc sẵn courseId=101
        final openMoreBtn = find.byKey(
          const ValueKey('f10-aa-term-open-more-1-101'),
        );
        await tester.scrollUntilVisible(
          openMoreBtn,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(openMoreBtn);
        await tester.pumpAndSettle();
        await tester.tap(openMoreBtn);
        await tester.pumpAndSettle();
        expect(sectionRepo.lastQueryTermId, 10);
        expect(sectionRepo.lastQueryCourseId, 101);
      },
    );

    testWidgets(
      'xác nhận cả kỳ tải lại getTermDetails cập nhật autoAssignmentConfirmedAt -> badge bước 4 thành Xong, chống gửi trùng',
      (tester) async {
        final termRepo = _FakeTermRepo(
          term: _sampleTerm(),
          termCourses: const [
            AdminTermCourse(
              courseId: 101,
              code: 'IT101',
              name: 'Nhập môn CNTT',
              credits: 3,
            ),
            AdminTermCourse(
              courseId: 102,
              code: 'IT102',
              name: 'Cấu trúc dữ liệu',
              credits: 4,
            ),
          ],
        );
        final confirmCompleter = Completer<TermAutoAssignmentResult>();
        final autoRepo = _FakePhase2AutoAssignRepo(
          previewResult: _sampleTermResult(confirmed: false),
          confirmResult: _sampleTermResult(confirmed: true),
        )..pendingConfirm = confirmCompleter;

        await tester.pumpWidget(
          _wrapAdmin(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              autoAssignmentRepository: autoRepo,
              initialStep: 3,
              nowProvider: () => DateTime.utc(2026, 8, 1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final step4Tab = find.byKey(const ValueKey('f10-step-tab-3'));
        expect(
          find.descendant(
            of: step4Tab,
            matching: find.text('Chưa hoàn thành'),
          ),
          findsOneWidget,
        );

        // Xem trước
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-preview')));
        await tester.pumpAndSettle();

        // Mở dialog xác nhận
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-confirm')));
        await tester.pumpAndSettle();
        expect(find.textContaining('620 lượt đăng ký'), findsOneWidget);

        // Xác nhận trong dialog -> RPC đang chạy, nút bị khóa chống gửi trùng
        await tester.tap(
          find.byKey(const ValueKey('f10-aa-term-confirm-dialog-ok')),
        );
        await tester.pump();
        expect(autoRepo.confirmTermIds, [10]);
        final confirmBtnWhileLoading = tester.widget<FilledButton>(
          find.byKey(const ValueKey('f10-aa-term-confirm')),
        );
        expect(confirmBtnWhileLoading.onPressed, isNull);

        // Giả lập Backend ghi autoAssignmentConfirmedAt và hoàn tất confirm
        termRepo.term = _sampleTerm(
          autoAssignmentConfirmedAt: DateTime.utc(2026, 8, 1, 10, 30),
        );
        confirmCompleter.complete(_sampleTermResult(confirmed: true));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('f10-aa-term-confirmed-banner')),
          findsOneWidget,
        );
        expect(termRepo.getTermDetailsCalls, greaterThanOrEqualTo(2));
        expect(
          find.descendant(of: step4Tab, matching: find.text('Xong')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'quá hạn trước hoặc trong lúc mở dialog đều chặn confirmTermAutoAssignment; badge hiện Đã quá hạn',
      (tester) async {
        var now = DateTime.utc(2026, 8, 12);
        final termRepo = _FakeTermRepo(
          term: _sampleTerm(round1SeniorStartAt: DateTime.utc(2026, 8, 11)),
        );
        final autoRepo = _FakePhase2AutoAssignRepo(
          previewResult: _sampleTermResult(confirmed: false),
          confirmResult: _sampleTermResult(confirmed: true),
        );

        await tester.pumpWidget(
          _wrapAdmin(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              autoAssignmentRepository: autoRepo,
              initialStep: 3,
              nowProvider: () => now,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final step4Tab = find.byKey(const ValueKey('f10-step-tab-3'));
        expect(
          find.descendant(of: step4Tab, matching: find.text('Đã quá hạn')),
          findsOneWidget,
        );
        // Vẫn xem trước được nhưng nút xác nhận bị khóa
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-preview')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f10-aa-term-confirm')),
              )
              .onPressed,
          isNull,
        );

        // Kịch bản vượt hạn trong lúc dialog đang mở
        now = DateTime.utc(2026, 8, 10);
        await tester.pumpWidget(
          _wrapAdmin(
            Scaffold(
              body: TermWideAutoAssignmentView(
                term: _sampleTerm(
                  round1SeniorStartAt: DateTime.utc(2026, 8, 11),
                ),
                repository: autoRepo,
                nowProvider: () => now,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('f10-aa-term-preview')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-confirm')));
        await tester.pumpAndSettle();

        // Quá hạn trước khi bấm Xác nhận trong dialog
        now = DateTime.utc(2026, 8, 12);
        await tester.tap(
          find.byKey(const ValueKey('f10-aa-term-confirm-dialog-ok')),
        );
        await tester.pumpAndSettle();
        expect(autoRepo.confirmTermIds, isEmpty);
        expect(
          find.byKey(const ValueKey('f10-aa-term-error')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'preview đến muộn bị bỏ qua và thay đổi dữ liệu lớp vô hiệu hóa preview cũ; chuyển qua lại chế độ cả kỳ & từng môn giữ nguyên ngữ cảnh',
      (tester) async {
        final termRepo = _FakeTermRepo(
          term: _sampleTerm(),
          termCourses: const [
            AdminTermCourse(
              courseId: 101,
              code: 'IT101',
              name: 'Nhập môn CNTT',
              credits: 3,
            ),
            AdminTermCourse(
              courseId: 102,
              code: 'IT102',
              name: 'Cấu trúc dữ liệu',
              credits: 4,
            ),
          ],
        );
        final sectionRepo = _FakeSectionRepo();
        final latePreview = Completer<TermAutoAssignmentResult>();
        final autoRepo = _FakePhase2AutoAssignRepo(
          previewResult: _sampleTermResult(confirmed: false),
          confirmResult: _sampleTermResult(confirmed: true),
        )..pendingPreview = latePreview;

        await tester.pumpWidget(
          _wrapAdmin(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              sectionRepository: sectionRepo,
              autoAssignmentRepository: autoRepo,
              initialStep: 3,
              nowProvider: () => DateTime.utc(2026, 8, 1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Gửi preview (đang pending)
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-preview')));
        await tester.pump();

        // Sang Bước 3 và thay đổi lớp -> tăng revision làm vô hiệu hóa preview đang chạy
        await tester.tap(find.byKey(const ValueKey('f10-step-tab-2')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final sectionsView = tester.widget<SectionManagementScreen>(
          find.byType(SectionManagementScreen),
        );
        sectionsView.onSectionsChanged!();
        await tester.pumpAndSettle();

        // Preview cũ trả về muộn -> bị bỏ qua hoàn toàn
        latePreview.complete(_sampleTermResult(confirmed: false));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('f10-step-tab-3')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f10-aa-term-invalidation-notice')),
          findsOneWidget,
        );
        expect(find.text('620 lượt'), findsNothing);
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f10-aa-term-confirm')),
              )
              .onPressed,
          isNull,
        );

        // Chuyển sang chế độ từng môn rồi quay lại chế độ cả kỳ
        await tester.tap(find.byKey(const ValueKey('f10-aa-mode-course')));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Chưa có chương trình đào tạo'),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('f10-aa-mode-term')));
        await tester.pumpAndSettle();
        expect(find.text('Phân lớp tự động cho cả học kỳ'), findsOneWidget);
      },
    );
  });

  group('Phase 2 Excel Export (XLSX)', () {
    test(
      'buildWorkbookBytes tạo file XLSX thật với đủ 6 cột và chặn danh sách rỗng',
      () {
        expect(
          () => TermUnassignedExcelExporter.buildWorkbookBytes(const []),
          throwsStateError,
        );

        final sample = _sampleTermResult().unassigned;
        final bytes = TermUnassignedExcelExporter.buildWorkbookBytes(sample);
        // Header ZIP/OOXML thật ('PK')
        expect(bytes.length, greaterThan(100));
        expect(bytes[0], 0x50);
        expect(bytes[1], 0x4B);

        final decoded = Excel.decodeBytes(bytes);
        final sheet = decoded.tables[TermUnassignedExcelExporter.sheetName];
        expect(sheet, isNotNull);
        expect(sheet!.maxRows, 4); // 1 header + 3 rows

        final headerValues = sheet.rows.first
            .map((cell) => cell?.value?.toString())
            .toList();
        expect(headerValues, [
          'STT',
          'MSSV',
          'Họ và tên',
          'Mã môn học',
          'Mã lý do',
          'Lý do chưa phân lớp',
        ]);

        final row1 = sheet.rows[1]
            .map((cell) => cell?.value?.toString())
            .toList();
        expect(row1, [
          '1',
          '26110001',
          'Nguyễn Văn A',
          'IT101',
          'NO_AUTO_SEAT',
          'Các lớp của môn đã hết chỗ phân lớp tự động.',
        ]);

        expect(
          TermUnassignedExcelExporter.buildFileName(term: _sampleTerm()),
          'Chua_phan_lop_hoc_ky_1_2026_2027_tat_ca',
        );
        expect(
          TermUnassignedExcelExporter.buildFileName(
            term: _sampleTerm(),
            reasonCodeFilter: 'NO_AUTO_SEAT',
          ),
          'Chua_phan_lop_hoc_ky_1_2026_2027_loc_no_auto_seat',
        );
      },
    );

    testWidgets(
      'xuất toàn bộ & danh sách đang lọc tạo đúng XLSX, không xuất khi danh sách rỗng hoặc preview mất hiệu lực',
      (tester) async {
        final savedFiles = <({String fileName, Uint8List bytes})>[];
        final autoRepo = _FakePhase2AutoAssignRepo(
          previewResult: _sampleTermResult(confirmed: false),
          confirmResult: _sampleTermResult(confirmed: true),
        );
        var invalidationToken = 0;
        late StateSetter rebuild;

        await tester.pumpWidget(
          _wrapAdmin(
            Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  rebuild = setState;
                  return TermWideAutoAssignmentView(
                    term: _sampleTerm(),
                    repository: autoRepo,
                    nowProvider: () => DateTime.utc(2026, 8, 1),
                    invalidationToken: invalidationToken,
                    excelSaver: ({required fileName, required bytes}) async {
                      savedFiles.add((fileName: fileName, bytes: bytes));
                    },
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Xem trước & mở tab Chưa phân lớp
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-preview')));
        await tester.pumpAndSettle();
        final unassignedTab = find.byKey(
          const ValueKey('f10-aa-term-tab-unassigned'),
        );
        await tester.scrollUntilVisible(
          unassignedTab,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(unassignedTab);
        await tester.pumpAndSettle();
        await tester.tap(unassignedTab);
        await tester.pumpAndSettle();

        // Xuất toàn bộ (3 dòng)
        final exportAllBtn = find.byKey(
          const ValueKey('f10-aa-term-export-all'),
        );
        await tester.scrollUntilVisible(
          exportAllBtn,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(exportAllBtn);
        await tester.pumpAndSettle();
        await tester.tap(exportAllBtn);
        await tester.pumpAndSettle();

        expect(savedFiles, hasLength(1));
        expect(
          savedFiles.last.fileName,
          'Chua_phan_lop_hoc_ky_1_2026_2027_tat_ca',
        );
        final allBook = Excel.decodeBytes(savedFiles.last.bytes);
        expect(
          allBook.tables[TermUnassignedExcelExporter.sheetName]!.maxRows,
          4,
        );

        // Lọc theo NO_AUTO_SEAT rồi xuất danh sách đang lọc (1 dòng)
        final filterDropdown = find.byKey(
          const ValueKey('f10-aa-term-reason-filter'),
        );
        await tester.ensureVisible(filterDropdown);
        await tester.pumpAndSettle();
        await tester.tap(filterDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Hết chỗ phân lớp').last);
        await tester.pumpAndSettle();

        final exportFilteredBtn = find.byKey(
          const ValueKey('f10-aa-term-export-filtered'),
        );
        await tester.ensureVisible(exportFilteredBtn);
        await tester.pumpAndSettle();
        await tester.tap(exportFilteredBtn);
        await tester.pumpAndSettle();

        expect(savedFiles, hasLength(2));
        expect(
          savedFiles.last.fileName,
          'Chua_phan_lop_hoc_ky_1_2026_2027_loc_no_auto_seat',
        );
        final filteredBook = Excel.decodeBytes(savedFiles.last.bytes);
        expect(
          filteredBook.tables[TermUnassignedExcelExporter.sheetName]!.maxRows,
          2, // 1 header + 1 row
        );

        // Vô hiệu hóa preview -> không còn nút xuất dữ liệu cũ
        rebuild(() => invalidationToken++);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f10-aa-term-export-all')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('f10-aa-term-export-filtered')),
          findsNothing,
        );

        // Danh sách rỗng -> không có nút xuất
        autoRepo.previewResult =
            _sampleTermResult(
              confirmed: false,
            ).copyWith(
              unassigned: const [],
              unassignedEnrollments: 0,
              unassignedStudents: 0,
            );
        await tester.tap(find.byKey(const ValueKey('f10-aa-term-preview')));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          unassignedTab,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(unassignedTab);
        await tester.pumpAndSettle();
        await tester.tap(unassignedTab);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f10-aa-term-export-all')),
          findsNothing,
        );
        expect(savedFiles, hasLength(2));
      },
    );
  });
}

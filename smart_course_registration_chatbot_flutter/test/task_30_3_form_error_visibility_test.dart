import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_term_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_form_screen.dart';

class _FakeTermRepo implements TermManagementRepository {
  _FakeTermRepo({this.existingTerm, this.saveError});

  final AdminAcademicTerm? existingTerm;
  Object? saveError;
  int createCalls = 0;
  int updateCalls = 0;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async =>
      existingTerm == null ? const [] : [existingTerm!];

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async => existingTerm!;

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term) async {
    createCalls++;
    if (saveError != null) throw saveError!;
    return term;
  }

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term) async {
    updateCalls++;
    if (saveError != null) throw saveError!;
    return term;
  }

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async => const [];

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async => const [];

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async => const [];
}

class _FakeSectionRepo implements SectionManagementRepository {
  _FakeSectionRepo({this.existingSection, this.saveError});

  final AdminCourseSection? existingSection;
  Object? saveError;
  int createCalls = 0;
  int updateCalls = 0;
  AdminCourseSection? updated;

  @override
  bool get supportsLecturerCatalog => true;

  @override
  bool get supportsBatchCreation => false;

  @override
  bool get supportsBulkOpen => false;

  @override
  bool get supportsAdminStudentList => false;

  @override
  bool get supportsRoomCatalog => true;

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => const [
    AdminSectionTermOption(
      id: 10,
      academicYear: '2026-2027',
      termName: 'HK1',
      status: 'ACTIVE',
    ),
  ];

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

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      const [
        AdminSectionCourseOption(
          id: 101,
          code: 'CS101',
          name: 'Lập trình căn bản',
          credits: 3,
          isActive: true,
          canOpenOnline: true,
        ),
      ];

  @override
  Future<List<AdminSectionLecturerOption>> getLecturers({
    String? query,
  }) async => const [];

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async => const [
    AdminSectionLecturerOption(
      id: 7,
      code: 'GV001',
      name: 'Nguyễn Văn A',
      sectionCountInTerm: 1,
    ),
  ];

  @override
  Future<List<AdminRoomOption>> getRooms() async => const [
    AdminRoomOption(
      id: 1,
      code: 'A3-305',
      building: 'A3',
      capacity: 60,
      isActive: true,
    ),
  ];

  @override
  Future<AdminSectionPage> getSections({
    int? termId,
    int? courseId,
    int? lecturerId,
    String? status,
    int? teachingPhase,
    String? query,
    int page = 1,
    int pageSize = 10,
  }) async => const AdminSectionPage(
    items: [],
    page: 1,
    pageSize: 10,
    total: 0,
  );

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) async =>
      existingSection!;

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) async {
    createCalls++;
    if (saveError != null) throw saveError!;
    return section;
  }

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) async {
    updateCalls++;
    updated = section;
    if (saveError != null) throw saveError!;
    return section;
  }

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) => throw UnimplementedError();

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
  Future<BulkStatusResult> openSections(int termId, List<int> sectionIds) =>
      throw UnimplementedError();

  @override
  Future<List<AdminRegisteredStudent>> getRegisteredStudents(int sectionId) =>
      Future.value(const []);
}

AdminAcademicTerm _validTerm() => AdminAcademicTerm(
  id: 10,
  academicYear: '2026-2027',
  termName: 'Học kỳ 1',
  status: 'PLANNED',
  maxCreditsPerTerm: 28,
  startAt: DateTime.utc(2026, 9, 1),
  endAt: DateTime.utc(2026, 12, 31),
  phase1StartAt: DateTime.utc(2026, 9, 1),
  phase1EndAt: DateTime.utc(2026, 10, 31),
  phase2StartAt: DateTime.utc(2026, 11, 1),
  phase2EndAt: DateTime.utc(2026, 12, 31),
  round1SeniorStartAt: DateTime.utc(2026, 8, 1, 1),
  round1JuniorStartAt: DateTime.utc(2026, 8, 2, 1),
  round1EndAt: DateTime.utc(2026, 8, 10, 16),
  round2SeniorStartAt: DateTime.utc(2026, 8, 15, 1),
  round2JuniorStartAt: DateTime.utc(2026, 8, 16, 1),
  round2EndAt: DateTime.utc(2026, 8, 20, 16),
);

AdminCourseSection _validSection() => const AdminCourseSection(
  id: 20,
  sectionCode: 'CS101_01',
  courseId: 101,
  courseCode: 'CS101',
  courseName: 'Lập trình căn bản',
  credits: 3,
  termId: 10,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 7,
  lecturerCode: 'GV001',
  lecturerName: 'Nguyễn Văn A',
  capacity: 40,
  minimumEnrollment: 10,
  reservedSeats: 0,
  status: 'DRAFT',
  deliveryMode: 'ONSITE',
  timetable: [
    AdminTimetableSlot(
      id: 1,
      dayOfWeek: 1,
      startPeriod: 1,
      endPeriod: 3,
      room: 'A3-305',
    ),
  ],
);

void main() {
  group('TASK 30.3 — F10 & F11 form error visibility (Bug 9)', () {
    testWidgets(
      'F10 missing required timestamps shows visible error banner above save bar and preserves typed input',
      (tester) async {
        final repo = _FakeTermRepo();
        await tester.pumpWidget(
          MaterialApp(home: TermFormScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        // Enter academic year and term name, leave all date timestamps empty.
        final textFields = find.byType(TextField);
        await tester.enterText(textFields.at(0), '2027-2028');
        await tester.enterText(textFields.at(1), 'Học kỳ 1');
        await tester.pump();

        // Tap Save while scrolled at top of form.
        final saveBtn = find.byKey(const ValueKey('f10-save'));
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        final errorBanner = find.byKey(const ValueKey('f10-form-error'));
        expect(errorBanner, findsOneWidget);
        expect(
          find.text('Vui lòng chọn ngày bắt đầu và kết thúc học kỳ.'),
          findsOneWidget,
        );

        // Error banner is visible within viewport and above the fixed Save button.
        final errRect = tester.getRect(errorBanner);
        final saveRect = tester.getRect(saveBtn);
        expect(errRect.top, greaterThanOrEqualTo(0));
        expect(errRect.bottom, lessThanOrEqualTo(saveRect.top));

        // Inline missing-field hint is visible and user input is preserved.
        expect(find.text('Cần cấu hình mốc này'), findsWidgets);
        expect(find.text('2027-2028'), findsOneWidget);
        expect(find.text('Học kỳ 1'), findsOneWidget);
        expect(repo.createCalls, 0);
      },
    );

    testWidgets(
      'F10 Backend error shows friendly message above save bar, preserves input, and saves after fix',
      (tester) async {
        final repo = _FakeTermRepo(
          existingTerm: _validTerm(),
          saveError: AppException(
            code: 'TERM_EXISTS',
            message: 'raw duplicate constraint',
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<bool>(
                        builder: (_) =>
                            TermFormScreen(repository: repo, termId: 10),
                      ),
                    ),
                    child: const Text('Mở form'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Mở form'));
        await tester.pumpAndSettle();

        final saveBtn = find.byKey(const ValueKey('f10-save'));
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        final errorBanner = find.byKey(const ValueKey('f10-form-error'));
        expect(errorBanner, findsOneWidget);
        expect(
          find.text('Học kỳ đã tồn tại trong năm học này.'),
          findsOneWidget,
        );
        expect(find.textContaining('raw duplicate'), findsNothing);
        expect(
          tester.getRect(errorBanner).bottom,
          lessThanOrEqualTo(tester.getRect(saveBtn).top),
        );
        expect(find.text('2026-2027'), findsOneWidget);
        expect(repo.updateCalls, 1);

        // Clear backend error and save again -> succeeds and pops.
        repo.saveError = null;
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        expect(repo.updateCalls, 2);
        expect(find.text('Mở form'), findsOneWidget);
      },
    );

    testWidgets(
      'F11 lecturer conflict and room conflict display above fixed save bar and inline in schedule card, preserving input and saving after fix',
      (tester) async {
        final repo = _FakeSectionRepo(
          existingSection: _validSection(),
          saveError: AppException(
            code: 'LECTURER_TIMETABLE_CONFLICT',
            message:
                'Giảng viên Nguyễn Văn A trùng tiết 1-3 Thứ 2 với lớp CS102_01.',
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<bool>(
                        builder: (_) =>
                            SectionFormScreen(repository: repo, sectionId: 20),
                      ),
                    ),
                    child: const Text('Mở F11'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Mở F11'));
        await tester.pumpAndSettle();

        // Trigger lecturer schedule conflict.
        final saveBtn = find.byKey(const ValueKey('f11-form-save'));
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        final formErr = find.byKey(const ValueKey('f11-form-error'));
        final scheduleErr = find.byKey(const ValueKey('f11-slot-room-error'));
        expect(formErr, findsOneWidget);
        expect(scheduleErr, findsOneWidget);
        expect(
          find.textContaining('Giảng viên Nguyễn Văn A trùng tiết 1-3'),
          findsWidgets,
        );
        // Error banner is never obscured by the fixed bottom Save button.
        expect(
          tester.getRect(formErr).bottom,
          lessThanOrEqualTo(tester.getRect(saveBtn).top),
        );
        expect(tester.getRect(formErr).top, greaterThanOrEqualTo(0));
        expect(repo.updateCalls, 1);

        // Trigger room conflict -> updates both pinned banner and schedule card.
        repo.saveError = AppException(
          code: 'ROOM_CONFLICT',
          message: 'Phòng A3-305 đã được sử dụng bởi lớp CS103_02.',
        );
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Phòng A3-305 đã được sử dụng'),
          findsWidgets,
        );
        expect(
          tester.getRect(formErr).bottom,
          lessThanOrEqualTo(tester.getRect(saveBtn).top),
        );

        // Fix and save -> succeeds and pops.
        repo.saveError = null;
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        expect(repo.updateCalls, 3);
        expect(find.text('Mở F11'), findsOneWidget);
      },
    );

    testWidgets(
      '320x640 viewport with open keyboard keeps F10 and F11 error banners visible without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.view.resetViewInsets();
        });

        // 1. F10 on 320x640 with open keyboard
        final termRepo = _FakeTermRepo();
        await tester.pumpWidget(
          MaterialApp(home: TermFormScreen(repository: termRepo)),
        );
        await tester.pumpAndSettle();
        final f10Save = find.byKey(const ValueKey('f10-save'));
        await tester.tap(f10Save);
        await tester.pumpAndSettle();
        final f10Err = find.byKey(const ValueKey('f10-form-error'));
        expect(f10Err, findsOneWidget);
        expect(
          tester.getRect(f10Err).bottom,
          lessThanOrEqualTo(tester.getRect(f10Save).top),
        );
        expect(tester.takeException(), isNull);

        // 2. F11 on 320x640 with open keyboard
        final secRepo = _FakeSectionRepo(
          existingSection: _validSection(),
          saveError: AppException(
            code: 'ROOM_CONFLICT',
            message:
                'Phòng A3-305 bị trùng lịch vào Thứ 2 tiết 1-3 với lớp học phần CS101_02 trong cùng học kỳ.',
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: SectionFormScreen(repository: secRepo, sectionId: 20),
          ),
        );
        await tester.pumpAndSettle();
        final f11Save = find.byKey(const ValueKey('f11-form-save'));
        await tester.tap(f11Save);
        await tester.pumpAndSettle();
        final f11Err = find.byKey(const ValueKey('f11-form-error'));
        expect(f11Err, findsOneWidget);
        expect(
          tester.getRect(f11Err).bottom,
          lessThanOrEqualTo(tester.getRect(f11Save).top),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'F11 chuyển sang Đã hủy trong form sửa phải hỏi xác nhận và gửi lý do',
      (tester) async {
        final repo = _FakeSectionRepo(existingSection: _validSection());
        await tester.pumpWidget(
          MaterialApp(home: SectionFormScreen(repository: repo, sectionId: 20)),
        );
        await tester.pumpAndSettle();

        final status = find.byKey(const ValueKey('f11-status-dropdown'));
        await tester.scrollUntilVisible(
          status,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(status);
        await tester.pumpAndSettle();
        await tester.tap(status);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Đã hủy').last);
        await tester.pumpAndSettle();

        final save = find.byKey(const ValueKey('f11-form-save'));
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(find.text('Xác nhận hủy lớp'), findsOneWidget);
        expect(repo.updateCalls, 0);

        // Đóng hộp thoại thì chưa có gì được lưu.
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.text('Xác nhận hủy lớp'), findsNothing);
        expect(repo.updateCalls, 0);

        await tester.tap(save);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('f11-cancel-reason-input')),
          'Không đủ đăng ký',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Hủy lớp'));
        await tester.pumpAndSettle();
        expect(repo.updateCalls, 1);
        expect(repo.updated?.status, 'CANCELLED');
        expect(repo.updated?.cancelReason, 'Không đủ đăng ký');
      },
    );
  });
}

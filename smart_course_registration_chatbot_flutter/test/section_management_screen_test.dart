import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/admin_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_students_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/section_management_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

class _FakeSectionRepo implements SectionManagementRepository {
  _FakeSectionRepo({this.lecturerCatalogEnabled = false});

  bool lecturerCatalogEnabled;
  List<AdminCourseSection> rows = [];
  List<AdminSectionTermOption> terms = const [
    AdminSectionTermOption(
      id: 2,
      academicYear: '2026-2027',
      termName: 'DEV-HK1',
      status: 'ACTIVE',
    ),
    AdminSectionTermOption(
      id: 9,
      academicYear: '2026-2027',
      termName: 'DEV-HK2',
      status: 'PLANNED',
    ),
  ];
  List<AdminSectionCourseOption> courses = const [
    AdminSectionCourseOption(
      id: 101,
      code: 'OOSE330679',
      name: 'Công nghệ Phần mềm HĐT',
      credits: 3,
      isActive: true,
    ),
    AdminSectionCourseOption(
      id: 102,
      code: 'DBMS330284',
      name: 'Hệ quản trị CSDL',
      credits: 4,
      isActive: true,
    ),
  ];
  List<AdminSectionLecturerOption> lecturers = const [
    AdminSectionLecturerOption(id: 7, code: 'GV11001', name: 'Nguyễn Minh Đạo'),
  ];

  bool failList = false;
  Object? statusError;
  Object? saveError;
  Completer<AdminCourseSection>? pendingSave;
  Completer<AdminCourseSection>? pendingStatus;
  int listCalls = 0,
      detailCalls = 0,
      createCalls = 0,
      updateCalls = 0,
      openCalls = 0,
      closeCalls = 0,
      cancelCalls = 0;
  int? lastTermId;
  int? lastPhase;
  String? lastStatus;
  int lastPage = 1;
  AdminCourseSection? lastCreated;
  AdminCourseSection? lastUpdated;

  @override
  bool get supportsLecturerCatalog => lecturerCatalogEnabled;

  @override
  bool get supportsAdminStudentList => false;

  @override
  Future<AdminSectionPage> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    listCalls++;
    lastTermId = termId;
    lastPhase = teachingPhase;
    lastStatus = status;
    lastPage = page;
    if (failList) throw StateError('offline');
    final filtered = rows
        .where(
          (r) =>
              (termId == null || r.termId == termId) &&
              (teachingPhase == null || r.teachingPhase == teachingPhase) &&
              (status == null || r.status == status),
        )
        .toList();
    final start = (page - 1) * pageSize;
    final items = start >= filtered.length
        ? const <AdminCourseSection>[]
        : filtered.skip(start).take(pageSize).toList();
    return AdminSectionPage(
      items: items,
      total: filtered.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) async {
    detailCalls++;
    return rows.firstWhere((r) => r.id == sectionId);
  }

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) async {
    createCalls++;
    lastCreated = section;
    if (pendingSave != null) return pendingSave!.future;
    if (saveError != null) throw saveError!;
    final created = AdminCourseSection(
      id: rows.length + 1,
      sectionCode: section.sectionCode,
      courseId: section.courseId,
      courseCode: section.courseCode,
      courseName: section.courseName,
      credits: section.credits,
      termId: section.termId,
      academicYear: section.academicYear,
      termName: section.termName,
      teachingPhase: section.teachingPhase,
      lecturerId: section.lecturerId,
      lecturerCode: section.lecturerCode,
      lecturerName: section.lecturerName,
      capacity: section.capacity,
      minimumEnrollment: section.minimumEnrollment,
      reservedSeats: section.reservedSeats,
      status: section.status,
      timetable: section.timetable,
    );
    rows = [created, ...rows];
    return created;
  }

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) async {
    updateCalls++;
    lastUpdated = section;
    if (pendingSave != null) return pendingSave!.future;
    if (saveError != null) throw saveError!;
    final idx = rows.indexWhere((r) => r.id == section.id);
    if (idx != -1) rows[idx] = section;
    return section;
  }

  Future<AdminCourseSection> _mutateStatus(int id, String status) async {
    if (pendingStatus != null) return pendingStatus!.future;
    if (statusError != null) throw statusError!;
    final idx = rows.indexWhere((r) => r.id == id);
    final old = rows[idx];
    final next = AdminCourseSection(
      id: old.id,
      sectionCode: old.sectionCode,
      courseId: old.courseId,
      courseCode: old.courseCode,
      courseName: old.courseName,
      credits: old.credits,
      termId: old.termId,
      academicYear: old.academicYear,
      termName: old.termName,
      teachingPhase: old.teachingPhase,
      lecturerId: old.lecturerId,
      lecturerCode: old.lecturerCode,
      lecturerName: old.lecturerName,
      capacity: old.capacity,
      minimumEnrollment: old.minimumEnrollment,
      reservedSeats: old.reservedSeats,
      currentEnrollment: status == 'CANCELLED' ? 0 : old.currentEnrollment,
      availableSeats: old.availableSeats,
      status: status,
      timetable: old.timetable,
    );
    rows[idx] = next;
    return next;
  }

  @override
  Future<AdminCourseSection> openSection(int sectionId) {
    openCalls++;
    return _mutateStatus(sectionId, 'OPEN');
  }

  @override
  Future<AdminCourseSection> closeSection(int sectionId) {
    closeCalls++;
    return _mutateStatus(sectionId, 'CLOSED');
  }

  @override
  Future<AdminCourseSection> cancelSection(int sectionId) {
    cancelCalls++;
    return _mutateStatus(sectionId, 'CANCELLED');
  }

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => terms;

  @override
  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  }) async => courses;

  @override
  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  }) async => courses
      .where(
        (c) =>
            c.code.toLowerCase().contains(query.toLowerCase()) ||
            c.name.toLowerCase().contains(query.toLowerCase()),
      )
      .toList();

  @override
  Future<List<AdminSectionLecturerOption>> getLecturers() async =>
      lecturerCatalogEnabled ? lecturers : const [];
}

AdminCourseSection _sample({
  int id = 11,
  String code = 'OOSE330679_01',
  String courseName = 'Công nghệ Phần mềm HĐT',
  int termId = 2,
  int phase = 1,
  String status = 'OPEN',
  int capacity = 40,
  int current = 36,
  int available = 4,
}) => AdminCourseSection(
  id: id,
  sectionCode: code,
  courseId: 101,
  courseCode: 'OOSE330679',
  courseName: courseName,
  credits: 3,
  termId: termId,
  academicYear: '2026-2027',
  termName: termId == 2 ? 'DEV-HK1' : 'DEV-HK2',
  teachingPhase: phase,
  lecturerId: 7,
  lecturerCode: 'GV11001',
  lecturerName: 'Nguyễn Minh Đạo',
  capacity: capacity,
  minimumEnrollment: 25,
  reservedSeats: 4,
  currentEnrollment: current,
  availableSeats: available,
  status: status,
  timetable: const [
    AdminTimetableSlot(
      id: 1,
      dayOfWeek: 1,
      startPeriod: 1,
      endPeriod: 4,
      room: 'A2-203',
    ),
  ],
);

Widget _adminWrap(Widget child, SectionManagementRepository repo, {Key? key}) =>
    MaterialApp(
      key: key,
      home: SectionManagementRepositoryScope(
        repository: repo,
        child: F01AuthScope(
          currentRole: F01Role.admin,
          authenticatedUser: const F01User(
            accountId: 6,
            role: F01Role.admin,
            status: 'active',
          ),
          isServerMode: false,
          child: child,
        ),
      ),
    );

void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets(
    'danh sách hiển thị lỗi + thử lại, lọc học kỳ/trạng thái/đợt, tìm kiếm và phân trang',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()
        ..failList = true
        ..rows = [
          _sample(id: 1, code: 'SEC_01', status: 'OPEN', phase: 1),
          _sample(id: 2, code: 'SEC_02', status: 'CLOSED', phase: 2),
          _sample(id: 3, code: 'SEC_03', status: 'DRAFT', phase: 1, termId: 9),
        ];

      await tester.pumpWidget(
        _adminWrap(SectionManagementScreen(repository: repo, pageSize: 2), repo),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thử lại'), findsOneWidget);

      repo.failList = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(find.text('3 lớp'), findsOneWidget);
      expect(find.text('Trang 1 / 2'), findsOneWidget);
      expect(find.textContaining('SEC_01'), findsOneWidget);

      // Chuyển sang trang 2
      final nextBtn = find.byKey(const ValueKey('f11-page-next'));
      await tester.scrollUntilVisible(
        nextBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(repo.lastPage, 2);
      expect(find.textContaining('SEC_03'), findsOneWidget);

      // Lọc theo Đợt 2 -> gọi lại trang 1 với teachingPhase = 2
      await tester.scrollUntilVisible(
        find.text('Đợt 2'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Đợt 2'));
      await tester.pumpAndSettle();
      expect(repo.lastPhase, 2);
      expect(repo.lastPage, 1);
      expect(find.textContaining('SEC_02'), findsOneWidget);

      // Tìm kiếm không khớp
      await tester.enterText(
        find.byKey(const ValueKey('f11-search')),
        'KHONG_TON_TAI',
      );
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy lớp học phần phù hợp.'), findsOneWidget);
    },
  );

  testWidgets(
    'chi tiết lớp hiển thị đủ thông tin, xác nhận/hủy hộp thoại đóng & hủy lớp, chống double-submit và refresh sau thao tác',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()..rows = [_sample(id: 11, status: 'OPEN')];

      await tester.pumpWidget(
        _adminWrap(SectionManagementScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();
      expect(repo.listCalls, 1);

      final detailBtn = find.text('Xem chi tiết lớp');
      await tester.scrollUntilVisible(
        detailBtn,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(detailBtn);
      await tester.pumpAndSettle();
      expect(repo.detailCalls, 1);
      expect(find.text('25 SV'), findsOneWidget);
      expect(find.text('4 chỗ'), findsOneWidget);

      // Bấm Đóng lớp rồi Quay lại trong hộp thoại -> không gọi RPC
      final closeBtn = find.byKey(const ValueKey('f11-action-close'));
      await tester.scrollUntilVisible(
        closeBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(closeBtn);
      await tester.pumpAndSettle();
      expect(find.text('Xác nhận đóng lớp'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('f11-confirm-cancel')));
      await tester.pumpAndSettle();
      expect(repo.closeCalls, 0);

      // Xác nhận Đóng lớp -> khóa chống double-submit, gọi closeSection 1 lần và refresh chi tiết
      repo.pendingStatus = Completer<AdminCourseSection>();
      await tester.tap(closeBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-confirm-accept')));
      await tester.pump();
      expect(repo.closeCalls, 1);
      expect(tester.widget<FilledButton>(closeBtn).onPressed, isNull);

      final closed = _sample(id: 11, status: 'CLOSED');
      repo.rows[0] = closed;
      repo.pendingStatus!.complete(closed);
      repo.pendingStatus = null;
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f11-action-open')), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, 500));
      await tester.pumpAndSettle();
      expect(find.text('Đã đóng'), findsOneWidget);

      // Mở hộp thoại Hủy lớp -> có cảnh báo ảnh hưởng 36 sinh viên đã đăng ký
      final cancelBtn = find.byKey(const ValueKey('f11-action-cancel'));
      await tester.scrollUntilVisible(
        cancelBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(cancelBtn);
      await tester.pumpAndSettle();
      expect(find.text('Xác nhận hủy lớp'), findsOneWidget);
      expect(
        find.textContaining('36 sinh viên đã đăng ký sẽ bị ảnh hưởng'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('f11-confirm-cancel')));
      await tester.pumpAndSettle();
      expect(repo.cancelCalls, 0);

      // Quay về danh sách phải tự refresh getSections()
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(repo.listCalls, 2);
    },
  );

  testWidgets(
    'màn hình danh sách sinh viên hiển thị trạng thái BLOCKED cho Admin và không hiển thị dữ liệu giả',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()..rows = [_sample()];
      await tester.pumpWidget(
        _adminWrap(SectionStudentsScreen(section: _sample()), repo),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('f11-students-blocked')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Chưa hỗ trợ API danh sách sinh viên cho Admin'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'form thêm vô hiệu hóa nút tạo khi thiếu API danh mục giảng viên; form sửa vẫn lưu được và giữ nguyên tín chỉ môn read-only',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo(lecturerCatalogEnabled: false)
        ..rows = [_sample(id: 11, status: 'DRAFT')];

      // 1) Form tạo mới -> bị khóa nút Tạo lớp học phần kèm thông báo rõ ràng
      await tester.pumpWidget(
        _adminWrap(
          SectionFormScreen(repository: repo),
          repo,
          key: const ValueKey('create-form-app'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('f11-lecturer-api-blocked')),
        findsOneWidget,
      );
      final createBtn = find.byKey(const ValueKey('f11-form-save'));
      expect(tester.widget<FilledButton>(createBtn).onPressed, isNull);
      expect(repo.createCalls, 0);

      // 2) Form chỉnh sửa lớp hiện có -> giữ giảng viên hiện tại và cập nhật được sĩ số
      await tester.pumpWidget(
        _adminWrap(
          SectionFormScreen(repository: repo, sectionId: 11),
          repo,
          key: const ValueKey('edit-form-app'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('f11-credits-readonly'))).data,
        '3',
      );
      await tester.enterText(
        find.byKey(const ValueKey('f11-capacity-field')),
        '45',
      );
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 1);
      expect(repo.lastUpdated!.capacity, 45);
      expect(repo.lastUpdated!.lecturerId, 7);
    },
  );

  testWidgets(
    'form tạo khi có danh mục giảng viên: kiểm tra validation, thêm/xóa nhiều lịch học và chống double-submit khi gặp lỗi API',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo(lecturerCatalogEnabled: true)
        ..saveError = AppException(
          code: 'SECTION_CODE_EXISTS',
          message: 'Duplicate',
        );

      await tester.pumpWidget(
        _adminWrap(SectionFormScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();

      // Bấm lưu khi chưa chọn môn học -> chặn tại validator, không gọi RPC
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(repo.createCalls, 0);
      await tester.scrollUntilVisible(
        find.text('Vui lòng chọn môn học.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Vui lòng chọn môn học.'), findsOneWidget);

      // Cuộn lên đầu form để chọn môn học từ bottom sheet
      await tester.drag(find.byType(ListView).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      final pickCourse = find.byKey(const ValueKey('f11-pick-course'));
      await tester.tap(pickCourse);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hệ quản trị CSDL'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('f11-credits-readonly'))).data,
        '4',
      );

      // Chọn giảng viên
      final lecturerDrop = find.byKey(const ValueKey('f11-lecturer-dropdown'));
      await tester.scrollUntilVisible(
        lecturerDrop,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(lecturerDrop);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nguyễn Minh Đạo (GV11001)').last);
      await tester.pumpAndSettle();

      // Nhập mã lớp và phòng buổi 1
      await tester.enterText(
        find.byKey(const ValueKey('f11-code-field')),
        'DBMS_01',
      );
      final room0 = find.byKey(const ValueKey('f11-slot-room-0'));
      await tester.scrollUntilVisible(
        room0,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(room0, 'A2-203');

      // Thêm buổi học thứ 2 rồi xóa lại
      final addSlot = find.byKey(const ValueKey('f11-add-slot'));
      await tester.scrollUntilVisible(
        addSlot,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(addSlot);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Buổi 2'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Buổi 2'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('f11-remove-slot-1')));
      await tester.pumpAndSettle();
      expect(find.text('Buổi 2'), findsNothing);

      // Lưu -> Backend trả SECTION_CODE_EXISTS -> giữ nguyên dữ liệu đã nhập
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(repo.createCalls, 1);
      expect(
        find.text('Mã lớp học phần đã tồn tại trong học kỳ này.'),
        findsWidgets,
      );
    },
  );

  testWidgets(
    'Admin mở F11 từ Dashboard; Student và Lecturer bị chặn hoàn toàn không gọi RPC',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()..rows = [_sample()];
      await tester.pumpWidget(
        _adminWrap(
          const AdminDashboard(),
          repo,
          key: const ValueKey('admin-dash-app'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Quản lý lớp học phần'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Quản lý lớp học phần'));
      await tester.pumpAndSettle();
      expect(find.byType(SectionManagementScreen), findsOneWidget);
      expect(repo.listCalls, 1);

      final blockedRepo = _FakeSectionRepo();
      for (final role in [F01Role.student, F01Role.lecturer]) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey('blocked-$role'),
            home: SectionManagementRepositoryScope(
              repository: blockedRepo,
              child: F01AuthScope(
                currentRole: role,
                authenticatedUser: null,
                isServerMode: false,
                child: Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () =>
                          SectionManagementQuickAccess.open(context),
                      child: const Text('Open F11'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open F11'));
        await tester.pumpAndSettle();
        expect(find.byType(SectionManagementScreen), findsNothing);
      }
      expect(blockedRepo.listCalls, 0);
    },
  );
}

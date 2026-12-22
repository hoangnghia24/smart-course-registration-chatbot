import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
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

class _AdminSession implements F01AuthGateway {
  @override
  Future<F01User> getCurrentUser() async =>
      const F01User(accountId: 1, role: F01Role.admin, status: 'active');

  @override
  Future<F01User> signIn(String email, String password) => getCurrentUser();

  @override
  Future<void> signOut() async {}
}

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
  Map<int, List<AdminSectionCourseOption>>? coursesByTerm;
  Map<int, Completer<List<AdminSectionCourseOption>>> pendingTermCourses = {};
  bool failTermCourses = false;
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
      cancelCalls = 0,
      termCoursesCalls = 0,
      globalCourseCatalogCalls = 0;
  int? lastTermId;
  int? lastPhase;
  String? lastStatus;
  int lastPage = 1;
  AdminCourseSection? lastCreated;
  AdminCourseSection? lastUpdated;
  String? lastQuery;
  bool bulkOpenEnabled = false;
  bool roomCatalogEnabled = false;
  List<AdminRoomOption> rooms = const [];
  List<AdminRegisteredStudent> registeredStudents = const [];
  Object? registeredStudentsError;
  int registeredStudentsCalls = 0;
  final List<(int, List<int>)> bulkOpenCalls = [];
  BulkStatusResult? bulkOpenResponse;

  @override
  bool get supportsLecturerCatalog => lecturerCatalogEnabled;

  @override
  bool get supportsBatchCreation => lecturerCatalogEnabled;

  @override
  bool get supportsBulkOpen => bulkOpenEnabled;

  @override
  bool get supportsRoomCatalog => roomCatalogEnabled;

  @override
  Future<List<AdminRoomOption>> getRooms() async => rooms;

  @override
  Future<List<AdminRegisteredStudent>> getRegisteredStudents(
    int sectionId,
  ) async {
    registeredStudentsCalls++;
    if (registeredStudentsError != null) throw registeredStudentsError!;
    return registeredStudents;
  }

  @override
  bool get supportsAdminStudentList => false;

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
    listCalls++;
    lastTermId = termId;
    lastPhase = teachingPhase;
    lastStatus = status;
    lastQuery = query;
    lastPage = page;
    if (failList) throw StateError('offline');
    final q = query?.trim().toLowerCase() ?? '';
    final filtered = rows
        .where(
          (r) =>
              (termId == null || r.termId == termId) &&
              (teachingPhase == null || r.teachingPhase == teachingPhase) &&
              (status == null || r.status == status) &&
              (q.isEmpty ||
                  r.sectionCode.toLowerCase().contains(q) ||
                  r.courseCode.toLowerCase().contains(q) ||
                  r.courseName.toLowerCase().contains(q)),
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
  Future<BulkStatusResult> openSections(
    int termId,
    List<int> sectionIds,
  ) async {
    bulkOpenCalls.add((termId, List<int>.from(sectionIds)));
    if (bulkOpenResponse != null) return bulkOpenResponse!;
    final opened = <String>[];
    for (var i = 0; i < rows.length; i++) {
      final r = rows[i];
      if (r.termId == termId &&
          r.status == 'DRAFT' &&
          (sectionIds.isEmpty || sectionIds.contains(r.id))) {
        opened.add(r.sectionCode);
        rows[i] = _sample(
          id: r.id ?? 1,
          code: r.sectionCode,
          status: 'OPEN',
          phase: r.teachingPhase,
          termId: r.termId,
          courseName: r.courseName,
        );
      }
    }
    return BulkStatusResult(opened: opened, skipped: const []);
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
  Future<AdminCourseSection> cancelSection(int sectionId, {String? reason}) {
    cancelCalls++;
    return _mutateStatus(sectionId, 'CANCELLED');
  }

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => terms;

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async {
    termCoursesCalls++;
    final pending = pendingTermCourses[termId];
    if (pending != null) return pending.future;
    if (failTermCourses) throw StateError('offline term courses');
    final map = coursesByTerm;
    if (map != null) {
      return List<AdminSectionCourseOption>.from(map[termId] ?? const []);
    }
    return List<AdminSectionCourseOption>.from(courses);
  }

  @override
  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  }) async {
    globalCourseCatalogCalls++;
    return courses;
  }

  @override
  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  }) async {
    globalCourseCatalogCalls++;
    return courses
        .where(
          (c) =>
              c.code.toLowerCase().contains(query.toLowerCase()) ||
              c.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) async => const [];

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async => lecturerCatalogEnabled ? lecturers : const [];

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
  testWidgets('Drawer keeps the unsaved F11 timetable when Admin stays', (
    tester,
  ) async {
    _setPhoneViewport(tester);
    final repo = _FakeSectionRepo(lecturerCatalogEnabled: true);
    await tester.pumpWidget(
      SectionManagementRepositoryScope(
        repository: repo,
        child: SmartCourseApp(f01Gateway: _AdminSession()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> select(String name) async {
      await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('drawer-$name')));
      await tester.pumpAndSettle();
    }

    await select('sections');
    final create = find.byKey(const ValueKey('f11-add'));
    await tester.ensureVisible(create);
    await tester.tap(create);
    await tester.pumpAndSettle();
    final room = find.byKey(const ValueKey('f11-slot-room-0'));
    await tester.scrollUntilVisible(
      room,
      230,
      scrollable: find
          .descendant(
            of: find.byType(SectionFormScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.enterText(room, 'A101');
    await select('overview');
    expect(find.text('Thay đổi chưa được lưu'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await tester.pumpAndSettle();
    expect(find.text('A101'), findsOneWidget);
    await select('overview');
    await tester.tap(find.text('Rời màn hình'));
    await tester.pumpAndSettle();
    expect(find.byType(AdminDashboard), findsOneWidget);
    expect(find.byType(SectionFormScreen, skipOffstage: false), findsNothing);
  });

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
        _adminWrap(
          SectionManagementScreen(repository: repo, pageSize: 2),
          repo,
        ),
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
    'màn hình danh sách sinh viên Admin tải từ getRegisteredStudents: hiển thị ENROLLED & COMPLETED, tìm kiếm, trạng thái rỗng và lỗi/thử lại',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()
        ..registeredStudents = [
          AdminRegisteredStudent(
            studentId: 101,
            studentCode: '22110001',
            studentName: 'Nguyễn Văn An',
            schoolEmail: '22110001@student.hcmute.edu.vn',
            enrollmentId: 501,
            registeredAt: DateTime(2026, 8, 15),
            status: 'ENROLLED',
          ),
          AdminRegisteredStudent(
            studentId: 102,
            studentCode: '22110002',
            studentName: 'Trần Thị Bình',
            schoolEmail: '22110002@student.hcmute.edu.vn',
            enrollmentId: 502,
            registeredAt: DateTime(2026, 8, 16),
            status: 'COMPLETED',
          ),
        ];

      await tester.pumpWidget(
        _adminWrap(SectionStudentsScreen(section: _sample()), repo),
      );
      await tester.pumpAndSettle();

      // Không còn placeholder BLOCKED
      expect(
        find.textContaining('Chưa hỗ trợ API danh sách sinh viên cho Admin'),
        findsNothing,
      );
      expect(repo.registeredStudentsCalls, 1);
      expect(find.text('2/40 SV'), findsOneWidget);
      expect(find.textContaining('Nguyễn Văn An'), findsOneWidget);
      expect(find.textContaining('22110001'), findsWidgets);
      expect(find.text('Đang học'), findsOneWidget);
      // Không lọc mất COMPLETED
      final completedCard = find.byKey(const ValueKey('f11-student-item-102'));
      await tester.scrollUntilVisible(
        completedCard,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Trần Thị Bình'), findsOneWidget);
      expect(find.text('Đã hoàn thành'), findsOneWidget);

      // Tìm kiếm theo MSSV
      final searchField = find.byKey(const ValueKey('f11-students-search'));
      await tester.scrollUntilVisible(
        searchField,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(searchField, '22110002');
      await tester.pumpAndSettle();
      expect(find.textContaining('Trần Thị Bình'), findsOneWidget);
      expect(find.textContaining('Nguyễn Văn An'), findsNothing);

      // Lớp trống
      final emptyRepo = _FakeSectionRepo()..registeredStudents = const [];
      await tester.pumpWidget(
        _adminWrap(SectionStudentsScreen(section: _sample()), emptyRepo),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f11-students-empty')), findsOneWidget);

      // Lỗi API và thử lại thành công
      final errorRepo = _FakeSectionRepo()
        ..registeredStudentsError = AppException(
          code: 'SECTION_NOT_FOUND',
          message: 'Không tìm thấy lớp.',
        );
      await tester.pumpWidget(
        _adminWrap(SectionStudentsScreen(section: _sample()), errorRepo),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f11-students-error')), findsOneWidget);

      errorRepo
        ..registeredStudentsError = null
        ..registeredStudents = repo.registeredStudents;
      await tester.tap(find.byKey(const ValueKey('f11-students-retry')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Nguyễn Văn An'), findsOneWidget);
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
        tester
            .widget<Text>(find.byKey(const ValueKey('f11-credits-readonly')))
            .data,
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
        tester
            .widget<Text>(find.byKey(const ValueKey('f11-credits-readonly')))
            .data,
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
    'Admin mở F11 qua route nghiệp vụ; Student và Lecturer bị chặn không gọi RPC',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()..rows = [_sample()];
      await tester.pumpWidget(
        _adminWrap(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => SectionManagementQuickAccess.open(context),
                child: const Text('Open F11'),
              ),
            ),
          ),
          repo,
          key: const ValueKey('admin-dash-app'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open F11'));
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

  testWidgets(
    'F11 bộ chọn môn theo học kỳ: chỉ dùng getTermCourses, đổi học kỳ xóa môn ngoài phạm vi, báo hướng dẫn F10 khi rỗng, lỗi + retry và bỏ qua response đến muộn',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo(lecturerCatalogEnabled: true)
        ..terms = const [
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
          AdminSectionTermOption(
            id: 12,
            academicYear: '2027-2028',
            termName: 'DEV-HK3',
            status: 'PLANNED',
          ),
        ]
        ..coursesByTerm = {
          2: const [
            AdminSectionCourseOption(
              id: 101,
              code: 'OOSE330679',
              name: 'Công nghệ Phần mềm HĐT',
              credits: 3,
              isActive: true,
            ),
            AdminSectionCourseOption(
              id: 199,
              code: 'OLD199',
              name: 'Môn ngừng hoạt động',
              credits: 2,
              isActive: false,
            ),
          ],
          9: const [],
          12: const [
            AdminSectionCourseOption(
              id: 102,
              code: 'DBMS330284',
              name: 'Hệ quản trị CSDL',
              credits: 4,
              isActive: true,
            ),
          ],
        }
        ..failTermCourses = true;

      await tester.pumpWidget(
        _adminWrap(SectionFormScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();

      // 1) Không gọi danh mục môn toàn cục; lỗi tải môn học kỳ hiển thị + retry
      expect(repo.globalCourseCatalogCalls, 0);
      expect(
        find.byKey(const ValueKey('f11-term-courses-error')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.byKey(const ValueKey('f11-pick-course')),
            )
            .onPressed,
        isNull,
      );

      repo.failTermCourses = false;
      await tester.tap(find.byKey(const ValueKey('f11-term-courses-retry')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('f11-term-courses-error')),
        findsNothing,
      );

      // 2) Mở picker học kỳ 2: chỉ hiển thị môn active trong kỳ 2 (OOSE330679), không có OLD199 hay DBMS330284
      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pumpAndSettle();
      expect(find.text('Công nghệ Phần mềm HĐT'), findsOneWidget);
      expect(find.text('Môn ngừng hoạt động'), findsNothing);
      expect(find.text('Hệ quản trị CSDL'), findsNothing);
      await tester.tap(find.text('Công nghệ Phần mềm HĐT'));
      await tester.pumpAndSettle();
      expect(find.text('Công nghệ Phần mềm HĐT'), findsOneWidget);

      // 3) Đổi sang học kỳ 9 (chưa có môn nào) với request trễ, sau đó đổi tiếp sang học kỳ 12 -> request học kỳ 9 đến muộn không ghi đè học kỳ 12
      final slowTerm9 = Completer<List<AdminSectionCourseOption>>();
      repo.pendingTermCourses[9] = slowTerm9;

      await tester.tap(find.byKey(const ValueKey('f11-term-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DEV-HK2 · 2026-2027').last);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('f11-term-courses-loading')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('f11-term-dropdown')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('DEV-HK3 · 2027-2028').last);
      await tester.pumpAndSettle();

      // Môn OOSE330679 của kỳ 2 không thuộc kỳ 12 nên bị xóa khỏi lựa chọn
      expect(find.text('Chọn môn học'), findsOneWidget);

      // Hoàn tất request trễ của kỳ 9 -> không được phép ghi đè kỳ 12
      slowTerm9.complete(const []);
      repo.pendingTermCourses.remove(9);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('f11-term-courses-empty')),
        findsNothing,
      );

      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pumpAndSettle();
      expect(find.text('Hệ quản trị CSDL'), findsOneWidget);
      await tester.tap(find.text('Hệ quản trị CSDL'));
      await tester.pumpAndSettle();

      // 4) Đổi sang học kỳ 9 (chưa có môn mở) -> hiện hướng dẫn cập nhật F10 và xóa môn không thuộc kỳ 9
      await tester.tap(find.byKey(const ValueKey('f11-term-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DEV-HK2 · 2026-2027').last);
      await tester.pumpAndSettle();
      expect(find.text('Chọn môn học'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('f11-term-courses-empty')),
        findsOneWidget,
      );
      expect(find.textContaining('Quản lý học kỳ (F10)'), findsOneWidget);
      expect(repo.globalCourseCatalogCalls, 0);
    },
  );

  testWidgets(
    'F11 chỉnh sửa lớp lịch sử có môn ngừng hoạt động và ánh xạ lỗi COURSE_NOT_OFFERED_IN_TERM, COURSE_INACTIVE',
    (tester) async {
      _setPhoneViewport(tester);
      final historicalSection = AdminCourseSection(
        id: 55,
        sectionCode: 'HIST_01',
        courseId: 199,
        courseCode: 'HIST199',
        courseName: 'Môn lịch sử ngừng mở',
        credits: 2,
        termId: 2,
        academicYear: '2026-2027',
        termName: 'DEV-HK1',
        teachingPhase: 1,
        lecturerId: 7,
        lecturerCode: 'GV11001',
        lecturerName: 'Nguyễn Minh Đạo',
        capacity: 40,
        minimumEnrollment: 20,
        reservedSeats: 0,
        status: 'DRAFT',
        timetable: const [
          AdminTimetableSlot(
            id: 1,
            dayOfWeek: 2,
            startPeriod: 1,
            endPeriod: 3,
            room: 'B1-101',
          ),
        ],
      );

      final repo = _FakeSectionRepo(lecturerCatalogEnabled: false)
        ..rows = [historicalSection]
        ..coursesByTerm = {
          2: const [
            AdminSectionCourseOption(
              id: 199,
              code: 'HIST199',
              name: 'Môn lịch sử ngừng mở',
              credits: 2,
              isActive: false,
              hasSections: true,
            ),
            AdminSectionCourseOption(
              id: 101,
              code: 'OOSE330679',
              name: 'Công nghệ Phần mềm HĐT',
              credits: 3,
              isActive: true,
            ),
          ],
          9: const [
            AdminSectionCourseOption(
              id: 101,
              code: 'OOSE330679',
              name: 'Công nghệ Phần mềm HĐT',
              credits: 3,
              isActive: true,
            ),
          ],
        };

      await tester.pumpWidget(
        _adminWrap(SectionFormScreen(repository: repo, sectionId: 55), repo),
      );
      await tester.pumpAndSettle();

      // 1) Môn lịch sử không bị tự xóa, hiện nhãn Ngừng hoạt động và cho phép sửa sĩ số mà không bị chặn
      expect(find.text('Môn lịch sử ngừng mở'), findsOneWidget);
      expect(find.textContaining('Ngừng hoạt động'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('f11-capacity-field')),
        '48',
      );
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 1);
      expect(repo.lastUpdated!.courseId, 199);
      expect(repo.lastUpdated!.capacity, 48);

      // 2) Mở lại form sửa, đổi sang học kỳ 9 (môn lịch sử ngừng mở không được chuyển sang kỳ mới) + kiểm tra COURSE_NOT_OFFERED_IN_TERM & COURSE_INACTIVE từ Backend
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        _adminWrap(SectionFormScreen(repository: repo, sectionId: 55), repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-term-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DEV-HK2 · 2026-2027').last);
      await tester.pumpAndSettle();
      // Đổi kỳ làm môn lịch sử bị xóa khỏi lựa chọn, buộc chọn môn active của kỳ mới
      expect(find.text('Chọn môn học'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Công nghệ Phần mềm HĐT'));
      await tester.pumpAndSettle();

      // Mô phỏng xung đột đồng thời: Backend trả COURSE_NOT_OFFERED_IN_TERM rồi COURSE_INACTIVE
      repo.saveError = AppException(
        code: 'COURSE_NOT_OFFERED_IN_TERM',
        message: 'Removed concurrently',
      );
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Môn học chưa được cấu hình mở trong học kỳ này'),
        findsWidgets,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      repo.saveError = AppException(
        code: 'COURSE_INACTIVE',
        message: 'Deactivated concurrently',
      );
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Môn học đã ngừng hoạt động'),
        findsWidgets,
      );
    },
  );

  testWidgets(
    'TASK 28.2: tìm kiếm getSections(query) gửi lên Backend, giữ bộ lọc và xóa từ khóa tải lại trang 1',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()
        ..rows = [
          _sample(
            id: 1,
            code: 'SEC_CS101_01',
            courseName: 'Nhập môn lập trình',
            termId: 10,
            status: 'DRAFT',
            phase: 1,
          ),
          _sample(
            id: 2,
            code: 'SEC_DB201_01',
            courseName: 'Cơ sở dữ liệu',
            termId: 10,
            status: 'DRAFT',
            phase: 1,
          ),
        ];

      await tester.pumpWidget(
        _adminWrap(SectionManagementScreen(repository: repo, termId: 10), repo),
      );
      await tester.pumpAndSettle();
      expect(repo.lastQuery, isNull);

      await tester.enterText(
        find.byKey(const ValueKey('f11-search')),
        'DB201',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(repo.lastQuery, 'DB201');
      expect(repo.lastPage, 1);
      expect(repo.lastTermId, 10);
      expect(find.textContaining('SEC_DB201_01'), findsOneWidget);
      expect(find.textContaining('SEC_CS101_01'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('f11-search-clear')));
      await tester.pumpAndSettle();
      expect(repo.lastQuery, isNull);
      expect(repo.lastPage, 1);
      expect(find.textContaining('SEC_CS101_01'), findsOneWidget);
    },
  );

  testWidgets(
    'TASK 28.2: chọn nhiều lớp DRAFT và mở hàng loạt hiển thị lớp đã mở, lớp bị bỏ qua và tải lại danh sách',
    (tester) async {
      _setPhoneViewport(tester);
      final repo = _FakeSectionRepo()
        ..bulkOpenEnabled = true
        ..rows = [
          _sample(id: 31, code: 'SEC_D1', status: 'DRAFT', termId: 10),
          _sample(id: 32, code: 'SEC_D2', status: 'DRAFT', termId: 10),
          _sample(id: 33, code: 'SEC_O1', status: 'OPEN', termId: 10),
        ]
        ..bulkOpenResponse = BulkStatusResult(
          opened: ['SEC_D1'],
          skipped: [
            BulkStatusSkipped(
              sectionId: 32,
              sectionCode: 'SEC_D2',
              reasonCode: 'MISSING_SCHEDULE',
              reason: 'Lớp phải có lịch học trước khi mở.',
            ),
          ],
        );

      await tester.pumpWidget(
        _adminWrap(SectionManagementScreen(repository: repo, termId: 10), repo),
      );
      await tester.pumpAndSettle();
      final callsBefore = repo.listCalls;

      // Chỉ lớp DRAFT có checkbox chọn
      final listScroll = find.byType(Scrollable).first;
      final cb31 = find.byKey(const ValueKey('f11-select-draft-31'));
      final cb32 = find.byKey(const ValueKey('f11-select-draft-32'));
      await tester.scrollUntilVisible(cb31, 200, scrollable: listScroll);
      expect(cb31, findsOneWidget);
      await tester.tap(cb31);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(cb32, 200, scrollable: listScroll);
      expect(cb32, findsOneWidget);
      await tester.tap(cb32);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('f11-select-draft-33')), findsNothing);

      final bulkOpenBtn = find.byKey(const ValueKey('f11-bulk-open-selected'));
      await tester.scrollUntilVisible(
        bulkOpenBtn,
        -200,
        scrollable: listScroll,
      );
      await tester.tap(bulkOpenBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-bulk-open-confirm')));
      await tester.pumpAndSettle();

      expect(repo.bulkOpenCalls, hasLength(1));
      expect(repo.bulkOpenCalls.single.$1, 10);
      expect(repo.bulkOpenCalls.single.$2, [31, 32]);
      expect(repo.listCalls, greaterThan(callsBefore));
      expect(
        find.byKey(const ValueKey('f11-bulk-open-result')),
        findsOneWidget,
      );
      expect(find.textContaining('1 đã mở, 1 bị bỏ qua'), findsOneWidget);
      expect(find.textContaining('SEC_D1'), findsWidgets);
      expect(find.textContaining('SEC_D2 (MISSING_SCHEDULE)'), findsOneWidget);
    },
  );
}

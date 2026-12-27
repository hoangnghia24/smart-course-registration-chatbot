import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/domain/admin_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/lecturer_department_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

const _deptCnpm = AdminDepartment(
  id: 1,
  code: 'CNPM',
  name: 'Công nghệ phần mềm',
  lecturerCount: 2,
  courseCount: 5,
);
const _deptTtnt = AdminDepartment(
  id: 2,
  code: 'TTNT',
  name: 'Trí tuệ nhân tạo',
  lecturerCount: 1,
  courseCount: 3,
);

class _FakeLecturerDeptRepo
    implements SectionManagementRepository, LecturerDepartmentRepository {
  List<AdminDepartment> departments = const [_deptCnpm, _deptTtnt];
  List<AdminManagedLecturer> lecturers = [
    const AdminManagedLecturer(
      lecturerId: 301,
      lecturerCode: 'GV001',
      fullName: 'Nguyễn Minh Đạo',
      email: 'dao@school.edu.vn',
      isActive: true,
      departmentCode: 'CNPM',
      departmentName: 'Công nghệ phần mềm',
    ),
    const AdminManagedLecturer(
      lecturerId: 302,
      lecturerCode: 'GV002',
      fullName: 'Trần Thu Hà',
      email: 'ha@school.edu.vn',
      isActive: true,
      departmentCode: null,
      departmentName: null,
    ),
    const AdminManagedLecturer(
      lecturerId: 303,
      lecturerCode: 'GV003',
      fullName: 'Lê Hoàng Nam',
      email: 'nam@school.edu.vn',
      isActive: false,
      departmentCode: 'TTNT',
      departmentName: 'Trí tuệ nhân tạo',
    ),
  ];

  bool failDepartments = false;
  bool failLecturersPage = false;
  Object? saveError;
  Map<(String?, int), Completer<AdminLecturerPage>> pendingPages = {};
  Completer<AdminManagedLecturer>? pendingSave;

  int getDepartmentsCalls = 0;
  int getLecturersPageCalls = 0;
  int setLecturerDepartmentCalls = 0;
  int eligibleLecturersCalls = 0;
  (int, int?)? lastSavedArgs;
  (String?, int, int)? lastPageArgs;

  @override
  bool get supportsLecturerCatalog => true;

  @override
  bool get supportsBatchCreation => true;

  @override
  bool get supportsLecturerDepartmentManagement => true;

  @override
  bool get supportsAdminStudentList => false;

  @override
  Future<List<AdminDepartment>> getDepartments() async {
    getDepartmentsCalls++;
    if (failDepartments) {
      throw AppException(
        code: 'DEPARTMENT_NOT_FOUND',
        message: 'Không tìm thấy bộ môn.',
      );
    }
    return List<AdminDepartment>.from(departments);
  }

  @override
  Future<AdminLecturerPage> getLecturersPage({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) async {
    getLecturersPageCalls++;
    final cleanQuery = query?.trim();
    final effectiveQuery = (cleanQuery == null || cleanQuery.isEmpty)
        ? null
        : cleanQuery;
    lastPageArgs = (effectiveQuery, page, pageSize);
    final pending = pendingPages[(effectiveQuery, page)];
    if (pending != null) return pending.future;
    if (failLecturersPage) throw StateError('offline');

    final filtered = effectiveQuery == null
        ? lecturers
        : lecturers
              .where(
                (l) =>
                    l.lecturerCode.toLowerCase().contains(
                      effectiveQuery.toLowerCase(),
                    ) ||
                    l.fullName.toLowerCase().contains(
                      effectiveQuery.toLowerCase(),
                    ) ||
                    l.email.toLowerCase().contains(
                      effectiveQuery.toLowerCase(),
                    ),
              )
              .toList();
    final start = (page - 1) * pageSize;
    final items = start >= filtered.length
        ? const <AdminManagedLecturer>[]
        : filtered.skip(start).take(pageSize).toList(growable: false);
    return AdminLecturerPage(
      items: items,
      page: page,
      pageSize: pageSize,
      totalItems: filtered.length,
      hasMore: page * pageSize < filtered.length,
    );
  }

  @override
  Future<AdminManagedLecturer> setLecturerDepartment({
    required int lecturerId,
    required int? departmentId,
  }) async {
    setLecturerDepartmentCalls++;
    lastSavedArgs = (lecturerId, departmentId);
    if (pendingSave != null) return pendingSave!.future;
    if (saveError != null) throw saveError!;
    final idx = lecturers.indexWhere((l) => l.lecturerId == lecturerId);
    final old = lecturers[idx];
    final dept = departmentId == null
        ? null
        : departments.firstWhere((d) => d.id == departmentId);
    final updated = AdminManagedLecturer(
      lecturerId: old.lecturerId,
      lecturerCode: old.lecturerCode,
      fullName: old.fullName,
      email: old.email,
      isActive: old.isActive,
      departmentCode: dept?.code,
      departmentName: dept?.name,
    );
    lecturers[idx] = updated;
    return updated;
  }

  @override
  bool get supportsBulkOpen => false;

  @override
  bool get supportsRoomCatalog => false;

  @override
  Future<List<AdminRoomOption>> getRooms() async => const [];

  @override
  Future<List<AdminRegisteredStudent>> getRegisteredStudents(
    int sectionId,
  ) async => const [];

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
  }) async =>
      const AdminSectionPage(items: [], total: 0, page: 1, pageSize: 20);

  @override
  Future<BulkStatusResult> openSections(int termId, List<int> sectionIds) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) =>
      throw UnimplementedError();

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) => throw UnimplementedError();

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
  Future<List<AdminSectionTermOption>> getTerms() async => const [
    AdminSectionTermOption(
      id: 2,
      academicYear: '2026-2027',
      termName: 'HK1',
      status: 'ACTIVE',
    ),
  ];

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      const [
        AdminSectionCourseOption(
          id: 101,
          code: 'SOTE01',
          name: 'Kiểm thử phần mềm',
          credits: 3,
          isActive: true,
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
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async {
    eligibleLecturersCalls++;
    // Mô phỏng BE: môn SOTE01 thuộc CNPM -> chỉ trả giảng viên đang hoạt động có departmentCode == CNPM
    return lecturers
        .where((l) => l.isActive && l.departmentCode == 'CNPM')
        .map(
          (l) => AdminSectionLecturerOption(
            id: l.lecturerId,
            code: l.lecturerCode,
            name: l.fullName,
            departmentCode: l.departmentCode,
            departmentName: l.departmentName,
            matchesCourseDepartment: true,
            sectionCountInTerm: 0,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<List<AdminSectionLecturerOption>> getLecturers() async => const [];
}

Widget _wrapRole(
  Widget child,
  _FakeLecturerDeptRepo repo, {
  F01Role role = F01Role.admin,
  Key? key,
}) => MaterialApp(
  key: key,
  home: SectionManagementRepositoryScope(
    repository: repo,
    child: F01AuthScope(
      currentRole: role,
      authenticatedUser: F01User(accountId: 99, role: role, status: 'active'),
      isServerMode: false,
      child: child,
    ),
  ),
);

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  test(
    'resolveDepartmentIdByUniqueCode chỉ khớp mã duy nhất, không suy đoán',
    () {
      expect(
        resolveDepartmentIdByUniqueCode('cnpm', const [_deptCnpm, _deptTtnt]),
        1,
      );
      expect(
        resolveDepartmentIdByUniqueCode(null, const [_deptCnpm, _deptTtnt]),
        isNull,
      );
      expect(
        resolveDepartmentIdByUniqueCode('UNKNOWN', const [
          _deptCnpm,
          _deptTtnt,
        ]),
        isNull,
      );
      // Trùng mã -> không tự suy đoán ID
      expect(
        resolveDepartmentIdByUniqueCode('CNPM', const [
          _deptCnpm,
          AdminDepartment(id: 99, code: 'CNPM', name: 'Trùng mã'),
        ]),
        isNull,
      );
    },
  );

  testWidgets(
    'Bộ môn giảng viên: hiển thị đầy đủ thông tin, gán/đổi/bỏ bộ môn, chống gửi trùng và cập nhật theo LecturerDto BE trả về',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeLecturerDeptRepo();

      await tester.pumpWidget(
        _wrapRole(LecturerDepartmentScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();

      // Hiển thị mã, tên, bộ môn hiện tại, trạng thái hoạt động
      expect(find.text('Nguyễn Minh Đạo'), findsOneWidget);
      expect(find.text('Mã GV: GV001'), findsOneWidget);
      expect(
        find.text('Bộ môn hiện tại: CNPM · Công nghệ phần mềm'),
        findsOneWidget,
      );
      expect(find.text('Bộ môn hiện tại: Chưa phân bộ môn'), findsOneWidget);
      expect(find.text('Đang hoạt động'), findsNWidgets(2));
      expect(find.text('Ngừng hoạt động'), findsOneWidget);

      // Chưa sửa -> nút Lưu bị vô hiệu hóa
      final save302 = find.byKey(const ValueKey('f11-lect-dept-save-302'));
      expect(tester.widget<FilledButton>(save302).onPressed, isNull);

      // 1) Gán bộ môn CNPM cho GV002 (chưa phân bộ môn) + chống gửi trùng
      await tester.tap(
        find.byKey(const ValueKey('f11-lect-dept-dropdown-302')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('CNPM — Công nghệ phần mềm').last);
      await tester.pumpAndSettle();
      expect(repo.setLecturerDepartmentCalls, 0);

      repo.pendingSave = Completer<AdminManagedLecturer>();
      await tester.tap(save302);
      await tester.pump();
      expect(repo.setLecturerDepartmentCalls, 1);
      expect(tester.widget<FilledButton>(save302).onPressed, isNull);

      const assigned302 = AdminManagedLecturer(
        lecturerId: 302,
        lecturerCode: 'GV002',
        fullName: 'Trần Thu Hà',
        email: 'ha@school.edu.vn',
        isActive: true,
        departmentCode: 'CNPM',
        departmentName: 'Công nghệ phần mềm',
      );
      repo.lecturers[1] = assigned302;
      repo.pendingSave!.complete(assigned302);
      repo.pendingSave = null;
      await tester.pumpAndSettle();

      expect(repo.lastSavedArgs, (302, 1));
      expect(
        find.byKey(const ValueKey('f11-lect-dept-current-302')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('f11-lect-dept-current-302')),
            )
            .data,
        'Bộ môn hiện tại: CNPM · Công nghệ phần mềm',
      );

      // 2) Đổi bộ môn GV001 từ CNPM -> TTNT
      await tester.tap(
        find.byKey(const ValueKey('f11-lect-dept-dropdown-301')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('TTNT — Trí tuệ nhân tạo').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-save-301')));
      await tester.pumpAndSettle();
      expect(repo.lastSavedArgs, (301, 2));
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('f11-lect-dept-current-301')),
            )
            .data,
        'Bộ môn hiện tại: TTNT · Trí tuệ nhân tạo',
      );

      // 3) Bỏ bộ môn GV001 -> "Chưa phân bộ môn" (departmentId: null)
      await tester.tap(
        find.byKey(const ValueKey('f11-lect-dept-dropdown-301')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chưa phân bộ môn').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-save-301')));
      await tester.pumpAndSettle();
      expect(repo.lastSavedArgs, (301, null));
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('f11-lect-dept-current-301')),
            )
            .data,
        'Bộ môn hiện tại: Chưa phân bộ môn',
      );
    },
  );

  testWidgets(
    'Bộ môn giảng viên: tìm kiếm, phân trang và bỏ qua response đến muộn',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeLecturerDeptRepo();

      await tester.pumpWidget(
        _wrapRole(
          LecturerDepartmentScreen(repository: repo, pageSize: 2),
          repo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Trang 1 / 2'), findsOneWidget);
      expect(find.text('Nguyễn Minh Đạo'), findsOneWidget);
      expect(find.text('Trần Thu Hà'), findsOneWidget);
      expect(find.text('Lê Hoàng Nam'), findsNothing);

      // Chuyển sang trang 2
      final nextBtn = find.byKey(const ValueKey('f11-lect-dept-next'));
      await tester.scrollUntilVisible(
        nextBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      expect(repo.lastPageArgs, (null, 2, 2));
      expect(find.text('Lê Hoàng Nam'), findsOneWidget);

      // Response đến muộn khi tìm kiếm: request 'GV001' chậm, request 'GV002' trả trước
      final slowSearch = Completer<AdminLecturerPage>();
      repo.pendingPages[('GV001', 1)] = slowSearch;

      await tester.enterText(
        find.byKey(const ValueKey('f11-lect-dept-search')),
        'GV001',
      );
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-search-btn')));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('f11-lect-dept-loading')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('f11-lect-dept-search')),
        'GV002',
      );
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-search-btn')));
      await tester.pumpAndSettle();
      expect(find.text('Trần Thu Hà'), findsOneWidget);

      // Hoàn tất response cũ của GV001 -> không được ghi đè kết quả GV002
      slowSearch.complete(
        AdminLecturerPage(
          items: [repo.lecturers.first],
          page: 1,
          pageSize: 2,
          totalItems: 1,
          hasMore: false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Trần Thu Hà'), findsOneWidget);
      expect(find.text('Nguyễn Minh Đạo'), findsNothing);
    },
  );

  testWidgets(
    'Bộ môn giảng viên: lỗi tải không ghi dữ liệu, hỗ trợ retry và ánh xạ lỗi LECTURER_NOT_FOUND / DEPARTMENT_NOT_FOUND khi lưu',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeLecturerDeptRepo()..failDepartments = true;

      await tester.pumpWidget(
        _wrapRole(LecturerDepartmentScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('f11-lect-dept-error')), findsOneWidget);
      expect(repo.setLecturerDepartmentCalls, 0);

      // Retry tải thành công
      repo.failDepartments = false;
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f11-lect-dept-error')), findsNothing);

      // Lưu thất bại với LECTURER_NOT_FOUND
      await tester.tap(
        find.byKey(const ValueKey('f11-lect-dept-dropdown-301')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('TTNT — Trí tuệ nhân tạo').last);
      await tester.pumpAndSettle();

      repo.saveError = AppException(
        code: 'LECTURER_NOT_FOUND',
        message: 'Not found',
      );
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-save-301')));
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy giảng viên.'), findsWidgets);
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('f11-lect-dept-current-301')),
            )
            .data,
        'Bộ môn hiện tại: CNPM · Công nghệ phần mềm',
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Lưu thất bại với DEPARTMENT_NOT_FOUND
      repo.saveError = AppException(
        code: 'DEPARTMENT_NOT_FOUND',
        message: 'Not found',
      );
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-save-301')));
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy bộ môn.'), findsWidgets);
    },
  );

  testWidgets(
    'Bộ môn giảng viên: Student và Lecturer bị chặn và không gọi RPC; luồng F11 phản ánh cấu hình mới qua getEligibleLecturers',
    (tester) async {
      _setViewport(tester);

      // 1) Student & Lecturer bị chặn
      for (final role in [F01Role.student, F01Role.lecturer]) {
        final blockedRepo = _FakeLecturerDeptRepo();
        await tester.pumpWidget(
          _wrapRole(
            LecturerDepartmentScreen(repository: blockedRepo),
            blockedRepo,
            role: role,
            key: ValueKey('blocked-$role'),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f11-lect-dept-forbidden')),
          findsOneWidget,
        );
        expect(blockedRepo.getDepartmentsCalls, 0);
        expect(blockedRepo.getLecturersPageCalls, 0);
        expect(blockedRepo.setLecturerDepartmentCalls, 0);
      }

      // 2) Từ F11 mở trang con Bộ môn giảng viên -> gán GV002 vào CNPM -> quay lại F11 mở Thêm lớp học phần -> GV002 xuất hiện trong getEligibleLecturers
      final repo = _FakeLecturerDeptRepo();
      await tester.pumpWidget(
        _wrapRole(
          SectionManagementScreen(repository: repo),
          repo,
          key: const ValueKey('f11-flow'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-lecturer-departments')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('f11-lect-dept-dropdown-302')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('CNPM — Công nghệ phần mềm').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-lect-dept-save-302')));
      await tester.pumpAndSettle();

      // Quay lại F11 và mở Thêm lớp học phần
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-add')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kiểm thử phần mềm'));
      await tester.pumpAndSettle();

      expect(repo.eligibleLecturersCalls, 1);
      await tester.tap(find.byKey(const ValueKey('f11-lecturer-dropdown')));
      await tester.pumpAndSettle();
      expect(find.text('Trần Thu Hà (GV002)'), findsWidgets);
    },
  );
}

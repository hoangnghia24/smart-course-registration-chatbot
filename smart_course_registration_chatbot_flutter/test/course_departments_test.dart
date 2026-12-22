import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/course_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/domain/admin_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/presentation/course_detail_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

const _courseA = AdminCourse(
  id: 101,
  code: 'SOTE01',
  name: 'Kiểm thử phần mềm',
  credits: 3,
  description: 'Môn học chuyên ngành kiểm thử.',
);

const _courseB = AdminCourse(
  id: 102,
  code: 'MATH01',
  name: 'Toán cao cấp',
  credits: 3,
  description: 'Môn học đại cương.',
);

const _cnpm = AdminDepartment(
  id: 1,
  code: 'CNPM',
  name: 'Công nghệ phần mềm',
  lecturerCount: 5,
  courseCount: 10,
);
const _ttnt = AdminDepartment(
  id: 2,
  code: 'TTNT',
  name: 'Trí tuệ nhân tạo',
  lecturerCount: 4,
  courseCount: 7,
);
const _httt = AdminDepartment(
  id: 3,
  code: 'HTTT',
  name: 'Hệ thống thông tin',
  lecturerCount: 3,
  courseCount: 6,
);

class _FakeCourseDeptRepo
    implements CourseManagementRepository, CourseDepartmentRepository {
  List<AdminDepartment> departments = const [_cnpm, _ttnt, _httt];
  Map<int, List<AdminDepartment>> courseDepartments = {
    101: const [_cnpm],
    102: const [],
  };

  bool failGetDepartments = false;
  Set<int> failCourseDepartmentsFor = {};
  Object? saveDepartmentsError;
  Map<int, Completer<List<AdminDepartment>>> pendingCourseDepartments = {};
  Completer<List<AdminDepartment>>? pendingSave;

  int getDepartmentsCalls = 0;
  int getCourseDepartmentsCalls = 0;
  int setCourseDepartmentsCalls = 0;
  int updateCourseCalls = 0;
  int? lastSavedCourseId;
  List<int>? lastSavedDeptIds;

  @override
  bool get supportsCourseDepartments => true;

  @override
  Future<List<AdminCourse>> getPage({
    required int page,
    int pageSize = 20,
    bool? isActive,
  }) async => const [_courseA, _courseB];

  @override
  Future<List<AdminCourse>> search({
    required String query,
    int page = 1,
    int pageSize = 20,
    bool? isActive,
  }) async => const [_courseA, _courseB];

  @override
  Future<AdminCourse> getById(int courseId) async =>
      courseId == 102 ? _courseB : _courseA;

  @override
  Future<AdminCourse> create(AdminCourse course) async => course;

  @override
  Future<AdminCourse> update(AdminCourse course) async {
    updateCourseCalls++;
    return course;
  }

  @override
  Future<bool> deactivate(int courseId) async => true;

  @override
  Future<List<AdminDepartment>> getDepartments() async {
    getDepartmentsCalls++;
    if (failGetDepartments) {
      throw AppException(
        code: 'INTERNAL',
        message: 'Không thể tải danh mục bộ môn.',
      );
    }
    return List<AdminDepartment>.from(departments);
  }

  @override
  Future<List<AdminDepartment>> getCourseDepartments(int courseId) async {
    getCourseDepartmentsCalls++;
    final pending = pendingCourseDepartments[courseId];
    if (pending != null) return pending.future;
    if (failCourseDepartmentsFor.contains(courseId)) {
      throw AppException(
        code: 'COURSE_NOT_FOUND',
        message: 'Môn học không tồn tại.',
      );
    }
    return List<AdminDepartment>.from(courseDepartments[courseId] ?? const []);
  }

  @override
  Future<List<AdminDepartment>> setCourseDepartments(
    int courseId,
    List<int> departmentIds,
  ) async {
    setCourseDepartmentsCalls++;
    lastSavedCourseId = courseId;
    lastSavedDeptIds = List<int>.from(departmentIds);
    if (pendingSave != null) return pendingSave!.future;
    if (saveDepartmentsError != null) throw saveDepartmentsError!;
    final updated = departments
        .where((d) => departmentIds.contains(d.id))
        .toList(growable: false);
    courseDepartments[courseId] = updated;
    return updated;
  }
}

Widget _wrapWithRole(Widget child, {F01Role role = F01Role.admin, Key? key}) =>
    MaterialApp(
      key: key,
      home: F01AuthScope(
        currentRole: role,
        authenticatedUser: F01User(accountId: 1, role: role, status: 'active'),
        isServerMode: false,
        child: child,
      ),
    );

void _setViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets(
    'F06 Bộ môn phụ trách: tải danh sách & bộ môn hiện tại, chọn nhiều bộ môn, chống gửi trùng, cập nhật theo kết quả BE và không gọi updateCourse',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeCourseDeptRepo();

      await tester.pumpWidget(
        _wrapWithRole(CourseDetailScreen(repository: repo, course: _courseA)),
      );
      await tester.pumpAndSettle();

      // Hiển thị mục Bộ môn phụ trách và cấu hình hiện tại (CNPM)
      final deptHeading = find.text('Bộ môn phụ trách');
      await tester.scrollUntilVisible(
        deptHeading,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(deptHeading, findsOneWidget);
      expect(
        find.byKey(const ValueKey('f06-dept-saved-chip-1')),
        findsOneWidget,
      );
      expect(find.text('CNPM · Công nghệ phần mềm'), findsOneWidget);
      expect(find.text('CNPM — Công nghệ phần mềm'), findsOneWidget);
      expect(find.text('TTNT — Trí tuệ nhân tạo'), findsOneWidget);
      expect(repo.getDepartmentsCalls, 1);
      expect(repo.getCourseDepartmentsCalls, 1);
      expect(repo.setCourseDepartmentsCalls, 0);

      // Chưa thay đổi -> nút Lưu bị vô hiệu hóa
      final saveBtn = find.byKey(const ValueKey('f06-dept-save'));
      await tester.scrollUntilVisible(
        saveBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.widget<FilledButton>(saveBtn).onPressed, isNull);

      // Chọn thêm bộ môn TTNT (id: 2) -> chỉ gọi API khi bấm Lưu
      final ttntBox = find.byKey(const ValueKey('f06-dept-checkbox-2'));
      await tester.ensureVisible(ttntBox);
      await tester.pumpAndSettle();
      await tester.tap(ttntBox);
      await tester.pumpAndSettle();
      expect(repo.setCourseDepartmentsCalls, 0);

      // Chống gửi request trùng khi đang lưu
      repo.pendingSave = Completer<List<AdminDepartment>>();
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pump();
      expect(repo.setCourseDepartmentsCalls, 1);
      expect(tester.widget<FilledButton>(saveBtn).onPressed, isNull);

      // Backend trả danh sách cập nhật [CNPM, TTNT]
      repo.pendingSave!.complete(const [_cnpm, _ttnt]);
      repo.pendingSave = null;
      await tester.pumpAndSettle();

      expect(repo.lastSavedCourseId, 101);
      expect(repo.lastSavedDeptIds, [1, 2]);
      expect(repo.updateCourseCalls, 0);
      expect(
        find.byKey(const ValueKey('f06-dept-saved-chip-1')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('f06-dept-saved-chip-2')),
        findsOneWidget,
      );
      expect(find.text('Đã lưu bộ môn phụ trách.'), findsOneWidget);
    },
  );

  testWidgets(
    'F06 Bộ môn phụ trách: chuyển môn thành Môn học dùng chung gửi departmentIds rỗng',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeCourseDeptRepo();

      await tester.pumpWidget(
        _wrapWithRole(CourseDetailScreen(repository: repo, course: _courseA)),
      );
      await tester.pumpAndSettle();

      final makeSharedBtn = find.byKey(const ValueKey('f06-dept-make-shared'));
      await tester.scrollUntilVisible(
        makeSharedBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(makeSharedBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('f06-dept-draft-shared')),
        findsOneWidget,
      );
      expect(repo.setCourseDepartmentsCalls, 0);

      final saveBtn = find.byKey(const ValueKey('f06-dept-save'));
      await tester.scrollUntilVisible(
        saveBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.setCourseDepartmentsCalls, 1);
      expect(repo.lastSavedCourseId, 101);
      expect(repo.lastSavedDeptIds, isEmpty);
      expect(
        find.byKey(const ValueKey('f06-dept-shared-label')),
        findsOneWidget,
      );
      expect(find.text('Môn học dùng chung'), findsOneWidget);
    },
  );

  testWidgets(
    'F06 Bộ môn phụ trách: lỗi tải không dẫn tới xóa cấu hình, hỗ trợ retry và hiển thị lỗi khi lưu thất bại',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeCourseDeptRepo()..failGetDepartments = true;

      await tester.pumpWidget(
        _wrapWithRole(CourseDetailScreen(repository: repo, course: _courseA)),
      );
      await tester.pumpAndSettle();

      final errorText = find.byKey(const ValueKey('f06-dept-error'));
      await tester.scrollUntilVisible(
        errorText,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(errorText, findsOneWidget);
      // Khi tải lỗi: không hiển thị nút Lưu và tuyệt đối không gọi setCourseDepartments([])
      expect(find.byKey(const ValueKey('f06-dept-save')), findsNothing);
      expect(repo.setCourseDepartmentsCalls, 0);

      // Thử lại thành công
      repo.failGetDepartments = false;
      await tester.tap(find.byKey(const ValueKey('f06-dept-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f06-dept-error')), findsNothing);
      expect(
        find.byKey(const ValueKey('f06-dept-saved-chip-1')),
        findsOneWidget,
      );

      // Chọn thêm HTTT nhưng Backend báo lỗi DEPARTMENT_NOT_FOUND khi lưu
      final htttBox = find.byKey(const ValueKey('f06-dept-checkbox-3'));
      await tester.scrollUntilVisible(
        htttBox,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(htttBox);
      await tester.pumpAndSettle();

      repo.saveDepartmentsError = AppException(
        code: 'DEPARTMENT_NOT_FOUND',
        message: 'Không tìm thấy bộ môn.',
      );
      final saveBtn = find.byKey(const ValueKey('f06-dept-save'));
      await tester.scrollUntilVisible(
        saveBtn,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.setCourseDepartmentsCalls, 1);
      expect(find.byKey(const ValueKey('f06-dept-save-error')), findsOneWidget);
      expect(find.textContaining('Không tìm thấy bộ môn'), findsWidgets);
      // Không cập nhật sai chip đã lưu
      expect(find.byKey(const ValueKey('f06-dept-saved-chip-3')), findsNothing);
    },
  );

  testWidgets(
    'F06 Bộ môn phụ trách: bỏ qua response đến muộn của môn cũ khi chuyển sang môn mới',
    (tester) async {
      _setViewport(tester);
      final slowCourseA = Completer<List<AdminDepartment>>();
      final repo = _FakeCourseDeptRepo()
        ..pendingCourseDepartments[101] = slowCourseA;

      await tester.pumpWidget(
        _wrapWithRole(CourseDetailScreen(repository: repo, course: _courseA)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Chuyển sang môn B (môn dùng chung, phản hồi nhanh) trước khi môn A trả về
      await tester.pumpWidget(
        _wrapWithRole(CourseDetailScreen(repository: repo, course: _courseB)),
      );
      await tester.pumpAndSettle();

      final sharedLabel = find.byKey(const ValueKey('f06-dept-shared-label'));
      await tester.scrollUntilVisible(
        sharedLabel,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(sharedLabel, findsOneWidget);

      // Hoàn tất response đến muộn của môn A ([CNPM]) -> không được ghi đè môn B
      slowCourseA.complete(const [_cnpm]);
      await tester.pumpAndSettle();

      expect(sharedLabel, findsOneWidget);
      expect(find.byKey(const ValueKey('f06-dept-saved-chip-1')), findsNothing);
    },
  );

  testWidgets(
    'F06 Bộ môn phụ trách: Student và Lecturer bị chặn cấu hình và không gọi department RPC',
    (tester) async {
      _setViewport(tester);
      for (final role in [F01Role.student, F01Role.lecturer]) {
        final repo = _FakeCourseDeptRepo();
        await tester.pumpWidget(
          _wrapWithRole(
            CourseDetailScreen(repository: repo, course: _courseA),
            role: role,
            key: ValueKey('role-$role'),
          ),
        );
        await tester.pumpAndSettle();

        final forbidden = find.byKey(const ValueKey('f06-dept-forbidden'));
        await tester.scrollUntilVisible(
          forbidden,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(forbidden, findsOneWidget);
        expect(repo.getDepartmentsCalls, 0);
        expect(repo.getCourseDepartmentsCalls, 0);
        expect(repo.setCourseDepartmentsCalls, 0);
      }
    },
  );
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_batch_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

class _FakeBatchDeptRepo implements SectionManagementRepository {
  List<AdminCourseSection> rows = [];
  List<AdminSectionTermOption> terms = const [
    AdminSectionTermOption(
      id: 2,
      academicYear: '2026-2027',
      termName: 'HK1',
      status: 'ACTIVE',
    ),
    AdminSectionTermOption(
      id: 9,
      academicYear: '2026-2027',
      termName: 'HK2',
      status: 'PLANNED',
    ),
  ];

  Map<int, List<AdminSectionCourseOption>> coursesByTerm = {
    2: const [
      AdminSectionCourseOption(
        id: 101,
        code: 'SOTE01',
        name: 'Kiểm thử phần mềm',
        credits: 3,
        isActive: true,
      ),
      AdminSectionCourseOption(
        id: 102,
        code: 'DS01',
        name: 'Khoa học dữ liệu chuyên sâu',
        credits: 3,
        isActive: true,
      ),
      AdminSectionCourseOption(
        id: 103,
        code: 'MOPR01',
        name: 'Lập trình di động',
        credits: 4,
        isActive: true,
      ),
    ],
    9: const [
      AdminSectionCourseOption(
        id: 103,
        code: 'MOPR01',
        name: 'Lập trình di động',
        credits: 4,
        isActive: true,
      ),
    ],
  };

  Map<(int, int), List<AdminSectionLecturerOption>> eligibleByCourseTerm = {
    (101, 2): const [
      AdminSectionLecturerOption(
        id: 12,
        code: 'GV-SE-B',
        name: 'Trần Thu Hà',
        departmentCode: 'CNPM',
        departmentName: 'Công nghệ phần mềm',
        matchesCourseDepartment: true,
        sectionCountInTerm: 0,
      ),
      AdminSectionLecturerOption(
        id: 7,
        code: 'GV-SE-A',
        name: 'Nguyễn Minh Đạo',
        departmentCode: 'CNPM',
        departmentName: 'Công nghệ phần mềm',
        matchesCourseDepartment: true,
        sectionCountInTerm: 2,
      ),
    ],
    (102, 2): const [],
    (103, 2): const [
      AdminSectionLecturerOption(
        id: 21,
        code: 'GV-AI-01',
        name: 'Lê Hoàng Nam',
        departmentCode: 'TTNT',
        departmentName: 'Trí tuệ nhân tạo',
        matchesCourseDepartment: true,
        sectionCountInTerm: 1,
      ),
      AdminSectionLecturerOption(
        id: 12,
        code: 'GV-SE-B',
        name: 'Trần Thu Hà',
        departmentCode: 'CNPM',
        departmentName: 'Công nghệ phần mềm',
        matchesCourseDepartment: true,
        sectionCountInTerm: 0,
      ),
    ],
    (103, 9): const [
      AdminSectionLecturerOption(
        id: 21,
        code: 'GV-AI-01',
        name: 'Lê Hoàng Nam',
        departmentCode: 'TTNT',
        departmentName: 'Trí tuệ nhân tạo',
        matchesCourseDepartment: true,
        sectionCountInTerm: 4,
      ),
    ],
  };

  Map<(int, int), Completer<List<AdminSectionLecturerOption>>>
  pendingLecturers = {};
  Set<(int, int)> failLecturersFor = {};
  Completer<List<AdminCourseSection>>? pendingBatch;
  Object? batchError;
  Object? saveError;

  int listCalls = 0;
  int createSingleCalls = 0;
  int batchCalls = 0;
  int updateCalls = 0;
  int openCalls = 0;
  final List<(int, int)> eligibleCalls = [];
  AdminSectionBatchInput? lastBatchInput;
  AdminCourseSection? lastUpdated;
  List<String>? nextServerGeneratedCodes;

  @override
  bool get supportsLecturerCatalog => true;

  @override
  bool get supportsBatchCreation => true;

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
  Future<AdminCourseSection> getSectionDetails(int sectionId) async =>
      rows.firstWhere((r) => r.id == sectionId);

  @override
  Future<BulkStatusResult> openSections(int termId, List<int> sectionIds) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) async {
    createSingleCalls++;
    if (saveError != null) throw saveError!;
    final created = AdminCourseSection(
      id: 500 + rows.length,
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
      availableSeats: section.capacity,
      status: section.status,
      timetable: section.timetable,
    );
    rows = [created, ...rows];
    return created;
  }

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) async {
    batchCalls++;
    lastBatchInput = input;
    if (pendingBatch != null) return pendingBatch!.future;
    if (batchError != null) throw batchError!;

    final course = coursesByTerm[input.termId]!.firstWhere(
      (c) => c.id == input.courseId,
    );
    final term = terms.firstWhere((t) => t.id == input.termId);
    final eligible = eligibleByCourseTerm[(input.courseId, input.termId)] ?? [];
    final codes =
        nextServerGeneratedCodes ??
        [
          for (var i = 0; i < input.count; i++)
            '${(input.sectionCodePrefix ?? course.code).trim().toUpperCase()}-0${i + 1}',
        ];
    final created = <AdminCourseSection>[];
    for (var i = 0; i < input.count; i++) {
      final assignedId = input.lecturerIds.isEmpty
          ? (eligible.isNotEmpty ? eligible.first.id : 12)
          : input.lecturerIds[i % input.lecturerIds.length];
      final assigned = eligible
          .where((l) => l.id == assignedId)
          .cast<AdminSectionLecturerOption?>()
          .firstOrNull;
      created.add(
        AdminCourseSection(
          id: 300 + rows.length + i,
          sectionCode: codes[i],
          courseId: course.id,
          courseCode: course.code,
          courseName: course.name,
          credits: course.credits,
          termId: term.id,
          academicYear: term.academicYear,
          termName: term.termName,
          teachingPhase: input.teachingPhase,
          lecturerId: assignedId,
          lecturerCode: assigned?.code ?? 'GV-$assignedId',
          lecturerName: assigned?.name,
          capacity: input.capacity,
          minimumEnrollment: input.minimumEnrollment,
          reservedSeats: input.reservedSeats,
          currentEnrollment: 0,
          availableSeats: input.capacity,
          autoAssignmentCapacity: input.capacity - input.reservedSeats,
          status: 'DRAFT',
          timetable: const [],
        ),
      );
    }
    rows = [...created, ...rows];
    return created;
  }

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) async {
    updateCalls++;
    lastUpdated = section;
    if (saveError != null) throw saveError!;
    final idx = rows.indexWhere((r) => r.id == section.id);
    if (idx != -1) rows[idx] = section;
    return section;
  }

  @override
  Future<AdminCourseSection> openSection(int sectionId) async {
    openCalls++;
    final idx = rows.indexWhere((r) => r.id == sectionId);
    final current = rows[idx];
    if (current.timetable.isEmpty) {
      throw AppException(
        code: 'SECTION_INCOMPLETE',
        message: 'Lớp phải có lịch học trước khi mở.',
      );
    }
    final opened = AdminCourseSection(
      id: current.id,
      sectionCode: current.sectionCode,
      courseId: current.courseId,
      courseCode: current.courseCode,
      courseName: current.courseName,
      credits: current.credits,
      termId: current.termId,
      academicYear: current.academicYear,
      termName: current.termName,
      teachingPhase: current.teachingPhase,
      lecturerId: current.lecturerId,
      lecturerCode: current.lecturerCode,
      lecturerName: current.lecturerName,
      capacity: current.capacity,
      minimumEnrollment: current.minimumEnrollment,
      reservedSeats: current.reservedSeats,
      currentEnrollment: current.currentEnrollment,
      availableSeats: current.availableSeats,
      status: 'OPEN',
      timetable: current.timetable,
    );
    rows[idx] = opened;
    return opened;
  }

  @override
  Future<AdminCourseSection> closeSection(int sectionId) =>
      throw UnimplementedError();

  @override
  Future<AdminCourseSection> cancelSection(int sectionId, {String? reason}) =>
      throw UnimplementedError();

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => terms;

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      List<AdminSectionCourseOption>.from(coursesByTerm[termId] ?? const []);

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
    final key = (courseId, termId);
    eligibleCalls.add(key);
    final pending = pendingLecturers[key];
    if (pending != null) return pending.future;
    if (failLecturersFor.contains(key)) {
      throw AppException(
        code: 'DEPARTMENT_NOT_FOUND',
        message: 'temporary error',
      );
    }
    return List<AdminSectionLecturerOption>.from(
      eligibleByCourseTerm[key] ?? const [],
    );
  }

  @override
  Future<List<AdminSectionLecturerOption>> getLecturers() async =>
      throw StateError(
        'F11 must use getEligibleLecturers instead of getLecturers',
      );
}

Widget _wrapAdmin(Widget child, SectionManagementRepository repo, {Key? key}) =>
    MaterialApp(
      key: key,
      home: SectionManagementRepositoryScope(
        repository: repo,
        child: F01AuthScope(
          currentRole: F01Role.admin,
          authenticatedUser: const F01User(
            accountId: 1,
            role: F01Role.admin,
            status: 'active',
          ),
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
  testWidgets(
    'F11 Tạo nhiều lớp: kiểm tra giới hạn 1–50 & tiền tố <= 40, bắt buộc chọn giảng viên, hiển thị mã DRAFT thực tế từ Backend và hoàn thiện mở lớp',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeBatchDeptRepo()
        ..nextServerGeneratedCodes = ['CLC-04', 'CLC-05'];

      await tester.pumpWidget(
        _wrapAdmin(SectionManagementScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-add-batch')));
      await tester.pumpAndSettle();

      // Chọn môn học SOTE01
      await tester.tap(find.byKey(const ValueKey('f11-batch-pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kiểm thử phần mềm'));
      await tester.pumpAndSettle();

      // Kiểm tra giới hạn số lớp 0 và 51 bị chặn tại client, không gọi RPC
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-count-field')),
        '0',
      );
      await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
      await tester.pumpAndSettle();
      expect(repo.batchCalls, 0);
      expect(find.text('Số lớp cần tạo phải từ 1 đến 50.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-count-field')),
        '51',
      );
      await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
      await tester.pumpAndSettle();
      expect(repo.batchCalls, 0);
      expect(find.text('Số lớp cần tạo phải từ 1 đến 50.'), findsOneWidget);

      // Kiểm tra tiền tố > 40 ký tự bị chặn
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-count-field')),
        '2',
      );
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-prefix-field')),
        'P' * 41,
      );
      await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
      await tester.pumpAndSettle();
      expect(repo.batchCalls, 0);
      expect(find.text('Tiền tố mã lớp tối đa 40 ký tự.'), findsOneWidget);

      // Nhập hợp lệ 2 lớp, tiền tố ' clc '
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-prefix-field')),
        ' clc ',
      );
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-capacity-field')),
        '50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-min-field')),
        '15',
      );
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-reserved-field')),
        '5',
      );

      // Không còn lựa chọn phân công tự động; chưa chọn giảng viên thì bị chặn.
      expect(find.textContaining('tự động'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
      await tester.pumpAndSettle();
      expect(repo.batchCalls, 0);
      expect(
        find.text('Vui lòng chọn ít nhất một giảng viên cho các lớp cần tạo.'),
        findsOneWidget,
      );

      final lecturerTile = find.byKey(const ValueKey('f11-batch-lecturer-7'));
      await tester.scrollUntilVisible(
        lecturerTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(lecturerTile);
      await tester.pumpAndSettle();
      await tester.tap(lecturerTile);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
      await tester.pumpAndSettle();

      // Đã gọi createSectionsBatch đúng 1 lần, không gọi createSection đơn lẻ
      expect(repo.batchCalls, 1);
      expect(repo.createSingleCalls, 0);
      expect(repo.lastBatchInput!.count, 2);
      expect(repo.lastBatchInput!.lecturerIds, [7]);
      expect(repo.lastBatchInput!.capacity, 50);
      expect(repo.lastBatchInput!.minimumEnrollment, 15);
      expect(repo.lastBatchInput!.reservedSeats, 5);

      // Quay về danh sách: hiển thị đúng mã lớp thực tế Backend trả về (CLC-04, CLC-05), DRAFT, chưa có lịch học
      expect(
        find.byKey(const ValueKey('f11-batch-result-card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('f11-batch-created-code-CLC-04')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('f11-batch-created-code-CLC-05')),
        findsOneWidget,
      );
      expect(find.text('2 lớp'), findsOneWidget);
      expect(find.text('Nháp'), findsWidgets);
      expect(find.text('Chưa có lịch học'), findsWidgets);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Mở lớp DRAFT vừa tạo qua 'Hoàn thiện ›' -> thêm lịch bằng form sửa hiện có -> Mở lớp
      await tester.tap(
        find.byKey(const ValueKey('f11-batch-open-section-CLC-04')),
      );
      await tester.pumpAndSettle();

      // Thử mở lớp khi chưa có lịch -> Backend trả SECTION_INCOMPLETE
      final openAction = find.byKey(const ValueKey('f11-action-open'));
      await tester.scrollUntilVisible(
        openAction,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(openAction);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-confirm-accept')));
      await tester.pumpAndSettle();
      expect(
        find.text('Lớp học phần phải có ít nhất một lịch học trước khi mở.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Bấm Chỉnh sửa lớp -> thêm 1 buổi học -> Lưu -> Mở lớp thành công
      await tester.tap(find.byKey(const ValueKey('f11-detail-edit')));
      await tester.pumpAndSettle();

      final addSlot = find.byKey(const ValueKey('f11-add-slot'));
      await tester.scrollUntilVisible(
        addSlot,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(addSlot);
      await tester.pumpAndSettle();

      final room0 = find.byKey(const ValueKey('f11-slot-room-0'));
      await tester.scrollUntilVisible(
        room0,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(room0, 'A1-202');
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 1);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        openAction,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(openAction);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f11-confirm-accept')));
      await tester.pumpAndSettle();
      expect(repo.openCalls, 2);
      expect(find.text('Đã mở lớp học phần.'), findsOneWidget);
    },
  );

  testWidgets(
    'F11 Tạo 1 lớp & nhiều lớp với phân công thủ công nhiều giảng viên: giữ đúng thứ tự lựa chọn, chống double-submit và không báo thành công khi lỗi batch',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeBatchDeptRepo();

      await tester.pumpWidget(
        _wrapAdmin(SectionBatchFormScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();

      // Chọn môn SOTE01
      await tester.tap(find.byKey(const ValueKey('f11-batch-pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kiểm thử phần mềm'));
      await tester.pumpAndSettle();

      // Kiểm tra thứ tự ưu tiên từ Backend (GV-SE-B 0 lớp đứng trên GV-SE-A 2 lớp) và đầy đủ mã, tên, bộ môn, số lớp
      final tileB = find.byKey(const ValueKey('f11-batch-lecturer-12'));
      final tileA = find.byKey(const ValueKey('f11-batch-lecturer-7'));
      await tester.scrollUntilVisible(
        tileA,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(tileA);
      await tester.pumpAndSettle();

      final posB = tester.getTopLeft(tileB);
      final posA = tester.getTopLeft(tileA);
      expect(posB.dy, lessThan(posA.dy));
      expect(find.textContaining('Công nghệ phần mềm (CNPM)'), findsWidgets);
      expect(find.textContaining('0 lớp trong kỳ'), findsOneWidget);
      expect(find.textContaining('2 lớp trong kỳ'), findsOneWidget);

      // Cố tình chọn GV-SE-A (id 7) trước, rồi GV-SE-B (id 12) sau -> phải giữ thứ tự [7, 12]
      await tester.tap(tileA);
      await tester.pumpAndSettle();
      await tester.ensureVisible(tileB);
      await tester.pumpAndSettle();
      await tester.tap(tileB);
      await tester.pumpAndSettle();

      expect(
        find.text('1. Nguyễn Minh Đạo (GV11001)'),
        findsNothing,
      );
      expect(find.text('1. Nguyễn Minh Đạo (GV-SE-A)'), findsOneWidget);
      expect(find.text('2. Trần Thu Hà (GV-SE-B)'), findsOneWidget);

      // 1) Backend báo lỗi LECTURER_DEPARTMENT_MISMATCH -> hiển thị message tiếng Việt Backend trả về, không báo thành công
      const mismatchMsg =
          'Giảng viên GV-AI thuộc bộ môn Trí tuệ nhân tạo, không được dạy môn SOTE01 (bộ môn Công nghệ phần mềm).';
      repo.batchError = AppException(
        code: 'LECTURER_DEPARTMENT_MISMATCH',
        message: mismatchMsg,
      );
      await tester.enterText(
        find.byKey(const ValueKey('f11-batch-count-field')),
        '1',
      );
      await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
      await tester.pumpAndSettle();

      expect(repo.batchCalls, 1);
      expect(find.text(mismatchMsg), findsWidgets);
      expect(
        find.byKey(const ValueKey('f11-batch-result-card')),
        findsNothing,
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // 2) Chống gửi request trùng khi đang chờ response
      repo.batchError = null;
      repo.pendingBatch = Completer<List<AdminCourseSection>>();
      repo.nextServerGeneratedCodes = ['SOTE01-09'];

      final saveBtn = find.byKey(const ValueKey('f11-batch-save'));
      await tester.tap(saveBtn);
      await tester.pump();
      expect(repo.batchCalls, 2);
      expect(tester.widget<FilledButton>(saveBtn).onPressed, isNull);

      repo.pendingBatch!.complete([
        const AdminCourseSection(
          id: 350,
          sectionCode: 'SOTE01-09',
          courseId: 101,
          courseCode: 'SOTE01',
          courseName: 'Kiểm thử phần mềm',
          credits: 3,
          termId: 2,
          academicYear: '2026-2027',
          termName: 'HK1',
          teachingPhase: 1,
          lecturerId: 7,
          lecturerCode: 'GV-SE-A',
          lecturerName: 'Nguyễn Minh Đạo',
          capacity: 40,
          minimumEnrollment: 0,
          status: 'DRAFT',
          timetable: [],
        ),
      ]);
      repo.pendingBatch = null;
      await tester.pumpAndSettle();

      // Xác nhận tạo 1 lớp với đúng thứ tự lecturerIds [7, 12]
      expect(repo.lastBatchInput!.count, 1);
      expect(repo.lastBatchInput!.lecturerIds, [7, 12]);
      await tester.drag(find.byType(ListView).first, const Offset(0, 500));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('f11-batch-created-code-SOTE01-09')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'F11 Chọn giảng viên theo bộ môn: tải lại theo môn/học kỳ, danh sách rỗng, lỗi + retry và bỏ qua response giảng viên đến muộn',
    (tester) async {
      _setViewport(tester);
      final repo = _FakeBatchDeptRepo()..failLecturersFor.add((101, 2));

      await tester.pumpWidget(
        _wrapAdmin(SectionFormScreen(repository: repo), repo),
      );
      await tester.pumpAndSettle();

      // Chưa chọn môn -> chưa gọi getEligibleLecturers
      expect(repo.eligibleCalls, isEmpty);
      expect(
        find.byKey(const ValueKey('f11-lecturer-awaiting-course')),
        findsOneWidget,
      );

      // 1) Chọn môn SOTE01 (lỗi tạm thời) -> hiện lỗi + nút Thử lại
      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kiểm thử phần mềm'));
      await tester.pumpAndSettle();

      expect(repo.eligibleCalls, [(101, 2)]);
      expect(find.byKey(const ValueKey('f11-lecturers-error')), findsOneWidget);

      repo.failLecturersFor.remove((101, 2));
      await tester.tap(find.byKey(const ValueKey('f11-lecturers-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f11-lecturers-error')), findsNothing);
      expect(
        find.byKey(const ValueKey('f11-lecturer-dropdown')),
        findsOneWidget,
      );

      // 2) Đổi sang môn DS01 không có giảng viên phù hợp -> hiện trạng thái rỗng
      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Khoa học dữ liệu chuyên sâu'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f11-lecturers-empty')), findsOneWidget);

      // 3) Response đến muộn: chọn SOTE01 (pending chậm), rồi đổi nhanh sang MOPR01 -> response cũ không được ghi đè MOPR01
      final slowSote = Completer<List<AdminSectionLecturerOption>>();
      repo.pendingLecturers[(101, 2)] = slowSote;

      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kiểm thử phần mềm'));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('f11-lecturers-loading')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Lập trình di động'));
      await tester.pumpAndSettle();

      // Hoàn tất response cũ của SOTE01 (rỗng) -> không ảnh hưởng dropdown MOPR01
      slowSote.complete(const []);
      repo.pendingLecturers.remove((101, 2));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('f11-lecturers-empty')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('f11-lecturer-dropdown')));
      await tester.pumpAndSettle();
      expect(find.text('Lê Hoàng Nam (GV-AI-01)'), findsWidgets);
      await tester.tap(find.text('Lê Hoàng Nam (GV-AI-01)').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('1 lớp trong kỳ'), findsOneWidget);

      // 4) Đổi học kỳ HK1 (2) -> HK2 (9) (nơi MOPR01 cũng được mở) -> tự động tải lại getEligibleLecturers(103, 9) với tải mới (4 lớp trong kỳ)
      await tester.tap(find.byKey(const ValueKey('f11-term-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('HK2 · 2026-2027').last);
      await tester.pumpAndSettle();

      expect(repo.eligibleCalls.last, (103, 9));
      expect(find.textContaining('4 lớp trong kỳ'), findsOneWidget);
    },
  );

  testWidgets(
    'F11 Sửa lớp: bảo toàn giảng viên cũ ngoài danh sách đủ điều kiện khi sửa lịch/sĩ số, và áp dụng danh sách mới khi đổi giảng viên hoặc đổi môn',
    (tester) async {
      _setViewport(tester);
      final legacySection = const AdminCourseSection(
        id: 77,
        sectionCode: 'SOTE01-01',
        courseId: 101,
        courseCode: 'SOTE01',
        courseName: 'Kiểm thử phần mềm',
        credits: 3,
        termId: 2,
        academicYear: '2026-2027',
        termName: 'HK1',
        teachingPhase: 1,
        lecturerId: 99,
        lecturerCode: 'GV-LEGACY-99',
        lecturerName: 'Phạm Văn Cũ',
        capacity: 35,
        minimumEnrollment: 10,
        reservedSeats: 0,
        status: 'DRAFT',
        timetable: [
          AdminTimetableSlot(
            id: 1,
            dayOfWeek: 2,
            startPeriod: 1,
            endPeriod: 3,
            room: 'B1-101',
          ),
        ],
      );

      final repo = _FakeBatchDeptRepo()..rows = [legacySection];

      // 1) Mở form sửa lớp cũ: GV-LEGACY-99 không có trong getEligibleLecturers(101, 2) nhưng vẫn được giữ nguyên
      await tester.pumpWidget(
        _wrapAdmin(
          SectionFormScreen(repository: repo, sectionId: 77),
          repo,
          key: const ValueKey('legacy-edit-1'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Phạm Văn Cũ (GV-LEGACY-99)'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('f11-capacity-field')),
        '48',
      );
      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();

      expect(repo.updateCalls, 1);
      expect(repo.lastUpdated!.lecturerId, 99);
      expect(repo.lastUpdated!.capacity, 48);

      // 2) Khi Admin chủ động đổi giảng viên sang người hợp lệ (GV-SE-B), giảng viên cũ không hợp lệ bị loại khỏi danh sách chọn
      await tester.pumpWidget(
        _wrapAdmin(
          SectionFormScreen(repository: repo, sectionId: 77),
          repo,
          key: const ValueKey('legacy-edit-2'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-lecturer-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Trần Thu Hà (GV-SE-B)').last);
      await tester.pumpAndSettle();

      // Mở lại dropdown để kiểm tra GV-LEGACY-99 không còn trong danh sách lựa chọn
      await tester.tap(find.byKey(const ValueKey('f11-lecturer-dropdown')));
      await tester.pumpAndSettle();
      expect(find.text('Phạm Văn Cũ (GV-LEGACY-99)'), findsNothing);
      await tester.tap(find.text('Trần Thu Hà (GV-SE-B)').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 2);
      expect(repo.lastUpdated!.lecturerId, 12);

      // 3) Khôi phục lớp cũ với GV-LEGACY-99 và đổi sang môn mới MOPR01 -> xóa GV-LEGACY-99, buộc chọn giảng viên đủ điều kiện của MOPR01
      repo.rows = [legacySection];
      await tester.pumpWidget(
        _wrapAdmin(
          SectionFormScreen(repository: repo, sectionId: 77),
          repo,
          key: const ValueKey('legacy-edit-3'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-pick-course')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Lập trình di động'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('f11-form-save')));
      await tester.pumpAndSettle();
      expect(repo.updateCalls, 2);
      await tester.scrollUntilVisible(
        find.text('Vui lòng chọn giảng viên phụ trách.'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Vui lòng chọn giảng viên phụ trách.'), findsOneWidget);
    },
  );
}

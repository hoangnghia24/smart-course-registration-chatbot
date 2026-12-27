import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/course_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/serverpod_course_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/domain/admin_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/presentation/course_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/serverpod_section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_error_message.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_ui.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_term_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_section_plan_view.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_section_widgets.dart'
    hide sectionErrorMessage;
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/domain/lecturer_timetable_entry.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/domain/lecturer_timetable_week.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/presentation/lecturer_timetable_list.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_lecturer_formatter.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/domain/registration_plan_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/domain/timetable_week.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_timetable/presentation/timetable_list.dart';

Widget _wrapAdmin(Widget child) => F01AuthScope(
  isServerMode: false,
  currentRole: F01Role.admin,
  authenticatedUser: const F01User(
    accountId: 1,
    role: F01Role.admin,
    status: 'active',
  ),
  child: MaterialApp(home: child),
);

class _FakeCourseRepo implements CourseManagementRepository {
  AdminCourse? lastCreated;
  AdminCourse? lastUpdated;

  @override
  Future<AdminCourse> create(AdminCourse course) async {
    lastCreated = course;
    return course;
  }

  @override
  Future<AdminCourse> update(AdminCourse course) async {
    lastUpdated = course;
    return course;
  }

  @override
  Future<bool> deactivate(int courseId) async => true;

  @override
  Future<AdminCourse> getById(int courseId) => throw UnimplementedError();

  @override
  Future<List<AdminCourse>> getPage({
    required int page,
    int pageSize = 20,
    bool? isActive,
  }) async => const [];

  @override
  Future<List<AdminCourse>> search({
    required String query,
    int page = 1,
    int pageSize = 20,
    bool? isActive,
  }) async => const [];
}

class _FakeRoomSectionRepo extends SectionManagementRepository
    implements TermSectionPlanningRepository {
  _FakeRoomSectionRepo({
    this.rooms = const [],
    this.termCourses = const [],
    this.lecturers = const [],
    this.existingDetail,
    this.previewResult,
  });

  final List<AdminRoomOption> rooms;
  final List<AdminSectionCourseOption> termCourses;
  final List<AdminSectionLecturerOption> lecturers;
  AdminCourseSection? existingDetail;
  TermSectionPlanResult? previewResult;
  Object? saveError;
  AdminCourseSection? lastSaved;
  final List<(int, List<int>)> openSectionsCalls = [];
  final List<TermSectionDraftInput> validateCalls = [];
  final List<TermSectionDraftInput> createPlanCalls = [];

  @override
  bool get supportsLecturerCatalog => true;

  @override
  bool get supportsRoomCatalog => true;

  @override
  bool get supportsBulkOpen => true;

  @override
  bool get supportsTermSectionPlanning => previewResult != null;

  @override
  Future<List<AdminRoomOption>> getRooms() async => rooms;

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
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      termCourses;

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async => lecturers;

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) async =>
      existingDetail!;

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) async {
    if (saveError != null) throw saveError!;
    lastSaved = section;
    return section;
  }

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) async {
    if (saveError != null) throw saveError!;
    lastSaved = section;
    return section;
  }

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
  }) async => AdminSectionPage(
    items: existingDetail == null ? const [] : [existingDetail!],
    total: existingDetail == null ? 0 : 1,
    page: page,
    pageSize: pageSize,
  );

  @override
  Future<BulkStatusResult> openSections(
    int termId,
    List<int> sectionIds,
  ) async {
    openSectionsCalls.add((termId, List<int>.from(sectionIds)));
    return BulkStatusResult(opened: const ['SEC01'], skipped: const []);
  }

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
  Future<TermSectionPlanResult> previewTermSections(
    TermSectionPlanInput input,
  ) async => previewResult!;

  @override
  Future<TermSectionPlanResult> validateTermSections(
    TermSectionDraftInput draft,
  ) async {
    validateCalls.add(draft);
    return TermSectionPlanResult(
      committed: false,
      sections: draft.sections,
      createdSectionIds: const [],
      skippedPlanKeys: const [],
      incompleteSections: const [],
      lecturerWorkloads: const [],
      issues: const [],
    );
  }

  @override
  Future<DraftLecturerOptionsDto> getDraftLecturerOptions(
    TermSectionDraftInput draft,
    String planKey,
  ) async => DraftLecturerOptionsDto(
    planKey: planKey,
    scheduleKnown: true,
    options: const [],
    busyLecturers: const [],
  );

  @override
  Future<TermSectionPlanResult> createTermSections(
    TermSectionDraftInput draft,
  ) async {
    createPlanCalls.add(draft);
    return TermSectionPlanResult(
      committed: true,
      sections: draft.sections,
      createdSectionIds: const [777],
      skippedPlanKeys: const [],
      incompleteSections: const [],
      lecturerWorkloads: const [],
      issues: const [],
    );
  }
}

CourseSectionDto _sampleOnlineSectionDto() => CourseSectionDto(
  id: 88,
  sectionCode: 'MATH101_01',
  courseId: 102,
  courseCode: 'MATH101',
  courseName: 'Toán rời rạc',
  credits: 3,
  termId: 10,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 7,
  lecturerCode: 'GV001',
  lecturerName: 'Nguyễn Văn A',
  capacity: 50,
  minimumEnrollment: 10,
  reservedSeats: 0,
  currentEnrollment: 12,
  availableSeats: 38,
  autoAssignmentCapacity: 50,
  status: 'OPEN',
  deliveryMode: 'ONLINE',
  timetable: [
    TimetableSlotDto(
      id: 1,
      dayOfWeek: 2,
      startPeriod: 1,
      endPeriod: 3,
      room: '',
    ),
  ],
);

void main() {
  group('TASK 28.3 — F06 Course.onlineAllowed', () {
    test(
      'Repository map onlineAllowed hai chiều và bảo toàn null khi cập nhật',
      () async {
        CourseDto? capturedCreate;
        CourseDto? capturedUpdate;
        final repo = ServerpodCourseManagementRepository.fromRpc(
          getCoursesPage: (_, _, {isActive}) async => [
            CourseDto(
              id: 1,
              code: 'PHED110130',
              name: 'Giáo dục thể chất 1',
              credits: 1,
              isActive: true,
              onlineAllowed: false,
            ),
          ],
          searchCourses: (_, _, _, {isActive}) async => const [],
          getCourseById: (_) async => throw UnimplementedError(),
          createCourse: (dto) async {
            capturedCreate = dto;
            return dto;
          },
          updateCourse: (dto) async {
            capturedUpdate = dto;
            return dto;
          },
          deleteCourse: (_) async => true,
        );

        final list = await repo.getPage(page: 1);
        expect(list.single.onlineAllowed, isFalse);

        await repo.create(
          const AdminCourse(
            code: 'GDQP01',
            name: 'Giáo dục quốc phòng',
            credits: 2,
            onlineAllowed: false,
          ),
        );
        expect(capturedCreate?.onlineAllowed, isFalse);

        await repo.update(
          const AdminCourse(
            id: 1,
            code: 'PHED110130',
            name: 'GDTC 1',
            credits: 1,
            onlineAllowed: null,
          ),
        );
        expect(capturedUpdate?.onlineAllowed, isNull);
      },
    );

    testWidgets(
      'Form F06 tạo môn tích Không cho mở trực tuyến gửi onlineAllowed=false; sửa môn không chạm cờ bảo toàn giá trị cũ',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _FakeCourseRepo();
        await tester.pumpWidget(
          _wrapAdmin(
            Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => Navigator.of(ctx).push(
                  MaterialPageRoute(
                    builder: (_) => CourseFormScreen(repository: repo),
                  ),
                ),
                child: const Text('open-create'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open-create'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('f06-form-name')),
          'Bóng đá',
        );
        await tester.enterText(
          find.byKey(const ValueKey('f06-form-code')),
          'FOOT112330',
        );
        await tester.enterText(
          find.byKey(const ValueKey('f06-form-credits')),
          '1',
        );
        final checkbox = find.byKey(const ValueKey('f06-form-disallow-online'));
        await tester.scrollUntilVisible(
          checkbox,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(checkbox);
        await tester.pumpAndSettle();

        final saveBtn = find.byKey(const ValueKey('f06-form-save'));
        await tester.scrollUntilVisible(
          saveBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        expect(repo.lastCreated?.onlineAllowed, isFalse);

        // Chỉnh sửa môn với onlineAllowed = null và không chạm checkbox -> giữ nguyên null
        final editRepo = _FakeCourseRepo();
        await tester.pumpWidget(
          _wrapAdmin(
            Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => Navigator.of(ctx).push(
                  MaterialPageRoute(
                    builder: (_) => CourseFormScreen(
                      repository: editRepo,
                      course: const AdminCourse(
                        id: 9,
                        code: 'CS101',
                        name: 'Lập trình',
                        credits: 3,
                        onlineAllowed: null,
                      ),
                    ),
                  ),
                ),
                child: const Text('open-edit'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open-edit'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('f06-form-name')),
          'Lập trình cơ bản',
        );
        await tester.scrollUntilVisible(
          saveBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();
        expect(editRepo.lastUpdated?.onlineAllowed, isNull);
      },
    );
  });

  group('TASK 28.3 — F11 Rooms, deliveryMode, errors & bulk open guard', () {
    test(
      'Repository map getRooms, deliveryMode và gửi room rỗng khi ONLINE',
      () async {
        CourseSectionInput? sentInput;
        final repo = ServerpodSectionManagementRepository.fromRpc(
          getSections:
              ({
                int? termId,
                int? teachingPhase,
                int? courseId,
                int? lecturerId,
                String? status,
                String? query,
                required int page,
                required int pageSize,
              }) async => CourseSectionPageDto(
                items: const [],
                total: 0,
                page: page,
                pageSize: pageSize,
              ),
          getSectionDetails: (_) async => _sampleOnlineSectionDto(),
          createSection: (input) async {
            sentInput = input;
            return _sampleOnlineSectionDto();
          },
          updateSection: (input) async => _sampleOnlineSectionDto(),
          openSection: (_) async => _sampleOnlineSectionDto(),
          closeSection: (_) async => _sampleOnlineSectionDto(),
          cancelSection: (_, {reason}) async => _sampleOnlineSectionDto(),
          getTerms: () async => const [],
          getCoursesPage: (_, _) async => const [],
          searchCourses: (_, _, _) async => const [],
          getRooms: () async => [
            Room(id: 1, code: 'A3-305', building: 'Tòa A3', capacity: 60),
          ],
        );

        expect(repo.supportsRoomCatalog, isTrue);
        final rooms = await repo.getRooms();
        expect(rooms.single.code, 'A3-305');
        expect(rooms.single.label, 'A3-305 · Tòa A3 · 60 chỗ');

        final detail = await repo.getSectionDetails(88);
        expect(detail.isOnline, isTrue);

        await repo.createSection(
          const AdminCourseSection(
            sectionCode: 'MATH101_02',
            courseId: 102,
            courseCode: 'MATH101',
            courseName: 'Toán rời rạc',
            credits: 3,
            termId: 10,
            academicYear: '2026-2027',
            termName: 'HK1',
            teachingPhase: 1,
            lecturerId: 7,
            lecturerCode: 'GV001',
            capacity: 50,
            minimumEnrollment: 10,
            status: 'DRAFT',
            deliveryMode: 'ONLINE',
            timetable: [
              AdminTimetableSlot(
                dayOfWeek: 2,
                startPeriod: 1,
                endPeriod: 3,
                room: 'A3-305',
              ),
            ],
          ),
        );
        expect(sentInput?.deliveryMode, 'ONLINE');
        expect(sentInput?.timetable.single.room, '');
      },
    );

    test('Map đầy đủ mã lỗi phòng học, trực tuyến và R24/R25', () {
      for (final code in const [
        'ROOM_CONFLICT',
        'ROOM_NOT_AVAILABLE',
        'ROOM_CAPACITY_EXCEEDED',
        'ONLINE_NOT_ALLOWED',
        'SECTION_INCOMPLETE',
        'NO_ACTIVE_ROOM',
        'SECTION_NOT_OPENED',
        'PREVIOUS_GRADES_NOT_FINAL',
      ]) {
        final msg = sectionErrorMessage(AppException(code: code, message: ''));
        expect(msg, isNot(contains('Không thể xử lý yêu cầu lớp học phần')));
      }
    });

    testWidgets(
      'Form F11 chọn phòng từ API, cảnh báo phòng cũ không hợp lệ, khóa Trực tuyến khi canOpenOnline=false và ẩn phòng khi chọn Trực tuyến',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1500);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final repo = _FakeRoomSectionRepo(
          rooms: const [
            AdminRoomOption(
              id: 1,
              code: 'A3-305',
              building: 'Tòa A3',
              capacity: 60,
            ),
          ],
          termCourses: const [
            AdminSectionCourseOption(
              id: 101,
              code: 'PHED110130',
              name: 'GDTC',
              credits: 1,
              isActive: true,
              canOpenOnline: false,
            ),
            AdminSectionCourseOption(
              id: 102,
              code: 'MATH101',
              name: 'Toán rời rạc',
              credits: 3,
              isActive: true,
              canOpenOnline: true,
            ),
          ],
          lecturers: const [
            AdminSectionLecturerOption(
              id: 7,
              code: 'GV001',
              name: 'Nguyễn Văn A',
              matchesCourseDepartment: true,
            ),
          ],
          existingDetail: const AdminCourseSection(
            id: 55,
            sectionCode: 'PHED_01',
            courseId: 101,
            courseCode: 'PHED110130',
            courseName: 'GDTC',
            credits: 1,
            termId: 10,
            academicYear: '2026-2027',
            termName: 'HK1',
            teachingPhase: 1,
            lecturerId: 7,
            lecturerCode: 'GV001',
            lecturerName: 'Nguyễn Văn A',
            capacity: 40,
            minimumEnrollment: 10,
            status: 'DRAFT',
            deliveryMode: 'ONSITE',
            timetable: [
              AdminTimetableSlot(
                id: 1,
                dayOfWeek: 1,
                startPeriod: 1,
                endPeriod: 3,
                room: 'OLD-999',
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          _wrapAdmin(SectionFormScreen(repository: repo, sectionId: 55)),
        );
        await tester.pumpAndSettle();

        final listScroll = find.byType(Scrollable).first;
        // Phòng cũ OLD-999 được bảo toàn kèm cảnh báo
        final legacyWarn = find.byKey(
          const ValueKey('f11-slot-room-legacy-warning-0'),
        );
        await tester.scrollUntilVisible(
          legacyWarn,
          200,
          scrollable: listScroll,
        );
        expect(legacyWarn, findsOneWidget);

        // Môn canOpenOnline=false -> nút Trực tuyến bị khóa
        final onlineChip = find.byKey(const ValueKey('f11-delivery-online'));
        await tester.scrollUntilVisible(
          onlineChip,
          -200,
          scrollable: listScroll,
        );
        expect(tester.widget<ChoiceChip>(onlineChip).onSelected, isNull);

        // Mở form tạo mới với môn MATH101 (canOpenOnline=true) -> chọn Trực tuyến ẩn ô phòng & gửi room rỗng
        final createRepo = _FakeRoomSectionRepo(
          rooms: repo.rooms,
          termCourses: repo.termCourses,
          lecturers: repo.lecturers,
        );
        await tester.pumpWidget(
          _wrapAdmin(
            SectionFormScreen(
              repository: createRepo,
              initialTermId: 10,
              initialCourseId: 102,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scroll2 = find.byType(Scrollable).first;
        final roomDropdown = find.byKey(
          const ValueKey('f11-slot-room-dropdown-0'),
        );
        await tester.scrollUntilVisible(roomDropdown, 200, scrollable: scroll2);
        expect(roomDropdown, findsOneWidget);

        final onlineChip2 = find.byKey(const ValueKey('f11-delivery-online'));
        await tester.scrollUntilVisible(onlineChip2, -200, scrollable: scroll2);
        await tester.tap(onlineChip2);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f11-slot-room-dropdown-0')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('f11-delivery-online-note')),
          findsOneWidget,
        );

        // Mô phỏng lỗi ROOM_CONFLICT hiển thị ngay trong khung lịch
        createRepo.saveError = AppException(
          code: 'ROOM_CONFLICT',
          message: 'Trùng phòng A3-305 với lớp CS101_02.',
        );
        final codeField = find.byKey(const ValueKey('f11-code-field'));
        await tester.scrollUntilVisible(codeField, -200, scrollable: scroll2);
        await tester.enterText(codeField, 'MATH101_09');
        final lectDropdown = find.byKey(
          const ValueKey('f11-lecturer-dropdown'),
        );
        await tester.scrollUntilVisible(lectDropdown, 150, scrollable: scroll2);
        await tester.tap(lectDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('Nguyễn Văn A').last);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('f11-form-save')));
        await tester.pumpAndSettle();
        final roomErr = find.byKey(const ValueKey('f11-slot-room-error'));
        await tester.scrollUntilVisible(roomErr, 200, scrollable: scroll2);
        expect(find.textContaining('Trùng phòng A3-305'), findsWidgets);
      },
    );

    testWidgets(
      'Mở lớp hàng loạt: nút Mở lớp đã chọn bị khóa khi chưa chọn lớp nào; chỉ Mở tất cả nháp mới gửi [] sau xác nhận',
      (tester) async {
        final repo = _FakeRoomSectionRepo(
          existingDetail: const AdminCourseSection(
            id: 31,
            sectionCode: 'SEC_D1',
            courseId: 101,
            courseCode: 'CS101',
            courseName: 'Lập trình',
            credits: 3,
            termId: 10,
            academicYear: '2026-2027',
            termName: 'HK1',
            teachingPhase: 1,
            lecturerId: 7,
            lecturerCode: 'GV001',
            capacity: 40,
            minimumEnrollment: 10,
            status: 'DRAFT',
            timetable: [],
          ),
        );

        await tester.pumpWidget(
          _wrapAdmin(SectionManagementScreen(repository: repo, termId: 10)),
        );
        await tester.pumpAndSettle();

        final openSelectedBtn = find.byKey(
          const ValueKey('f11-bulk-open-selected'),
        );
        expect(tester.widget<FilledButton>(openSelectedBtn).onPressed, isNull);
        expect(repo.openSectionsCalls, isEmpty);

        await tester.tap(find.byKey(const ValueKey('f11-bulk-open-all')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f11-bulk-open-confirm')));
        await tester.pumpAndSettle();

        expect(repo.openSectionsCalls, hasLength(1));
        expect(repo.openSectionsCalls.single.$1, 10);
        expect(repo.openSectionsCalls.single.$2, isEmpty);
      },
    );
  });

  group('TASK 28.3 — F10 Chuyển lớp hết phòng sang trực tuyến', () {
    testWidgets(
      'Chỉ hiện nút Chuyển sang trực tuyến cho môn canOpenOnline=true, vô hiệu hóa validation cũ và yêu cầu validateTermSections trước khi tạo',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1500);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final secOnlineEligible = PlannedSectionDto(
          planKey: 'K_MATH',
          courseId: 102,
          courseCode: 'MATH101',
          courseName: 'Toán rời rạc',
          teachingPhase: 1,
          sessionPeriods: 3,
          sectionCode: 'MATH101_01',
          capacity: 50,
          minimumEnrollment: 10,
          reservedSeats: 0,
          deliveryMode: 'ONSITE',
          lecturerId: 7,
          lecturerCode: 'GV001',
          lecturerName: 'Nguyễn Văn A',
          lecturerSource: 'MANUAL',
          weeklyPeriods: 3,
          scheduleReasonCode: 'NO_FREE_ROOM',
          timetable: [
            TimetableSlotDto(
              dayOfWeek: 1,
              startPeriod: 1,
              endPeriod: 3,
              room: '',
            ),
          ],
        );
        final secOnsiteOnly = PlannedSectionDto(
          planKey: 'K_PHED',
          courseId: 101,
          courseCode: 'PHED110130',
          courseName: 'GDTC',
          teachingPhase: 1,
          sessionPeriods: 3,
          sectionCode: 'PHED_01',
          capacity: 50,
          minimumEnrollment: 10,
          reservedSeats: 0,
          deliveryMode: 'ONSITE',
          lecturerId: 7,
          lecturerCode: 'GV001',
          lecturerName: 'Nguyễn Văn A',
          lecturerSource: 'MANUAL',
          weeklyPeriods: 3,
          scheduleReasonCode: 'NO_FREE_ROOM',
          timetable: [
            TimetableSlotDto(
              dayOfWeek: 2,
              startPeriod: 1,
              endPeriod: 3,
              room: '',
            ),
          ],
        );

        final repo = _FakeRoomSectionRepo(
          previewResult: TermSectionPlanResult(
            committed: false,
            sections: [secOnlineEligible, secOnsiteOnly],
            createdSectionIds: const [],
            skippedPlanKeys: const [],
            incompleteSections: const [],
            lecturerWorkloads: const [],
            issues: const [],
          ),
        );

        await tester.pumpWidget(
          _wrapAdmin(
            Scaffold(
              body: TermSectionPlanView(
                termId: 10,
                termCourses: const [
                  AdminTermCourse(
                    courseId: 101,
                    code: 'PHED110130',
                    name: 'GDTC',
                    credits: 1,
                    hasSections: false,
                    canOpenOnline: false,
                  ),
                  AdminTermCourse(
                    courseId: 102,
                    code: 'MATH101',
                    name: 'Toán rời rạc',
                    credits: 3,
                    hasSections: false,
                    canOpenOnline: true,
                  ),
                ],
                sectionRepository: repo,
                planningRepository: repo,
                suggestion: TermOfferingSuggestionDto(
                  termId: 10,
                  items: [
                    TermOfferingItemDto(
                      courseId: 101,
                      code: 'PHED110130',
                      name: 'GDTC',
                      credits: 1,
                      teachingPhase: 1,
                      phaseConflict: false,
                      phaseOptions: const [],
                      expectedStudents: 50,
                      cohorts: const [],
                      alreadyOffered: false,
                      existingSectionCount: 0,
                      existingSectionCountPhase1: 0,
                      existingSectionCountPhase2: 0,
                      suggestedSessionPeriods: 3,
                      canOpenOnline: false,
                    ),
                    TermOfferingItemDto(
                      courseId: 102,
                      code: 'MATH101',
                      name: 'Toán rời rạc',
                      credits: 3,
                      teachingPhase: 1,
                      phaseConflict: false,
                      phaseOptions: const [],
                      expectedStudents: 50,
                      cohorts: const [],
                      alreadyOffered: false,
                      existingSectionCount: 0,
                      existingSectionCountPhase1: 0,
                      existingSectionCountPhase2: 0,
                      suggestedSessionPeriods: 3,
                      canOpenOnline: true,
                    ),
                  ],
                  unresolvedCohorts: const [],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scroll = find.byType(Scrollable).first;
        await tester.enterText(
          find.byKey(const ValueKey('f10-step3-bulk-capacity')),
          '50',
        );
        await tester.tap(
          find.byKey(const ValueKey('f10-step3-plan-apply-all')),
        );
        await tester.pumpAndSettle();

        final previewBtn = find.byKey(
          const ValueKey('f10-step3-plan-preview-btn'),
        );
        await tester.scrollUntilVisible(previewBtn, 200, scrollable: scroll);
        await tester.tap(previewBtn);
        await tester.pumpAndSettle();

        // K_MATH có nút chuyển trực tuyến, K_PHED không có
        final switchMath = find.byKey(
          const ValueKey('f10-step3-switch-online-K_MATH'),
        );
        await tester.scrollUntilVisible(switchMath, 250, scrollable: scroll);
        expect(switchMath, findsOneWidget);
        expect(
          find.byKey(const ValueKey('f10-step3-switch-online-K_PHED')),
          findsNothing,
        );

        await tester.tap(switchMath);
        await tester.pumpAndSettle();

        // Đã sửa bản nháp -> nút Xác nhận tạo lớp bị khóa cho đến khi kiểm tra lại
        final createBtn = find.byKey(
          const ValueKey('f10-step3-create-sections'),
        );
        await tester.scrollUntilVisible(createBtn, -250, scrollable: scroll);
        expect(tester.widget<FilledButton>(createBtn).onPressed, isNull);

        await tester.tap(
          find.byKey(const ValueKey('f10-step3-validate-draft')),
        );
        await tester.pumpAndSettle();
        expect(repo.validateCalls, hasLength(1));
        expect(
          repo.validateCalls.single.sections
              .firstWhere((s) => s.planKey == 'K_MATH')
              .deliveryMode,
          'ONLINE',
        );
        expect(tester.widget<FilledButton>(createBtn).onPressed, isNotNull);
      },
    );
  });

  group('TASK 28.3 — Hiển thị Trực tuyến trên các màn hình liên quan', () {
    test(
      'Admin F11, Course Lookup và Student Registration hiển thị Trực tuyến thay cho phòng trống',
      () {
        final dto = _sampleOnlineSectionDto();
        final slot = dto.timetable.single;

        expect(
          SectionUi.slotLine(
            const AdminTimetableSlot(
              dayOfWeek: 2,
              startPeriod: 1,
              endPeriod: 3,
              room: '',
            ),
            isOnline: true,
          ),
          contains('Trực tuyến'),
        );
        expect(sectionSchedule(slot, isOnline: true), contains('Trực tuyến'));
        expect(
          formatRegistrationSchedule(slot, isOnline: true),
          contains('Trực tuyến'),
        );
        expect(formatCompactSectionSchedule(dto), contains('Trực tuyến'));
      },
    );

    testWidgets(
      'Student Timetable và Lecturer Timetable hiển thị Trực tuyến cho lớp ONLINE',
      (tester) async {
        final dto = _sampleOnlineSectionDto();
        final date = DateTime(2026, 9, 8);
        final studentMeeting = TimetableMeeting(
          section: dto,
          slot: dto.timetable.single,
          date: date,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: TimetableList(meetings: [studentMeeting]),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Trực tuyến'), findsOneWidget);
        expect(find.textContaining('Phòng'), findsNothing);

        final lecturerEntry = LecturerTimetableEntry.fromDto(dto);
        expect(lecturerEntry.isOnline, isTrue);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: LecturerTimetableList(
                  meetings: [
                    LecturerMeeting(
                      date,
                      lecturerEntry,
                      lecturerEntry.slots.single,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Trực tuyến'), findsOneWidget);
        expect(find.textContaining('Phòng'), findsNothing);
      },
    );
  });
}

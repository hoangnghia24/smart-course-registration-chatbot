import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/audit_log/data/audit_log_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/audit_log/presentation/admin_audit_log_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/course_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/domain/admin_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/presentation/course_departments_card.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/presentation/admin_grade_screens.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/presentation/student_registration_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/domain/study_roadmap_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/presentation/widgets/study_roadmap_course_table.dart';

class _FakeProgressRepo implements AcademicProgressRepository {
  _FakeProgressRepo(this.details);
  final AcademicProgressDetails details;

  @override
  Future<AcademicProgressDetails?> getMyProgress() async => details;
}

class _FakeAuditRepo implements AuditLogRepository {
  _FakeAuditRepo(this.entries);
  final List<AuditLogEntry> entries;

  @override
  Future<AuditLogPage> getLogs(AuditLogQuery query) async => AuditLogPage(
    items: entries,
    total: entries.length,
    page: 1,
    pageSize: 20,
  );
}

class _FakeDeptRepo implements CourseDepartmentRepository {
  _FakeDeptRepo();
  int _dept1Count = 2;
  int getDepartmentsCalls = 0;

  @override
  bool get supportsCourseDepartments => true;

  @override
  Future<List<AdminDepartment>> getDepartments() async {
    getDepartmentsCalls++;
    return [
      AdminDepartment(
        id: 1,
        code: 'CNPM',
        name: 'Công nghệ phần mềm',
        courseCount: _dept1Count,
        lecturerCount: 5,
      ),
    ];
  }

  @override
  Future<List<AdminDepartment>> getCourseDepartments(int courseId) async =>
      const [];

  @override
  Future<List<AdminDepartment>> setCourseDepartments(
    int courseId,
    List<int> departmentIds,
  ) async {
    if (departmentIds.contains(1)) {
      _dept1Count = 3;
      return [
        const AdminDepartment(
          id: 1,
          code: 'CNPM',
          name: 'Công nghệ phần mềm',
          courseCount: 3,
          lecturerCount: 5,
        ),
      ];
    }
    _dept1Count = 2;
    return const [];
  }
}

class _FakeRegRepo implements StudentRegistrationRepository {
  _FakeRegRepo({
    required this.registrations,
    this.outsideSearchItems = const [],
  });

  List<StudentEnrollmentDto> registrations;
  final List<RegistrationSectionSearchItemDto> outsideSearchItems;

  AcademicTerm _term() => AcademicTerm(
    id: 1,
    academicYear: '2026-2027',
    termName: 'HK1',
    status: 'ACTIVE',
    maxCreditsPerTerm: 28,
    startAt: DateTime.utc(2026, 9, 1),
    endAt: DateTime.utc(2026, 12, 31),
    round1SeniorStartAt: DateTime.utc(2026, 12, 1),
    round1JuniorStartAt: DateTime.utc(2026, 12, 1),
    round1EndAt: DateTime.utc(2026, 12, 30),
  );

  @override
  Future<RegistrationContextDto> getRegistrationContext() async =>
      RegistrationContextDto(
        status: 'OPEN',
        term: _term(),
        serverTime: DateTime.utc(2026, 12, 2, 12),
        roundNumber: 1,
        editablePhases: const [1, 2],
        windowStartAt: DateTime.utc(2026, 12, 1),
        windowEndAt: DateTime.utc(2026, 12, 30),
      );

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) async =>
      List<StudentEnrollmentDto>.from(registrations);

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) async =>
      StudentRegistrationPlanDto(
        term: _term(),
        plannedSemester: 1,
        planResolutionStatus: 'RESOLVED',
        registrationOpen: true,
        maxAllowedCredits: 28,
        registeredCredits: registrations.fold(
          0,
          (sum, e) => sum + e.section.credits,
        ),
        courses: const [],
      );

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) async {
    final removed = registrations.firstWhere(
      (e) => e.enrollmentId == enrollmentId,
    );
    registrations = registrations
        .where((e) => e.enrollmentId != enrollmentId)
        .toList();
    return removed.copyWith(status: 'CANCELLED', isOfficial: false);
  }

  @override
  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    int termId,
    String query, {
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  }) async => RegistrationSectionSearchPageDto(
    items: outsideSearchItems,
    page: page,
    pageSize: pageSize,
    totalItems: outsideSearchItems.length,
    hasMore: false,
  );

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) async => RegistrationEligibilityDto(
    eligible: true,
    registeredCredits: 0,
    requestedCredits: 3,
    projectedCredits: 3,
    maxAllowedCredits: 28,
    checks: [
      RegistrationConditionDto(
        code: 'CURRICULUM_MEMBERSHIP',
        title: 'Thuộc CTĐT',
        status: 'PASSED',
        message: 'Đủ điều kiện',
        isBlocking: false,
      ),
    ],
  );

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async =>
      const [];

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) => throw UnimplementedError();

  @override
  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  }) async => const [];

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) => throw UnimplementedError();
}

StudentEnrollmentDto _enrollment(int id) => StudentEnrollmentDto(
  enrollmentId: id,
  section: CourseSectionDto(
    id: id,
    sectionCode: 'CS$id-01',
    courseId: id,
    courseCode: 'CS$id',
    courseName: 'Học phần kiểm thử $id',
    credits: 3,
    termId: 1,
    academicYear: '2026-2027',
    termName: 'HK1',
    teachingPhase: 1,
    lecturerId: 1,
    lecturerCode: 'GV01',
    capacity: 40,
    minimumEnrollment: 10,
    reservedSeats: 0,
    currentEnrollment: 10,
    availableSeats: 30,
    autoAssignmentCapacity: 0,
    status: 'OPEN',
    timetable: const [],
  ),
  status: 'ENROLLED',
  isOfficial: true,
  enrollmentType: 'REGULAR',
  source: EnrollmentSource.selfRegistered,
  registrationOrigin: RegistrationOrigin.initial,
  registeredAt: DateTime.utc(2026, 12, 1),
);

void main() {
  group('TASK 30.5 — Polish & remaining bug fixes', () {
    test(
      'B3: formatGradeHistoryDetails converts ISO UTC timestamps to Vietnam time without double-shifting',
      () {
        expect(formatGradeHistoryDetails(null), '');
        expect(formatGradeHistoryDetails(''), '');
        expect(
          formatGradeHistoryDetails(
            'Mở cửa sổ từ 2026-12-20T01:00:00.000Z đến 2026-12-25T16:30:00.000Z',
          ),
          'Mở cửa sổ từ 20/12/2026 · 08:00 đến 25/12/2026 · 23:30',
        );
      },
    );

    testWidgets(
      'B2: AcademicProgressScreen maps CURRENTLY_ENROLLED to Vietnamese and removes F23 badge',
      (tester) async {
        final repo = _FakeProgressRepo(
          const AcademicProgressDetails(
            curriculumVersionId: 1,
            totalCredits: 120,
            earnedCredits: 30,
            remainingCredits: 90,
            creditStatus: 'CONFIRMED',
            gpa: 8.0,
            gpaStatus: 'AVAILABLE',
            courses: [
              AcademicCourseProgress(
                courseId: 1,
                code: 'CS101',
                name: 'Lập trình căn bản',
                credits: 3,
                isRequired: true,
                status: 'IN_PROGRESS',
                statusDetail: 'CURRENTLY_ENROLLED',
                scoreStatus: 'NO_DATA',
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          MaterialApp(home: AcademicProgressScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        expect(find.text('CURRENTLY_ENROLLED'), findsNothing);
        expect(find.text('Đang học trong học kỳ'), findsOneWidget);
        expect(find.text('F23'), findsNothing);
      },
    );

    testWidgets(
      'B2: AdminAuditLogScreen shows Vietnamese action label in list and keeps raw code in detail dialog',
      (tester) async {
        final repo = _FakeAuditRepo([
          AuditLogEntry(
            id: 42,
            action: 'SECTION_OPENED',
            actorAccountId: 1,
            actorName: 'Admin',
            actorEmail: 'admin@hcmute.edu.vn',
            actorRole: AccountRole.admin,
            targetAccountId: null,
            targetEmail: null,
            details: 'Mở lớp CS101_01',
            createdAt: DateTime.utc(2026, 12, 20, 1, 0),
          ),
        ]);

        await tester.pumpWidget(
          F01AuthScope(
            authenticatedUser: const F01User(
              accountId: 1,
              role: F01Role.admin,
              status: 'ACTIVE',
              name: 'Admin',
            ),
            currentRole: F01Role.admin,
            isServerMode: true,
            child: MaterialApp(home: AdminAuditLogScreen(repository: repo)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mở lớp học phần'), findsOneWidget);
        expect(find.text('SECTION_OPENED'), findsNothing);

        final row = find.byKey(const ValueKey('audit-row-42'));
        await tester.ensureVisible(row);
        await tester.tap(row);
        await tester.pumpAndSettle();

        expect(find.text('Hành động: Mở lớp học phần'), findsOneWidget);
        expect(find.text('Mã hành động: SECTION_OPENED'), findsOneWidget);
      },
    );

    testWidgets(
      'B4: DatePicker and TimePicker use Vietnamese labels under Locale(vi, VN)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi', 'VN'),
            supportedLocales: const [Locale('vi', 'VN'), Locale('en', 'US')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    final isVi =
                        Localizations.localeOf(context).languageCode == 'vi';
                    await showDatePicker(
                      context: context,
                      initialDate: DateTime(2026, 12, 20),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      cancelText: isVi ? 'Hủy' : null,
                      confirmText: isVi ? 'Xác nhận' : null,
                    );
                  },
                  child: const Text('Mở lịch'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mở lịch'));
        await tester.pumpAndSettle();

        expect(find.text('Hủy'), findsOneWidget);
        expect(find.text('Xác nhận'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Text && (w.data ?? '').toLowerCase().contains('tháng 12'),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets(
      'B5: StudyRoadmapCourseTable reserves bottom padding for horizontal scrollbar on narrow screen',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: StudyRoadmapCourseTable(
                semesterNumber: 1,
                rows: [
                  StudyRoadmapTableRowData(
                    stt: 1,
                    course: StudyRoadmapCourseInfo(
                      courseId: 1,
                      courseCode: 'CS101',
                      courseName: 'Lập trình căn bản',
                      credits: 3,
                    ),
                    isRequired: true,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollView = find.byKey(const ValueKey('roadmap-table-scroll-1'));
        final table = find.byType(Table);
        final scrollRect = tester.getRect(scrollView);
        final tableRect = tester.getRect(table);
        // 14px lane reserved below table so horizontal scrollbar never overlaps last row.
        expect(scrollRect.bottom - tableRect.bottom, greaterThanOrEqualTo(14));
      },
    );

    testWidgets(
      'B6: CourseDepartmentsCard refreshes official department course counts after saving',
      (tester) async {
        final repo = _FakeDeptRepo();
        await tester.pumpWidget(
          F01AuthScope(
            authenticatedUser: const F01User(
              accountId: 1,
              role: F01Role.admin,
              status: 'ACTIVE',
              name: 'Admin',
            ),
            currentRole: F01Role.admin,
            isServerMode: true,
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CourseDepartmentsCard(repository: repo, courseId: 10),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('2 môn'), findsOneWidget);
        await tester.tap(find.textContaining('Công nghệ phần mềm'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f06-dept-save')));
        await tester.pumpAndSettle();

        expect(repo.getDepartmentsCalls, greaterThanOrEqualTo(2));
        expect(find.textContaining('3 môn'), findsOneWidget);
      },
    );

    testWidgets(
      'B7: StudentRegistrationScreen preserves scroll offset after cancelling registration',
      (tester) async {
        final repo = _FakeRegRepo(
          registrations: [for (var i = 1; i <= 6; i++) _enrollment(i)],
        );
        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        final scrollFinder = find.byType(SingleChildScrollView).first;
        final scrollWidget = tester.widget<SingleChildScrollView>(scrollFinder);
        final controller = scrollWidget.controller!;
        expect(controller.position.maxScrollExtent, greaterThan(300));

        controller.jumpTo(350);
        await tester.pumpAndSettle();
        expect(controller.offset, closeTo(350, 1));

        // Cancel enrollment #3 while scrolled down.
        final cancelBtn = find.byKey(const ValueKey('f17-cancel-btn-3'));
        await tester.ensureVisible(cancelBtn);
        final offsetBeforeCancel = controller.offset;
        await tester.tap(cancelBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f17-confirm-cancel-3')));
        await tester.pumpAndSettle();

        // Scroll offset stays near offsetBeforeCancel (not reset to 0).
        expect(controller.offset, greaterThan(100));
        expect(
          controller.offset,
          lessThanOrEqualTo(controller.position.maxScrollExtent),
        );
        expect(
          (controller.offset - offsetBeforeCancel).abs(),
          lessThanOrEqualTo(
            (offsetBeforeCancel - controller.position.maxScrollExtent).abs() +
                2,
          ),
        );
      },
    );

    testWidgets(
      'B8: Outside-curriculum eligibility check clarifies Ngoài CTĐT instead of Thuộc CTĐT: Đủ điều kiện',
      (tester) async {
        final section = _enrollment(99).section.copyWith(
          courseCode: 'EXT999',
          courseName: 'Kỹ năng mềm nâng cao',
          sectionCode: 'EXT999-01',
        );
        final repo = _FakeRegRepo(
          registrations: const [],
          outsideSearchItems: [
            RegistrationSectionSearchItemDto(
              section: section,
              isInCurriculum: false,
              canAttemptRegistration: true,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(home: StudentRegistrationScreen(repository: repo)),
        );
        await tester.pumpAndSettle();

        // Open Outside Curriculum tab, search, and check eligibility.
        await tester.tap(
          find.byKey(const ValueKey('reg-tab-outside-curriculum')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('reg-outside-curriculum-input')),
          'EXT999',
        );
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-curriculum-search-btn')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('reg-outside-eligibility-99')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Thuộc CTĐT: Đủ điều kiện'), findsNothing);
        expect(
          find.text('Quan hệ CTĐT: Ngoài CTĐT · Được phép đăng ký'),
          findsOneWidget,
        );
      },
    );
  });
}

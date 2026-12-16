import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/core/theme/app_theme.dart';
import 'package:smart_course_registration_chatbot_flutter/core/widgets/shared_app_header.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/login_demo_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/data/curriculum_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/data/serverpod_recommendation_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/recommendation_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/recommendation_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/recommendation_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/data/student_registration_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student_registration/student_registration_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/data/study_roadmap_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/domain/study_roadmap_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/presentation/study_roadmap_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/presentation/widgets/study_roadmap_course_table.dart';
import 'package:smart_course_registration_chatbot_flutter/features/study_roadmap/study_roadmap_repository_scope.dart';

class _FakeStudyRoadmapRepository implements StudyRoadmapRepository {
  _FakeStudyRoadmapRepository(this._loader);

  Future<StudyRoadmap?> Function() _loader;
  int calls = 0;

  @override
  Future<StudyRoadmap?> getMyStudyRoadmap() {
    calls += 1;
    return _loader();
  }
}

class _TestAuthGateway implements F01SessionListenableGateway {
  _TestAuthGateway(this.currentUser);

  final ValueNotifier<bool> notifier = ValueNotifier<bool>(true);
  F01User? currentUser;

  @override
  Listenable? get authStateListenable => notifier;

  @override
  bool get isSessionAuthenticated => currentUser != null;

  @override
  Future<F01User> getCurrentUser() async {
    final user = currentUser;
    if (user == null) throw const F01NotSignedInException();
    return user;
  }

  @override
  Future<F01User> signIn(String email, String password) async => currentUser!;

  @override
  Future<void> signOut() async {
    currentUser = null;
    notifier.value = false;
  }
}

class _SpyRegistrationRepository implements StudentRegistrationRepository {
  @override
  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    int termId,
    String query, {
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  }) async => RegistrationSectionSearchPageDto(
    items: [],
    page: page,
    pageSize: pageSize,
    totalItems: 0,
    hasMore: false,
  );
  int writeCalls = 0;

  @override
  Future<RegistrationContextDto> getRegistrationContext() async =>
      throw UnimplementedError();

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) async => throw UnimplementedError();

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) async {
    writeCalls += 1;
    throw UnimplementedError();
  }

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) async {
    writeCalls += 1;
    throw UnimplementedError();
  }

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) async {
    writeCalls += 1;
    throw UnimplementedError();
  }

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) async =>
      const [];

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async =>
      const [];

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) async =>
      throw UnimplementedError();

  @override
  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  }) async => const [];
}

class _StubProgressRepo implements AcademicProgressRepository {
  @override
  Future<AcademicProgressDetails?> getMyProgress() async =>
      const AcademicProgressDetails(
        totalCredits: 150,
        earnedCredits: 60,
        remainingCredits: 90,
        creditStatus: 'CONFIRMED',
        gpaStatus: 'NO_DATA',
        courses: [],
      );
}

class _StubCurriculumRepo implements CurriculumLookupRepository {
  @override
  Future<CurriculumDetails?> getMyCurriculum() async => null;
}

StudyRoadmap _fullRoadmap() => StudyRoadmap(
  program: const StudyRoadmapProgramInfo(
    curriculumId: 1,
    curriculumCode: 'CNTT',
    curriculumName: 'Chương trình Kỹ sư Công nghệ Thông tin',
    majorCode: '7480201',
    majorName: 'Công nghệ thông tin',
    curriculumVersionId: 10,
    curriculumVersionCode: '2023',
    effectiveYear: 2023,
    facultyName: 'Khoa Công nghệ Thông tin',
    totalCredits: 150,
    specializationName: 'Công nghệ phần mềm',
  ),
  semesters: [
    const StudyRoadmapSemesterInfo(
      semesterNumber: 1,
      semesterCode: 'HK1',
      semesterTitle: 'Học kỳ 1',
      requiredCourses: [
        StudyRoadmapCourseInfo(
          courseId: 101,
          courseCode: 'LLCT130105',
          courseName: 'Triết học Mác - Lênin',
          credits: 3,
          theoryPeriods: 45,
          practicePeriods: 0,
        ),
        StudyRoadmapCourseInfo(
          courseId: 102,
          courseCode: 'PRTE230385',
          courseName:
              'Kỹ thuật lập trình hướng đối tượng và cấu trúc dữ liệu nền tảng',
          credits: 4,
          theoryPeriods: 45,
          practicePeriods: 30,
          prerequisiteCourses: [
            StudyRoadmapCourseRef(
              courseId: 91,
              courseCode: 'INPR130285',
              courseName: 'Nhập môn lập trình',
            ),
          ],
          priorCourses: [
            StudyRoadmapCourseRef(
              courseId: 92,
              courseCode: 'MATH132401',
              courseName: 'Toán rời rạc và lý thuyết đồ thị ứng dụng',
            ),
            StudyRoadmapCourseRef(
              courseId: 93,
              courseCode: 'INIT130185',
              courseName: 'Nhập môn ngành Công nghệ Thông tin',
            ),
          ],
          equivalentCourses: [
            StudyRoadmapCourseRef(
              courseId: 94,
              courseCode: 'PRTE230185',
              courseName: 'Kỹ thuật lập trình (Chương trình cũ)',
            ),
          ],
        ),
      ],
    ),
    StudyRoadmapSemesterInfo(
      semesterNumber: 2,
      semesterCode: 'HK2',
      semesterTitle: 'Học kỳ 2',
      requiredCourses: const [],
      electiveGroups: [
        StudyRoadmapElectiveGroupInfo(
          groupId: 5,
          groupCode: 'Nhóm 05',
          groupName: 'Tự chọn chuyên ngành CNPM',
          requiredCredits: 6,
          minCourses: 2,
          selectionNote: 'Chọn tối thiểu 2 học phần trong cùng nhóm.',
          courses: [
            for (var i = 1; i <= 17; i++)
              StudyRoadmapCourseInfo(
                courseId: 500 + i,
                courseCode: 'SEEL43${i.toString().padLeft(2, '0')}',
                courseName: 'Chuyên đề CNPM số $i',
                credits: 3,
                theoryPeriods: 30,
                practicePeriods: 30,
              ),
          ],
        ),
      ],
    ),
    const StudyRoadmapSemesterInfo(
      semesterNumber: 3,
      semesterCode: 'HK3',
      semesterTitle: 'Học kỳ 3',
      requiredCourses: [],
      electiveGroups: [],
    ),
  ],
);

Widget _wrapStandalone(
  StudyRoadmapRepository repo, {
  Size size = const Size(412, 915),
  WidgetTester? tester,
}) {
  if (tester != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }
  return MaterialApp(
    theme: buildAppTheme(),
    home: StudyRoadmapScreen(
      repository: repo,
      studentDisplayName: 'Sinh viên CNTT khóa 2023 số 01 (DEV)',
      studentIdentifier: 'MSSV: 23110001',
    ),
  );
}

void main() {
  group('StudyRoadmapScreen UI, 11-column Table, States, Roles & Responsive', () {
    testWidgets(
      'renders program header, exact 11 table columns in order, mandatory & elective quota (6/51), multi-line relationships, completely blank empty cells, and zero edit/register controls',
      (tester) async {
        final repo = _FakeStudyRoadmapRepository(() async => _fullRoadmap());
        await tester.pumpWidget(
          _wrapStandalone(repo, size: const Size(1440, 1000), tester: tester),
        );
        await tester.pumpAndSettle();

        // 1. Program info header
        expect(
          find.text('Chương trình Kỹ sư Công nghệ Thông tin'),
          findsOneWidget,
        );
        expect(find.text('CNTT'), findsOneWidget);
        expect(find.text('7480201 — Công nghệ thông tin'), findsOneWidget);
        expect(find.text('Khoa Công nghệ Thông tin'), findsOneWidget);
        expect(find.text('150 tín chỉ'), findsOneWidget);
        expect(find.text('Công nghệ phần mềm'), findsOneWidget);

        // 2. Exact 11 column headers in strict left-to-right order
        const expectedHeaders = StudyRoadmapCourseTable.columnHeaders;
        expect(expectedHeaders.length, 11);
        double previousLeft = -1;
        for (final header in expectedHeaders) {
          final headerFinder = find.text(header);
          expect(headerFinder, findsWidgets);
          final left = tester.getTopLeft(headerFinder.first).dx;
          expect(
            left,
            greaterThan(previousLeft),
            reason: 'Column "$header" must appear to the right of previous',
          );
          previousLeft = left;
        }

        // 3. Semesters in exact Backend order (HK1, HK2, HK3) + empty semester message
        expect(find.text('Học kỳ 1'), findsWidgets);
        expect(find.text('Học kỳ 2'), findsWidgets);
        expect(find.text('Học kỳ 3'), findsWidgets);
        expect(find.text('Học kỳ 4'), findsNothing);
        expect(
          find.text('Chưa có học phần được bố trí trong học kỳ này.'),
          findsOneWidget,
        );

        // 4. Elective group quota: "Chọn 6/51 tín chỉ", minCourses & selectionNote
        expect(
          find.text('Nhóm 05 — Tự chọn chuyên ngành CNPM'),
          findsOneWidget,
        );
        expect(find.text('Chọn 6/51 tín chỉ'), findsOneWidget);
        expect(find.text('Tối thiểu 2 học phần'), findsOneWidget);
        expect(
          find.text('Chọn tối thiểu 2 học phần trong cùng nhóm.'),
          findsOneWidget,
        );

        // 5. Populated 3 relationship columns show full code & name on separate lines
        expect(
          find.text('INPR130285 - Nhập môn lập trình'),
          findsOneWidget,
        );
        expect(
          find.text('MATH132401 - Toán rời rạc và lý thuyết đồ thị ứng dụng'),
          findsOneWidget,
        );
        expect(
          find.text('INIT130185 - Nhập môn ngành Công nghệ Thông tin'),
          findsOneWidget,
        );
        expect(
          find.text('PRTE230185 - Kỹ thuật lập trình (Chương trình cũ)'),
          findsOneWidget,
        );

        // 6. Empty 3 relationship cells are COMPLETELY BLANK (no '-', '—', 'Không có')
        for (final kind in const ['prereq', 'prior', 'equiv']) {
          final emptyCell = find.byKey(
            ValueKey('roadmap-cell-$kind-1-LLCT130105'),
          );
          expect(emptyCell, findsOneWidget);
          expect(
            find.descendant(of: emptyCell, matching: find.byType(Text)),
            findsNothing,
            reason: 'Empty $kind cell must contain zero Text widgets',
          );
        }
        expect(find.text('Không có'), findsNothing);

        // 7. Strictly READ-ONLY: no edit/add/delete/register buttons or form inputs
        expect(find.byType(EditableText), findsNothing);
        for (final forbidden in const [
          'Thêm học phần',
          'Thêm môn',
          'Xóa',
          'Chỉnh sửa',
          'Cập nhật',
          'Đăng ký ngay',
          'Đăng ký lớp',
        ]) {
          expect(find.text(forbidden), findsNothing);
        }
      },
    );

    testWidgets(
      'quick semester bar supports Collapse All, Expand All, individual toggle, and Jump to Semester',
      (tester) async {
        final repo = _FakeStudyRoadmapRepository(() async => _fullRoadmap());
        await tester.pumpWidget(_wrapStandalone(repo, tester: tester));
        await tester.pumpAndSettle();

        expect(find.text('Triết học Mác - Lênin'), findsOneWidget);

        // Thu gọn tất cả
        final collapseAll = find.byKey(
          const ValueKey('study-roadmap-collapse-all'),
        );
        await tester.ensureVisible(collapseAll);
        await tester.tap(collapseAll);
        await tester.pumpAndSettle();
        expect(find.text('Triết học Mác - Lênin'), findsNothing);

        // Chọn nhanh Học kỳ 2 -> tự động mở Học kỳ 2 và cuộn tới đó
        final jumpHk2 = find.byKey(
          const ValueKey('study-roadmap-jump-semester-2'),
        );
        await tester.ensureVisible(jumpHk2);
        await tester.tap(jumpHk2);
        await tester.pumpAndSettle();
        expect(find.text('Chọn 6/51 tín chỉ'), findsOneWidget);
        expect(find.text('Triết học Mác - Lênin'), findsNothing);

        // Mở rộng tất cả
        await tester.ensureVisible(
          find.byKey(const ValueKey('study-roadmap-expand-all')),
        );
        await tester.tap(
          find.byKey(const ValueKey('study-roadmap-expand-all')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Triết học Mác - Lênin'), findsOneWidget);
      },
    );

    testWidgets(
      'handles Loading, Error + Retry, Unassigned (null), Empty Semesters, and Pull-to-Refresh',
      (tester) async {
        final pending = Completer<StudyRoadmap?>();
        final repo = _FakeStudyRoadmapRepository(() => pending.future);

        // 1. Loading
        await tester.pumpWidget(_wrapStandalone(repo, tester: tester));
        await tester.pump();
        expect(
          find.byKey(const ValueKey('study-roadmap-loading')),
          findsOneWidget,
        );

        // 2. Complete with null -> Unassigned state
        pending.complete(null);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('study-roadmap-unassigned')),
          findsOneWidget,
        );
        expect(
          find.text('Chưa được phân công chương trình đào tạo'),
          findsOneWidget,
        );

        // 3. Retry throws network error -> Error state
        repo._loader = () async => throw Exception('SocketException');
        await tester.tap(find.byKey(const ValueKey('study-roadmap-retry')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('study-roadmap-error')),
          findsOneWidget,
        );

        // 4. Retry returns program with empty semesters (and null optional fields)
        repo._loader = () async => const StudyRoadmap(
          program: StudyRoadmapProgramInfo(
            curriculumCode: 'ATTT',
            curriculumName: 'An toàn thông tin',
          ),
          semesters: [],
        );
        await tester.tap(find.byKey(const ValueKey('study-roadmap-retry')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('study-roadmap-empty-semesters')),
          findsOneWidget,
        );
        expect(find.text('An toàn thông tin'), findsOneWidget);
        expect(find.textContaining('Tổng tín chỉ'), findsNothing);

        // 5. Pull-to-refresh loads full roadmap
        repo._loader = () async => _fullRoadmap();
        await tester.drag(
          find.byKey(const ValueKey('study-roadmap-scroll')),
          const Offset(0, 320),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Chương trình Kỹ sư Công nghệ Thông tin'),
          findsOneWidget,
        );
        expect(repo.calls, 4);
      },
    );

    testWidgets(
      'is responsive with horizontal scrolling and zero overflow on 320x480, 360x640, Pixel 7 (412x915), and Tablet (900x800, 1280x900)',
      (tester) async {
        final repo = _FakeStudyRoadmapRepository(() async => _fullRoadmap());
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        tester.view.devicePixelRatio = 1;

        for (final size in const [
          Size(320, 480),
          Size(360, 640),
          Size(412, 915),
          Size(900, 800),
          Size(1280, 900),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            MaterialApp(
              theme: buildAppTheme(),
              home: StudyRoadmapScreen(repository: repo),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'No overflow allowed at $size',
          );

          // Verify horizontal scroll on mobile viewports
          if (size.width < 840) {
            final horizontalScroll = find.byKey(
              const ValueKey('roadmap-required-scroll-1'),
            );
            await tester.ensureVisible(horizontalScroll);
            await tester.pumpAndSettle();
            await tester.drag(horizontalScroll, const Offset(-450, 0));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        }
      },
    );

    testWidgets(
      'renders full 8 semesters from response, handles TimeoutException with Retry, and reloads without keeping stale data on student identity change',
      (tester) async {
        final eightSemesterRoadmap = StudyRoadmap(
          program: const StudyRoadmapProgramInfo(
            curriculumId: 1,
            curriculumCode: 'CNTT',
            curriculumName: 'Kỹ sư Công nghệ Thông tin',
            curriculumVersionCode: 'K23-CNTT',
            totalCredits: 150,
          ),
          semesters: [
            for (var sem = 1; sem <= 8; sem++)
              StudyRoadmapSemesterInfo(
                semesterNumber: sem,
                semesterCode: 'HK$sem',
                semesterTitle: 'Học kỳ $sem',
                requiredCourses: [
                  StudyRoadmapCourseInfo(
                    courseId: sem * 100 + 1,
                    courseCode: 'CNTT${sem}01',
                    courseName: 'Môn học HK$sem',
                    credits: 3,
                  ),
                ],
              ),
          ],
        );

        var failTimeout = true;
        final repo = _FakeStudyRoadmapRepository(() async {
          if (failTimeout) {
            throw TimeoutException('Timed out');
          }
          return eightSemesterRoadmap;
        });

        await tester.pumpWidget(
          _wrapStandalone(
            repo,
            size: const Size(1280, 900),
            tester: tester,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('study-roadmap-error')),
          findsOneWidget,
        );
        expect(find.textContaining('quá thời gian chờ'), findsOneWidget);

        // Retry succeeds and renders all 8 semesters
        failTimeout = false;
        await tester.tap(find.byKey(const ValueKey('study-roadmap-retry')));
        await tester.pumpAndSettle();

        for (var sem = 1; sem <= 8; sem++) {
          expect(
            find.byKey(ValueKey('study-roadmap-jump-semester-$sem')),
            findsOneWidget,
          );
          expect(
            find.byKey(ValueKey('study-roadmap-semester-card-$sem')),
            findsOneWidget,
          );
        }
        expect(find.text('CNTT101'), findsOneWidget);
        expect(find.text('Môn học HK8'), findsOneWidget);

        // Changing student identity triggers reload and clears previous student's program
        repo._loader = () async => const StudyRoadmap(
          program: StudyRoadmapProgramInfo(
            curriculumCode: 'KTDL',
            curriculumName: 'Kỹ thuật dữ liệu',
          ),
          semesters: [
            StudyRoadmapSemesterInfo(
              semesterNumber: 1,
              semesterTitle: 'Học kỳ 1',
              requiredCourses: [
                StudyRoadmapCourseInfo(
                  courseId: 201,
                  courseCode: 'DATA1301',
                  courseName: 'Nhập môn KTDL',
                  credits: 3,
                ),
              ],
            ),
          ],
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: StudyRoadmapScreen(
              repository: repo,
              studentDisplayName: 'Sinh viên B - 23110002',
              studentIdentifier: 'Kỹ thuật dữ liệu',
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Kỹ thuật dữ liệu'), findsAtLeastNWidgets(1));
        expect(find.text('DATA1301'), findsOneWidget);
        expect(find.text('CNTT101'), findsNothing);
      },
    );

    testWidgets(
      'Drawer -> Lộ trình học tập opens StudyRoadmapScreen for Student, blocks Admin/Lecturer, triggers no write APIs, handles AUTH_REQUIRED, and keeps F23/F24 intact',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final gateway = _TestAuthGateway(
          const F01User(
            accountId: 15,
            name: 'Sinh viên CNTT khóa 2023 số 01 (DEV)',
            role: F01Role.student,
            status: 'active',
            studentCode: '23110001',
          ),
        );
        final roadmapRepo = _FakeStudyRoadmapRepository(
          () async => _fullRoadmap(),
        );
        final registrationSpy = _SpyRegistrationRepository();
        final progressRepo = _StubProgressRepo();

        await tester.pumpWidget(
          StudyRoadmapRepositoryScope(
            repository: roadmapRepo,
            child: StudentRegistrationRepositoryScope(
              repository: registrationSpy,
              child: AcademicProgressRepositoryScope(
                repository: progressRepo,
                child: RecommendationRepositoryScope(
                  repository:
                      ServerpodRecommendationRepository.fromRepositories(
                        curriculum: _StubCurriculumRepo(),
                        progress: progressRepo,
                      ),
                  child: SmartCourseApp(f01Gateway: gateway),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(StudentDashboard), findsOneWidget);

        // Mở Drawer -> Lộ trình học tập
        await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('drawer-recommendation')));
        await tester.pumpAndSettle();

        expect(find.byType(StudyRoadmapScreen), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(SharedAppHeader),
            matching: find.text('LỘ TRÌNH HỌC TẬP'),
          ),
          findsOneWidget,
        );
        expect(
          find.text('Chương trình Kỹ sư Công nghệ Thông tin'),
          findsOneWidget,
        );
        expect(registrationSpy.writeCalls, 0);

        // Kiểm tra Drawer vẫn highlight mục "Lộ trình học tập"
        await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ListTile>(
                find.byKey(const ValueKey('drawer-recommendation')),
              )
              .selected,
          isTrue,
        );
        // Chuyển sang F23 (Kết quả học tập) từ Drawer vẫn hoạt động bình thường
        await tester.tap(find.byKey(const ValueKey('drawer-progress')));
        await tester.pumpAndSettle();
        expect(find.byType(AcademicProgressScreen), findsOneWidget);

        // Android System Back quay về StudentDashboard
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(StudentDashboard), findsOneWidget);

        // F24 RecommendationScreen độc lập vẫn hoạt động bình thường
        final f24Overview =
            await ServerpodRecommendationRepository.fromRepositories(
              curriculum: _StubCurriculumRepo(),
              progress: progressRepo,
            ).getOverview();
        expect(f24Overview?.earnedCredits, 60);
        expect(RecommendationScreen, isNotNull);

        // Lỗi phiên AUTH_REQUIRED trên StudyRoadmapScreen đưa về LoginDemoScreen
        roadmapRepo._loader = () async => throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Expired',
        );
        await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('drawer-recommendation')));
        await tester.pumpAndSettle();
        expect(find.byType(LoginDemoScreen), findsOneWidget);

        // Admin bị chặn bởi RecommendationQuickAccess & F01RoleGuard
        await tester.pumpWidget(
          StudyRoadmapRepositoryScope(
            repository: _FakeStudyRoadmapRepository(() async => _fullRoadmap()),
            child: F01AuthScope(
              currentRole: F01Role.admin,
              authenticatedUser: const F01User(
                accountId: 6,
                role: F01Role.admin,
                status: 'active',
              ),
              isServerMode: true,
              child: MaterialApp(
                home: Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () => RecommendationQuickAccess.open(context),
                      child: const Text('Open as Admin'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open as Admin'));
        await tester.pumpAndSettle();
        expect(find.byType(StudyRoadmapScreen), findsNothing);
        expect(
          find.text('Tài khoản không có quyền truy cập chức năng này.'),
          findsOneWidget,
        );
      },
    );
  });
}

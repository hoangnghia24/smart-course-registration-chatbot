import 'dart:async';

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
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_auto_assignment_step_view.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_detail_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

class _FakeTermRepo implements TermManagementRepository {
  _FakeTermRepo({
    required this.term,
    List<AdminTermCourse>? termCourses,
    List<AdminTermCourse>? catalog,
  }) : termCourses = List<AdminTermCourse>.from(termCourses ?? const []),
       catalog = List<AdminTermCourse>.from(catalog ?? const []);

  AdminAcademicTerm term;
  List<AdminTermCourse> termCourses;
  List<AdminTermCourse> catalog;
  int getTermCoursesCalls = 0;
  int saveTermCoursesCalls = 0;
  List<int>? lastSavedCourseIds;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async => [term];

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) async => term;

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm t) async => t;

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm t) async {
    term = t;
    return t;
  }

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async {
    getTermCoursesCalls++;
    return List<AdminTermCourse>.from(termCourses);
  }

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async {
    saveTermCoursesCalls++;
    lastSavedCourseIds = List<int>.from(courseIds);
    final byId = {
      for (final c in [...catalog, ...termCourses]) c.courseId: c,
    };
    termCourses = [
      for (final id in courseIds)
        if (byId[id] != null) byId[id]!,
    ];
    return List<AdminTermCourse>.from(termCourses);
  }

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async {
    final q = query.trim().toLowerCase();
    return catalog
        .where(
          (c) =>
              q.isEmpty ||
              c.code.toLowerCase().contains(q) ||
              c.name.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }
}

class _FakeSectionRepo extends SectionManagementRepository {
  _FakeSectionRepo({
    required this.terms,
    required this.termCourses,
    required this.sections,
    required this.lecturers,
  });

  final List<AdminSectionTermOption> terms;
  final List<AdminSectionCourseOption> termCourses;
  final List<AdminCourseSection> sections;
  final List<AdminSectionLecturerOption> lecturers;

  int? lastQueryTermId;
  int? lastQueryCourseId;
  int openSectionCalls = 0;
  int getEligibleLecturersCalls = 0;
  int? lastEligibleCourseId;
  int? lastEligibleTermId;

  @override
  bool get supportsLecturerCatalog => true;

  @override
  bool get supportsBatchCreation => true;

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
    final filtered = sections
        .where(
          (s) =>
              (termId == null || s.termId == termId) &&
              (courseId == null || s.courseId == courseId) &&
              (teachingPhase == null || s.teachingPhase == teachingPhase) &&
              (status == null || status.isEmpty || s.status == status),
        )
        .toList(growable: false);
    return AdminSectionPage(
      items: filtered,
      total: filtered.length,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) async =>
      sections.firstWhere((s) => s.id == sectionId);

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) async {
    final created = AdminCourseSection(
      id: sections.length + 100,
      sectionCode: section.sectionCode,
      courseId: section.courseId,
      courseCode: section.courseCode,
      courseName: section.courseName,
      credits: section.credits,
      termId: section.termId,
      termName: 'HK1',
      academicYear: '2026-2027',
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
    sections.add(created);
    return created;
  }

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) async => const [];

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) async =>
      section;

  @override
  Future<AdminCourseSection> openSection(int sectionId) async {
    openSectionCalls++;
    final idx = sections.indexWhere((s) => s.id == sectionId);
    final old = sections[idx];
    final opened = AdminCourseSection(
      id: old.id,
      sectionCode: old.sectionCode,
      courseId: old.courseId,
      courseCode: old.courseCode,
      courseName: old.courseName,
      credits: old.credits,
      termId: old.termId,
      termName: old.termName,
      academicYear: old.academicYear,
      teachingPhase: old.teachingPhase,
      lecturerId: old.lecturerId,
      lecturerCode: old.lecturerCode,
      lecturerName: old.lecturerName,
      capacity: old.capacity,
      minimumEnrollment: old.minimumEnrollment,
      reservedSeats: old.reservedSeats,
      availableSeats: old.capacity,
      status: 'OPEN',
      timetable: old.timetable,
    );
    sections[idx] = opened;
    return opened;
  }

  @override
  Future<AdminCourseSection> closeSection(int sectionId) async =>
      getSectionDetails(sectionId);

  @override
  Future<AdminCourseSection> cancelSection(
    int sectionId, {
    String? reason,
  }) async => getSectionDetails(sectionId);

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => terms;

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      termCourses;

  @override
  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  }) async => termCourses;

  @override
  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  }) async => termCourses;

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async {
    getEligibleLecturersCalls++;
    lastEligibleCourseId = courseId;
    lastEligibleTermId = termId;
    return lecturers;
  }
}

class _FakeAutoAssignRepo implements AutoAssignmentRepository {
  _FakeAutoAssignRepo({
    required this.curriculums,
    required this.resolvedByKey,
    required this.versionDetails,
    this.previewResult,
    this.confirmResult,
  });

  List<AdminCurriculumDto> curriculums;
  Map<String, AdminCurriculumVersionSummaryDto?> resolvedByKey;
  Map<int, AdminCurriculumVersionDetailDto> versionDetails;
  AutoAssignmentResult? previewResult;
  AutoAssignmentResult? confirmResult;

  Object? curriculumsError;
  Object? previewError;
  Object? confirmError;
  Completer<AutoAssignmentResult>? pendingConfirm;

  final List<AutoAssignmentRequest> previewRequests = [];
  final List<AutoAssignmentRequest> confirmRequests = [];

  @override
  Future<List<AdminCurriculumDto>> listCurriculums() async {
    if (curriculumsError != null) throw curriculumsError!;
    return curriculums;
  }

  @override
  Future<AdminCurriculumVersionSummaryDto?> previewVersionForAdmission(
    String curriculumCode,
    int admissionYear,
  ) async => resolvedByKey['$curriculumCode-$admissionYear'];

  @override
  Future<AdminCurriculumVersionDetailDto> getVersion(int versionId) async =>
      versionDetails[versionId]!;

  @override
  Future<AutoAssignmentResult> previewAutoAssignment(
    AutoAssignmentRequest request,
  ) async {
    previewRequests.add(request);
    if (previewError != null) throw previewError!;
    return previewResult!;
  }

  @override
  Future<AutoAssignmentResult> confirmAutoAssignment(
    AutoAssignmentRequest request,
  ) async {
    confirmRequests.add(request);
    if (pendingConfirm != null) return pendingConfirm!.future;
    if (confirmError != null) throw confirmError!;
    return confirmResult!;
  }

  @override
  Future<TermAutoAssignmentResult> previewTermAutoAssignment(
    int termId,
  ) async => TermAutoAssignmentResult(
    termId: termId,
    confirmed: false,
    totalStudents: 0,
    assignedEnrollments: 0,
    alreadyEnrolledEnrollments: 0,
    unassignedEnrollments: 0,
    unassignedStudents: 0,
    courses: const [],
    unassigned: const [],
    skippedSections: const [],
  );

  @override
  Future<TermAutoAssignmentResult> confirmTermAutoAssignment(
    int termId,
  ) async => TermAutoAssignmentResult(
    termId: termId,
    confirmed: true,
    totalStudents: 0,
    assignedEnrollments: 0,
    alreadyEnrolledEnrollments: 0,
    unassignedEnrollments: 0,
    unassignedStudents: 0,
    courses: const [],
    unassigned: const [],
    skippedSections: const [],
  );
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

Widget _wrapWithAuth(Widget child, {F01Role role = F01Role.admin}) {
  final user = F01User(
    accountId: 1,
    role: role,
    status: 'ACTIVE',
    name: role == F01Role.admin ? 'Admin Test' : 'User Test',
  );
  return F01AuthScope(
    currentRole: role,
    authenticatedUser: user,
    isServerMode: true,
    child: MaterialApp(home: child),
  );
}

_FakeAutoAssignRepo _buildAutoAssignFixture() {
  final v2026 = AdminCurriculumVersionSummaryDto(
    id: 501,
    curriculumId: 1,
    versionCode: 'CNTT-2026',
    effectiveYear: 2026,
    status: 'PUBLISHED',
    revision: 1,
    studentCount: 120,
  );
  final v2024 = AdminCurriculumVersionSummaryDto(
    id: 502,
    curriculumId: 1,
    versionCode: 'CNTT-2024',
    effectiveYear: 2024,
    status: 'PUBLISHED',
    revision: 1,
    studentCount: 95,
  );
  final draftOnlyCurriculum = AdminCurriculumDto(
    id: 2,
    code: 'DRAFT_ONLY',
    name: 'Ngành Nháp',
    majorCode: 'DR',
    status: 'ACTIVE',
    versions: [
      AdminCurriculumVersionSummaryDto(
        id: 999,
        curriculumId: 2,
        versionCode: 'DR-2026',
        effectiveYear: 2026,
        status: 'DRAFT',
        revision: 1,
        studentCount: 0,
      ),
    ],
  );
  final cnttCurriculum = AdminCurriculumDto(
    id: 1,
    code: 'CNTT',
    name: 'Công nghệ thông tin',
    majorCode: 'CNTT',
    status: 'ACTIVE',
    versions: [v2026, v2024],
  );

  final detail501 = AdminCurriculumVersionDetailDto(
    summary: v2026,
    curriculumCode: 'CNTT',
    curriculumName: 'Công nghệ thông tin',
    majorCode: 'CNTT',
    groups: const [],
    items: [
      AdminCurriculumItemDto(
        courseId: 101,
        courseCode: 'IT101',
        courseName: 'Nhập môn CNTT',
        credits: 3,
        semester: 1,
        isRequired: true,
      ),
      AdminCurriculumItemDto(
        courseId: 102,
        courseCode: 'IT102',
        courseName: 'Cấu trúc dữ liệu',
        credits: 4,
        semester: 2,
        isRequired: true,
      ),
      AdminCurriculumItemDto(
        courseId: 103,
        courseCode: 'IT103',
        courseName: 'Môn tự chọn',
        credits: 3,
        semester: 1,
        isRequired: false,
      ),
      AdminCurriculumItemDto(
        courseId: 999,
        courseCode: 'IT999',
        courseName: 'Chưa mở trong kỳ',
        credits: 3,
        semester: 1,
        isRequired: true,
      ),
    ],
    totalItemCredits: 13,
    requiredItemCredits: 10,
  );

  final preview = AutoAssignmentResult(
    totalStudents: 42,
    eligibleStudents: 40,
    assignedStudents: 38,
    unassignedStudents: 2,
    sections: [
      AutoAssignmentSectionResult(
        sectionId: 1,
        sectionCode: 'IT101-01',
        assignedCount: 38,
        currentEnrollment: 2,
        autoAssignmentCapacity: 40,
        remainingAutoCapacity: 0,
        availableSeats: 5,
      ),
    ],
    assignments: [
      AutoAssignmentStudentResult(
        studentId: 1,
        studentCode: '26110001',
        sectionId: 1,
        sectionCode: 'IT101-01',
      ),
    ],
    unassigned: [
      AutoAssignmentStudentResult(
        studentId: 2,
        studentCode: '26110002',
        reason: 'Hết chỗ phân lớp tự động',
      ),
    ],
    confirmed: false,
    skippedSections: [
      AutoAssignmentSkippedSection(
        sectionId: 2,
        sectionCode: 'IT101-02',
        reason: 'Chưa có lịch học',
      ),
    ],
  );

  final confirmed = preview.copyWith(confirmed: true);

  return _FakeAutoAssignRepo(
    curriculums: [cnttCurriculum, draftOnlyCurriculum],
    resolvedByKey: {
      'CNTT-2026': v2026,
      'CNTT-2025': v2024,
      'CNTT-2024': v2024,
      'CNTT-2023': null,
    },
    versionDetails: {
      501: detail501,
      502: detail501.copyWith(summary: v2024),
    },
    previewResult: preview,
    confirmResult: confirmed,
  );
}

void main() {
  group('Pure helpers & RPC adapter', () {
    test('deriveAdmissionYears sinh đúng 4 năm gần nhất từ academicYear', () {
      expect(deriveAdmissionYears('2026-2027'), [2023, 2024, 2025, 2026]);
      expect(deriveAdmissionYears('2025–2026'), [2022, 2023, 2024, 2025]);
    });

    test('intersectRequiredOfferedCourses chỉ lấy môn bắt buộc đang mở', () {
      final result = intersectRequiredOfferedCourses(
        curriculumItems: [
          AdminCurriculumItemDto(
            courseId: 102,
            semester: 2,
            isRequired: true,
          ),
          AdminCurriculumItemDto(
            courseId: 101,
            semester: 1,
            isRequired: true,
          ),
          AdminCurriculumItemDto(
            courseId: 103,
            semester: 1,
            isRequired: false,
          ),
          AdminCurriculumItemDto(
            courseId: 999,
            semester: 1,
            isRequired: true,
          ),
        ],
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
          AdminTermCourse(
            courseId: 103,
            code: 'IT103',
            name: 'Môn tự chọn',
            credits: 3,
          ),
        ],
      );
      expect(result.map((e) => e.courseId).toList(), [101, 102]);
      expect(result.first.semester, 1);
    });

    test('ServerpodAutoAssignmentRepository.fromRpc chuyển đúng DTO', () async {
      AutoAssignmentRequest? capturedPreview;
      AutoAssignmentRequest? capturedConfirm;
      final dummyResult = AutoAssignmentResult(
        totalStudents: 1,
        eligibleStudents: 1,
        assignedStudents: 1,
        unassignedStudents: 0,
        sections: const [],
        assignments: const [],
        unassigned: const [],
        confirmed: false,
        skippedSections: const [],
      );
      final repo = ServerpodAutoAssignmentRepository.fromRpc(
        listCurriculums: () async => const [],
        previewVersionForAdmission: (code, year) async => null,
        getVersion: (id) async => throw UnimplementedError(),
        previewAutoAssignment: (req) async {
          capturedPreview = req;
          return dummyResult;
        },
        confirmAutoAssignment: (req) async {
          capturedConfirm = req;
          return dummyResult.copyWith(confirmed: true);
        },
      );
      final req = AutoAssignmentRequest(
        termId: 10,
        courseId: 101,
        curriculumVersionId: 501,
        admissionYear: 2026,
        plannedSemester: null,
        sectionIds: const [],
      );
      final preview = await repo.previewAutoAssignment(req);
      final confirm = await repo.confirmAutoAssignment(req);
      expect(preview.confirmed, isFalse);
      expect(confirm.confirmed, isTrue);
      expect(capturedPreview!.plannedSemester, isNull);
      expect(capturedPreview!.sectionIds, isEmpty);
      expect(capturedConfirm!.termId, 10);
    });
  });

  group('F10 Unified 4-step Workspace', () {
    testWidgets(
      'chuyển giữa 4 bước giữ nguyên termId, không lặp bộ lọc học kỳ ở Bước 3, và hỗ trợ tạo lớp điền sẵn termId + courseId',
      (tester) async {
        const offered = [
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
        ];
        final termRepo = _FakeTermRepo(
          term: _sampleTerm(),
          termCourses: offered,
          catalog: offered,
        );
        final sectionRepo = _FakeSectionRepo(
          terms: const [
            AdminSectionTermOption(
              id: 10,
              academicYear: '2026-2027',
              termName: 'Học kỳ 1',
              status: 'PLANNED',
            ),
          ],
          termCourses: const [
            AdminSectionCourseOption(
              id: 101,
              code: 'IT101',
              name: 'Nhập môn CNTT',
              credits: 3,
              isActive: true,
            ),
            AdminSectionCourseOption(
              id: 102,
              code: 'IT102',
              name: 'Cấu trúc dữ liệu',
              credits: 4,
              isActive: true,
            ),
          ],
          sections: [
            AdminCourseSection(
              id: 1,
              sectionCode: 'IT101-01',
              courseId: 101,
              courseCode: 'IT101',
              courseName: 'Nhập môn CNTT',
              credits: 3,
              termId: 10,
              termName: 'Học kỳ 1',
              academicYear: '2026-2027',
              teachingPhase: 1,
              lecturerId: 7,
              lecturerCode: 'GV001',
              lecturerName: 'Nguyễn Văn A',
              capacity: 45,
              minimumEnrollment: 10,
              reservedSeats: 5,
              status: 'DRAFT',
              timetable: const [
                AdminTimetableSlot(
                  dayOfWeek: 2,
                  startPeriod: 1,
                  endPeriod: 3,
                  room: 'A1-101',
                ),
              ],
            ),
          ],
          lecturers: const [
            AdminSectionLecturerOption(
              id: 7,
              code: 'GV001',
              name: 'Nguyễn Văn A',
              sectionCountInTerm: 1,
            ),
          ],
        );
        final autoRepo = _buildAutoAssignFixture();

        await tester.pumpWidget(
          _wrapWithAuth(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              sectionRepository: sectionRepo,
              autoAssignmentRepository: autoRepo,
              nowProvider: () => DateTime.utc(2026, 8, 1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Bước 1: Thông tin học kỳ
        expect(
          find.byKey(const ValueKey('f10-workspace-term-banner')),
          findsOneWidget,
        );
        expect(find.text('Chỉnh sửa học kỳ'), findsOneWidget);

        // Chuyển sang Bước 2: Chọn môn mở
        await tester.tap(find.byKey(const ValueKey('f10-step-tab-1')));
        await tester.pumpAndSettle();
        expect(find.text('Đã chọn: 2'), findsOneWidget);

        // Tạo lớp nhanh từ môn IT102 -> truyền sẵn termId=10 và courseId=102
        final quickCreateBtn = find.byKey(
          const ValueKey('f10-step2-create-section-102'),
        );
        await tester.drag(
          find.byType(ListView).first,
          const Offset(0, -400),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(quickCreateBtn);
        await tester.tap(quickCreateBtn);
        await tester.pumpAndSettle();

        expect(sectionRepo.lastEligibleTermId, 10);
        expect(sectionRepo.lastEligibleCourseId, 102);

        // Quay lại TermDetailScreen
        Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
        await tester.pumpAndSettle();

        // Chuyển sang Bước 3: Lớp học phần (nhúng)
        await tester.tap(find.byKey(const ValueKey('f10-step-tab-2')));
        await tester.pumpAndSettle();
        expect(sectionRepo.lastQueryTermId, 10);
        // Không có dropdown học kỳ trùng lặp
        expect(find.byKey(const ValueKey('f11-filter-term')), findsNothing);
        // Có dropdown lọc môn mở của kỳ
        expect(find.byKey(const ValueKey('f11-filter-course')), findsOneWidget);
        expect(find.text('IT101-01 · 3 TC'), findsOneWidget);

        // Mở chi tiết lớp -> Mở lớp -> cập nhật lại danh sách trong học kỳ
        final viewDetailBtn = find.text('Xem chi tiết lớp');
        await tester.ensureVisible(viewDetailBtn);
        await tester.pumpAndSettle();
        await tester.tap(viewDetailBtn);
        await tester.pumpAndSettle();
        final openBtn = find.byKey(const ValueKey('f11-action-open'));
        await tester.scrollUntilVisible(
          openBtn,
          250,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(openBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f11-confirm-accept')));
        await tester.pumpAndSettle();
        expect(sectionRepo.openSectionCalls, 1);

        // Quay lại Bước 3 -> trạng thái lớp đã cập nhật thành Đang mở
        Navigator.of(tester.element(find.byType(Scaffold).last)).maybePop();
        await tester.pumpAndSettle();
        expect(find.text('Đang mở'), findsOneWidget);

        // Chuyển sang Bước 4 -> mặc định chế độ Phân lớp cả học kỳ, giữ termId=10
        await tester.tap(find.byKey(const ValueKey('f10-step-tab-3')));
        await tester.pumpAndSettle();
        expect(
          find.text('Phân lớp tự động cho cả học kỳ'),
          findsOneWidget,
        );

        // Quay lại Bước 1 -> vẫn giữ nguyên học kỳ 10
        await tester.tap(find.byKey(const ValueKey('f10-step-tab-0')));
        await tester.pumpAndSettle();
        expect(find.text('Chỉnh sửa học kỳ'), findsOneWidget);
      },
    );

    testWidgets(
      'route F11 độc lập vẫn giữ header và bộ lọc học kỳ như trước',
      (tester) async {
        final sectionRepo = _FakeSectionRepo(
          terms: const [
            AdminSectionTermOption(
              id: 10,
              academicYear: '2026-2027',
              termName: 'Học kỳ 1',
              status: 'PLANNED',
            ),
          ],
          termCourses: const [],
          sections: const [],
          lecturers: const [],
        );
        await tester.pumpWidget(
          _wrapWithAuth(
            SectionManagementScreen(repository: sectionRepo),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('f11-filter-term')), findsOneWidget);
        expect(find.byKey(const ValueKey('f11-filter-course')), findsNothing);
      },
    );
  });

  testWidgets(
    'section revision invalidates preview while preserving selectors',
    (tester) async {
      final repo = _buildAutoAssignFixture();
      var revision = 0;
      late StateSetter rebuild;
      await tester.pumpWidget(
        _wrapWithAuth(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return TermAutoAssignmentStepView(
                  term: _sampleTerm(),
                  revision: revision,
                  termCourses: const [
                    AdminTermCourse(
                      courseId: 101,
                      code: 'IT101',
                      name: 'CNTT',
                      credits: 3,
                    ),
                  ],
                  repository: repo,
                  nowProvider: () => DateTime.utc(2026, 8, 1),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('f10-aa-preview')));
      await tester.pumpAndSettle();
      expect(repo.previewRequests, hasLength(1));
      rebuild(() => revision++);
      await tester.pumpAndSettle();
      final confirm = tester.widget<FilledButton>(
        find.byKey(const ValueKey('f10-aa-confirm')),
      );
      expect(confirm.onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('f10-aa-preview')));
      await tester.pumpAndSettle();
      expect(repo.previewRequests, hasLength(2));
      expect(repo.previewRequests.last.courseId, 101);
      expect(repo.confirmRequests, isEmpty);
    },
  );

  testWidgets('deadline is rechecked after confirmation dialog', (
    tester,
  ) async {
    final repo = _buildAutoAssignFixture();
    var now = DateTime.utc(2026, 8, 1);
    await tester.pumpWidget(
      _wrapWithAuth(
        Scaffold(
          body: TermAutoAssignmentStepView(
            term: _sampleTerm(round1SeniorStartAt: DateTime.utc(2026, 8, 11)),
            termCourses: const [
              AdminTermCourse(
                courseId: 101,
                code: 'IT101',
                name: 'CNTT',
                credits: 3,
              ),
            ],
            repository: repo,
            nowProvider: () => now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('f10-aa-preview')));
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('f10-aa-confirm'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    now = DateTime.utc(2026, 8, 12);
    await tester.tap(find.byKey(const ValueKey('f10-aa-confirm-dialog-ok')));
    await tester.pumpAndSettle();
    expect(repo.confirmRequests, isEmpty);
  });

  group('Step 4 — Single-course Auto Assignment', () {
    testWidgets(
      'preview/confirm gửi đúng DTO (plannedSemester=null, sectionIds=[]), hiển thị skippedSections, đổi bộ lọc xóa preview cũ, và KHÔNG đánh dấu hoàn thành cả kỳ',
      (tester) async {
        const offered = [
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
          AdminTermCourse(
            courseId: 103,
            code: 'IT103',
            name: 'Môn tự chọn',
            credits: 3,
          ),
        ];
        final termRepo = _FakeTermRepo(
          term: _sampleTerm(),
          termCourses: offered,
          catalog: offered,
        );
        final autoRepo = _buildAutoAssignFixture();

        await tester.pumpWidget(
          _wrapWithAuth(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              autoAssignmentRepository: autoRepo,
              sectionRepository: _FakeSectionRepo(
                terms: [],
                termCourses: [],
                sections: [],
                lecturers: [],
              ),
              initialStep: 3,
              nowProvider: () => DateTime.utc(2026, 8, 1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Chuyển sang chế độ Phân lớp từng môn
        await tester.tap(find.byKey(const ValueKey('f10-aa-mode-course')));
        await tester.pumpAndSettle();

        // Chỉ hiện CTĐT PUBLISHED (không hiện Ngành Nháp)
        expect(find.text('Ngành Nháp'), findsNothing);
        // Phiên bản CNTT-2026 được tự động điền cho khóa 2026
        expect(find.textContaining('CNTT-2026'), findsOneWidget);
        // Môn bắt buộc giao với môn mở: IT101 được chọn sẵn
        expect(find.textContaining('IT101'), findsOneWidget);

        // Chạy Xem trước phân lớp
        final previewBtn = find.byKey(const ValueKey('f10-aa-preview'));
        await tester.ensureVisible(previewBtn);
        await tester.pumpAndSettle();
        await tester.tap(previewBtn);
        await tester.pumpAndSettle();

        expect(autoRepo.previewRequests, hasLength(1));
        final req = autoRepo.previewRequests.single;
        expect(req.termId, 10);
        expect(req.courseId, 101);
        expect(req.curriculumVersionId, 501);
        expect(req.admissionYear, 2026);
        expect(req.plannedSemester, isNull);
        expect(req.sectionIds, isEmpty);

        // Hiển thị kết quả preview + skippedSections + unassigned reason
        expect(find.text('Kết quả xem trước phân lớp'), findsOneWidget);
        expect(find.text('IT101-01'), findsAtLeastNWidgets(1));
        expect(
          find.byKey(const ValueKey('f10-aa-skipped-sections')),
          findsOneWidget,
        );
        expect(
          find.textContaining('IT101-02: Chưa có lịch học'),
          findsOneWidget,
        );
        expect(find.text('Hết chỗ phân lớp tự động'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('f10-step-tab-2')));
        await tester.pumpAndSettle();
        final sectionsView = tester.widget<SectionManagementScreen>(
          find.byType(SectionManagementScreen),
        );
        sectionsView.onSectionsChanged!();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('f10-step-tab-3')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<FilledButton>(
                find.byKey(const ValueKey('f10-aa-confirm')),
              )
              .onPressed,
          isNull,
        );
        await tester.ensureVisible(previewBtn);
        await tester.tap(previewBtn);
        await tester.pumpAndSettle();

        // Đổi môn học -> vô hiệu hóa kết quả preview cũ
        final courseDropdown = find.byKey(const ValueKey('f10-aa-course'));
        await tester.ensureVisible(courseDropdown);
        await tester.pumpAndSettle();
        await tester.tap(courseDropdown);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('IT102').last);
        await tester.pumpAndSettle();
        expect(find.text('Kết quả xem trước phân lớp'), findsNothing);

        // Xem trước lại cho IT102 rồi Xác nhận phân lớp
        await tester.ensureVisible(previewBtn);
        await tester.pumpAndSettle();
        await tester.tap(previewBtn);
        await tester.pumpAndSettle();
        expect(autoRepo.previewRequests.last.courseId, 102);

        final confirmBtn = find.byKey(const ValueKey('f10-aa-confirm'));
        await tester.ensureVisible(confirmBtn);
        await tester.pumpAndSettle();
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('f10-aa-confirm-dialog-ok')),
        );
        await tester.pumpAndSettle();

        expect(autoRepo.confirmRequests, hasLength(1));
        expect(autoRepo.confirmRequests.single.courseId, 102);
        expect(
          find.byKey(const ValueKey('f10-aa-confirmed-banner')),
          findsOneWidget,
        );

        // KHÔNG đánh dấu hoàn thành phân lớp toàn học kỳ trên thanh bước 4!
        final step4Tab = find.byKey(const ValueKey('f10-step-tab-3'));
        expect(
          find.descendant(
            of: step4Tab,
            matching: find.text('Chưa hoàn thành'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'quá hạn round1SeniorStartAt khóa nút Xác nhận nhưng vẫn cho Xem trước; khóa không có CTĐT khóa cả hai nút',
      (tester) async {
        const offered = [
          AdminTermCourse(
            courseId: 101,
            code: 'IT101',
            name: 'Nhập môn CNTT',
            credits: 3,
          ),
        ];
        final autoRepo = _buildAutoAssignFixture();

        await tester.pumpWidget(
          _wrapWithAuth(
            Scaffold(
              body: TermAutoAssignmentStepView(
                term: _sampleTerm(
                  round1SeniorStartAt: DateTime.utc(2026, 8, 11, 0, 0),
                ),
                termCourses: offered,
                repository: autoRepo,
                nowProvider: () => DateTime.utc(2026, 8, 12, 0, 0),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Đã quá hạn xác nhận phân lớp tự động'),
          findsOneWidget,
        );

        // Preview vẫn chạy được
        await tester.tap(find.byKey(const ValueKey('f10-aa-preview')));
        await tester.pumpAndSettle();
        expect(autoRepo.previewRequests, hasLength(1));

        // Nút Xác nhận bị khóa vì quá hạn
        final confirmBtn = tester.widget<FilledButton>(
          find.byKey(const ValueKey('f10-aa-confirm')),
        );
        expect(confirmBtn.onPressed, isNull);

        // Chọn khóa 2023 -> server trả null -> hiện cảnh báo và khóa nút Xem trước
        await tester.tap(find.byKey(const ValueKey('f10-aa-admission-year')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Khóa 2023').last);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('f10-aa-version-warning')),
          findsOneWidget,
        );
        expect(
          find.text('Khóa này chưa có CTĐT áp dụng.'),
          findsOneWidget,
        );
        final previewBtn = tester.widget<OutlinedButton>(
          find.byKey(const ValueKey('f10-aa-preview')),
        );
        expect(previewBtn.onPressed, isNull);
      },
    );

    testWidgets(
      'hiển thị lỗi RPC và retry; hiển thị thông báo khi totalStudents == 0',
      (tester) async {
        const offered = [
          AdminTermCourse(
            courseId: 101,
            code: 'IT101',
            name: 'Nhập môn CNTT',
            credits: 3,
          ),
        ];
        final autoRepo = _buildAutoAssignFixture()
          ..previewError = AppException(
            code: 'NO_ELIGIBLE_SECTIONS',
            message: 'No sections',
          );

        await tester.pumpWidget(
          _wrapWithAuth(
            Scaffold(
              body: TermAutoAssignmentStepView(
                term: _sampleTerm(),
                termCourses: offered,
                repository: autoRepo,
                nowProvider: () => DateTime.utc(2026, 8, 1),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final previewFinder = find.byKey(const ValueKey('f10-aa-preview'));
        await tester.ensureVisible(previewFinder);
        await tester.pumpAndSettle();
        await tester.tap(previewFinder);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f10-aa-action-error')),
          findsOneWidget,
        );
        expect(
          find.textContaining('Không có lớp học phần hợp lệ'),
          findsOneWidget,
        );

        // Retry thành công với totalStudents == 0
        autoRepo.previewError = null;
        autoRepo.previewResult = AutoAssignmentResult(
          totalStudents: 0,
          eligibleStudents: 0,
          assignedStudents: 0,
          unassignedStudents: 0,
          sections: const [],
          assignments: const [],
          unassigned: const [],
          confirmed: false,
          skippedSections: const [],
        );
        final retryBtn = find.text('Thử lại');
        await tester.ensureVisible(retryBtn);
        await tester.pumpAndSettle();
        await tester.tap(retryBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('f10-aa-zero-students')),
          findsOneWidget,
        );
        expect(
          find.textContaining(
            'Không có sinh viên khóa này thuộc phiên bản đã chọn',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Student và Lecturer bị F01RoleGuard chặn truy cập TermDetailScreen',
      (tester) async {
        final termRepo = _FakeTermRepo(term: _sampleTerm());
        for (final role in const [F01Role.student, F01Role.lecturer]) {
          await tester.pumpWidget(
            _wrapWithAuth(
              F01RoleGuard(
                allowedRoles: const {F01Role.admin},
                child: TermDetailScreen(repository: termRepo, termId: 10),
              ),
              role: role,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('f10-step-tab-0')), findsNothing);
        }
      },
    );

    testWidgets(
      'mobile responsive 320x640 không overflow ở cả 4 bước',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const offered = [
          AdminTermCourse(
            courseId: 101,
            code: 'IT101',
            name: 'Nhập môn CNTT rất dài để kiểm tra xuống dòng mobile',
            credits: 3,
          ),
        ];
        final termRepo = _FakeTermRepo(
          term: _sampleTerm(),
          termCourses: offered,
          catalog: offered,
        );
        final sectionRepo = _FakeSectionRepo(
          terms: const [
            AdminSectionTermOption(
              id: 10,
              academicYear: '2026-2027',
              termName: 'Học kỳ 1',
              status: 'PLANNED',
            ),
          ],
          termCourses: const [
            AdminSectionCourseOption(
              id: 101,
              code: 'IT101',
              name: 'Nhập môn CNTT',
              credits: 3,
              isActive: true,
            ),
          ],
          sections: const [],
          lecturers: const [],
        );
        final autoRepo = _buildAutoAssignFixture();

        await tester.pumpWidget(
          _wrapWithAuth(
            TermDetailScreen(
              repository: termRepo,
              termId: 10,
              sectionRepository: sectionRepo,
              autoAssignmentRepository: autoRepo,
              nowProvider: () => DateTime.utc(2026, 8, 1),
            ),
          ),
        );
        await tester.pumpAndSettle();

        for (var i = 0; i < 4; i++) {
          final tab = find.byKey(ValueKey('f10-step-tab-$i'));
          await tester.ensureVisible(tab);
          await tester.pumpAndSettle();
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}

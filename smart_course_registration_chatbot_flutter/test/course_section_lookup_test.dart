import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_lookup_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_registration_period.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/course_section_widgets.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/data/course_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/course_lookup/data/serverpod_course_lookup_repository.dart';

AcademicTerm term(int id, String name, {bool registrationOpen = true}) =>
    AcademicTerm(
      id: id,
      academicYear: '2026-2027',
      termName: name,
      status: id == 1 ? 'ACTIVE' : 'PLANNED',
      maxCreditsPerTerm: 25,
      startAt: DateTime(2026, 9),
      endAt: DateTime(2027, 1),
      phase1StartAt: DateTime.utc(2026, 9, 1),
      phase1EndAt: DateTime.utc(2026, 10, 31),
      phase2StartAt: DateTime.utc(2026, 11, 1),
      phase2EndAt: DateTime.utc(2027, 1, 31),
      registrationStartAt: DateTime.now().subtract(
        Duration(days: registrationOpen ? 1 : 3),
      ),
      registrationEndAt: DateTime.now().subtract(
        Duration(days: registrationOpen ? -1 : 2),
      ),
    );

CourseSectionDto section(int id, int courseId, int termId, {int seats = 12}) =>
    CourseSectionDto(
      id: id,
      sectionCode: 'LHP$id',
      courseId: courseId,
      courseCode: courseId == 10 ? 'MOPR' : 'OOPR',
      courseName: courseId == 10
          ? 'Lập trình di động'
          : 'Lập trình hướng đối tượng',
      credits: 3,
      termId: termId,
      academicYear: '2026-2027',
      termName: termId == 1 ? 'Học kỳ 1' : 'Học kỳ 2',
      teachingPhase: 2,
      lecturerId: 7,
      lecturerCode: 'GV007',
      lecturerName: 'gv@school.edu.vn',
      capacity: 40,
      minimumEnrollment: 10,
      reservedSeats: 0,
      currentEnrollment: 40 - seats,
      availableSeats: seats,
      autoAssignmentCapacity: 0,
      status: 'OPEN',
      timetable: [
        TimetableSlotDto(
          dayOfWeek: 2,
          startPeriod: 3,
          endPeriod: 5,
          room: 'B205',
        ),
      ],
    );

class FakeLookup
    implements
        CourseLookupRepository,
        CourseDetailsRepository,
        CourseSectionLookupRepository {
  List<AcademicTerm> terms = [
    term(1, 'Học kỳ 1'),
    term(2, 'Học kỳ 2', registrationOpen: false),
  ];
  Map<int, List<CourseSectionDto>> byTerm = {
    1: [
      section(101, 10, 1),
      section(102, 11, 1, seats: 0),
      section(103, 10, 1).copyWith(status: 'CLOSED'),
      section(104, 10, 1).copyWith(status: 'DRAFT'),
    ],
    2: [section(201, 10, 2)],
  };
  final calls = <int>[];
  Object? termsError;
  Object? listError;
  Object? detailError;
  int detailCalls = 0;
  int lookupCalls = 0;
  int termsCalls = 0;
  Completer<List<AcademicTerm>>? pendingTerms;
  Completer<List<CourseSectionDto>>? pendingSections;

  @override
  Future<List<CourseInfo>> lookup({
    required String query,
    required CourseLookupFilter filter,
  }) async {
    lookupCalls++;
    return [
      const CourseInfo(
        id: 10,
        code: 'MOPR',
        name: 'Lập trình di động',
        credits: 3,
        inMajor: false,
        isCompleted: false,
      ),
      const CourseInfo(
        id: 11,
        code: 'OOPR',
        name: 'Lập trình hướng đối tượng',
        credits: 3,
        inMajor: false,
        isCompleted: false,
      ),
    ];
  }

  @override
  Future<CourseInfo> getCourseById(int courseId) async => CourseInfo(
    id: courseId,
    code: courseId == 10 ? 'MOPR' : 'OOPR',
    name: courseId == 10 ? 'Lập trình di động' : 'Lập trình hướng đối tượng',
    credits: 3,
    inMajor: false,
    isCompleted: false,
    description: 'Mô tả từ F03',
    isActive: true,
  );

  @override
  Future<List<AcademicTerm>> getTerms() async {
    termsCalls++;
    if (termsError != null) throw termsError!;
    if (pendingTerms != null) return pendingTerms!.future;
    return terms;
  }

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) async {
    calls.add(termId);
    if (listError != null) throw listError!;
    if (pendingSections != null) return pendingSections!.future;
    return byTerm[termId] ?? [];
  }

  @override
  Future<CourseSectionDto> getSectionDetails(int sectionId) async {
    detailCalls++;
    if (detailError != null) throw detailError!;
    return byTerm.values
        .expand((items) => items)
        .firstWhere((item) => item.id == sectionId);
  }
}

class CatalogOnlyLookup
    implements CourseLookupRepository, CourseDetailsRepository {
  int lookupCalls = 0;

  @override
  Future<List<CourseInfo>> lookup({
    required String query,
    required CourseLookupFilter filter,
  }) async {
    lookupCalls++;
    return [
      const CourseInfo(
        id: 10,
        code: 'MOPR',
        name: 'Lập trình di động',
        credits: 3,
        inMajor: false,
        isCompleted: false,
      ),
    ];
  }

  @override
  Future<CourseInfo> getCourseById(int courseId) async => const CourseInfo(
    id: 10,
    code: 'MOPR',
    name: 'Lập trình di động',
    credits: 3,
    inMajor: false,
    isCompleted: false,
    description: 'Chi tiết F03',
  );
}

Future<void> pumpLive(
  WidgetTester tester,
  FakeLookup repo, {
  DateTime Function()? clock,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: CourseLookupScreen(
        repository: repo,
        isLiveData: true,
        clock: clock,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('F03-only live repository keeps its catalog lookup flow', (
    tester,
  ) async {
    final repo = CatalogOnlyLookup();
    await tester.pumpWidget(
      MaterialApp(
        home: CourseLookupScreen(
          repository: repo,
          isLiveData: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repo.lookupCalls, 1);
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(find.text('Chi tiết F03'), findsOneWidget);
    expect(find.byKey(const ValueKey('course-sections-panel')), findsNothing);
  });

  test('Serverpod adapter passes term and section IDs to F05 RPC', () async {
    int? receivedTerm;
    int? receivedSection;
    var catalogSearches = 0;
    final repo = ServerpodCourseLookupRepository.fromRpc(
      search: (_, _, _) async {
        catalogSearches++;
        return [];
      },
      detail: (_) => throw UnimplementedError(),
      terms: () async => [term(1, 'Học kỳ 1')],
      sections: (id) async {
        receivedTerm = id;
        return [section(101, 10, id)];
      },
      sectionDetail: (id) async {
        receivedSection = id;
        return section(id, 10, 1);
      },
    );
    expect((await repo.getTerms()).single.termName, 'Học kỳ 1');
    expect((await repo.getAvailableSections(1)).single.id, 101);
    expect((await repo.getSectionDetails(101)).id, 101);
    expect(receivedTerm, 1);
    expect(receivedSection, 101);
    await repo.lookup(query: 'MOPR', filter: CourseLookupFilter.all);
    expect(catalogSearches, 1); // Hợp đồng F03 dùng chung vẫn hoạt động.
  });

  testWidgets(
    'Student groups only open sections by course without catalog search',
    (tester) async {
      final repo = FakeLookup();
      await pumpLive(tester, repo);
      expect(find.byKey(const ValueKey('course-search')), findsOneWidget);
      expect(find.text('Mô tả từ F03'), findsOneWidget);
      expect(repo.lookupCalls, 0);
      expect(repo.calls, [1]);
      expect(find.byKey(const ValueKey('section-term-picker')), findsNothing);
      expect(find.text('Học kỳ 1 · 2026-2027'), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-101')), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-102')), findsNothing);
      expect(find.byKey(const ValueKey('section-card-103')), findsNothing);
      expect(find.byKey(const ValueKey('section-card-104')), findsNothing);
      expect(find.text('1 lớp đang mở'), findsNWidgets(2));
      expect(
        find.byKey(const ValueKey('course-register-preview')),
        findsNothing,
      );
      expect(
        find.textContaining('Thời gian giảng dạy: 01/11/2026 – 31/01/2027'),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('course-live-toggle-OOPR')),
      );
      await tester.tap(find.byKey(const ValueKey('course-live-toggle-OOPR')));
      await tester.pumpAndSettle();
      expect(repo.calls, [1]);
      expect(find.byKey(const ValueKey('section-card-102')), findsOneWidget);
      expect(find.textContaining('Còn 0 chỗ'), findsOneWidget);
    },
  );

  testWidgets(
    'current registration term is selected automatically without a picker',
    (tester) async {
      final repo = FakeLookup()
        ..terms = [
          term(1, 'Học kỳ 1', registrationOpen: false),
          term(2, 'Học kỳ 2'),
        ];
      await pumpLive(tester, repo);
      expect(repo.calls, [2]);
      expect(find.byKey(const ValueKey('section-term-picker')), findsNothing);
      expect(find.byKey(const ValueKey('section-card-201')), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-101')), findsNothing);
    },
  );

  testWidgets('detail fetches fresh data with room, capacity and email label', (
    tester,
  ) async {
    final repo = FakeLookup();
    await pumpLive(tester, repo);
    await tester.ensureVisible(find.byKey(const ValueKey('section-card-101')));
    await tester.tap(find.byKey(const ValueKey('section-card-101')));
    await tester.pumpAndSettle();
    expect(repo.detailCalls, 1);
    expect(
      find.byKey(const ValueKey('section-detail-content')),
      findsOneWidget,
    );
    expect(find.text('Email giảng viên: gv@school.edu.vn'), findsWidgets);
    expect(find.text('Ngày bắt đầu giảng dạy: 01/11/2026'), findsOneWidget);
    expect(find.text('Ngày kết thúc giảng dạy: 31/01/2027'), findsOneWidget);
    expect(find.text('Sĩ số hiện tại: 28'), findsOneWidget);
    expect(find.text('Sức chứa tối đa: 40'), findsOneWidget);
    expect(find.text('Số chỗ còn lại: 12'), findsOneWidget);
    expect(find.textContaining('Thứ 3 · Tiết 3–5 · Phòng B205'), findsWidgets);
  });

  testWidgets('local search by course name, course code and section code', (
    tester,
  ) async {
    final repo = FakeLookup();
    await pumpLive(tester, repo);
    for (final query in ['lap trinh di dong', 'MOPR', 'LHP101']) {
      await tester.enterText(
        find.byKey(const ValueKey('course-search')),
        query,
      );
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
      expect(find.byKey(const ValueKey('course-card-OOPR')), findsNothing);
    }
    expect(repo.lookupCalls, 0);
    expect(repo.calls, [1]);
  });

  testWidgets(
    'multiple open sections share one course; credits filter is local',
    (
      tester,
    ) async {
      final repo = FakeLookup()
        ..byTerm = {
          1: [
            section(101, 10, 1),
            section(105, 10, 1, seats: 0),
            section(102, 11, 1).copyWith(credits: 4),
          ],
        };
      await pumpLive(tester, repo);
      expect(find.text('2 học phần'), findsOneWidget);
      expect(find.text('2 lớp đang mở'), findsOneWidget);
      expect(find.byKey(const ValueKey('section-card-105')), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const ValueKey('course-filter-threeCredits')),
      );
      await tester.tap(
        find.byKey(const ValueKey('course-filter-threeCredits')),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 học phần'), findsOneWidget);
      expect(find.byKey(const ValueKey('course-card-OOPR')), findsNothing);
      expect(repo.lookupCalls, 0);
    },
  );

  testWidgets('checking registration blocks search and discards old results', (
    tester,
  ) async {
    final repo = FakeLookup()..pendingTerms = Completer<List<AcademicTerm>>();
    await tester.pumpWidget(
      MaterialApp(home: CourseLookupScreen(repository: repo, isLiveData: true)),
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('course-eligibility-loading')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('course-search')))
          .enabled,
      isFalse,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    expect(repo.lookupCalls, 0);
    repo.pendingTerms!.complete(repo.terms);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
  });

  testWidgets(
    'registration expiry clears courses and ignores a late section response',
    (
      tester,
    ) async {
      var now = DateTime.utc(2026, 12, 1, 8);
      final repo = FakeLookup()
        ..terms = [
          term(1, 'Học kỳ 1').copyWith(
            registrationStartAt: now.subtract(const Duration(hours: 1)),
            registrationEndAt: now.add(const Duration(seconds: 1)),
          ),
        ]
        ..pendingSections = Completer<List<CourseSectionDto>>();
      await tester.pumpWidget(
        MaterialApp(
          home: CourseLookupScreen(
            repository: repo,
            isLiveData: true,
            clock: () => now,
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.byKey(const ValueKey('course-eligibility-loading')),
        findsOneWidget,
      );
      now = now.add(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      repo.pendingSections!.complete(repo.byTerm[1]!);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('course-registration-closed')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('course-search')))
            .enabled,
        isFalse,
      );
      expect(repo.lookupCalls, 0);
    },
  );

  testWidgets('registration ending removes already visible course results', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 12, 1, 8);
    final repo = FakeLookup()
      ..terms = [
        term(1, 'Học kỳ 1').copyWith(
          registrationStartAt: now.subtract(const Duration(hours: 1)),
          registrationEndAt: now.add(const Duration(seconds: 1)),
        ),
      ];
    await pumpLive(tester, repo, clock: () => now);
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    now = now.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('course-registration-closed')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    expect(repo.lookupCalls, 0);
  });

  testWidgets('app resume refreshes registration eligibility', (tester) async {
    final repo = FakeLookup()
      ..terms = [term(1, 'Học kỳ 1', registrationOpen: false)];
    await pumpLive(tester, repo);
    expect(
      find.byKey(const ValueKey('course-registration-closed')),
      findsOneWidget,
    );
    repo.terms = [term(1, 'Học kỳ 1')];
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsOneWidget);
    expect(repo.termsCalls, 2);
    expect(repo.lookupCalls, 0);
  });

  testWidgets('term error and empty section list offer retry', (tester) async {
    final repo = FakeLookup()..termsError = StateError('offline');
    await pumpLive(tester, repo);
    expect(
      find.byKey(const ValueKey('course-eligibility-error')),
      findsOneWidget,
    );
    expect(repo.lookupCalls, 0);
    repo.termsError = null;
    repo.byTerm[1] = [];
    await tester.tap(find.text('Tải lại'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hiện chưa có lớp học phần đang mở phù hợp để tra cứu.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
  });

  testWidgets('empty and API error show distinct messages with retry', (
    tester,
  ) async {
    final repo = FakeLookup()..byTerm = {1: []};
    await pumpLive(tester, repo);
    expect(
      find.text('Hiện chưa có lớp học phần đang mở phù hợp để tra cứu.'),
      findsOneWidget,
    );
    repo.listError = StateError('network');
    await tester.ensureVisible(find.text('Tải lại').first);
    await tester.tap(find.text('Tải lại').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Không thể kết nối Backend'), findsOneWidget);
    repo.listError = null;
    repo.byTerm[1] = [section(101, 10, 1)];
    await tester.ensureVisible(find.text('Tải lại').first);
    await tester.tap(find.text('Tải lại').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-card-101')), findsOneWidget);
  });

  testWidgets('new account screen does not retain previous account sections', (
    tester,
  ) async {
    final first = FakeLookup();
    await pumpLive(tester, first);
    expect(find.byKey(const ValueKey('section-card-101')), findsOneWidget);

    final second = FakeLookup()
      ..terms = [term(2, 'Học kỳ 2')]
      ..byTerm = {
        2: [section(201, 10, 2)],
      };
    await tester.pumpWidget(
      MaterialApp(
        home: CourseLookupScreen(
          key: const ValueKey('new-account'),
          repository: second,
          isLiveData: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-card-101')), findsNothing);
    expect(find.byKey(const ValueKey('section-card-201')), findsOneWidget);
  });

  testWidgets('no registration window does not request sections', (
    tester,
  ) async {
    final repo = FakeLookup()
      ..terms = [term(1, 'Học kỳ 1', registrationOpen: false)];
    await pumpLive(tester, repo);
    expect(repo.calls, isEmpty);
    expect(repo.lookupCalls, 0);
    expect(
      find.text('Chưa có đợt đăng ký học phần đang diễn ra'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Danh sách học phần sẽ được cập nhật khi nhà trường mở đợt đăng ký.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-card-MOPR')), findsNothing);
    expect(
      find.byKey(const ValueKey('course-filter-threeCredits')),
      findsNothing,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('course-search')))
          .enabled,
      isFalse,
    );
  });

  testWidgets('ambiguous registration terms do not choose one arbitrarily', (
    tester,
  ) async {
    final repo = FakeLookup()
      ..terms = [term(1, 'Học kỳ 1'), term(2, 'Học kỳ 2')];
    await pumpLive(tester, repo);
    expect(repo.calls, isEmpty);
    expect(
      find.textContaining('Không xác định được đợt đăng ký hiện tại'),
      findsOneWidget,
    );
  });

  test(
    'registration selection requires one eligible term and teaching dates use phase',
    () {
      final now = DateTime.now();
      final active = term(1, 'Học kỳ 1');
      final closed = term(2, 'Học kỳ 2', registrationOpen: false);
      expect(currentRegistrationTerms([closed, active], now).single.id, 1);
      expect(currentRegistrationTerms([closed], now), isEmpty);
      expect(
        currentRegistrationTerms([active.copyWith(status: 'CLOSED')], now),
        isEmpty,
      );
      expect(
        currentRegistrationTerms([active, term(3, 'Học kỳ 3')], now),
        hasLength(2),
      );
      expect(sectionTeachingDates(active, 1), '01/09/2026 – 31/10/2026');
      expect(sectionTeachingDates(active, 2), '01/11/2026 – 31/01/2027');
      expect(sectionTeachingDates(active, 3), contains('Chưa có'));
    },
  );

  test(
    'specific errors and expired session are not confused with empty list',
    () {
      expect(
        sectionErrorMessage(
          AppException(code: 'STUDENT_NOT_FOUND', message: 'x'),
        ),
        contains('hồ sơ sinh viên'),
      );
      expect(
        sectionErrorMessage(AppException(code: 'AUTH_REQUIRED', message: 'x')),
        contains('hết hạn'),
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'FORBIDDEN', message: 'x'),
          detail: true,
        ),
        contains('quyền xem chi tiết'),
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'SECTION_NOT_FOUND', message: 'x'),
          detail: true,
        ),
        contains('không còn tồn tại'),
      );
    },
  );

  test('lecturer label follows the actual value supplied by Backend', () {
    final base = section(101, 10, 1);
    expect(sectionLecturerLabel(base), 'Email giảng viên');
    expect(
      sectionLecturerLabel(base.copyWith(lecturerName: 'Nguyễn Văn A')),
      'Họ và tên giảng viên',
    );
    expect(
      sectionLecturerLabel(base.copyWith(lecturerName: null)),
      'Mã giảng viên',
    );
  });
}

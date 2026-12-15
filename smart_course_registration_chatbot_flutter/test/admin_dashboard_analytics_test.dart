import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/admin_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/dashboard/admin_dashboard_model.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/dashboard/admin_dashboard_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';

const admin = F01User(
  accountId: 1,
  role: F01Role.admin,
  status: 'active',
  name: 'Quản trị DEV',
);

const term1 = AdminDashboardTerm(
  id: 1,
  academicYear: '2026-2027',
  name: 'Kỳ 1',
  status: 'ACTIVE',
);
const term2 = AdminDashboardTerm(
  id: 2,
  academicYear: '2026-2027',
  name: 'Kỳ 2',
  status: 'PLANNED',
);

class _Repository implements AdminDashboardRepository {
  List<AdminDashboardTerm> terms = [term1, term2];
  Future<AdminDashboardSummary> Function(int? termId)? summary;
  final requested = <int?>[];
  int termCalls = 0;

  @override
  Future<List<AdminDashboardTerm>> getTerms() async {
    termCalls++;
    return terms;
  }

  @override
  Future<AdminDashboardSummary> getSummary({int? termId}) {
    requested.add(termId);
    return summary?.call(termId) ??
        Future.value(
          AdminDashboardSummary(
            termId: termId,
            lecturerCount: 12,
            totalSectionCount: termId == null ? null : 8,
            sectionCountsByStatus: termId == null
                ? null
                : {
                    'DRAFT': 1,
                    'OPEN': termId == 1 ? 3 : 2,
                    'IN_PROGRESS': 2,
                    'CLOSED': 1,
                    'COMPLETED': 0,
                    'CANCELLED': 1,
                  },
          ),
        );
  }
}

void main() {
  Future<void> pumpDashboard(
    WidgetTester tester,
    AdminDashboardRepository? repository, {
    F01User? user = admin,
    double width = 393,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 852),
            textScaler: TextScaler.linear(textScale),
          ),
          child: AdminDashboard(
            authenticatedUser: user,
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('uses only authenticated Admin data and no example totals', (
    tester,
  ) async {
    final repository = _Repository();
    await pumpDashboard(tester, repository);
    expect(repository.requested, [1]);
    expect(find.text('Quản trị DEV'), findsWidgets);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('1,248'), findsNothing);
    expect(find.text('Chờ dữ liệu Backend'), findsNWidgets(3));
    expect(find.byKey(const ValueKey('admin-section-donut')), findsOneWidget);
    expect(find.text('Tỷ lệ lấp đầy: Chưa có dữ liệu'), findsOneWidget);
  });

  testWidgets(
    'official global and term values reach existing dashboard cards',
    (tester) async {
      final repository = _Repository()
        ..summary = (termId) async => AdminDashboardSummary(
          termId: termId,
          studentCount: 123,
          lecturerCount: 8,
          courseCount: 42,
          curriculumCount: 3,
          totalSectionCount: 4,
          sectionCountsByStatus: const {'OPEN': 3, 'CLOSED': 1},
          officialEnrollmentCount: 12,
          totalCapacity: 20,
          fillRatePercent: 60,
          occupancyBuckets: const {'50–79%': 2},
          registrationStatus: 'OPEN',
        );
      await pumpDashboard(tester, repository);
      expect(find.text('123'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
      expect(find.text('3'), findsWidgets);
      expect(find.text('Tỷ lệ lấp đầy: 60.0%'), findsOneWidget);
      expect(find.text('Trạng thái: Đang mở'), findsOneWidget);
      expect(find.text('2 lớp'), findsOneWidget);
    },
  );

  testWidgets('switching terms updates the displayed counts', (
    tester,
  ) async {
    final repository = _Repository();
    final pending = Completer<AdminDashboardSummary>();
    repository.summary = (termId) => termId == 1
        ? pending.future
        : Future.value(
            AdminDashboardSummary(
              termId: termId,
              lecturerCount: 12,
              sectionCountsByStatus: const {'OPEN': 4},
            ),
          );
    await tester.pumpWidget(
      MaterialApp(
        home: AdminDashboard(authenticatedUser: admin, repository: repository),
      ),
    );
    await tester.pump();
    // Initial request is pending; complete it so that the selector is available.
    pending.complete(
      const AdminDashboardSummary(
        termId: 1,
        lecturerCount: 12,
        sectionCountsByStatus: {'OPEN': 3},
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('admin-term-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2026-2027 · Kỳ 2').last);
    await tester.pumpAndSettle();
    expect(repository.requested, [1, 2]);
    expect(find.text('4'), findsWidgets);
  });

  testWidgets('a response from the previous Admin session is discarded', (
    tester,
  ) async {
    final repository = _Repository();
    final pending = Completer<AdminDashboardSummary>();
    repository.summary = (termId) => repository.requested.length == 1
        ? pending.future
        : Future.value(
            AdminDashboardSummary(
              termId: termId,
              lecturerCount: 9,
              sectionCountsByStatus: const {'OPEN': 2},
            ),
          );
    await tester.pumpWidget(
      MaterialApp(
        home: AdminDashboard(authenticatedUser: admin, repository: repository),
      ),
    );
    await tester.pump();
    await tester.pumpWidget(
      MaterialApp(
        home: AdminDashboard(
          authenticatedUser: const F01User(
            accountId: 2,
            role: F01Role.admin,
            status: 'active',
            name: 'Admin mới',
          ),
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Admin mới'), findsWidgets);
    expect(find.text('9'), findsOneWidget);
    pending.complete(
      const AdminDashboardSummary(termId: 1, lecturerCount: 99),
    );
    await tester.pumpAndSettle();
    expect(find.text('99'), findsNothing);
    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('no session makes no protected calls or mock dashboard', (
    tester,
  ) async {
    final repository = _Repository();
    await pumpDashboard(tester, repository, user: null);
    expect(repository.termCalls, 0);
    expect(find.text('Chưa có phiên Admin được xác thực.'), findsOneWidget);
    expect(find.text('Lê Thanh Hùng'), findsNothing);
  });

  testWidgets('student role makes no Admin Dashboard calls', (tester) async {
    final repository = _Repository();
    await pumpDashboard(
      tester,
      repository,
      user: const F01User(
        accountId: 3,
        role: F01Role.student,
        status: 'active',
        name: 'Sinh viên',
      ),
    );
    expect(repository.termCalls, 0);
    expect(repository.requested, isEmpty);
  });

  testWidgets('an empty term shows an explicit zero-section state', (
    tester,
  ) async {
    final repository = _Repository();
    repository.terms = [term2];
    repository.summary = (termId) async => AdminDashboardSummary(
      termId: termId,
      lecturerCount: 0,
      totalSectionCount: 0,
      sectionCountsByStatus: const {
        'DRAFT': 0,
        'OPEN': 0,
        'IN_PROGRESS': 0,
        'CLOSED': 0,
        'COMPLETED': 0,
        'CANCELLED': 0,
      },
    );
    await pumpDashboard(tester, repository);
    expect(find.text('Học kỳ này chưa có lớp học phần.'), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-section-total')), findsOneWidget);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('shows error and retries the official RPC', (tester) async {
    final repository = _Repository();
    var fail = true;
    repository.summary = (termId) {
      if (fail) throw StateError('network');
      return Future.value(
        AdminDashboardSummary(termId: termId, lecturerCount: 5),
      );
    };
    await pumpDashboard(tester, repository);
    expect(find.text('Không tải được dữ liệu Dashboard.'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    expect(repository.termCalls, 2);
  });

  testWidgets('multiple terms without one ACTIVE use global summary only', (
    tester,
  ) async {
    final repository = _Repository()
      ..terms = [
        const AdminDashboardTerm(
          id: 1,
          academicYear: '2026-2027',
          name: 'Kỳ 1',
          status: 'PLANNED',
        ),
        term2,
      ];
    await pumpDashboard(tester, repository);
    expect(repository.requested, [null]);
    expect(
      find.text('Hãy chọn học kỳ để xem số liệu lớp học phần.'),
      findsOneWidget,
    );
  });

  testWidgets('late response from a previously selected term is ignored', (
    tester,
  ) async {
    final repository = _Repository();
    final old = Completer<AdminDashboardSummary>();
    repository.summary = (termId) {
      if (termId == 2) return old.future;
      return Future.value(
        AdminDashboardSummary(
          termId: termId,
          lecturerCount: termId == 1 ? 12 : 0,
          totalSectionCount: 3,
          sectionCountsByStatus: const {'OPEN': 3},
        ),
      );
    };
    await pumpDashboard(tester, repository);
    await tester.tap(find.byKey(const ValueKey('admin-term-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2026-2027 · Kỳ 2').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Học kỳ này chưa có lớp học phần.'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('admin-term-selector')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('2026-2027 · Kỳ 1').last);
    await tester.pumpAndSettle();
    old.complete(
      const AdminDashboardSummary(
        termId: 2,
        lecturerCount: 99,
        totalSectionCount: 99,
        sectionCountsByStatus: {'OPEN': 99},
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.requested, [1, 2, 1]);
    expect(find.text('99'), findsNothing);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('expired Admin session displays an authentication error', (
    tester,
  ) async {
    final repository = _Repository()
      ..summary = (termId) => throw StateError('AUTH_REQUIRED');
    await pumpDashboard(tester, repository);
    expect(find.textContaining('Phiên đăng nhập đã hết hạn'), findsOneWidget);
  });

  testWidgets('narrow screens and larger text can scroll every card', (
    tester,
  ) async {
    for (final width in [320.0, 393.0]) {
      for (final scale in [1.0, 1.8]) {
        final repository = _Repository();
        await pumpDashboard(
          tester,
          repository,
          width: width,
          textScale: scale,
        );
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('admin-registration-window-card')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  test(
    'official adapter maps global and term aggregates with one RPC each',
    () async {
      final calls = <int?>[];
      final source = ServerpodAdminDashboardRepository.fromRpc(
        getTermsRpc: () async => [
          AcademicTerm(
            id: 1,
            academicYear: '2026-2027',
            termName: 'Kỳ 1',
            status: 'ACTIVE',
            maxCreditsPerTerm: 28,
            startAt: DateTime.utc(2026, 9),
            endAt: DateTime.utc(2027, 1),
          ),
        ],
        getSummaryRpc: ({int? termId}) async {
          calls.add(termId);
          return _dto(termId: termId);
        },
      );
      expect((await source.getTerms()).single.label, '2026-2027 · Kỳ 1');
      final global = await source.getSummary();
      expect(global.studentCount, 123);
      expect(global.lecturerCount, 8);
      expect(global.courseCount, 42);
      expect(global.curriculumCount, 3);
      expect(global.sectionCount, isNull);
      final term = await source.getSummary(termId: 1);
      expect(term.termId, 1);
      expect(term.sectionCount, 4);
      expect(term.sectionCountsByStatus?['OPEN'], 3);
      expect(term.officialEnrollmentCount, 12);
      expect(term.totalCapacity, 20);
      expect(term.fillRatio, 0.6);
      expect(term.occupancyBuckets?['50–79%'], 2);
      expect(term.registrationStatus, 'OPEN');
      expect(calls, [null, 1]);
    },
  );

  test(
    'official zero stays zero and null fill rate stays unavailable',
    () async {
      final source = ServerpodAdminDashboardRepository.fromRpc(
        getTermsRpc: () async => [],
        getSummaryRpc: ({int? termId}) async =>
            _dto(termId: termId, empty: true),
      );
      final summary = await source.getSummary(termId: 1);
      expect(summary.studentCount, 0);
      expect(summary.sectionCount, 0);
      expect(summary.officialEnrollmentCount, 0);
      expect(summary.totalCapacity, 0);
      expect(summary.fillRatio, isNull);
    },
  );

  test('adapter rejects a term response for another term', () async {
    final source = ServerpodAdminDashboardRepository.fromRpc(
      getTermsRpc: () async => [],
      getSummaryRpc: ({int? termId}) async => _dto(termId: 2),
    );
    await expectLater(source.getSummary(termId: 1), throwsStateError);
  });
}

AdminDashboardSummaryDto _dto({int? termId, bool empty = false}) {
  final count = empty ? 0 : 1;
  return AdminDashboardSummaryDto(
    generatedAt: DateTime.utc(2026, 12, 15),
    accounts: AdminDashboardAccountSummaryDto(
      studentCount: empty ? 0 : 123,
      lecturerCount: empty ? 0 : 8,
      adminCount: 2,
    ),
    academic: AdminDashboardAcademicSummaryDto(
      courseCount: empty ? 0 : 42,
      curriculumCount: empty ? 0 : 3,
    ),
    termSummary: termId == null
        ? null
        : AdminDashboardTermSummaryDto(
            termId: termId,
            termName: 'Kỳ 1',
            totalSectionCount: empty ? 0 : 4,
            sectionCountsByStatus: [
              SectionStatusCountDto(
                statusCode: 'OPEN',
                statusName: 'Đang mở',
                count: empty ? 0 : 3,
              ),
              SectionStatusCountDto(
                statusCode: 'CLOSED',
                statusName: 'Đã đóng',
                count: count,
              ),
            ],
            officialEnrollmentCount: empty ? 0 : 12,
            totalCapacity: empty ? 0 : 20,
            fillRatePercent: empty ? null : 60,
            occupancyDistribution: OccupancyDistributionDto(
              under50: 0,
              from50To79: empty ? 0 : 2,
              from80To99: 0,
              atCapacity: 0,
              overCapacity: 0,
              zeroCapacity: 0,
            ),
            registrationWindow: RegistrationWindowSummaryDto(
              status: 'OPEN',
              serverNow: DateTime.utc(2026, 12, 15),
            ),
            gradeNotStartedCount: 0,
            gradeInProgressCount: 0,
            gradeCompletedCount: 0,
          ),
  );
}

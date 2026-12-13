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
    expect(find.text('Tỷ lệ lấp đầy: Chờ API tổng hợp'), findsOneWidget);
  });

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

  testWidgets('an empty term shows an explicit zero-section state', (
    tester,
  ) async {
    final repository = _Repository();
    repository.terms = [term2];
    repository.summary = (termId) async => AdminDashboardSummary(
      termId: termId,
      lecturerCount: 0,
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
    'adapter requests only pagination totals for six official statuses',
    () async {
      final calls = <(int?, String?, int, int)>[];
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
        getSectionsRpc:
            ({
              int? termId,
              int? teachingPhase,
              int? courseId,
              int? lecturerId,
              String? status,
              required int page,
              required int pageSize,
            }) async {
              calls.add((termId, status, page, pageSize));
              return CourseSectionPageDto(
                items: [],
                total: status == 'OPEN' ? 3 : 0,
                page: page,
                pageSize: pageSize,
              );
            },
        getLecturersPageRpc: (query, page, pageSize) async => LecturerPageDto(
          items: [],
          page: page,
          pageSize: pageSize,
          totalItems: 8,
          hasMore: true,
        ),
      );
      expect((await source.getTerms()).single.id, 1);
      final summary = await source.getSummary(termId: 1);
      expect(summary.lecturerCount, 8);
      expect(summary.sectionCount, 3);
      expect(summary.studentCount, isNull);
      expect(summary.officialEnrollmentCount, isNull);
      expect(calls, hasLength(6));
      expect(
        calls.every((call) => call.$1 == 1 && call.$3 == 1 && call.$4 == 1),
        isTrue,
      );
    },
  );
}

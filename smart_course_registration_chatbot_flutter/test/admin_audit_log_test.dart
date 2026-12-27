import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/core/navigation/app_navigation.dart';
import 'package:smart_course_registration_chatbot_flutter/core/navigation/app_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/audit_log/data/audit_log_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/audit_log/data/audit_log_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/audit_log/presentation/admin_audit_log_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';

AuditLogDto log(int id, {String action = 'SECTION_CANCELLED'}) => AuditLogDto(
  id: id,
  createdAt: DateTime.utc(2026, 12, 1, 9, 30),
  action: action,
  details: 'Đã hủy lớp CS101',
  actorAccountId: 7,
  actorName: 'Quản trị viên',
  actorEmail: 'admin@hcmute.edu.vn',
  actorRole: AccountRole.admin,
  targetAccountId: 12,
  targetEmail: 'student@hcmute.edu.vn',
);

AuditLogPage page(int number, {int total = 1, List<AuditLogDto>? items}) =>
    AuditLogPage.fromDto(
      AuditLogPageDto(
        items: items ?? [log(number)],
        total: total,
        page: number,
        pageSize: 20,
      ),
    );

class FakeAuditRepository implements AuditLogRepository {
  FakeAuditRepository(this.load);
  final Future<AuditLogPage> Function(AuditLogQuery) load;
  final queries = <AuditLogQuery>[];

  @override
  Future<AuditLogPage> getLogs(AuditLogQuery query) {
    queries.add(query);
    return load(query);
  }
}

class SessionGateway implements F01AuthGateway {
  SessionGateway(this.role);
  final F01Role role;

  F01User get user => F01User(
    accountId: 7,
    role: role,
    status: 'active',
    name: 'Người dùng',
  );

  @override
  Future<F01User> getCurrentUser() async => user;
  @override
  Future<F01User> signIn(String email, String password) async => user;
  @override
  Future<void> signOut() async {}
}

Future<void> pumpScreen(
  WidgetTester tester,
  FakeAuditRepository repository,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: AdminAuditLogScreen(repository: repository),
    ),
  );
  await tester.pump();
}

void main() {
  test(
    'RPC mapping passes all supported filters and preserves Backend fields',
    () async {
      String? capturedAction;
      int? actorId;
      DateTime? capturedFrom;
      DateTime? capturedTo;
      int? requestedPage;
      int? size;
      final repository = ServerpodAuditLogRepository.fromRpc(({
        action,
        actorAccountId,
        from,
        to,
        required page,
        required pageSize,
      }) async {
        capturedAction = action;
        actorId = actorAccountId;
        capturedFrom = from;
        capturedTo = to;
        requestedPage = page;
        size = pageSize;
        return AuditLogPageDto(
          items: [log(19)],
          total: 35,
          page: page,
          pageSize: pageSize,
        );
      });
      final result = await repository.getLogs(
        AuditLogQuery(
          action: 'SECTION_CANCELLED',
          actorAccountId: 7,
          from: DateTime(2026, 12, 1),
          to: DateTime(2026, 12, 2, 23, 59),
          page: 2,
          pageSize: 20,
        ),
      );
      expect(capturedAction, 'SECTION_CANCELLED');
      expect(actorId, 7);
      expect(capturedFrom, DateTime(2026, 12, 1).toUtc());
      expect(capturedTo, DateTime(2026, 12, 2, 23, 59).toUtc());
      expect(requestedPage, 2);
      expect(size, 20);
      expect(result.total, 35);
      expect(result.pageCount, 2);
      expect(result.items.single.actorLabel, 'Quản trị viên');
      expect(result.items.single.targetLabel, 'student@hcmute.edu.vn');
      expect(result.items.single.details, 'Đã hủy lớp CS101');
    },
  );

  testWidgets('loading, list, detail, filtering and pagination', (
    tester,
  ) async {
    final first = Completer<AuditLogPage>();
    final repository = FakeAuditRepository((query) {
      if (query.page == 2) return Future.value(page(2, total: 25));
      if (query.action != null) return Future.value(page(1, total: 1));
      return first.future;
    });
    await pumpScreen(tester, repository);
    expect(find.byKey(const ValueKey('audit-loading')), findsOneWidget);
    first.complete(page(1, total: 25));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('audit-row-1')), findsOneWidget);
    expect(find.textContaining('Quản trị viên'), findsWidgets);
    expect(find.textContaining('student@hcmute.edu.vn'), findsWidgets);
    await tester.ensureVisible(find.byKey(const ValueKey('audit-row-1')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('audit-row-1')),
        matching: find.byType(ListTile),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nhật ký #1'), findsOneWidget);
    expect(find.text('Đã hủy lớp CS101'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('audit-next')));
    await tester.tap(find.byKey(const ValueKey('audit-next')));
    await tester.pumpAndSettle();
    expect(repository.queries.last.page, 2);
    expect(find.byKey(const ValueKey('audit-row-2')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('audit-action')),
      'section_cancelled',
    );
    await tester.enterText(find.byKey(const ValueKey('audit-actor')), '7');
    tester.testTextInput.hide();
    await tester.ensureVisible(find.byKey(const ValueKey('audit-apply')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-apply')));
    await tester.pumpAndSettle();
    expect(repository.queries.last.action, 'SECTION_CANCELLED');
    expect(repository.queries.last.actorAccountId, 7);
    expect(repository.queries.last.page, 1);
  });

  testWidgets('empty, error and retry', (tester) async {
    var calls = 0;
    final repository = FakeAuditRepository((query) async {
      calls++;
      if (calls == 1) throw StateError('offline');
      return page(1, total: 0, items: []);
    });
    await pumpScreen(tester, repository);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('audit-error')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('audit-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('audit-empty')), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('late filter response cannot replace current results', (
    tester,
  ) async {
    final old = Completer<AuditLogPage>();
    final repository = FakeAuditRepository(
      (query) => query.action == null
          ? old.future
          : Future.value(page(1, items: [log(3)])),
    );
    await pumpScreen(tester, repository);
    await tester.enterText(find.byKey(const ValueKey('audit-action')), 'new');
    await tester.tap(find.byKey(const ValueKey('audit-apply')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('audit-row-3')), findsOneWidget);
    old.complete(page(1, items: [log(4)]));
    await tester.pump();
    expect(find.byKey(const ValueKey('audit-row-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('audit-row-4')), findsNothing);
  });

  testWidgets('Admin Drawer opens F35; other roles cannot navigate to it', (
    tester,
  ) async {
    final repository = FakeAuditRepository((query) async => page(1));
    for (final role in F01Role.values) {
      await tester.pumpWidget(
        AuditLogRepositoryScope(
          repository: repository,
          child: SmartCourseApp(f01Gateway: SessionGateway(role)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
      await tester.pumpAndSettle();
      if (role == F01Role.admin) {
        expect(find.text('Nhật ký quản trị'), findsOneWidget);
        await tester.tap(find.text('Nhật ký quản trị'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('audit-row-1')), findsOneWidget);
        expect(repository.queries, isNotEmpty);
      } else {
        expect(find.text('Nhật ký quản trị'), findsNothing);
        expect(destinationsByRole[role], isNot(contains(AppScreen.auditLogs)));
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}

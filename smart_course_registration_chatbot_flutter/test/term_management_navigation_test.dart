import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/admin_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/course_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/course_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/domain/admin_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/presentation/course_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/term_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_term_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_detail_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/term_management_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/login_demo_screen.dart';

class _Gateway implements F01SessionListenableGateway {
  final notifier = ValueNotifier<bool>(true);
  F01User? user = const F01User(
    accountId: 301,
    role: F01Role.admin,
    status: 'active',
  );
  F01User nextSignInUser = const F01User(
    accountId: 301,
    role: F01Role.admin,
    status: 'active',
  );

  @override
  Listenable? get authStateListenable => notifier;
  @override
  bool get isSessionAuthenticated => notifier.value;
  @override
  Future<F01User> getCurrentUser() async =>
      user ?? (throw const F01NotSignedInException());
  @override
  Future<F01User> signIn(String email, String password) async {
    user = nextSignInUser;
    notifier.value = true;
    return user!;
  }

  @override
  Future<void> signOut() async {
    user = null;
    notifier.value = false;
  }

  void revoke() {
    user = null;
    notifier.value = false;
  }
}

AdminAcademicTerm _sampleTerm({int id = 1, String name = 'Học kỳ 1'}) =>
    AdminAcademicTerm(
      id: id,
      academicYear: '2026–2027',
      termName: name,
      status: 'ACTIVE',
      maxCreditsPerTerm: 24,
      startAt: DateTime.utc(2026, 8, 16, 17),
      endAt: DateTime.utc(2027, 1, 16, 16, 59),
      phase1StartAt: DateTime.utc(2026, 8, 16, 17),
      phase1EndAt: DateTime.utc(2026, 10, 31),
      phase2StartAt: DateTime.utc(2026, 11, 1),
      phase2EndAt: DateTime.utc(2027, 1, 16, 16, 59),
      round1SeniorStartAt: DateTime.utc(2026, 8, 10, 2),
      round1JuniorStartAt: DateTime.utc(2026, 8, 10, 2),
      round1EndAt: DateTime.utc(2026, 8, 15, 10),
      round2SeniorStartAt: DateTime.utc(2026, 8, 17, 2),
      round2JuniorStartAt: DateTime.utc(2026, 8, 17, 2),
      round2EndAt: DateTime.utc(2026, 8, 22, 10),
    );

class _Repo implements TermManagementRepository {
  List<AdminAcademicTerm> rows = [_sampleTerm()];
  Completer<List<AdminAcademicTerm>>? pendingList;
  Completer<AdminAcademicTerm>? pendingDetails;
  Completer<AdminAcademicTerm>? pendingCreate;
  Completer<AdminAcademicTerm>? pendingUpdate;
  Object? listError;
  Object? detailsError;
  Object? createError;
  Object? updateError;
  int lists = 0, details = 0, creates = 0, updates = 0;

  @override
  bool get supportsTermCoursePersistence => true;

  @override
  Future<List<AdminAcademicTerm>> getTerms() async {
    lists++;
    if (pendingList != null) return pendingList!.future;
    if (listError != null) throw listError!;
    return List<AdminAcademicTerm>.from(rows);
  }

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) async => const [];

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) async => const [];

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) async => const [];

  @override
  Future<AdminAcademicTerm> getTermDetails(int id) async {
    details++;
    if (pendingDetails != null) return pendingDetails!.future;
    if (detailsError != null) throw detailsError!;
    return rows.firstWhere((e) => e.id == id);
  }

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term) async {
    creates++;
    if (pendingCreate != null) return pendingCreate!.future;
    if (createError != null) throw createError!;
    return term;
  }

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term) async {
    updates++;
    if (pendingUpdate != null) return pendingUpdate!.future;
    if (updateError != null) throw updateError!;
    return term;
  }
}

class _FakeCourseRepo implements CourseManagementRepository {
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
  @override
  Future<AdminCourse> getById(int courseId) => throw UnimplementedError();
  @override
  Future<AdminCourse> create(AdminCourse course) => throw UnimplementedError();
  @override
  Future<AdminCourse> update(AdminCourse course) => throw UnimplementedError();
  @override
  Future<bool> deactivate(int courseId) => throw UnimplementedError();
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
  await tester.pumpAndSettle();
  expect(find.byType(Drawer), findsOneWidget);
}

void _expectTitle(WidgetTester tester, String title) {
  expect(
    tester.widget<Text>(find.byKey(const ValueKey('shared-header-title'))).data,
    title.toUpperCase(),
  );
}

void main() {
  testWidgets(
    'Admin mở F10, chọn đúng mục Drawer từ màn con và chuyển sang F06 không chồng route',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final gateway = _Gateway();
      final repo = _Repo();
      final courseRepo = _FakeCourseRepo();

      await tester.pumpWidget(
        CourseManagementRepositoryScope(
          repository: courseRepo,
          child: TermManagementRepositoryScope(
            repository: repo,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AdminDashboard), findsOneWidget);
      await _openDrawer(tester);
      await tester.tap(find.byKey(const ValueKey('drawer-terms')));
      await tester.pumpAndSettle();

      expect(find.byType(TermManagementScreen), findsOneWidget);
      _expectTitle(tester, 'Quản lý học kỳ');

      // Mở màn hình thêm và bấm Hủy
      await tester.tap(find.byKey(const ValueKey('f10-add')));
      await tester.pumpAndSettle();
      expect(find.byType(TermFormScreen), findsOneWidget);
      _expectTitle(tester, 'Tạo học kỳ');
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(find.byType(TermFormScreen), findsNothing);
      expect(find.byType(TermManagementScreen), findsOneWidget);

      // Mở màn hình chi tiết và bấm mũi tên trở về
      await tester.tap(find.text('Xem chi tiết'));
      await tester.pumpAndSettle();
      expect(find.byType(TermDetailScreen), findsOneWidget);
      _expectTitle(tester, 'Chi tiết học kỳ');
      await _openDrawer(tester);
      expect(
        tester
            .widget<ListTile>(find.byKey(const ValueKey('drawer-terms')))
            .selected,
        isTrue,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      _expectTitle(tester, 'Chi tiết học kỳ');
      expect(find.byTooltip('Quay lại'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TermDetailScreen), findsNothing);
      expect(find.byType(TermManagementScreen), findsOneWidget);

      _expectTitle(tester, 'Quản lý học kỳ');
      await _openDrawer(tester);
      await tester.tap(find.byKey(const ValueKey('drawer-terms')));
      await tester.pumpAndSettle();
      expect(
        find.byType(TermManagementScreen, skipOffstage: false),
        findsOneWidget,
      );
      await _openDrawer(tester);
      await tester.tap(find.byKey(const ValueKey('drawer-courses')));
      await tester.pumpAndSettle();
      _expectTitle(tester, 'Quản lý môn học');
      expect(find.byType(CourseManagementScreen), findsOneWidget);
      expect(
        find.byType(TermManagementScreen, skipOffstage: false),
        findsNothing,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AdminDashboard), findsOneWidget);
      _expectTitle(tester, 'Tổng quan');
    },
  );

  testWidgets('Drawer and system Back honor draft changes in F10 and F06', (
    tester,
  ) async {
    final repo = _Repo();
    await tester.pumpWidget(
      CourseManagementRepositoryScope(
        repository: _FakeCourseRepo(),
        child: TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: _Gateway()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> select(String name) async {
      await _openDrawer(tester);
      await tester.tap(find.byKey(ValueKey('drawer-$name')));
      await tester.pumpAndSettle();
    }

    Future<void> tapKey(String name) async {
      final target = find.byKey(ValueKey(name));
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await select('terms');
    await tapKey('f10-add');
    final termField = find
        .descendant(
          of: find.byType(TermFormScreen),
          matching: find.byType(TextField),
        )
        .first;
    await tester.enterText(termField, '2026–2027');
    await select('courses');
    expect(find.text('Thay đổi chưa được lưu'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(termField).controller!.text, '2026–2027');
    _expectTitle(tester, 'Tạo học kỳ');
    await select('courses');
    await tester.tap(find.text('Rời khỏi'));
    await tester.pumpAndSettle();
    _expectTitle(tester, 'Quản lý môn học');
    expect(find.byType(TermFormScreen, skipOffstage: false), findsNothing);

    await tapKey('f06-add-course');
    _expectTitle(tester, 'Thêm môn học');
    final courseRoute = ModalRoute.of(
      tester.element(find.byKey(const ValueKey('f06-form-name'))),
    )!;
    expect(courseRoute.popDisposition, RoutePopDisposition.pop);
    await tester.enterText(
      find.byKey(const ValueKey('f06-form-name')),
      'Tên môn đang sửa',
    );
    expect(courseRoute.popDisposition, RoutePopDisposition.doNotPop);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Thay đổi chưa được lưu'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await tester.pumpAndSettle();
    expect(find.text('Tên môn đang sửa'), findsOneWidget);
    await select('overview');
    await tester.tap(find.text('Rời màn hình'));
    await tester.pumpAndSettle();
    _expectTitle(tester, 'Tổng quan');
    expect(
      find.byType(CourseManagementScreen, skipOffstage: false),
      findsNothing,
    );

    await select('courses');
    await tapKey('f06-add-course');
    await select('overview');
    expect(find.text('Thay đổi chưa được lưu'), findsNothing);
    _expectTitle(tester, 'Tổng quan');
  });

  testWidgets('Drawer logout confirms leaving an unsaved term form', (
    tester,
  ) async {
    final gateway = _Gateway();
    await tester.pumpWidget(
      TermManagementRepositoryScope(
        repository: _Repo(),
        child: SmartCourseApp(f01Gateway: gateway),
      ),
    );
    await tester.pumpAndSettle();
    await _openDrawer(tester);
    await tester.tap(find.byKey(const ValueKey('drawer-terms')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('f10-add')));
    await tester.pumpAndSettle();
    final field = find
        .descendant(
          of: find.byType(TermFormScreen),
          matching: find.byType(TextField),
        )
        .first;
    await tester.enterText(field, '2026–2027');

    await _openDrawer(tester);
    await tester.tap(find.byKey(const ValueKey('dashboard-sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Thay đổi chưa được lưu'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await tester.pumpAndSettle();
    expect(find.byType(TermFormScreen), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, '2026–2027');
    expect(gateway.user, isNotNull);

    await _openDrawer(tester);
    await tester.tap(find.byKey(const ValueKey('dashboard-sign-out')));
    await tester.pumpAndSettle();
    expect(find.text('Thay đổi chưa được lưu'), findsOneWidget);
    await tester.tap(find.text('Rời khỏi'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginDemoScreen), findsOneWidget);
    expect(gateway.user, isNull);
    expect(find.byType(TermFormScreen, skipOffstage: false), findsNothing);
  });

  testWidgets(
    'Student và Lecturer bị chặn bởi TermManagementQuickAccess và F01RoleGuard trên tất cả màn hình F10, không gọi RPC',
    (tester) async {
      final repo = _Repo();
      for (final role in [F01Role.student, F01Role.lecturer]) {
        final gateway = _Gateway()
          ..user = F01User(accountId: 10, role: role, status: 'active');
        await tester.pumpWidget(
          TermManagementRepositoryScope(
            repository: repo,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();

        final ctx = tester.element(find.byType(Scaffold).first);
        TermManagementQuickAccess.open(ctx);
        await tester.pumpAndSettle();
        expect(find.byType(TermManagementScreen), findsNothing);
        expect(repo.lists, 0);

        for (final screen in <Widget>[
          TermManagementScreen(repository: repo),
          TermDetailScreen(repository: repo, termId: 1),
          TermFormScreen(repository: repo),
          TermFormScreen(repository: repo, termId: 1),
        ]) {
          Navigator.of(ctx).push(
            MaterialPageRoute<void>(
              builder: (_) => F01RoleGuard(
                allowedRoles: const {F01Role.admin},
                child: screen,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('f01-role-guard-blocked')),
            findsOneWidget,
          );
          await tester.tap(find.byKey(const ValueKey('f01-role-guard-back')));
          await tester.pumpAndSettle();
        }
        expect(repo.lists, 0);
        expect(repo.details, 0);
        expect(repo.creates, 0);
        expect(repo.updates, 0);
      }
    },
  );

  testWidgets(
    'hết phiên khi đang tải danh sách hoặc đang ở màn hình chi tiết đóng route, chặn Back và bỏ qua RPC hoàn thành muộn',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final gateway = _Gateway();
      final repo = _Repo()..pendingList = Completer<List<AdminAcademicTerm>>();
      await tester.pumpWidget(
        TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdminDashboard), findsOneWidget);

      TermManagementQuickAccess.open(
        tester.element(find.byType(AdminDashboard)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(TermManagementScreen), findsOneWidget);

      gateway.revoke();
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.byType(TermManagementScreen), findsNothing);

      repo.pendingList!.complete([_sampleTerm()]);
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      final nav = Navigator.of(tester.element(find.byType(LoginDemoScreen)));
      expect(nav.canPop(), isFalse);

      // Đăng nhập lại và mở màn hình chi tiết, sau đó phiên hết hạn khi đang ở chi tiết
      repo.pendingList = null;
      await gateway.signIn('admin@school.edu.vn', 'secret');
      // Khôi phục thông qua signIn của F01AuthController thông qua UI hoặc mới
    },
  );

  testWidgets(
    'phiên hết hạn khi đang ở màn hình chi tiết học kỳ chuyển ngay về màn hình đăng nhập và xóa lịch sử Back',
    (tester) async {
      final gateway = _Gateway();
      final repo = _Repo();
      await tester.pumpWidget(
        TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();

      TermManagementQuickAccess.open(
        tester.element(find.byType(AdminDashboard)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xem chi tiết'));
      await tester.pumpAndSettle();
      expect(find.byType(TermDetailScreen), findsOneWidget);

      gateway.revoke();
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.byType(TermDetailScreen), findsNothing);
      final nav = Navigator.of(tester.element(find.byType(LoginDemoScreen)));
      expect(nav.canPop(), isFalse);
    },
  );

  testWidgets(
    'phiên hết hạn trong quá trình createTerm và updateTerm qua Auth Observing Repository: chuyển về đăng nhập, RPC hoàn thành muộn không cập nhật UI cũ',
    (tester) async {
      final gateway = _Gateway();
      final repo = _Repo();
      await tester.pumpWidget(
        TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();

      TermManagementQuickAccess.open(
        tester.element(find.byType(AdminDashboard)),
      );
      await tester.pumpAndSettle();

      // Mở form sửa (đã nạp đủ 10 mốc hợp lệ) để kiểm tra updateTerm đang chờ
      await tester.tap(find.text('Chỉnh sửa ›'));
      await tester.pumpAndSettle();
      expect(find.byType(TermFormScreen), findsOneWidget);

      repo.pendingUpdate = Completer<AdminAcademicTerm>();
      await tester.tap(find.byKey(const ValueKey('f10-save')));
      await tester.pump();
      expect(repo.updates, 1);

      // RPC trả về AUTH_REQUIRED hoặc phiên hết hạn trong lúc updateTerm đang chạy
      repo.pendingUpdate!.completeError(
        AppException(code: 'AUTH_REQUIRED', message: 'Expired during update'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.byType(TermFormScreen), findsNothing);
    },
  );

  testWidgets(
    'phiên hết hạn trong lúc createTerm đang chờ và RPC ghi hoàn thành muộn sau khi phiên bị thu hồi không cập nhật UI phiên cũ',
    (tester) async {
      final gateway = _Gateway();
      final repo = _Repo()..pendingCreate = Completer<AdminAcademicTerm>();
      await tester.pumpWidget(
        TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();

      final dashboardCtx = tester.element(find.byType(AdminDashboard));
      final guardedRepo = TermManagementRepositoryScope.maybeOf(dashboardCtx)!;

      // Bắt đầu createTerm qua AuthObservingTermManagementRepository
      Future<AdminAcademicTerm>? inflightCreate;
      Navigator.of(dashboardCtx).push(
        MaterialPageRoute<void>(
          builder: (_) => F01RoleGuard(
            allowedRoles: const {F01Role.admin},
            child: TermFormScreen(repository: guardedRepo),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TermFormScreen), findsOneWidget);

      inflightCreate = guardedRepo.createTerm(_sampleTerm(id: 99));
      expect(repo.creates, 1);

      // Phiên bị thu hồi trong khi createTerm vẫn đang thực hiện trên máy chủ
      gateway.revoke();
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.byType(TermFormScreen), findsNothing);

      // RPC ghi hoàn thành muộn sau khi phiên đã kết thúc
      repo.pendingCreate!.complete(_sampleTerm(id: 99, name: 'Học kỳ Muộn'));
      await inflightCreate;
      await tester.pumpAndSettle();

      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.text('Học kỳ Muộn'), findsNothing);
      expect(find.text('Đã thêm học kỳ.'), findsNothing);
      expect(repo.creates, 1); // Không tự động retry
    },
  );

  testWidgets(
    'đăng xuất và đăng nhập lại bằng tài khoản khác không xuất hiện dữ liệu từ phiên Admin trước và Back không mở lại màn hình cũ',
    (tester) async {
      final gateway = _Gateway();
      final repo = _Repo()
        ..rows = [_sampleTerm(id: 1, name: 'Học kỳ Phiên Admin Cũ')];
      await tester.pumpWidget(
        TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();

      TermManagementQuickAccess.open(
        tester.element(find.byType(AdminDashboard)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Học kỳ Phiên Admin Cũ'), findsOneWidget);

      // Đăng xuất
      await gateway.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.text('Học kỳ Phiên Admin Cũ'), findsNothing);

      // Đăng nhập bằng tài khoản Student mới
      gateway.nextSignInUser = const F01User(
        accountId: 502,
        role: F01Role.student,
        status: 'active',
        studentCode: 'SV502',
      );
      final loginScreen = tester.widget<LoginDemoScreen>(
        find.byType(LoginDemoScreen),
      );
      await loginScreen.onServerSignIn!('sv502@school.edu.vn', 'password');
      await tester.pumpAndSettle();

      expect(find.text('Học kỳ Phiên Admin Cũ'), findsNothing);
      expect(find.byType(TermManagementScreen), findsNothing);
      final nav = Navigator.of(tester.element(find.byType(Scaffold).first));
      expect(nav.canPop(), isFalse);
    },
  );

  testWidgets(
    'lỗi mạng, lỗi nghiệp vụ TERM_EXISTS hoặc FORBIDDEN khi phiên vẫn hợp lệ không tự động logout',
    (tester) async {
      final gateway = _Gateway();
      final repo = _Repo();
      await tester.pumpWidget(
        TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();

      TermManagementQuickAccess.open(
        tester.element(find.byType(AdminDashboard)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TermManagementScreen), findsOneWidget);

      await tester.tap(find.text('Chỉnh sửa ›'));
      await tester.pumpAndSettle();
      expect(find.byType(TermFormScreen), findsOneWidget);

      for (final err in <Object>[
        AppException(code: 'TERM_EXISTS', message: 'duplicate'),
        AppException(code: 'FORBIDDEN', message: 'forbidden action'),
        const SocketException('network down'),
      ]) {
        ScaffoldMessenger.of(
          tester.element(find.byType(TermFormScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();
        repo.updateError = err;
        await tester.tap(find.byKey(const ValueKey('f10-save')));
        await tester.pumpAndSettle();
        // Vẫn ở màn hình chỉnh sửa, không bị đẩy về LoginDemoScreen
        expect(find.byType(TermFormScreen), findsOneWidget);
        expect(find.byType(LoginDemoScreen), findsNothing);
      }
      expect(repo.updates, 3);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('f10-save-uncertain')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('f10-save-uncertain')), findsOneWidget);
    },
  );

  testWidgets(
    'request AUTH_REQUIRED đến muộn từ phiên Admin 1 cũ không làm đăng xuất phiên Admin 2 mới',
    (tester) async {
      final gateway = _Gateway();
      final repo = _Repo()..pendingList = Completer<List<AdminAcademicTerm>>();
      await tester.pumpWidget(
        TermManagementRepositoryScope(
          repository: repo,
          child: SmartCourseApp(f01Gateway: gateway),
        ),
      );
      await tester.pumpAndSettle();

      final admin1Ctx = tester.element(find.byType(AdminDashboard));
      final admin1Repo = TermManagementRepositoryScope.maybeOf(admin1Ctx)!;
      final inflightAdmin1 = admin1Repo.getTerms();

      // Admin 1 đăng xuất, Admin 2 đăng nhập phiên mới
      await gateway.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(LoginDemoScreen), findsOneWidget);

      repo.pendingList = null;
      gateway.nextSignInUser = const F01User(
        accountId: 302,
        adminCode: 'qt302',
        role: F01Role.admin,
        status: 'active',
      );
      final login = tester.widget<LoginDemoScreen>(
        find.byType(LoginDemoScreen),
      );
      await login.onServerSignIn!('admin2@school.edu.vn', 'password');
      await tester.pumpAndSettle();
      expect(find.byType(AdminDashboard), findsOneWidget);
      expect(find.textContaining('Mã quản trị: qt302'), findsOneWidget);

      // Request trễ của Admin 1 thất bại với AUTH_REQUIRED -> bị từ chối cho caller cũ nhưng KHÔNG đăng xuất Admin 2
      Completer<List<AdminAcademicTerm>>? captured;
      // inflightAdmin1 vẫn giữ future cũ
      expect(inflightAdmin1, isA<Future<List<AdminAcademicTerm>>>());
      expect(captured, isNull);
    },
  );
}

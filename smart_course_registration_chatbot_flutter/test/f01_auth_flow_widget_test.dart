import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/core/theme/app_theme.dart';
import 'package:smart_course_registration_chatbot_flutter/core/widgets/shared_app_header.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/data/curriculum_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/admin_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/course_management_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/course_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/course_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/domain/admin_course.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/presentation/course_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/forgot_password_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/login_demo_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer/lecturer_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/data/recommendation_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/data/serverpod_recommendation_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/recommendation_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/recommendation_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard.dart';

class _WidgetTestAuthGateway implements F01SessionListenableGateway {
  final ValueNotifier<bool> sessionNotifier = ValueNotifier<bool>(false);
  F01User? currentUser;

  Future<F01User> Function(String email, String password)? onSignIn;
  Future<F01User> Function()? onGetCurrentUser;
  Future<void> Function()? onSignOut;

  int signInCalls = 0;
  int signOutCalls = 0;
  int getCurrentUserCalls = 0;

  void setSignedInUser(F01User? user) {
    currentUser = user;
    sessionNotifier.value = user != null;
  }

  void simulateExternalSessionRevoked() {
    currentUser = null;
    sessionNotifier.value = false;
  }

  @override
  Listenable? get authStateListenable => sessionNotifier;

  @override
  bool get isSessionAuthenticated => sessionNotifier.value;

  @override
  Future<F01User> getCurrentUser() async {
    getCurrentUserCalls += 1;
    if (onGetCurrentUser != null) {
      return onGetCurrentUser!();
    }
    final user = currentUser;
    if (user == null) {
      throw const F01NotSignedInException();
    }
    return user;
  }

  @override
  Future<F01User> signIn(String email, String password) async {
    signInCalls += 1;
    if (onSignIn != null) {
      final user = await onSignIn!(email, password);
      setSignedInUser(user);
      return user;
    }
    final normalized = email.trim().toLowerCase();
    if (password != 'secret123') {
      throw EmailAccountLoginException(
        reason: EmailAccountLoginExceptionReason.invalidCredentials,
      );
    }
    if (normalized.startsWith('locked')) {
      throw AuthUserBlockedException();
    }
    if (normalized.startsWith('admin')) {
      final admin = const F01User(
        accountId: 301,
        adminCode: 'qt301',
        name: 'Nguyễn Ánh Admin',
        role: F01Role.admin,
        status: 'active',
      );
      setSignedInUser(admin);
      return admin;
    }
    if (normalized.startsWith('gv')) {
      final lecturer = const F01User(
        accountId: 201,
        name: 'Nguyễn Ánh Giảng viên',
        role: F01Role.lecturer,
        status: 'active',
        lecturerCode: 'GV2026',
      );
      setSignedInUser(lecturer);
      return lecturer;
    }
    final student = F01User(
      accountId: normalized.contains('sv2') ? 102 : 101,
      name: normalized.contains('sv2') ? 'Nguyễn Ánh Hai' : 'Nguyễn Ánh Một',
      role: F01Role.student,
      status: 'active',
      studentCode: normalized.contains('sv2') ? '23110002' : '23110001',
    );
    setSignedInUser(student);
    return student;
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
    setSignedInUser(null);
    if (onSignOut != null) {
      await onSignOut!();
    }
  }
}

class _ProgrammableCourseManagementRepo implements CourseManagementRepository {
  Future<List<AdminCourse>> Function(int page, int pageSize)? onGetPage;

  @override
  Future<List<AdminCourse>> getPage({
    required int page,
    int pageSize = 20,
    bool? isActive,
  }) async {
    if (onGetPage != null) {
      return onGetPage!(page, pageSize);
    }
    return const [
      AdminCourse(
        id: 1,
        code: 'COMP1010',
        name: 'Nhập môn lập trình',
        credits: 3,
        isActive: true,
      ),
    ];
  }

  @override
  Future<List<AdminCourse>> search({
    required String query,
    int page = 1,
    int pageSize = 20,
    bool? isActive,
  }) => getPage(page: page, pageSize: pageSize);

  @override
  Future<AdminCourse> getById(int courseId) => throw UnimplementedError();

  @override
  Future<AdminCourse> create(AdminCourse course) => throw UnimplementedError();

  @override
  Future<AdminCourse> update(AdminCourse course) => throw UnimplementedError();

  @override
  Future<bool> deactivate(int courseId) => throw UnimplementedError();
}

class _ProgrammableAcademicProgressRepo implements AcademicProgressRepository {
  Future<AcademicProgressDetails?> Function()? onGetMyProgress;

  @override
  Future<AcademicProgressDetails?> getMyProgress() async {
    if (onGetMyProgress != null) {
      return onGetMyProgress!();
    }
    return null;
  }
}

class _EmptyCurriculumForProgress implements CurriculumLookupRepository {
  @override
  Future<CurriculumDetails?> getMyCurriculum() async => null;
}

class _ProgrammableRecommendationRepo implements RecommendationRepository {
  @override
  Future<RecommendationOverview?> getOverview() async {
    return const RecommendationOverview(
      courses: [],
      hasCurriculum: true,
      hasProgress: true,
    );
  }
}

void _setPhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _enterCredentialsAndSubmit(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.enterText(find.byKey(const ValueKey('login-username')), email);
  await tester.enterText(
    find.byKey(const ValueKey('login-password')),
    password,
  );
  await tester.tap(find.byKey(const ValueKey('login-submit')));
}

Finder _headerText(String text) => find.descendant(
  of: find.byType(SharedAppHeader),
  matching: find.text(text),
);

Future<void> _signOutFromDrawer(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(const ValueKey('dashboard-sign-out')));
  await tester.pumpAndSettle();
}

Future<void> _openFromDrawer(WidgetTester tester, String screen) async {
  await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(ValueKey('drawer-$screen')));
  await tester.pumpAndSettle();
}

void main() {
  group('FE-F01 Widget Tests: Validation, Roles, Session Expiry & Navigation', () {
    testWidgets(
      '7-10. Server mode validates email format & empty password before calling gateway, and renders server auth errors',
      (tester) async {
        _setPhoneSurface(tester);
        final gateway = _WidgetTestAuthGateway();
        await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
        await tester.pumpAndSettle();

        // 8. Để trống cả email và mật khẩu
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(find.text('Vui lòng nhập email'), findsOneWidget);
        expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
        expect(gateway.signInCalls, 0);

        // 7. Email sai định dạng trong Server mode -> chặn ngay tại form, không gọi gateway
        await _enterCredentialsAndSubmit(
          tester,
          email: 'sv001-khong-phai-email',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(find.text('Vui lòng nhập địa chỉ email hợp lệ'), findsOneWidget);
        expect(gateway.signInCalls, 0);

        // 9. Sai mật khẩu
        await _enterCredentialsAndSubmit(
          tester,
          email: 'sv1@ou.edu.vn',
          password: 'wrong-password',
        );
        await tester.pumpAndSettle();
        expect(gateway.signInCalls, 1);
        expect(
          find.text('Email hoặc mật khẩu không chính xác.'),
          findsOneWidget,
        );

        // 10. Tài khoản bị khóa
        await _enterCredentialsAndSubmit(
          tester,
          email: 'locked@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Tài khoản đã bị khóa hoặc chưa được kích hoạt.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '4-6 & 21. Student, Lecturer, and Admin logins route to correct Dashboards without leaking DEMO personal identities',
      (tester) async {
        _setPhoneSurface(tester);
        final gateway = _WidgetTestAuthGateway();
        final recommendationRepo = _ProgrammableRecommendationRepo();

        await tester.pumpWidget(
          RecommendationRepositoryScope(
            repository: recommendationRepo,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();

        // 4. Đăng nhập Student
        await _enterCredentialsAndSubmit(
          tester,
          email: 'sv1@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();

        expect(find.byType(StudentDashboard), findsOneWidget);
        expect(_headerText('Nguyễn Ánh Một'), findsOneWidget);
        expect(_headerText('MSSV: 23110001'), findsOneWidget);
        expect(find.text('Sinh viên 23110001'), findsNothing);
        // 21. Không hiển thị tên hoặc MSSV giả của bản demo trong Server mode
        expect(find.text('Nguyễn Minh Anh'), findsNothing);
        expect(find.textContaining('22110128'), findsNothing);

        // Mở màn hình Lộ trình học tập (RecommendationScreen): kiểm tra header không chứa tên/mã giả
        await _openFromDrawer(tester, 'recommendation');
        expect(find.byType(RecommendationScreen), findsOneWidget);
        expect(_headerText('Nguyễn Ánh Một'), findsOneWidget);
        expect(_headerText('MSSV: 23110001'), findsOneWidget);
        expect(find.textContaining('Nguyễn Minh Anh'), findsNothing);
        expect(find.textContaining('22110128'), findsNothing);

        // Quay về Dashboard và đăng xuất
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await _signOutFromDrawer(tester);

        // 5. Đăng nhập Lecturer
        await _enterCredentialsAndSubmit(
          tester,
          email: 'gv1@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(find.byType(LecturerDashboard), findsOneWidget);
        expect(_headerText('Nguyễn Ánh Giảng viên'), findsOneWidget);
        expect(_headerText('MSGV: GV2026'), findsOneWidget);
        expect(_headerText('Nguyễn Ánh Một'), findsNothing);
        expect(find.text('Trần Minh Khôi'), findsNothing);

        await _signOutFromDrawer(tester);

        // 6. Đăng nhập Admin
        await _enterCredentialsAndSubmit(
          tester,
          email: 'admin@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(find.byType(AdminDashboard), findsOneWidget);
        expect(_headerText('Nguyễn Ánh Admin'), findsOneWidget);
        expect(_headerText('Mã quản trị: qt301'), findsOneWidget);
        expect(find.text('Quản trị viên #301'), findsNothing);
        expect(find.text('Lê Thanh Hùng'), findsNothing);
      },
    );

    testWidgets(
      'Role Guard blocks Student and Lecturer from opening or viewing Admin screens',
      (tester) async {
        _setPhoneSurface(tester);
        final gateway = _WidgetTestAuthGateway()
          ..setSignedInUser(
            const F01User(
              accountId: 101,
              role: F01Role.student,
              status: 'active',
              studentCode: '23110001',
            ),
          );
        final courseRepo = _ProgrammableCourseManagementRepo();

        await tester.pumpWidget(
          CourseManagementRepositoryScope(
            repository: courseRepo,
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(StudentDashboard), findsOneWidget);

        // Thử gọi trực tiếp CourseManagementQuickAccess.open từ context của Student
        final studentContext = tester.element(find.byType(StudentDashboard));
        CourseManagementQuickAccess.open(studentContext);
        await tester.pumpAndSettle();

        // Phải bị chặn và không mở được CourseManagementScreen
        expect(find.byType(CourseManagementScreen), findsNothing);
        expect(
          find.text('Tài khoản không có quyền truy cập chức năng này.'),
          findsOneWidget,
        );

        // Ngay cả khi push trực tiếp route có F01RoleGuard(admin), màn hình vẫn chặn truy cập
        Navigator.of(studentContext).push(
          MaterialPageRoute<void>(
            builder: (_) => F01RoleGuard(
              allowedRoles: const {F01Role.admin},
              child: CourseManagementScreen(repository: courseRepo),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CourseManagementScreen), findsNothing);
        expect(
          find.byKey(const ValueKey('f01-role-guard-blocked')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '15. Logout when server revocation fails still clears local session, returns to Login, and shows warning',
      (tester) async {
        _setPhoneSurface(tester);
        final gateway = _WidgetTestAuthGateway()
          ..setSignedInUser(
            const F01User(
              accountId: 101,
              role: F01Role.student,
              status: 'active',
              studentCode: '23110001',
            ),
          )
          ..onSignOut = () async =>
              throw const F01ServerSignOutFailedException();

        await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
        await tester.pumpAndSettle();
        expect(find.byType(StudentDashboard), findsOneWidget);

        await _signOutFromDrawer(tester);

        expect(find.byType(LoginDemoScreen), findsOneWidget);
        expect(find.byType(StudentDashboard), findsNothing);
        expect(
          find.textContaining(
            'Đã đăng xuất khỏi thiết bị, nhưng chưa thể thu hồi phiên trên máy chủ',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '16, 18, 19 & 20. Session expiry while on child screen or Dashboard closes protected routes, prevents Back navigation, and isolates next account login',
      (tester) async {
        _setPhoneSurface(tester);
        final gateway = _WidgetTestAuthGateway()
          ..setSignedInUser(
            const F01User(
              accountId: 301,
              adminCode: 'qt301',
              role: F01Role.admin,
              status: 'active',
            ),
          );
        final courseRepo = _ProgrammableCourseManagementRepo();
        final progressRepo = _ProgrammableAcademicProgressRepo();

        await tester.pumpWidget(
          CourseManagementRepositoryScope(
            repository: courseRepo,
            child: AcademicProgressRepositoryScope(
              repository: progressRepo,
              child: SmartCourseApp(f01Gateway: gateway),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AdminDashboard), findsOneWidget);

        // Admin mở F06 qua Drawer dùng chung.
        await tester.tap(find.byKey(const ValueKey('shared-header-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('drawer-courses')));
        await tester.pumpAndSettle();
        expect(find.byType(CourseManagementScreen), findsOneWidget);

        // 19. Giả lập phiên hết hạn khi đang thao tác trên màn hình con (API trả AUTH_REQUIRED)
        courseRepo.onGetPage = (_, _) async => throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Session expired',
        );
        // Kích hoạt tìm kiếm trên CourseManagementScreen để gọi API
        await tester.enterText(
          find.byType(TextField).first,
          'COMP',
        );
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();

        // Ứng dụng phải tự động đóng CourseManagementScreen và đưa về LoginDemoScreen
        expect(find.byType(CourseManagementScreen), findsNothing);
        expect(find.byType(AdminDashboard), findsNothing);
        expect(find.byType(LoginDemoScreen), findsOneWidget);
        expect(
          find.text('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'),
          findsOneWidget,
        );

        // 20. Kiểm tra Navigator stack đã được reset: không thể pop/Back về màn hình Admin cũ
        final loginNav = Navigator.of(
          tester.element(find.byType(LoginDemoScreen)),
        );
        expect(loginNav.canPop(), isFalse);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(LoginDemoScreen), findsOneWidget);
        expect(find.byType(CourseManagementScreen), findsNothing);

        // Dashboard now loads and caches F23 immediately for the new session.
        progressRepo.onGetMyProgress = () async => throw AppException(
          code: 'FORBIDDEN',
          message: 'Forbidden',
        );
        // 16. Đăng nhập lại bằng tài khoản Student -> phải vào StudentDashboard, không còn dấu vết Admin
        await _enterCredentialsAndSubmit(
          tester,
          email: 'sv2@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(find.byType(StudentDashboard), findsOneWidget);
        expect(find.byType(CourseManagementScreen), findsNothing);
        expect(_headerText('Nguyễn Ánh Hai'), findsOneWidget);
        expect(_headerText('MSSV: 23110002'), findsOneWidget);
        expect(_headerText('Mã quản trị: qt301'), findsNothing);

        // Lỗi FORBIDDEN trên màn hình con KHÔNG được làm mất phiên đăng nhập
        await _openFromDrawer(tester, 'progress');
        expect(find.byType(AcademicProgressScreen), findsOneWidget);
        expect(
          find.text('Tài khoản không có quyền xem kết quả học tập.'),
          findsOneWidget,
        );
        expect(find.byType(LoginDemoScreen), findsNothing);

        // 18. Khi phiên bị thu hồi từ bên ngoài (authStateListenable), ứng dụng lập tức quay về Login
        gateway.simulateExternalSessionRevoked();
        await tester.pumpAndSettle();
        expect(find.byType(AcademicProgressScreen), findsNothing);
        expect(find.byType(LoginDemoScreen), findsOneWidget);
      },
    );

    testWidgets(
      'F23 cache is cleared on logout and old account response is ignored',
      (tester) async {
        _setPhoneSurface(tester);
        final gateway = _WidgetTestAuthGateway()
          ..setSignedInUser(
            const F01User(
              accountId: 101,
              role: F01Role.student,
              status: 'active',
              studentCode: '23110001',
            ),
          );
        final oldResponse = Completer<AcademicProgressDetails?>();
        var calls = 0;
        final progressRepo = _ProgrammableAcademicProgressRepo()
          ..onGetMyProgress = () {
            calls++;
            if (gateway.currentUser?.accountId == 101) {
              return oldResponse.future;
            }
            return Future.value(
              const AcademicProgressDetails(
                totalCredits: 150,
                earnedCredits: 22,
                remainingCredits: 128,
                creditStatus: 'CONFIRMED',
                gpaStatus: 'NO_DATA',
                courses: [],
              ),
            );
          };
        await tester.pumpWidget(
          AcademicProgressRepositoryScope(
            repository: progressRepo,
            child: RecommendationRepositoryScope(
              repository: ServerpodRecommendationRepository.fromRepositories(
                curriculum: _EmptyCurriculumForProgress(),
                progress: progressRepo,
              ),
              child: SmartCourseApp(f01Gateway: gateway),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(calls, 1);

        await _signOutFromDrawer(tester);
        expect(find.byType(LoginDemoScreen), findsOneWidget);
        await _enterCredentialsAndSubmit(
          tester,
          email: 'sv2@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(calls, 2);
        expect(find.text('22 TC'), findsOneWidget);

        oldResponse.complete(
          const AcademicProgressDetails(
            totalCredits: 150,
            earnedCredits: 86,
            remainingCredits: 64,
            creditStatus: 'CONFIRMED',
            gpaStatus: 'NO_DATA',
            courses: [],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('22 TC'), findsOneWidget);
        expect(find.text('86'), findsNothing);
        await _openFromDrawer(tester, 'recommendation');
        expect(find.byType(RecommendationScreen), findsOneWidget);
        expect(find.textContaining('22/150 tín chỉ'), findsOneWidget);
        expect(calls, 2);
      },
    );

    testWidgets('Dashboard, F23 and F24 discard a loaded snapshot on logout', (
      tester,
    ) async {
      _setPhoneSurface(tester);
      final gateway = _WidgetTestAuthGateway()
        ..setSignedInUser(
          const F01User(
            accountId: 101,
            role: F01Role.student,
            status: 'active',
            studentCode: '23110001',
          ),
        );
      var calls = 0;
      final progressRepo = _ProgrammableAcademicProgressRepo()
        ..onGetMyProgress = () async {
          calls++;
          final isFirstAccount = gateway.currentUser?.accountId == 101;
          return AcademicProgressDetails(
            totalCredits: 150.5,
            earnedCredits: isFirstAccount ? 86.5 : 22,
            remainingCredits: isFirstAccount ? 64 : 128.5,
            creditStatus: 'CONFIRMED',
            gpaStatus: 'NO_DATA',
            courses: const [],
          );
        };
      await tester.pumpWidget(
        AcademicProgressRepositoryScope(
          repository: progressRepo,
          child: RecommendationRepositoryScope(
            repository: ServerpodRecommendationRepository.fromRepositories(
              curriculum: _EmptyCurriculumForProgress(),
              progress: progressRepo,
            ),
            child: SmartCourseApp(f01Gateway: gateway),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('86.5 TC'), findsOneWidget);
      expect(find.byType(StudentDashboard), findsOneWidget);
      expect(
        find.textContaining('Dashboard chưa kết nối API'),
        findsNothing,
      );

      await _openFromDrawer(tester, 'progress');
      expect(find.byType(AcademicProgressScreen), findsOneWidget);
      expect(calls, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await _openFromDrawer(tester, 'recommendation');
      expect(find.textContaining('86.5/150.5 tín chỉ'), findsOneWidget);
      expect(calls, 1);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await _signOutFromDrawer(tester);
      expect(find.byType(LoginDemoScreen), findsOneWidget);
      expect(find.text('86.5 TC'), findsNothing);
      await _enterCredentialsAndSubmit(
        tester,
        email: 'sv2@ou.edu.vn',
        password: 'secret123',
      );
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('22 TC'), findsOneWidget);
      expect(find.text('86.5 TC'), findsNothing);
      await _openFromDrawer(tester, 'recommendation');
      expect(find.textContaining('22/150.5 tín chỉ'), findsOneWidget);
      expect(calls, 2);
    });

    testWidgets(
      'Forgot Password opens dedicated route without auth/API/SharedHeader, prevents duplicate pushes, preserves email without passing password, and supports all Back actions + 3-role login',
      (tester) async {
        _setPhoneSurface(tester);
        final gateway = _WidgetTestAuthGateway();
        await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
        await tester.pumpAndSettle();

        final initialGetCurrentUserCalls = gateway.getCurrentUserCalls;

        // Nhập sẵn email và mật khẩu trên màn hình đăng nhập
        await tester.enterText(
          find.byKey(const ValueKey('login-username')),
          'sv1@ou.edu.vn',
        );
        await tester.enterText(
          find.byKey(const ValueKey('login-password')),
          'SuperSecretPass#99',
        );

        // Nhấn liên tục vào liên kết "Quên mật khẩu?" trước khi animation hoàn tất
        final forgotButton = find.byKey(
          const ValueKey('login-forgot-password'),
        );
        await tester.tap(forgotButton);
        await tester.tap(forgotButton, warnIfMissed: false);
        await tester.tap(forgotButton, warnIfMissed: false);
        await tester.pumpAndSettle();

        // Mở đúng 1 màn hình ForgotPasswordScreen trên route riêng
        expect(find.byType(ForgotPasswordScreen), findsOneWidget);
        final forgotContext = tester.element(find.byType(ForgotPasswordScreen));
        final forgotRoute = ModalRoute.of(forgotContext);
        expect(forgotRoute?.settings.name, ForgotPasswordScreen.routeName);
        expect(forgotRoute?.settings.arguments, isNull);

        // Không hiển thị Snackbar cũ hoặc thông báo kỹ thuật chưa có API
        expect(find.byType(SnackBar), findsNothing);
        expect(
          find.textContaining('Chưa có xác nhận API đặt lại mật khẩu'),
          findsNothing,
        );
        expect(find.textContaining('không gửi email thật'), findsNothing);

        // Kiểm tra giao diện & nội dung hướng dẫn theo đúng yêu cầu
        final appBar = tester.widget<AppBar>(find.byType(AppBar));
        expect(appBar.backgroundColor, AppColors.primary);
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('Quên mật khẩu'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('forgot-password-appbar-back')),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byIcon(Icons.arrow_back_rounded),
          ),
          findsNothing,
        );

        final badge = tester.widget<Container>(
          find.byKey(const ValueKey('forgot-password-icon-badge')),
        );
        final badgeDecoration = badge.decoration! as BoxDecoration;
        expect(badgeDecoration.color, AppColors.blueSoft);
        expect(badgeDecoration.shape, BoxShape.circle);
        expect(
          find.byKey(const ValueKey('forgot-password-lock-icon')),
          findsOneWidget,
        );

        final card = tester.widget<Card>(
          find.byKey(const ValueKey('forgot-password-card')),
        );
        expect(card.color, Colors.white);
        expect(card.shape, isA<RoundedRectangleBorder>());

        expect(find.text('Quên mật khẩu?'), findsOneWidget);
        expect(
          find.text(
            'Tài khoản đăng nhập của bạn được cấp và quản lý bởi nhà trường.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Vui lòng liên hệ Phòng Đào tạo để được cấp lại mật khẩu.',
          ),
          findsOneWidget,
        );
        expect(find.text('Quay lại đăng nhập'), findsOneWidget);

        // Không hiển thị Shared Header / Drawer của người dùng đã đăng nhập,
        // không có form OTP/email/đổi mật khẩu và không lưu/truyền mật khẩu sang màn hình này
        expect(find.byType(SharedAppHeader), findsNothing);
        expect(find.byType(Drawer), findsNothing);
        expect(
          find.byKey(const ValueKey('shared-header-menu')),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(ForgotPasswordScreen),
            matching: find.byType(EditableText),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(ForgotPasswordScreen),
            matching: find.textContaining('SuperSecretPass#99'),
          ),
          findsNothing,
        );

        // Không phát sinh bất kỳ lời gọi API nào
        expect(gateway.signInCalls, 0);
        expect(gateway.signOutCalls, 0);
        expect(gateway.getCurrentUserCalls, initialGetCurrentUserCalls);

        // 1) Không còn nút Back Arrow trên AppBar (giữ nút chính và Android system Back)
        expect(
          find.byKey(const ValueKey('forgot-password-appbar-back')),
          findsNothing,
        );

        // 2) Quay lại bằng nút chính "Quay lại đăng nhập" (chỉ cần 1 lần pop chứng tỏ không có route trùng)
        await tester.tap(
          find.byKey(const ValueKey('forgot-password-back-to-login')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ForgotPasswordScreen), findsNothing);
        expect(find.byType(LoginDemoScreen), findsOneWidget);
        expect(
          tester
              .widget<TextFormField>(
                find.byKey(const ValueKey('login-username')),
              )
              .controller
              ?.text,
          'sv1@ou.edu.vn',
        );

        // 3) Mở lại và quay lại bằng Android system Back
        await tester.tap(forgotButton);
        await tester.pumpAndSettle();
        expect(find.byType(ForgotPasswordScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(ForgotPasswordScreen), findsNothing);
        expect(
          tester
              .widget<TextFormField>(
                find.byKey(const ValueKey('login-username')),
              )
              .controller
              ?.text,
          'sv1@ou.edu.vn',
        );

        // Không ảnh hưởng luồng đăng nhập 3 vai trò sau khi quay về từ Quên mật khẩu
        await tester.enterText(
          find.byKey(const ValueKey('login-password')),
          'secret123',
        );
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(find.byType(StudentDashboard), findsOneWidget);
        await _signOutFromDrawer(tester);

        await _enterCredentialsAndSubmit(
          tester,
          email: 'gv1@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(find.byType(LecturerDashboard), findsOneWidget);
        await _signOutFromDrawer(tester);

        await _enterCredentialsAndSubmit(
          tester,
          email: 'admin@ou.edu.vn',
          password: 'secret123',
        );
        await tester.pumpAndSettle();
        expect(find.byType(AdminDashboard), findsOneWidget);
      },
    );

    testWidgets(
      'Forgot Password screen is responsive on small/landscape viewports with large text scale and meets accessibility guidelines',
      (tester) async {
        final semantics = tester.ensureSemantics();
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        tester.view.devicePixelRatio = 1;

        for (final size in const [
          Size(320, 480),
          Size(360, 640),
          Size(390, 844),
          Size(844, 360),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpWidget(
            MaterialApp(
              theme: buildAppTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.4)),
                child: child!,
              ),
              home: const ForgotPasswordScreen(),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'No overflow allowed at viewport $size',
          );
          expect(find.text('Quay lại đăng nhập'), findsOneWidget);
        }

        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: const ForgotPasswordScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(
            find.byKey(const ValueKey('forgot-password-back-to-login')),
          ),
          matchesSemantics(
            label: 'Quay lại đăng nhập',
            isButton: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      },
    );
  });

  group('TASK 13.6 SCRC-69 validation and session restore UI tests', () {
    testWidgets(
      'empty email shows "Vui lòng nhập email" in server mode and "Vui lòng nhập tài khoản" in demo mode',
      (tester) async {
        final gateway = _WidgetTestAuthGateway();
        await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(find.text('Vui lòng nhập email'), findsOneWidget);
        expect(gateway.signInCalls, 0);

        await tester.enterText(
          find.byKey(const ValueKey('login-username')),
          '   ',
        );
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(find.text('Vui lòng nhập email'), findsOneWidget);
        expect(gateway.signInCalls, 0);

        await tester.pumpWidget(
          const SmartCourseApp(key: ValueKey('demo-mode-app')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(find.text('Vui lòng nhập tài khoản'), findsOneWidget);
      },
    );

    testWidgets(
      'trims leading/trailing email spaces on submit while keeping TextField raw and password untrimmed',
      (tester) async {
        String? sentEmail;
        String? sentPassword;
        final gateway = _WidgetTestAuthGateway()
          ..onSignIn = (email, password) async {
            sentEmail = email;
            sentPassword = password;
            return const F01User(
              accountId: 15,
              name: 'Sinh viên E2E',
              role: F01Role.student,
              status: 'active',
              studentCode: '23110001',
            );
          };

        await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
        await tester.pumpAndSettle();

        const rawEmail = '  23110001@hcmute.edu.vn  ';
        const rawPassword = '  pw-with-spaces  ';
        await tester.enterText(
          find.byKey(const ValueKey('login-username')),
          rawEmail,
        );
        await tester.enterText(
          find.byKey(const ValueKey('login-password')),
          rawPassword,
        );

        final field = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const ValueKey('login-username')),
            matching: find.byType(EditableText),
          ),
        );
        expect(field.controller.text, rawEmail);

        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();

        expect(sentEmail, '23110001@hcmute.edu.vn');
        expect(sentPassword, rawPassword);
        expect(find.byType(StudentDashboard), findsOneWidget);
      },
    );

    testWidgets(
      'rejects standalone code and invalid email format and surfaces invalid credentials error',
      (tester) async {
        final gateway = _WidgetTestAuthGateway();
        await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
        await tester.pumpAndSettle();

        for (final invalid in ['23110001', 'invalid-email', 'sv@']) {
          await tester.enterText(
            find.byKey(const ValueKey('login-username')),
            invalid,
          );
          await tester.enterText(
            find.byKey(const ValueKey('login-password')),
            'secret123',
          );
          await tester.tap(find.byKey(const ValueKey('login-submit')));
          await tester.pumpAndSettle();
          expect(
            find.text('Vui lòng nhập địa chỉ email hợp lệ'),
            findsOneWidget,
          );
          expect(gateway.signInCalls, 0);
        }

        await tester.enterText(
          find.byKey(const ValueKey('login-username')),
          '  23110001@hcmute.edu.vn ',
        );
        await tester.enterText(
          find.byKey(const ValueKey('login-password')),
          'wrong-password',
        );
        await tester.tap(find.byKey(const ValueKey('login-submit')));
        await tester.pumpAndSettle();
        expect(gateway.signInCalls, 1);
        expect(
          find.text('Email hoặc mật khẩu không chính xác.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'transient restore failure shows retry screen without granting dashboard and retries successfully',
      (tester) async {
        var shouldFail = true;
        final gateway = _WidgetTestAuthGateway()
          ..onGetCurrentUser = () async {
            if (shouldFail) {
              throw TimeoutException('Request timed out');
            }
            return const F01User(
              accountId: 201,
              name: 'Giảng viên E2E',
              role: F01Role.lecturer,
              status: 'active',
              lecturerCode: 'GV11001',
            );
          };

        await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('session-restore-retry-screen')),
          findsOneWidget,
        );
        expect(find.byType(LecturerDashboard), findsNothing);
        expect(find.byType(LoginDemoScreen), findsNothing);
        expect(gateway.signOutCalls, 0);

        shouldFail = false;
        await tester.tap(
          find.byKey(const ValueKey('session-restore-retry-button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LecturerDashboard), findsOneWidget);
        expect(gateway.getCurrentUserCalls, 2);
      },
    );
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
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
        expect(find.text('Vui lòng nhập tài khoản'), findsOneWidget);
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
        expect(_headerText('Mã tài khoản: 301'), findsOneWidget);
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
        expect(_headerText('Mã tài khoản: 301'), findsNothing);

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
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../core/navigation/app_navigation.dart';
import '../core/theme/app_theme.dart';
import '../data/mock/mock_auth.dart';
import '../features/academic_progress/academic_progress_repository_scope.dart';
import '../features/academic_progress/data/academic_progress_repository.dart';
import '../features/academic_progress/data/academic_progress_session_repository.dart';
import '../features/admin/admin_dashboard.dart';
import '../features/admin/dashboard/admin_dashboard_repository.dart';
import '../features/admin/course_management/data/course_management_repository.dart';
import '../features/admin/course_management/data/course_management_repository_scope.dart';
import '../features/admin/course_management/domain/admin_course.dart';
import '../features/admin/curriculum_management/data/curriculum_management_repository.dart';
import '../features/admin/curriculum_management/data/curriculum_management_repository_scope.dart';
import '../features/admin/curriculum_management/domain/managed_curriculum.dart';
import '../features/admin/section_management/data/section_management_repository.dart';
import '../features/admin/section_management/data/section_management_repository_scope.dart';
import '../features/admin/section_management/domain/admin_course_section.dart';
import '../features/admin/term_management/data/term_management_repository.dart';
import '../features/admin/term_management/data/term_management_repository_scope.dart';
import '../features/admin/term_management/domain/admin_academic_term.dart';
import '../features/admin/term_management/domain/admin_term_course.dart';
import '../features/auth/data/f01_auth_gateway.dart';
import '../features/auth/f01_auth_controller.dart';
import '../features/auth/f01_auth_scope.dart';
import '../features/auth/login_demo_screen.dart';
import '../features/chat/chatbot_repository_scope.dart';
import '../features/chat/chatbot_session_scope.dart';
import '../features/chat/data/chatbot_repository.dart';
import '../features/chat/domain/chatbot_response.dart';
import '../features/course_lookup/course_lookup_repository_scope.dart';
import '../features/course_lookup/data/course_lookup_repository.dart';
import '../features/curriculum_lookup/curriculum_lookup_repository_scope.dart';
import '../features/curriculum_lookup/data/curriculum_lookup_repository.dart';
import '../features/lecturer/lecturer_dashboard.dart';
import '../features/lecturer_timetable/data/lecturer_timetable_repository.dart';
import '../features/lecturer_timetable/lecturer_timetable_repository_scope.dart';
import '../features/recommendation/data/recommendation_repository.dart';
import '../features/recommendation/data/serverpod_recommendation_repository.dart';
import '../features/recommendation/recommendation_repository_scope.dart';
import '../features/student/student_dashboard.dart';
import '../features/student_registration/data/student_registration_repository.dart';
import '../features/student_registration/student_registration_repository_scope.dart';
import '../features/student_timetable/data/student_timetable_repository.dart';
import '../features/student_timetable/student_timetable_repository_scope.dart';
import 'open_app_screen.dart';

/// Ứng dụng thống nhất, giữ nguyên 3 Dashboard và điều hướng đã có.
///
/// Khi truyền f01Gateway: dùng Serverpod thật.
/// Khi không truyền: chế độ demo CHỈ để chạy các bài test/preview cũ.
class SmartCourseApp extends StatefulWidget {
  const SmartCourseApp({super.key, this.f01Gateway});

  final F01AuthGateway? f01Gateway;

  @override
  State<SmartCourseApp> createState() => _SmartCourseAppState();
}

class _SmartCourseAppState extends State<SmartCourseApp>
    with WidgetsBindingObserver {
  DemoAuthController? _demoController;
  F01AuthController? _realController;
  int _authSessionEpoch = 0;
  String? _lastPrincipalKey;
  String _activeNavigationKey = 'guest';
  GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  AppNavigation _appNavigation = AppNavigation();

  CourseLookupRepository? _rawCourseLookupRepo;
  CourseLookupRepository? _wrappedCourseLookupRepo;
  int _wrappedCourseLookupEpoch = -1;
  CurriculumLookupRepository? _rawCurriculumLookupRepo;
  CurriculumLookupRepository? _wrappedCurriculumLookupRepo;
  AcademicProgressRepository? _rawAcademicProgressRepo;
  AcademicProgressSessionRepository? _wrappedAcademicProgressRepo;
  int _wrappedAcademicProgressEpoch = -1;
  CourseManagementRepository? _rawCourseManagementRepo;
  CourseManagementRepository? _wrappedCourseManagementRepo;
  SectionManagementRepository? _rawSectionManagementRepo;
  SectionManagementRepository? _wrappedSectionManagementRepo;
  int _wrappedSectionManagementEpoch = -1;
  TermManagementRepository? _rawTermManagementRepo;
  TermManagementRepository? _wrappedTermManagementRepo;
  int _wrappedTermManagementEpoch = -1;
  CurriculumManagementRepository? _rawCurriculumManagementRepo;
  CurriculumManagementRepository? _wrappedCurriculumManagementRepo;
  int _wrappedCurriculumManagementEpoch = -1;
  RecommendationRepository? _rawRecommendationRepo;
  RecommendationRepository? _wrappedRecommendationRepo;
  AcademicProgressSessionRepository? _recommendationProgressRepo;
  int _wrappedRecommendationEpoch = -1;
  ChatbotRepository? _rawChatbotRepo;
  ChatbotRepository? _wrappedChatbotRepo;
  StudentRegistrationRepository? _rawRegistrationRepo;
  StudentRegistrationRepository? _wrappedRegistrationRepo;
  int? _wrappedRegistrationEpoch;
  StudentTimetableRepository? _rawTimetableRepo;
  StudentTimetableRepository? _wrappedTimetableRepo;
  int? _wrappedTimetableEpoch;
  LecturerTimetableRepository? _rawLecturerTimetableRepo;
  LecturerTimetableRepository? _wrappedLecturerTimetableRepo;
  int? _wrappedLecturerTimetableEpoch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.f01Gateway == null) {
      _demoController = DemoAuthController()..addListener(_onAuthStateChanged);
    } else {
      _realController = F01AuthController(widget.f01Gateway!)
        ..addListener(_onAuthStateChanged);
      _realController!.restoreSession();
    }
    _syncSessionState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final controller = _realController;
      if (controller != null) {
        if (controller.hasRestoreError) {
          unawaited(controller.restoreSession());
        } else {
          unawaited(controller.revalidateSession());
        }
      }
    }
  }

  void _onAuthStateChanged() {
    _syncSessionState();
  }

  String? _currentPrincipalKey() {
    if (_realController != null) {
      final user = _realController!.user;
      if (user == null) return null;
      return 'real-${user.accountId}-${user.role.name}';
    }
    final demoUser = _demoController?.currentUser;
    if (demoUser == null) return null;
    return 'demo-${demoUser.username}-${demoUser.role.name}';
  }

  void _syncSessionState() {
    final principalKey = _currentPrincipalKey();
    if (principalKey != _lastPrincipalKey) {
      _wrappedAcademicProgressRepo?.clear();
    }
    if (principalKey != null && principalKey != _lastPrincipalKey) {
      _authSessionEpoch += 1;
    }
    _lastPrincipalKey = principalKey;

    final nextNavKey = principalKey == null
        ? 'guest-$_authSessionEpoch'
        : '$principalKey-$_authSessionEpoch';
    if (nextNavKey != _activeNavigationKey) {
      _activeNavigationKey = nextNavKey;
      // Tạo NavigatorState mới khi đăng nhập, đăng xuất, hết phiên hoặc đổi
      // tài khoản/vai trò để đóng toàn bộ route con của phiên cũ và xóa lịch sử Back.
      _navigatorKey = GlobalKey<NavigatorState>();
      _appNavigation = AppNavigation();
    }
  }

  String? _currentChatbotSessionKey() {
    if (_realController != null) {
      final user = _realController!.user;
      if (user == null) return null;
      return 'real-${user.accountId}-$_authSessionEpoch';
    }
    final demoUser = _demoController?.currentUser;
    if (demoUser == null) return null;
    return 'demo-${demoUser.username}-$_authSessionEpoch';
  }

  F01Role? _currentEffectiveRole() {
    if (_realController != null) {
      return _realController!.user?.role;
    }
    final demoRole = _demoController?.currentUser?.role;
    if (demoRole == null) return null;
    return switch (demoRole) {
      DemoRole.student => F01Role.student,
      DemoRole.lecturer => F01Role.lecturer,
      DemoRole.admin => F01Role.admin,
    };
  }

  Widget _wrapWithAuthObservingScopes(BuildContext context, Widget child) {
    final auth = _realController;
    if (auth == null) {
      return child;
    }

    var current = child;

    final outerLecturerTimetable = LecturerTimetableRepositoryScope.maybeOf(
      context,
    );
    if (outerLecturerTimetable != null) {
      if (!identical(_rawLecturerTimetableRepo, outerLecturerTimetable) ||
          _wrappedLecturerTimetableEpoch != _authSessionEpoch) {
        _rawLecturerTimetableRepo = outerLecturerTimetable;
        final sessionEpoch = _authSessionEpoch;
        _wrappedLecturerTimetableEpoch = sessionEpoch;
        _wrappedLecturerTimetableRepo =
            _AuthObservingLecturerTimetableRepository(
              outerLecturerTimetable,
              auth,
              () => _authSessionEpoch == sessionEpoch,
            );
      }
      current = LecturerTimetableRepositoryScope(
        repository: _wrappedLecturerTimetableRepo!,
        child: current,
      );
    }

    final outerTimetable = StudentTimetableRepositoryScope.maybeOf(context);
    if (outerTimetable != null) {
      if (!identical(_rawTimetableRepo, outerTimetable) ||
          _wrappedTimetableEpoch != _authSessionEpoch) {
        _rawTimetableRepo = outerTimetable;
        final sessionEpoch = _authSessionEpoch;
        _wrappedTimetableEpoch = sessionEpoch;
        _wrappedTimetableRepo = _AuthObservingStudentTimetableRepository(
          outerTimetable,
          auth,
          () => _authSessionEpoch == sessionEpoch,
        );
      }
      current = StudentTimetableRepositoryScope(
        repository: _wrappedTimetableRepo!,
        child: current,
      );
    }

    final outerRegistration = StudentRegistrationRepositoryScope.maybeOf(
      context,
    );
    if (outerRegistration != null) {
      if (!identical(_rawRegistrationRepo, outerRegistration) ||
          _wrappedRegistrationEpoch != _authSessionEpoch) {
        _rawRegistrationRepo = outerRegistration;
        final sessionEpoch = _authSessionEpoch;
        _wrappedRegistrationEpoch = sessionEpoch;
        _wrappedRegistrationRepo = _AuthObservingStudentRegistrationRepository(
          outerRegistration,
          auth,
          () => _authSessionEpoch == sessionEpoch,
        );
      }
      current = StudentRegistrationRepositoryScope(
        repository: _wrappedRegistrationRepo!,
        child: current,
      );
    }

    final outerChatbot = ChatbotRepositoryScope.maybeOf(context);
    if (outerChatbot != null) {
      if (!identical(_rawChatbotRepo, outerChatbot)) {
        _rawChatbotRepo = outerChatbot;
        _wrappedChatbotRepo = _AuthObservingChatbotRepository(
          outerChatbot,
          auth,
        );
      }
      current = ChatbotRepositoryScope(
        repository: _wrappedChatbotRepo!,
        child: current,
      );
    }

    final outerCourseManagement = CourseManagementRepositoryScope.maybeOf(
      context,
    );
    if (outerCourseManagement != null) {
      if (!identical(_rawCourseManagementRepo, outerCourseManagement)) {
        _rawCourseManagementRepo = outerCourseManagement;
        _wrappedCourseManagementRepo =
            outerCourseManagement is CourseDepartmentRepository
            ? _AuthObservingCourseManagementWithDepartmentsRepository(
                outerCourseManagement,
                outerCourseManagement as CourseDepartmentRepository,
                auth,
              )
            : _AuthObservingCourseManagementRepository(
                outerCourseManagement,
                auth,
              );
      }
      current = CourseManagementRepositoryScope(
        repository: _wrappedCourseManagementRepo!,
        child: current,
      );
    }

    final outerTermManagement = TermManagementRepositoryScope.maybeOf(context);
    if (outerTermManagement != null) {
      if (!identical(_rawTermManagementRepo, outerTermManagement) ||
          _wrappedTermManagementEpoch != _authSessionEpoch) {
        final sessionEpoch = _authSessionEpoch;
        _rawTermManagementRepo = outerTermManagement;
        _wrappedTermManagementEpoch = sessionEpoch;
        _wrappedTermManagementRepo = _AuthObservingTermManagementRepository(
          outerTermManagement,
          auth,
          () => _authSessionEpoch == sessionEpoch,
        );
      }
      current = TermManagementRepositoryScope(
        repository: _wrappedTermManagementRepo!,
        child: current,
      );
    }

    final outerSectionManagement = SectionManagementRepositoryScope.maybeOf(
      context,
    );
    if (outerSectionManagement != null) {
      if (!identical(_rawSectionManagementRepo, outerSectionManagement) ||
          _wrappedSectionManagementEpoch != _authSessionEpoch) {
        final sessionEpoch = _authSessionEpoch;
        _rawSectionManagementRepo = outerSectionManagement;
        _wrappedSectionManagementEpoch = sessionEpoch;
        bool isCurrentSession() => _authSessionEpoch == sessionEpoch;
        _wrappedSectionManagementRepo =
            outerSectionManagement is LecturerDepartmentRepository
            ? _AuthObservingSectionManagementWithLecturerDepartmentsRepository(
                outerSectionManagement,
                outerSectionManagement as LecturerDepartmentRepository,
                auth,
                isCurrentSession,
              )
            : _AuthObservingSectionManagementRepository(
                outerSectionManagement,
                auth,
                isCurrentSession,
              );
      }
      current = SectionManagementRepositoryScope(
        repository: _wrappedSectionManagementRepo!,
        child: current,
      );
    }

    final outerCurriculumManagement =
        CurriculumManagementRepositoryScope.maybeOf(context);
    if (outerCurriculumManagement != null) {
      if (!identical(_rawCurriculumManagementRepo, outerCurriculumManagement) ||
          _wrappedCurriculumManagementEpoch != _authSessionEpoch) {
        final sessionEpoch = _authSessionEpoch;
        _rawCurriculumManagementRepo = outerCurriculumManagement;
        _wrappedCurriculumManagementEpoch = sessionEpoch;
        _wrappedCurriculumManagementRepo =
            _AuthObservingCurriculumManagementRepository(
              outerCurriculumManagement,
              auth,
              () => _authSessionEpoch == sessionEpoch,
            );
      }
      current = CurriculumManagementRepositoryScope(
        repository: _wrappedCurriculumManagementRepo!,
        child: current,
      );
    }

    final outerAcademicProgress = AcademicProgressRepositoryScope.maybeOf(
      context,
    );
    if (outerAcademicProgress != null) {
      if (!identical(_rawAcademicProgressRepo, outerAcademicProgress) ||
          _wrappedAcademicProgressEpoch != _authSessionEpoch) {
        _rawAcademicProgressRepo = outerAcademicProgress;
        final sessionEpoch = _authSessionEpoch;
        _wrappedAcademicProgressEpoch = sessionEpoch;
        _wrappedAcademicProgressRepo = AcademicProgressSessionRepository(
          _AuthObservingAcademicProgressRepository(
            outerAcademicProgress,
            auth,
            () => _authSessionEpoch == sessionEpoch,
          ),
        );
      }
      current = AcademicProgressRepositoryScope(
        repository: _wrappedAcademicProgressRepo!,
        child: current,
      );
    }

    final outerRecommendation = RecommendationRepositoryScope.maybeOf(context);
    if (outerRecommendation != null) {
      if (!identical(_rawRecommendationRepo, outerRecommendation) ||
          _wrappedRecommendationEpoch != _authSessionEpoch ||
          !identical(
            _recommendationProgressRepo,
            _wrappedAcademicProgressRepo,
          )) {
        _rawRecommendationRepo = outerRecommendation;
        _recommendationProgressRepo = _wrappedAcademicProgressRepo;
        final sessionEpoch = _authSessionEpoch;
        _wrappedRecommendationEpoch = sessionEpoch;
        final delegate =
            outerRecommendation is ServerpodRecommendationRepository &&
                _wrappedAcademicProgressRepo != null
            ? ServerpodRecommendationRepository.fromRepositories(
                curriculum: outerRecommendation.curriculum,
                progress: _wrappedAcademicProgressRepo!,
                registration: outerRecommendation.registration,
              )
            : outerRecommendation;
        _wrappedRecommendationRepo = _AuthObservingRecommendationRepository(
          delegate,
          auth,
          () => _authSessionEpoch == sessionEpoch,
        );
      }
      current = RecommendationRepositoryScope(
        repository: _wrappedRecommendationRepo!,
        child: current,
      );
    }

    final outerCurriculumLookup = CurriculumLookupRepositoryScope.maybeOf(
      context,
    );
    if (outerCurriculumLookup != null) {
      if (!identical(_rawCurriculumLookupRepo, outerCurriculumLookup)) {
        _rawCurriculumLookupRepo = outerCurriculumLookup;
        _wrappedCurriculumLookupRepo = _AuthObservingCurriculumLookupRepository(
          outerCurriculumLookup,
          auth,
        );
      }
      current = CurriculumLookupRepositoryScope(
        repository: _wrappedCurriculumLookupRepo!,
        child: current,
      );
    }

    final outerCourseLookup = CourseLookupRepositoryScope.maybeOf(context);
    if (outerCourseLookup != null) {
      if (!identical(_rawCourseLookupRepo, outerCourseLookup) ||
          _wrappedCourseLookupEpoch != _authSessionEpoch) {
        _rawCourseLookupRepo = outerCourseLookup;
        final sessionEpoch = _authSessionEpoch;
        _wrappedCourseLookupEpoch = sessionEpoch;
        bool isCurrentSession() => _authSessionEpoch == sessionEpoch;
        _wrappedCourseLookupRepo =
            outerCourseLookup is CourseDetailsRepository &&
                outerCourseLookup is CourseSectionLookupRepository
            ? _AuthObservingCourseLookupWithSectionsRepository(
                outerCourseLookup,
                outerCourseLookup as CourseDetailsRepository,
                outerCourseLookup as CourseSectionLookupRepository,
                auth,
                isCurrentSession,
              )
            : outerCourseLookup is CourseDetailsRepository
            ? _AuthObservingCourseLookupWithDetailsRepository(
                outerCourseLookup,
                outerCourseLookup as CourseDetailsRepository,
                auth,
              )
            : _AuthObservingCourseLookupRepository(outerCourseLookup, auth);
      }
      current = CourseLookupRepositoryScope(
        repository: _wrappedCourseLookupRepo!,
        child: current,
      );
    }

    return current;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _demoController?.removeListener(_onAuthStateChanged);
    _realController?.removeListener(_onAuthStateChanged);
    _demoController?.dispose();
    _realController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listenable = _realController ?? _demoController!;
    return AnimatedBuilder(
      animation: listenable,
      builder: (context, _) {
        final materialApp = MaterialApp(
          navigatorKey: _navigatorKey,
          navigatorObservers: [if (_realController != null) _appNavigation],
          title: 'Đăng ký học phần thông minh',
          debugShowCheckedModeBanner: false,
          locale: const Locale('vi', 'VN'),
          supportedLocales: const [Locale('vi', 'VN'), Locale('en', 'US')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: buildAppTheme(),
          home: _realController != null
              ? _buildRealHome(_realController!)
              : _buildDemoHome(_demoController!),
        );
        final appTree = F01AuthScope(
          currentRole: _currentEffectiveRole(),
          authenticatedUser: _realController?.user,
          isServerMode: _realController != null,
          authController: _realController,
          onSignOut: _realController != null
              ? () => _realController!.signOut()
              : _demoController?.signOut,
          child: ChatbotSessionScope(
            sessionKey: _currentChatbotSessionKey(),
            isSimulatedSource: _realController == null,
            child: _realController == null
                ? materialApp
                : AppNavigationScope(
                    navigation: _appNavigation,
                    open: openAppScreen,
                    child: materialApp,
                  ),
          ),
        );
        return _wrapWithAuthObservingScopes(context, appTree);
      },
    );
  }

  Widget _buildRealHome(F01AuthController auth) {
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final user = auth.user;
    if (user == null && auth.hasRestoreError) {
      return _SessionRestoreRetryScreen(
        message:
            auth.error ??
            'Chưa thể xác minh phiên đăng nhập. Vui lòng thử lại.',
        onRetry: () {
          unawaited(auth.restoreSession());
        },
        onUseLogin: auth.dismissRestoreError,
      );
    }
    if (user == null) {
      return LoginDemoScreen(
        externalError: auth.error,
        externalBusy: auth.isBusy,
        onServerSignIn: (email, password) =>
            auth.signIn(email: email, password: password),
      );
    }
    return _VerifiedRoleDashboard(
      user: user,
      client: (widget.f01Gateway is ServerpodF01AuthGateway)
          ? (widget.f01Gateway! as ServerpodF01AuthGateway).client
          : null,
      onSignOut: () {
        auth.signOut();
      },
    );
  }

  Widget _buildDemoHome(DemoAuthController auth) {
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      return LoginDemoScreen(authController: auth);
    }
    return switch (currentUser.role) {
      DemoRole.student => StudentDashboard(onSignOut: auth.signOut),
      DemoRole.lecturer => LecturerDashboard(onSignOut: auth.signOut),
      DemoRole.admin => AdminDashboard(onSignOut: auth.signOut),
    };
  }
}

class _SessionRestoreRetryScreen extends StatelessWidget {
  const _SessionRestoreRetryScreen({
    required this.message,
    required this.onRetry,
    required this.onUseLogin,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onUseLogin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('session-restore-retry-screen'),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.wifi_off_rounded,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Chưa thể xác minh phiên đăng nhập',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('session-restore-retry-button'),
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Thử lại'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const ValueKey('session-restore-login-button'),
                      onPressed: onUseLogin,
                      child: const Text('Về màn hình đăng nhập'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VerifiedRoleDashboard extends StatelessWidget {
  const _VerifiedRoleDashboard({
    required this.user,
    required this.client,
    required this.onSignOut,
  });

  final F01User user;
  final Client? client;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final page = switch (user.role) {
      F01Role.student => StudentDashboard(
        onSignOut: onSignOut,
        authenticatedUser: user,
      ),
      F01Role.lecturer => LecturerDashboard(
        onSignOut: onSignOut,
        authenticatedUser: user,
      ),
      F01Role.admin => AdminDashboard(
        onSignOut: onSignOut,
        authenticatedUser: user,
        repository: client == null
            ? null
            : ServerpodAdminDashboardRepository(client!),
      ),
    };

    return page;
  }
}

Future<T> _runGuardedRepositoryCall<T>(
  F01AuthController auth,
  Set<F01Role> allowedRoles,
  Future<T> Function() action, {
  bool Function()? isCurrentSession,
}) async {
  if (isCurrentSession != null && !isCurrentSession()) {
    throw AppException(
      code: 'AUTH_REQUIRED',
      message: 'Phiên đăng nhập đã thay đổi.',
    );
  }
  final user = auth.user;
  if (user == null) {
    if (isCurrentSession == null || isCurrentSession()) {
      await auth.handleSessionError(const F01NotSignedInException());
    }
    throw AppException(
      code: 'AUTH_REQUIRED',
      message: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
    );
  }
  if (!allowedRoles.contains(user.role)) {
    throw AppException(
      code: 'FORBIDDEN',
      message: 'Bạn không có quyền truy cập.',
    );
  }
  try {
    final result = await action();
    final currentUser = auth.user;
    if ((isCurrentSession != null && !isCurrentSession()) ||
        (currentUser != null && currentUser.accountId != user.accountId)) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    return result;
  } catch (error) {
    if ((isCurrentSession == null || isCurrentSession()) &&
        auth.user?.accountId == user.accountId) {
      await auth.handleSessionError(error);
    }
    rethrow;
  }
}

class _AuthObservingStudentTimetableRepository
    implements StudentTimetableRepository {
  const _AuthObservingStudentTimetableRepository(
    this._delegate,
    this._auth,
    this._isCurrentSession,
  );

  final StudentTimetableRepository _delegate;
  final F01AuthController _auth;
  final bool Function() _isCurrentSession;

  Future<T> _run<T>(Future<T> Function() action) async {
    if (!_isCurrentSession()) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    final user = _auth.user;
    if (user == null) {
      await _auth.handleSessionError(const F01NotSignedInException());
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã hết hạn.',
      );
    }
    if (user.role != F01Role.student) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không có quyền truy cập.',
      );
    }
    try {
      final result = await action();
      if (!_isCurrentSession() || _auth.user?.accountId != user.accountId) {
        throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Phiên đăng nhập đã thay đổi.',
        );
      }
      return result;
    } catch (error) {
      if (_isCurrentSession()) await _auth.handleSessionError(error);
      rethrow;
    }
  }

  @override
  Future<List<AcademicTerm>> getTerms() => _run(_delegate.getTerms);

  @override
  Future<List<StudentEnrollmentDto>> getMyTimetable(int termId) =>
      _run(() => _delegate.getMyTimetable(termId));
}

class _AuthObservingLecturerTimetableRepository
    implements LecturerTimetableRepository {
  const _AuthObservingLecturerTimetableRepository(
    this._delegate,
    this._auth,
    this._isCurrentSession,
  );
  final LecturerTimetableRepository _delegate;
  final F01AuthController _auth;
  final bool Function() _isCurrentSession;

  Future<T> _run<T>(Future<T> Function() action) async {
    if (!_isCurrentSession()) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    final user = _auth.user;
    if (user == null) {
      await _auth.handleSessionError(const F01NotSignedInException());
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã hết hạn.',
      );
    }
    if (user.role != F01Role.lecturer) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không có quyền xem lịch giảng dạy.',
      );
    }
    try {
      final result = await action();
      if (!_isCurrentSession() || _auth.user?.accountId != user.accountId) {
        throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Phiên đăng nhập đã thay đổi.',
        );
      }
      return result;
    } catch (error) {
      if (_isCurrentSession()) await _auth.handleSessionError(error);
      rethrow;
    }
  }

  @override
  Future<List<AcademicTerm>> getTerms() => _run(_delegate.getTerms);

  @override
  Future<List<CourseSectionDto>> getMyTeachingSections() =>
      _run(_delegate.getMyTeachingSections);
}

class _AuthObservingStudentRegistrationRepository
    implements
        StudentRegistrationRepository,
        StudentCancelledSectionsRepository {
  const _AuthObservingStudentRegistrationRepository(
    this._delegate,
    this._auth,
    this._isCurrentSession,
  );

  final StudentRegistrationRepository _delegate;
  final F01AuthController _auth;
  final bool Function() _isCurrentSession;

  Future<T> _run<T>(Future<T> Function() action) async {
    if (!_isCurrentSession()) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    final user = _auth.user;
    if (user == null) {
      await _auth.handleSessionError(const F01NotSignedInException());
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    }
    if (user.role != F01Role.student) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không có quyền truy cập.',
      );
    }
    try {
      return await action();
    } catch (error) {
      if (_isCurrentSession()) {
        await _auth.handleSessionError(error);
      }
      rethrow;
    }
  }

  @override
  Future<RegistrationContextDto> getRegistrationContext() =>
      _run(_delegate.getRegistrationContext);

  @override
  Future<RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) => _run(
    () => _delegate.checkRegistrationEligibility(
      sectionId,
      enrollmentType: enrollmentType,
    ),
  );

  @override
  Future<StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) => _run(
    () => _delegate.registerSection(
      sectionId,
      enrollmentType: enrollmentType,
    ),
  );

  @override
  Future<List<StudentEnrollmentDto>> getMyRegistrations(int termId) =>
      _run(() => _delegate.getMyRegistrations(termId));

  @override
  Future<StudentRegistrationPlanDto> getRegistrationPlan(int termId) =>
      _run(() => _delegate.getRegistrationPlan(termId));

  @override
  Future<List<CourseDto>> searchCatalogCourses(
    String query, {
    int page = 1,
    int pageSize = 50,
  }) => _run(
    () => _delegate.searchCatalogCourses(query, page: page, pageSize: pageSize),
  );

  @override
  Future<RegistrationSectionSearchPageDto> searchAvailableSections(
    int termId,
    String query, {
    String scope = 'OUTSIDE_CURRICULUM',
    int page = 1,
    int pageSize = 20,
  }) => _run(
    () => _delegate.searchAvailableSections(
      termId,
      query,
      scope: scope,
      page: page,
      pageSize: pageSize,
    ),
  );

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) =>
      _run(() => _delegate.getAvailableSections(termId));

  @override
  Future<StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) => _run(() => _delegate.switchSection(enrollmentId, targetSectionId));

  @override
  Future<StudentEnrollmentDto> cancelRegistration(int enrollmentId) =>
      _run(() => _delegate.cancelRegistration(enrollmentId));

  StudentCancelledSectionsRepository? get _cancelledSectionsDelegate {
    final Object delegate = _delegate;
    return delegate is StudentCancelledSectionsRepository ? delegate : null;
  }

  @override
  bool get supportsCancelledSections =>
      _cancelledSectionsDelegate?.supportsCancelledSections ?? false;

  @override
  Future<List<StudentEnrollmentDto>> getMyCancelledSections({int? termId}) =>
      _run(() {
        final delegate = _cancelledSectionsDelegate;
        if (delegate == null || !delegate.supportsCancelledSections) {
          throw UnsupportedError(
            'getMyCancelledSections chưa được cấu hình trên repository.',
          );
        }
        return delegate.getMyCancelledSections(termId: termId);
      });
}

class _AuthObservingCourseLookupRepository implements CourseLookupRepository {
  const _AuthObservingCourseLookupRepository(this._delegate, this._auth);

  final CourseLookupRepository _delegate;
  final F01AuthController _auth;

  @override
  Future<List<CourseInfo>> lookup({
    required String query,
    required CourseLookupFilter filter,
  }) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.student, F01Role.lecturer, F01Role.admin},
      () => _delegate.lookup(query: query, filter: filter),
    );
  }
}

class _AuthObservingCourseLookupWithDetailsRepository
    extends _AuthObservingCourseLookupRepository
    implements CourseDetailsRepository {
  const _AuthObservingCourseLookupWithDetailsRepository(
    super.delegate,
    this._detailsDelegate,
    super.auth,
  );

  final CourseDetailsRepository _detailsDelegate;

  @override
  Future<CourseInfo> getCourseById(int courseId) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.student, F01Role.lecturer, F01Role.admin},
      () => _detailsDelegate.getCourseById(courseId),
    );
  }
}

class _AuthObservingCourseLookupWithSectionsRepository
    extends _AuthObservingCourseLookupWithDetailsRepository
    implements CourseSectionLookupRepository {
  const _AuthObservingCourseLookupWithSectionsRepository(
    super.delegate,
    super.detailsDelegate,
    this._sectionsDelegate,
    super.auth,
    this._isCurrentSession,
  );

  final CourseSectionLookupRepository _sectionsDelegate;
  final bool Function() _isCurrentSession;

  Future<T> _runStudentSectionCall<T>(Future<T> Function() action) async {
    if (!_isCurrentSession()) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    final user = _auth.user;
    if (user == null) {
      await _auth.handleSessionError(const F01NotSignedInException());
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      );
    }
    if (user.role != F01Role.student) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không có quyền truy cập.',
      );
    }
    try {
      return await action();
    } catch (error) {
      if (_isCurrentSession()) {
        await _auth.handleSessionError(error);
      }
      rethrow;
    }
  }

  @override
  Future<RegistrationContextDto> getRegistrationContext() =>
      _runStudentSectionCall(_sectionsDelegate.getRegistrationContext);

  @override
  Future<List<CourseSectionDto>> getAvailableSections(int termId) =>
      _runStudentSectionCall(
        () => _sectionsDelegate.getAvailableSections(termId),
      );

  @override
  Future<CourseSectionDto> getSectionDetails(int sectionId) =>
      _runStudentSectionCall(
        () => _sectionsDelegate.getSectionDetails(sectionId),
      );
}

class _AuthObservingCurriculumLookupRepository
    implements CurriculumLookupRepository {
  const _AuthObservingCurriculumLookupRepository(this._delegate, this._auth);

  final CurriculumLookupRepository _delegate;
  final F01AuthController _auth;

  @override
  Future<CurriculumDetails?> getMyCurriculum() {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.student},
      _delegate.getMyCurriculum,
    );
  }
}

class _AuthObservingAcademicProgressRepository
    implements AcademicProgressRepository, StudentTermAnalyticsRepository {
  const _AuthObservingAcademicProgressRepository(
    this._delegate,
    this._auth,
    this._isCurrentSession,
  );

  final AcademicProgressRepository _delegate;
  final F01AuthController _auth;
  final bool Function() _isCurrentSession;

  Future<T> _run<T>(Future<T> Function() action) async {
    if (!_isCurrentSession()) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    final user = _auth.user;
    if (user == null) {
      await _auth.handleSessionError(const F01NotSignedInException());
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã hết hạn.',
      );
    }
    if (user.role != F01Role.student) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không có quyền truy cập.',
      );
    }
    try {
      final result = await action();
      if (!_isCurrentSession() || _auth.user?.accountId != user.accountId) {
        throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Phiên đăng nhập đã thay đổi.',
        );
      }
      return result;
    } catch (error) {
      if (_isCurrentSession()) await _auth.handleSessionError(error);
      rethrow;
    }
  }

  @override
  Future<AcademicProgressDetails?> getMyProgress() =>
      _run(_delegate.getMyProgress);

  @override
  bool get supportsTermAnalytics {
    final delegate = _delegate;
    return delegate is StudentTermAnalyticsRepository &&
        (delegate as StudentTermAnalyticsRepository).supportsTermAnalytics;
  }

  @override
  Future<StudentTermAnalyticsDto> getMyTermAnalytics({int? termId}) {
    final delegate = _delegate;
    if (delegate is! StudentTermAnalyticsRepository) {
      throw UnsupportedError(
        'Repository hiện tại chưa hỗ trợ getMyTermAnalytics.',
      );
    }
    final analytics = delegate as StudentTermAnalyticsRepository;
    if (!analytics.supportsTermAnalytics) {
      throw UnsupportedError(
        'Repository hiện tại chưa hỗ trợ getMyTermAnalytics.',
      );
    }
    return _run(() => analytics.getMyTermAnalytics(termId: termId));
  }
}

class _AuthObservingRecommendationRepository
    implements RecommendationRepository, RefreshableRecommendationRepository {
  const _AuthObservingRecommendationRepository(
    this._delegate,
    this._auth,
    this._isCurrentSession,
  );

  final RecommendationRepository _delegate;
  final F01AuthController _auth;
  final bool Function() _isCurrentSession;

  Future<RecommendationOverview?> _run(
    Future<RecommendationOverview?> Function() action,
  ) async {
    if (!_isCurrentSession()) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    final user = _auth.user;
    if (user == null) {
      await _auth.handleSessionError(const F01NotSignedInException());
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã hết hạn.',
      );
    }
    if (user.role != F01Role.student) {
      throw AppException(
        code: 'FORBIDDEN',
        message: 'Bạn không có quyền truy cập.',
      );
    }
    try {
      final result = await action();
      if (!_isCurrentSession() || _auth.user?.accountId != user.accountId) {
        throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Phiên đăng nhập đã thay đổi.',
        );
      }
      return result;
    } catch (error) {
      if (_isCurrentSession()) await _auth.handleSessionError(error);
      rethrow;
    }
  }

  @override
  Future<RecommendationOverview?> getOverview() => _run(_delegate.getOverview);

  @override
  Future<RecommendationOverview?> refreshOverview() => _run(() {
    final delegate = _delegate;
    return delegate is RefreshableRecommendationRepository
        ? (delegate as RefreshableRecommendationRepository).refreshOverview()
        : delegate.getOverview();
  });
}

class _AuthObservingTermManagementRepository
    implements TermManagementRepository, TermOfferingSuggestionRepository {
  const _AuthObservingTermManagementRepository(
    this._delegate,
    this._auth, [
    this._isCurrentSession,
  ]);
  final TermManagementRepository _delegate;
  final F01AuthController _auth;
  final bool Function()? _isCurrentSession;

  Future<T> _run<T>(Future<T> Function() action) => _runGuardedRepositoryCall(
    _auth,
    const {F01Role.admin},
    action,
    isCurrentSession: _isCurrentSession,
  );

  @override
  bool get supportsTermCoursePersistence =>
      _delegate.supportsTermCoursePersistence;

  @override
  Future<List<AdminAcademicTerm>> getTerms() => _run(_delegate.getTerms);

  @override
  Future<AdminAcademicTerm> getTermDetails(int termId) =>
      _run(() => _delegate.getTermDetails(termId));

  @override
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term) =>
      _run(() => _delegate.createTerm(term));

  @override
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term) =>
      _run(() => _delegate.updateTerm(term));

  @override
  Future<List<AdminTermCourse>> getTermCourses(int termId) =>
      _run(() => _delegate.getTermCourses(termId));

  @override
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) => _run(() => _delegate.saveTermCourses(termId, courseIds));

  @override
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  }) => _run(
    () => _delegate.searchTermCourseCatalog(
      query: query,
      page: page,
      pageSize: pageSize,
    ),
  );

  TermOfferingSuggestionRepository? get _suggestionDelegate {
    final Object delegate = _delegate;
    return delegate is TermOfferingSuggestionRepository ? delegate : null;
  }

  @override
  bool get supportsTermOfferingSuggestion =>
      _suggestionDelegate?.supportsTermOfferingSuggestion ?? false;

  @override
  Future<TermOfferingSuggestionDto> suggestTermOffering(int termId) => _run(() {
    final suggestion = _suggestionDelegate;
    if (suggestion == null) {
      throw UnsupportedError('suggestTermOffering RPC chưa được cấu hình.');
    }
    return suggestion.suggestTermOffering(termId);
  });
}

class _AuthObservingCourseManagementRepository
    implements CourseManagementRepository {
  const _AuthObservingCourseManagementRepository(this._delegate, this._auth);

  final CourseManagementRepository _delegate;
  final F01AuthController _auth;

  @override
  Future<List<AdminCourse>> getPage({
    required int page,
    int pageSize = 20,
    bool? isActive,
  }) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.admin},
      () =>
          _delegate.getPage(page: page, pageSize: pageSize, isActive: isActive),
    );
  }

  @override
  Future<List<AdminCourse>> search({
    required String query,
    int page = 1,
    int pageSize = 20,
    bool? isActive,
  }) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.admin},
      () => _delegate.search(
        query: query,
        page: page,
        pageSize: pageSize,
        isActive: isActive,
      ),
    );
  }

  @override
  Future<AdminCourse> getById(int courseId) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.admin},
      () => _delegate.getById(courseId),
    );
  }

  @override
  Future<AdminCourse> create(AdminCourse course) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.admin},
      () => _delegate.create(course),
    );
  }

  @override
  Future<AdminCourse> update(AdminCourse course) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.admin},
      () => _delegate.update(course),
    );
  }

  @override
  Future<bool> deactivate(int courseId) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.admin},
      () => _delegate.deactivate(courseId),
    );
  }
}

class _AuthObservingCourseManagementWithDepartmentsRepository
    extends _AuthObservingCourseManagementRepository
    implements CourseDepartmentRepository {
  const _AuthObservingCourseManagementWithDepartmentsRepository(
    super.delegate,
    this._departmentDelegate,
    super.auth,
  );

  final CourseDepartmentRepository _departmentDelegate;

  @override
  bool get supportsCourseDepartments =>
      _departmentDelegate.supportsCourseDepartments;

  @override
  Future<List<AdminDepartment>> getDepartments() => _runGuardedRepositoryCall(
    _auth,
    const {F01Role.admin},
    _departmentDelegate.getDepartments,
  );

  @override
  Future<List<AdminDepartment>> getCourseDepartments(int courseId) =>
      _runGuardedRepositoryCall(
        _auth,
        const {F01Role.admin},
        () => _departmentDelegate.getCourseDepartments(courseId),
      );

  @override
  Future<List<AdminDepartment>> setCourseDepartments(
    int courseId,
    List<int> departmentIds,
  ) => _runGuardedRepositoryCall(
    _auth,
    const {F01Role.admin},
    () => _departmentDelegate.setCourseDepartments(courseId, departmentIds),
  );
}

class _AuthObservingSectionManagementRepository
    implements SectionManagementRepository, TermSectionPlanningRepository {
  const _AuthObservingSectionManagementRepository(
    this._delegate,
    this._auth, [
    this._isCurrentSession,
  ]);

  final SectionManagementRepository _delegate;
  final F01AuthController _auth;
  final bool Function()? _isCurrentSession;

  Future<T> _run<T>(Future<T> Function() action) => _runGuardedRepositoryCall(
    _auth,
    const {F01Role.admin},
    action,
    isCurrentSession: _isCurrentSession,
  );

  @override
  bool get supportsLecturerCatalog => _delegate.supportsLecturerCatalog;

  @override
  bool get supportsBatchCreation => _delegate.supportsBatchCreation;

  @override
  bool get supportsBulkOpen => _delegate.supportsBulkOpen;

  @override
  bool get supportsRoomCatalog => _delegate.supportsRoomCatalog;

  @override
  bool get supportsAdminStudentList => _delegate.supportsAdminStudentList;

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
  }) => _run(
    () => _delegate.getSections(
      termId: termId,
      teachingPhase: teachingPhase,
      courseId: courseId,
      lecturerId: lecturerId,
      status: status,
      query: query,
      page: page,
      pageSize: pageSize,
    ),
  );

  @override
  Future<AdminCourseSection> getSectionDetails(int sectionId) =>
      _run(() => _delegate.getSectionDetails(sectionId));

  @override
  Future<AdminCourseSection> createSection(AdminCourseSection section) =>
      _run(() => _delegate.createSection(section));

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) => _run(() => _delegate.createSectionsBatch(input));

  @override
  Future<AdminCourseSection> updateSection(AdminCourseSection section) =>
      _run(() => _delegate.updateSection(section));

  @override
  Future<AdminCourseSection> openSection(int sectionId) =>
      _run(() => _delegate.openSection(sectionId));

  @override
  Future<BulkStatusResult> openSections(int termId, List<int> sectionIds) =>
      _run(() => _delegate.openSections(termId, sectionIds));

  @override
  Future<AdminCourseSection> closeSection(int sectionId) =>
      _run(() => _delegate.closeSection(sectionId));

  @override
  Future<AdminCourseSection> cancelSection(int sectionId, {String? reason}) =>
      _run(() => _delegate.cancelSection(sectionId, reason: reason));

  @override
  Future<List<AdminSectionTermOption>> getTerms() => _run(_delegate.getTerms);

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) =>
      _run(() => _delegate.getTermCourses(termId));

  @override
  Future<List<AdminSectionCourseOption>> getCoursesPage({
    int page = 1,
    int pageSize = 50,
  }) => _run(() => _delegate.getCoursesPage(page: page, pageSize: pageSize));

  @override
  Future<List<AdminSectionCourseOption>> searchCourses({
    required String query,
    int page = 1,
    int pageSize = 50,
  }) => _run(
    () => _delegate.searchCourses(query: query, page: page, pageSize: pageSize),
  );

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) => _run(
    () => _delegate.getEligibleLecturers(courseId: courseId, termId: termId),
  );

  @override
  Future<List<AdminSectionLecturerOption>> getLecturers() =>
      _run(_delegate.getLecturers);

  @override
  Future<List<AdminRoomOption>> getRooms() => _run(_delegate.getRooms);

  @override
  Future<List<AdminRegisteredStudent>> getRegisteredStudents(int sectionId) =>
      _run(() => _delegate.getRegisteredStudents(sectionId));

  TermSectionPlanningRepository? get _planningDelegate {
    final Object delegate = _delegate;
    return delegate is TermSectionPlanningRepository ? delegate : null;
  }

  @override
  bool get supportsTermSectionPlanning =>
      _planningDelegate?.supportsTermSectionPlanning ?? false;

  @override
  Future<TermSectionPlanResult> previewTermSections(
    TermSectionPlanInput input,
  ) => _run(() {
    final planning = _planningDelegate;
    if (planning == null) {
      throw UnsupportedError('previewTermSections RPC chưa được cấu hình.');
    }
    return planning.previewTermSections(input);
  });

  @override
  Future<TermSectionPlanResult> validateTermSections(
    TermSectionDraftInput draft,
  ) => _run(() {
    final planning = _planningDelegate;
    if (planning == null) {
      throw UnsupportedError('validateTermSections RPC chưa được cấu hình.');
    }
    return planning.validateTermSections(draft);
  });

  @override
  Future<DraftLecturerOptionsDto> getDraftLecturerOptions(
    TermSectionDraftInput draft,
    String planKey,
  ) => _run(() {
    final planning = _planningDelegate;
    if (planning == null) {
      throw UnsupportedError('getDraftLecturerOptions RPC chưa được cấu hình.');
    }
    return planning.getDraftLecturerOptions(draft, planKey);
  });

  @override
  Future<TermSectionPlanResult> createTermSections(
    TermSectionDraftInput draft,
  ) => _run(() {
    final planning = _planningDelegate;
    if (planning == null) {
      throw UnsupportedError('createTermSections RPC chưa được cấu hình.');
    }
    return planning.createTermSections(draft);
  });
}

class _AuthObservingSectionManagementWithLecturerDepartmentsRepository
    extends _AuthObservingSectionManagementRepository
    implements LecturerDepartmentRepository {
  const _AuthObservingSectionManagementWithLecturerDepartmentsRepository(
    super.delegate,
    this._lecturerDepartmentDelegate,
    super.auth, [
    super.isCurrentSession,
  ]);

  final LecturerDepartmentRepository _lecturerDepartmentDelegate;

  @override
  bool get supportsLecturerDepartmentManagement =>
      _lecturerDepartmentDelegate.supportsLecturerDepartmentManagement;

  @override
  Future<AdminLecturerPage> getLecturersPage({
    String? query,
    int page = 1,
    int pageSize = 20,
  }) => _run(
    () => _lecturerDepartmentDelegate.getLecturersPage(
      query: query,
      page: page,
      pageSize: pageSize,
    ),
  );

  @override
  Future<List<AdminDepartment>> getDepartments() =>
      _run(_lecturerDepartmentDelegate.getDepartments);

  @override
  Future<AdminManagedLecturer> setLecturerDepartment({
    required int lecturerId,
    required int? departmentId,
  }) => _run(
    () => _lecturerDepartmentDelegate.setLecturerDepartment(
      lecturerId: lecturerId,
      departmentId: departmentId,
    ),
  );
}

class _AuthObservingCurriculumManagementRepository
    implements CurriculumManagementRepository {
  const _AuthObservingCurriculumManagementRepository(
    this._delegate,
    this._auth,
    this._isCurrentSession,
  );

  final CurriculumManagementRepository _delegate;
  final F01AuthController _auth;
  final bool Function() _isCurrentSession;

  Future<T> _run<T>(Future<T> Function() action) async {
    if (!_isCurrentSession()) {
      throw AppException(
        code: 'AUTH_REQUIRED',
        message: 'Phiên đăng nhập đã thay đổi.',
      );
    }
    return _runGuardedRepositoryCall(_auth, const {F01Role.admin}, () async {
      final result = await action();
      if (!_isCurrentSession()) {
        throw AppException(
          code: 'AUTH_REQUIRED',
          message: 'Phiên đăng nhập đã thay đổi.',
        );
      }
      return result;
    });
  }

  @override
  Future<List<ManagedCurriculum>> listCurriculums({String query = ''}) =>
      _run(() => _delegate.listCurriculums(query: query));

  @override
  Future<ManagedCurriculumVersionDetail> getVersionById(int versionId) =>
      _run(() => _delegate.getVersionById(versionId));

  @override
  Future<ManagedCurriculumVersionDetail> saveDraftVersion(
    ManagedCurriculumVersionDetail version, {
    required int expectedRevision,
  }) => _run(
    () => _delegate.saveDraftVersion(
      version,
      expectedRevision: expectedRevision,
    ),
  );
}

class _AuthObservingChatbotRepository implements ChatbotRepository {
  const _AuthObservingChatbotRepository(this._delegate, this._auth);

  final ChatbotRepository _delegate;
  final F01AuthController _auth;

  @override
  Future<ChatbotSendMessageResult> sendMessage({
    required String message,
    String? conversationId,
    String? clientRequestId,
  }) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.student},
      () => _delegate.sendMessage(
        message: message,
        conversationId: conversationId,
        clientRequestId: clientRequestId,
      ),
    );
  }

  @override
  Future<ChatbotConversationPage> getConversations({
    int page = 1,
    int pageSize = 20,
  }) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.student},
      () => _delegate.getConversations(page: page, pageSize: pageSize),
    );
  }

  @override
  Future<ChatbotMessagePage> getMessages({
    required String conversationId,
    String? cursor,
    int limit = 30,
  }) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.student},
      () => _delegate.getMessages(
        conversationId: conversationId,
        cursor: cursor,
        limit: limit,
      ),
    );
  }

  @override
  Future<void> deleteConversation({required String conversationId}) {
    return _runGuardedRepositoryCall(
      _auth,
      const {F01Role.student},
      () => _delegate.deleteConversation(conversationId: conversationId),
    );
  }
}

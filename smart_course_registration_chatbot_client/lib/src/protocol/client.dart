/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'dart:async' as _i2;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_progress_dto.dart'
    as _i3;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term.dart'
    as _i4;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term_input.dart'
    as _i5;
import 'package:smart_course_registration_chatbot_client/src/protocol/current_user_dto.dart'
    as _i6;
import 'package:smart_course_registration_chatbot_client/src/protocol/chatbot_reply_dto.dart'
    as _i7;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_dto.dart'
    as _i8;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_dto.dart'
    as _i9;
import 'package:smart_course_registration_chatbot_client/src/protocol/registered_student_dto.dart'
    as _i10;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_input.dart'
    as _i11;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_page_dto.dart'
    as _i12;
import 'package:smart_course_registration_chatbot_client/src/protocol/auto_assignment_result.dart'
    as _i13;
import 'package:smart_course_registration_chatbot_client/src/protocol/auto_assignment_request.dart'
    as _i14;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_dto.dart'
    as _i15;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_version_detail_dto.dart'
    as _i16;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_version_summary_dto.dart'
    as _i17;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_curriculum_assignment_dto.dart'
    as _i18;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i19;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i20;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_context_dto.dart'
    as _i21;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_enrollment_dto.dart'
    as _i22;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_registration_plan_dto.dart'
    as _i23;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_eligibility_dto.dart'
    as _i24;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_recommendation_dto.dart'
    as _i25;
import 'package:smart_course_registration_chatbot_client/src/protocol/curriculum_details_dto.dart'
    as _i26;
import 'protocol.dart' as _i27;

/// {@category Endpoint}
class EndpointAcademic extends _i1.EndpointRef {
  EndpointAcademic(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'academic';

  _i2.Future<_i3.AcademicProgressDto?> getMyProgress() =>
      caller.callServerEndpoint<_i3.AcademicProgressDto?>(
        'academic',
        'getMyProgress',
        {},
      );
}

/// {@category Endpoint}
class EndpointAcademicTerm extends _i1.EndpointRef {
  EndpointAcademicTerm(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'academicTerm';

  _i2.Future<_i4.AcademicTerm> createTerm(_i5.AcademicTermInput input) =>
      caller.callServerEndpoint<_i4.AcademicTerm>(
        'academicTerm',
        'createTerm',
        {'input': input},
      );

  _i2.Future<_i4.AcademicTerm> updateTerm(_i5.AcademicTermInput input) =>
      caller.callServerEndpoint<_i4.AcademicTerm>(
        'academicTerm',
        'updateTerm',
        {'input': input},
      );

  _i2.Future<List<_i4.AcademicTerm>> getTerms() =>
      caller.callServerEndpoint<List<_i4.AcademicTerm>>(
        'academicTerm',
        'getTerms',
        {},
      );

  _i2.Future<_i4.AcademicTerm> getTermDetails(int termId) =>
      caller.callServerEndpoint<_i4.AcademicTerm>(
        'academicTerm',
        'getTermDetails',
        {'termId': termId},
      );
}

/// API dành cho người dùng đang đăng nhập.
/// {@category Endpoint}
class EndpointAccount extends _i1.EndpointRef {
  EndpointAccount(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'account';

  /// Lấy thông tin người dùng từ session.
  _i2.Future<_i6.CurrentUserDto> me() =>
      caller.callServerEndpoint<_i6.CurrentUserDto>(
        'account',
        'me',
        {},
      );

  /// Đăng xuất tài khoản khỏi tất cả các thiết bị.
  _i2.Future<bool> logoutAll() => caller.callServerEndpoint<bool>(
    'account',
    'logoutAll',
    {},
  );
}

/// API quản trị tài khoản.
/// Chỉ tài khoản Admin mới được thực hiện các thao tác.
/// {@category Endpoint}
class EndpointAdminAccount extends _i1.EndpointRef {
  EndpointAdminAccount(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'adminAccount';

  /// Kiểm tra quyền truy cập Admin.
  _i2.Future<String> checkAccess() => caller.callServerEndpoint<String>(
    'adminAccount',
    'checkAccess',
    {},
  );

  /// Khóa hoặc mở khóa tài khoản.
  ///
  /// active = true: kích hoạt tài khoản.
  /// active = false: khóa tài khoản.
  _i2.Future<bool> setActive(
    int accountId,
    bool active,
  ) => caller.callServerEndpoint<bool>(
    'adminAccount',
    'setActive',
    {
      'accountId': accountId,
      'active': active,
    },
  );
}

/// {@category Endpoint}
class EndpointChatbot extends _i1.EndpointRef {
  EndpointChatbot(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'chatbot';

  /// Hàm để sinh viên gửi câu hỏi.
  _i2.Future<_i7.ChatbotReplyDto> sendMessage(
    String message,
    int? conversationId,
    String clientRequestId,
  ) => caller.callServerEndpoint<_i7.ChatbotReplyDto>(
    'chatbot',
    'sendMessage',
    {
      'message': message,
      'conversationId': conversationId,
      'clientRequestId': clientRequestId,
    },
  );
}

/// {@category Endpoint}
class EndpointCourse extends _i1.EndpointRef {
  EndpointCourse(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'course';

  _i2.Future<List<_i8.CourseDto>> getCoursesPage(
    int page,
    int pageSize,
  ) => caller.callServerEndpoint<List<_i8.CourseDto>>(
    'course',
    'getCoursesPage',
    {
      'page': page,
      'pageSize': pageSize,
    },
  );

  _i2.Future<_i8.CourseDto> createCourse(_i8.CourseDto courseDto) =>
      caller.callServerEndpoint<_i8.CourseDto>(
        'course',
        'createCourse',
        {'courseDto': courseDto},
      );

  /// Cập nhật thông tin môn học.
  _i2.Future<_i8.CourseDto> updateCourse(_i8.CourseDto courseDto) =>
      caller.callServerEndpoint<_i8.CourseDto>(
        'course',
        'updateCourse',
        {'courseDto': courseDto},
      );

  _i2.Future<bool> deleteCourse(int courseId) =>
      caller.callServerEndpoint<bool>(
        'course',
        'deleteCourse',
        {'courseId': courseId},
      );

  /// Tìm kiếm môn học có phân trang.
  /// Admin: Xem tất cả môn học.
  /// Student, Lecturer: Chỉ xem môn học đang hoạt động.
  _i2.Future<List<_i8.CourseDto>> searchCourses(
    String query,
    int page,
    int pageSize,
  ) => caller.callServerEndpoint<List<_i8.CourseDto>>(
    'course',
    'searchCourses',
    {
      'query': query,
      'page': page,
      'pageSize': pageSize,
    },
  );

  _i2.Future<_i8.CourseDto> getCourseById(int courseId) =>
      caller.callServerEndpoint<_i8.CourseDto>(
        'course',
        'getCourseById',
        {'courseId': courseId},
      );
}

/// {@category Endpoint}
class EndpointCourseSection extends _i1.EndpointRef {
  EndpointCourseSection(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'courseSection';

  /// Admin dat hoac dieu chinh thoi gian nhap diem cua mot lop.
  _i2.Future<_i9.CourseSectionDto> setGradeEntryWindow(
    int sectionId,
    DateTime startAt,
    DateTime endAt,
  ) => caller.callServerEndpoint<_i9.CourseSectionDto>(
    'courseSection',
    'setGradeEntryWindow',
    {
      'sectionId': sectionId,
      'startAt': startAt,
      'endAt': endAt,
    },
  );

  /// Giang vien chi duoc xin gia han sau khi het han.
  _i2.Future<_i9.CourseSectionDto> requestGradeExtension(int sectionId) =>
      caller.callServerEndpoint<_i9.CourseSectionDto>(
        'courseSection',
        'requestGradeExtension',
        {'sectionId': sectionId},
      );

  /// Duyet gia han 3 ngay ke tu luc duyet, hoac tu han cu neu con hieu luc.
  _i2.Future<_i9.CourseSectionDto> reviewGradeExtension(
    int sectionId,
    bool approve,
  ) => caller.callServerEndpoint<_i9.CourseSectionDto>(
    'courseSection',
    'reviewGradeExtension',
    {
      'sectionId': sectionId,
      'approve': approve,
    },
  );

  /// Tra ve noi dung XLSX; client luu bytes thanh file .xlsx.
  _i2.Future<List<int>> downloadGradeTemplate(int sectionId) =>
      caller.callServerEndpoint<List<int>>(
        'courseSection',
        'downloadGradeTemplate',
        {'sectionId': sectionId},
      );

  /// Nhan bytes cua file .xlsx, tra ve so sinh vien da duoc cap nhat diem.
  _i2.Future<int> uploadGrades(
    int sectionId,
    List<int> fileBytes,
  ) => caller.callServerEndpoint<int>(
    'courseSection',
    'uploadGrades',
    {
      'sectionId': sectionId,
      'fileBytes': fileBytes,
    },
  );

  _i2.Future<List<_i10.RegisteredStudentDto>> getRegisteredStudents(
    int sectionId,
  ) => caller.callServerEndpoint<List<_i10.RegisteredStudentDto>>(
    'courseSection',
    'getRegisteredStudents',
    {'sectionId': sectionId},
  );

  _i2.Future<_i9.CourseSectionDto> createSection(
    _i11.CourseSectionInput input,
  ) => caller.callServerEndpoint<_i9.CourseSectionDto>(
    'courseSection',
    'createSection',
    {'input': input},
  );

  _i2.Future<_i9.CourseSectionDto> updateSection(
    _i11.CourseSectionInput input,
  ) => caller.callServerEndpoint<_i9.CourseSectionDto>(
    'courseSection',
    'updateSection',
    {'input': input},
  );

  _i2.Future<_i12.CourseSectionPageDto> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    required int page,
    required int pageSize,
  }) => caller.callServerEndpoint<_i12.CourseSectionPageDto>(
    'courseSection',
    'getSections',
    {
      'termId': termId,
      'teachingPhase': teachingPhase,
      'courseId': courseId,
      'lecturerId': lecturerId,
      'status': status,
      'page': page,
      'pageSize': pageSize,
    },
  );

  _i2.Future<_i9.CourseSectionDto> getSectionDetails(int sectionId) =>
      caller.callServerEndpoint<_i9.CourseSectionDto>(
        'courseSection',
        'getSectionDetails',
        {'sectionId': sectionId},
      );

  _i2.Future<_i9.CourseSectionDto> openSection(int sectionId) =>
      caller.callServerEndpoint<_i9.CourseSectionDto>(
        'courseSection',
        'openSection',
        {'sectionId': sectionId},
      );

  _i2.Future<_i9.CourseSectionDto> closeSection(int sectionId) =>
      caller.callServerEndpoint<_i9.CourseSectionDto>(
        'courseSection',
        'closeSection',
        {'sectionId': sectionId},
      );

  _i2.Future<_i9.CourseSectionDto> cancelSection(int sectionId) =>
      caller.callServerEndpoint<_i9.CourseSectionDto>(
        'courseSection',
        'cancelSection',
        {'sectionId': sectionId},
      );

  _i2.Future<_i13.AutoAssignmentResult> previewAutoAssignment(
    _i14.AutoAssignmentRequest request,
  ) => caller.callServerEndpoint<_i13.AutoAssignmentResult>(
    'courseSection',
    'previewAutoAssignment',
    {'request': request},
  );

  _i2.Future<_i13.AutoAssignmentResult> confirmAutoAssignment(
    _i14.AutoAssignmentRequest request,
  ) => caller.callServerEndpoint<_i13.AutoAssignmentResult>(
    'courseSection',
    'confirmAutoAssignment',
    {'request': request},
  );

  _i2.Future<List<_i9.CourseSectionDto>> getMyTeachingSections() =>
      caller.callServerEndpoint<List<_i9.CourseSectionDto>>(
        'courseSection',
        'getMyTeachingSections',
        {},
      );

  _i2.Future<List<_i9.CourseSectionDto>> getAvailableSections({int? termId}) =>
      caller.callServerEndpoint<List<_i9.CourseSectionDto>>(
        'courseSection',
        'getAvailableSections',
        {'termId': termId},
      );
}

/// API Admin CTDT chi doc. Khong cung cap cac ham tao/sua/xoa/gan CTDT.
/// CHU Y: thay the endpoint cu va chay serverpod generate.
/// {@category Endpoint}
class EndpointCurriculumAdmin extends _i1.EndpointRef {
  EndpointCurriculumAdmin(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'curriculumAdmin';

  _i2.Future<List<_i15.AdminCurriculumDto>> listCurriculums(String query) =>
      caller.callServerEndpoint<List<_i15.AdminCurriculumDto>>(
        'curriculumAdmin',
        'listCurriculums',
        {'query': query},
      );

  _i2.Future<_i16.AdminCurriculumVersionDetailDto> getVersion(int versionId) =>
      caller.callServerEndpoint<_i16.AdminCurriculumVersionDetailDto>(
        'curriculumAdmin',
        'getVersion',
        {'versionId': versionId},
      );

  /// Chi xem phien ban phu hop theo khoa, khong thuc hien gan.
  _i2.Future<_i17.AdminCurriculumVersionSummaryDto?> previewVersionForAdmission(
    String curriculumCode,
    int admissionYear,
  ) => caller.callServerEndpoint<_i17.AdminCurriculumVersionSummaryDto?>(
    'curriculumAdmin',
    'previewVersionForAdmission',
    {
      'curriculumCode': curriculumCode,
      'admissionYear': admissionYear,
    },
  );

  /// Chi xem phien ban dang gan cho sinh vien.
  _i2.Future<_i18.StudentCurriculumAssignmentDto> getStudentAssignment(
    String studentCode,
  ) => caller.callServerEndpoint<_i18.StudentCurriculumAssignmentDto>(
    'curriculumAdmin',
    'getStudentAssignment',
    {'studentCode': studentCode},
  );
}

/// By extending [EmailIdpBaseEndpoint], the email identity provider endpoints
/// are made available on the server and enable the corresponding sign-in widget
/// on the client.
/// {@category Endpoint}
class EndpointEmailIdp extends _i19.EndpointEmailIdpBase {
  EndpointEmailIdp(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _i2.Future<_i20.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_i20.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Always returns a account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  @override
  _i2.Future<_i1.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_i1.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _i2.Future<String> verifyRegistrationCode({
    required _i1.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _i2.Future<_i20.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_i20.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _i2.Future<_i1.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_i1.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _i2.Future<String> verifyPasswordResetCode({
    required _i1.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _i2.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _i2.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// Chi sinh vien duoc doc CTDT dang duoc gan cho tai khoan cua minh.
/// {@category Endpoint}
class EndpointStudent extends _i1.EndpointRef {
  EndpointStudent(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'student';

  _i2.Future<_i21.RegistrationContextDto> getRegistrationContext() =>
      caller.callServerEndpoint<_i21.RegistrationContextDto>(
        'student',
        'getRegistrationContext',
        {},
      );

  _i2.Future<_i22.StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) => caller.callServerEndpoint<_i22.StudentEnrollmentDto>(
    'student',
    'registerSection',
    {
      'sectionId': sectionId,
      'enrollmentType': enrollmentType,
    },
  );

  _i2.Future<_i23.StudentRegistrationPlanDto> getRegistrationPlan(int termId) =>
      caller.callServerEndpoint<_i23.StudentRegistrationPlanDto>(
        'student',
        'getRegistrationPlan',
        {'termId': termId},
      );

  _i2.Future<_i24.RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) => caller.callServerEndpoint<_i24.RegistrationEligibilityDto>(
    'student',
    'checkRegistrationEligibility',
    {
      'sectionId': sectionId,
      'enrollmentType': enrollmentType,
    },
  );

  _i2.Future<_i22.StudentEnrollmentDto> cancelRegistration(int enrollmentId) =>
      caller.callServerEndpoint<_i22.StudentEnrollmentDto>(
        'student',
        'cancelRegistration',
        {'enrollmentId': enrollmentId},
      );

  _i2.Future<_i22.StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) => caller.callServerEndpoint<_i22.StudentEnrollmentDto>(
    'student',
    'switchSection',
    {
      'enrollmentId': enrollmentId,
      'targetSectionId': targetSectionId,
    },
  );

  _i2.Future<List<_i22.StudentEnrollmentDto>> getMyRegistrations({
    int? termId,
  }) => caller.callServerEndpoint<List<_i22.StudentEnrollmentDto>>(
    'student',
    'getMyRegistrations',
    {'termId': termId},
  );

  _i2.Future<List<_i22.StudentEnrollmentDto>> getMyTimetable(int termId) =>
      caller.callServerEndpoint<List<_i22.StudentEnrollmentDto>>(
        'student',
        'getMyTimetable',
        {'termId': termId},
      );

  _i2.Future<List<_i25.RegistrationRecommendationDto>>
  getRegistrationRecommendations(int termId) =>
      caller.callServerEndpoint<List<_i25.RegistrationRecommendationDto>>(
        'student',
        'getRegistrationRecommendations',
        {'termId': termId},
      );

  _i2.Future<_i26.CurriculumDetailsDto?> getMyCurriculum() =>
      caller.callServerEndpoint<_i26.CurriculumDetailsDto?>(
        'student',
        'getMyCurriculum',
        {},
      );
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _i19.Caller(client);
    serverpod_auth_core = _i20.Caller(client);
  }

  late final _i19.Caller serverpod_auth_idp;

  late final _i20.Caller serverpod_auth_core;
}

class Client extends _i1.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    @Deprecated(
      'Use authKeyProvider instead. This will be removed in future releases.',
    )
    super.authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i1.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_i1.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
         host,
         _i27.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
       ) {
    academic = EndpointAcademic(this);
    academicTerm = EndpointAcademicTerm(this);
    account = EndpointAccount(this);
    adminAccount = EndpointAdminAccount(this);
    chatbot = EndpointChatbot(this);
    course = EndpointCourse(this);
    courseSection = EndpointCourseSection(this);
    curriculumAdmin = EndpointCurriculumAdmin(this);
    emailIdp = EndpointEmailIdp(this);
    student = EndpointStudent(this);
    modules = Modules(this);
  }

  late final EndpointAcademic academic;

  late final EndpointAcademicTerm academicTerm;

  late final EndpointAccount account;

  late final EndpointAdminAccount adminAccount;

  late final EndpointChatbot chatbot;

  late final EndpointCourse course;

  late final EndpointCourseSection courseSection;

  late final EndpointCurriculumAdmin curriculumAdmin;

  late final EndpointEmailIdp emailIdp;

  late final EndpointStudent student;

  late final Modules modules;

  @override
  Map<String, _i1.EndpointRef> get endpointRefLookup => {
    'academic': academic,
    'academicTerm': academicTerm,
    'account': account,
    'adminAccount': adminAccount,
    'chatbot': chatbot,
    'course': course,
    'courseSection': courseSection,
    'curriculumAdmin': curriculumAdmin,
    'emailIdp': emailIdp,
    'student': student,
  };

  @override
  Map<String, _i1.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}

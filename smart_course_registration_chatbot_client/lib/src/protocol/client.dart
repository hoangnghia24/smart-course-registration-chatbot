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
import 'package:smart_course_registration_chatbot_client/src/protocol/student_term_analytics_dto.dart'
    as _i3;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_progress_dto.dart'
    as _i4;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term.dart'
    as _i5;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term_input.dart'
    as _i6;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term_course_dto.dart'
    as _i7;
import 'package:smart_course_registration_chatbot_client/src/protocol/term_offering_suggestion_dto.dart'
    as _i8;
import 'package:smart_course_registration_chatbot_client/src/protocol/current_user_dto.dart'
    as _i9;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_dashboard_summary_dto.dart'
    as _i10;
import 'package:smart_course_registration_chatbot_client/src/protocol/audit_log_page_dto.dart'
    as _i11;
import 'package:smart_course_registration_chatbot_client/src/protocol/chatbot_reply_dto.dart'
    as _i12;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_dto.dart'
    as _i13;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_dto.dart'
    as _i14;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_window_status_dto.dart'
    as _i15;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_history_dto.dart'
    as _i16;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_preview_dto.dart'
    as _i17;
import 'package:smart_course_registration_chatbot_client/src/protocol/section_grade_sheet_dto.dart'
    as _i18;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_draft_input.dart'
    as _i19;
import 'package:smart_course_registration_chatbot_client/src/protocol/registered_student_dto.dart'
    as _i20;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_input.dart'
    as _i21;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_batch_input.dart'
    as _i22;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_page_dto.dart'
    as _i23;
import 'package:smart_course_registration_chatbot_client/src/protocol/bulk_status_result.dart'
    as _i24;
import 'package:smart_course_registration_chatbot_client/src/protocol/room.dart'
    as _i25;
import 'package:smart_course_registration_chatbot_client/src/protocol/term_section_plan_result.dart'
    as _i26;
import 'package:smart_course_registration_chatbot_client/src/protocol/term_section_plan_input.dart'
    as _i27;
import 'package:smart_course_registration_chatbot_client/src/protocol/term_section_draft_input.dart'
    as _i28;
import 'package:smart_course_registration_chatbot_client/src/protocol/draft_lecturer_options_dto.dart'
    as _i29;
import 'package:smart_course_registration_chatbot_client/src/protocol/term_auto_assignment_result.dart'
    as _i30;
import 'package:smart_course_registration_chatbot_client/src/protocol/auto_assignment_result.dart'
    as _i31;
import 'package:smart_course_registration_chatbot_client/src/protocol/auto_assignment_request.dart'
    as _i32;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_section_search_page_dto.dart'
    as _i33;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_dto.dart'
    as _i34;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_version_detail_dto.dart'
    as _i35;
import 'package:smart_course_registration_chatbot_client/src/protocol/curriculum_draft_input.dart'
    as _i36;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_version_summary_dto.dart'
    as _i37;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_curriculum_assignment_dto.dart'
    as _i38;
import 'package:smart_course_registration_chatbot_client/src/protocol/department_dto.dart'
    as _i39;
import 'package:smart_course_registration_chatbot_client/src/protocol/lecturer_dto.dart'
    as _i40;
import 'package:smart_course_registration_chatbot_client/src/protocol/eligible_lecturer_dto.dart'
    as _i41;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i42;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i43;
import 'package:smart_course_registration_chatbot_client/src/protocol/lecturer_grade_summary_dto.dart'
    as _i44;
import 'package:smart_course_registration_chatbot_client/src/protocol/lecturer_page_dto.dart'
    as _i45;
import 'package:smart_course_registration_chatbot_client/src/protocol/study_roadmap_response.dart'
    as _i46;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_context_dto.dart'
    as _i47;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_enrollment_dto.dart'
    as _i48;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_registration_plan_dto.dart'
    as _i49;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_eligibility_dto.dart'
    as _i50;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_recommendation_dto.dart'
    as _i51;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_advisory_dto.dart'
    as _i52;
import 'package:smart_course_registration_chatbot_client/src/protocol/curriculum_details_dto.dart'
    as _i53;
import 'protocol.dart' as _i54;

/// {@category Endpoint}
class EndpointAcademic extends _i1.EndpointRef {
  EndpointAcademic(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'academic';

  /// Ket qua tung luot hoc; trung binh chi tinh trong dung lop hoc phan.
  _i2.Future<_i3.StudentTermAnalyticsDto> getMyTermAnalytics({int? termId}) =>
      caller.callServerEndpoint<_i3.StudentTermAnalyticsDto>(
        'academic',
        'getMyTermAnalytics',
        {'termId': termId},
      );

  _i2.Future<_i4.AcademicProgressDto?> getMyProgress() =>
      caller.callServerEndpoint<_i4.AcademicProgressDto?>(
        'academic',
        'getMyProgress',
        {},
      );

  /// F21 - Admin xem bang diem / tien do cua mot sinh vien theo MSSV.
  /// Tra ve null neu sinh vien chua duoc gan CTDT.
  _i2.Future<_i4.AcademicProgressDto?> getStudentProgress(String studentCode) =>
      caller.callServerEndpoint<_i4.AcademicProgressDto?>(
        'academic',
        'getStudentProgress',
        {'studentCode': studentCode},
      );
}

/// {@category Endpoint}
class EndpointAcademicTerm extends _i1.EndpointRef {
  EndpointAcademicTerm(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'academicTerm';

  _i2.Future<_i5.AcademicTerm> createTerm(_i6.AcademicTermInput input) =>
      caller.callServerEndpoint<_i5.AcademicTerm>(
        'academicTerm',
        'createTerm',
        {'input': input},
      );

  _i2.Future<_i5.AcademicTerm> updateTerm(_i6.AcademicTermInput input) =>
      caller.callServerEndpoint<_i5.AcademicTerm>(
        'academicTerm',
        'updateTerm',
        {'input': input},
      );

  /// F10 - Danh sach mon du kien mo cua hoc ky (chi Admin).
  _i2.Future<List<_i7.AcademicTermCourseDto>> getTermCourses(int termId) =>
      caller.callServerEndpoint<List<_i7.AcademicTermCourseDto>>(
        'academicTerm',
        'getTermCourses',
        {'termId': termId},
      );

  /// F10 - Thay toan bo danh sach mon du kien mo cua hoc ky bang [courseIds].
  ///
  /// Nguyen tu: loi bat ky (COURSE_NOT_FOUND, COURSE_INACTIVE,
  /// COURSE_HAS_SECTIONS, INVALID_COURSE_IDS) rollback toan bo.
  _i2.Future<List<_i7.AcademicTermCourseDto>> saveTermCourses(
    int termId,
    List<int> courseIds,
  ) => caller.callServerEndpoint<List<_i7.AcademicTermCourseDto>>(
    'academicTerm',
    'saveTermCourses',
    {
      'termId': termId,
      'courseIds': courseIds,
    },
  );

  /// Goi y mon mo trong hoc ky: mon ke hoach cua cac khoa (chi dem sinh vien
  /// dung tien do) va moi mon da chon mo. Chi doc; luu bang [saveTermCourses].
  _i2.Future<_i8.TermOfferingSuggestionDto> suggestTermOffering(int termId) =>
      caller.callServerEndpoint<_i8.TermOfferingSuggestionDto>(
        'academicTerm',
        'suggestTermOffering',
        {'termId': termId},
      );

  _i2.Future<List<_i5.AcademicTerm>> getTerms() =>
      caller.callServerEndpoint<List<_i5.AcademicTerm>>(
        'academicTerm',
        'getTerms',
        {},
      );

  _i2.Future<_i5.AcademicTerm> getTermDetails(int termId) =>
      caller.callServerEndpoint<_i5.AcademicTerm>(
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
  _i2.Future<_i9.CurrentUserDto> me() =>
      caller.callServerEndpoint<_i9.CurrentUserDto>(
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

/// Small aggregate queries keep account and enrollment rows off the wire.
/// {@category Endpoint}
class EndpointAdminDashboard extends _i1.EndpointRef {
  EndpointAdminDashboard(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'adminDashboard';

  _i2.Future<_i10.AdminDashboardSummaryDto> getSummary({int? termId}) =>
      caller.callServerEndpoint<_i10.AdminDashboardSummaryDto>(
        'adminDashboard',
        'getSummary',
        {'termId': termId},
      );
}

/// F35 - Admin xem nhật ký quản trị.
/// {@category Endpoint}
class EndpointAuditLog extends _i1.EndpointRef {
  EndpointAuditLog(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'auditLog';

  /// Lấy nhật ký, mới nhất trước, có lọc và phân trang.
  ///
  /// - [action]: mã hành động, ví dụ `REGISTRATION_CANCELLED`.
  /// - [actorAccountId]: chỉ xem thao tác của một tài khoản.
  /// - [from], [to]: khoảng thời gian.
  _i2.Future<_i11.AuditLogPageDto> getLogs({
    String? action,
    int? actorAccountId,
    DateTime? from,
    DateTime? to,
    required int page,
    required int pageSize,
  }) => caller.callServerEndpoint<_i11.AuditLogPageDto>(
    'auditLog',
    'getLogs',
    {
      'action': action,
      'actorAccountId': actorAccountId,
      'from': from,
      'to': to,
      'page': page,
      'pageSize': pageSize,
    },
  );
}

/// {@category Endpoint}
class EndpointChatbot extends _i1.EndpointRef {
  EndpointChatbot(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'chatbot';

  /// Hàm để sinh viên gửi câu hỏi.
  _i2.Future<_i12.ChatbotReplyDto> sendMessage(
    String message,
    int? conversationId,
    String clientRequestId,
  ) => caller.callServerEndpoint<_i12.ChatbotReplyDto>(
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

  /// Danh mục môn học có phân trang, chỉ dành cho Admin.
  /// [isActive] = null lấy mọi trạng thái.
  _i2.Future<List<_i13.CourseDto>> getCoursesPage(
    int page,
    int pageSize, {
    bool? isActive,
  }) => caller.callServerEndpoint<List<_i13.CourseDto>>(
    'course',
    'getCoursesPage',
    {
      'page': page,
      'pageSize': pageSize,
      'isActive': isActive,
    },
  );

  _i2.Future<_i13.CourseDto> createCourse(_i13.CourseDto courseDto) =>
      caller.callServerEndpoint<_i13.CourseDto>(
        'course',
        'createCourse',
        {'courseDto': courseDto},
      );

  /// Cập nhật thông tin môn học.
  _i2.Future<_i13.CourseDto> updateCourse(_i13.CourseDto courseDto) =>
      caller.callServerEndpoint<_i13.CourseDto>(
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

  /// Tìm kiếm môn học.
  /// Tìm kiếm môn học có phân trang.
  /// Admin: Xem tất cả môn học.
  /// Student, Lecturer: Chỉ xem môn học đang hoạt động.
  /// [isActive] chỉ có tác dụng với Admin; null lấy mọi trạng thái.
  _i2.Future<List<_i13.CourseDto>> searchCourses(
    String query,
    int page,
    int pageSize, {
    bool? isActive,
  }) => caller.callServerEndpoint<List<_i13.CourseDto>>(
    'course',
    'searchCourses',
    {
      'query': query,
      'page': page,
      'pageSize': pageSize,
      'isActive': isActive,
    },
  );

  _i2.Future<_i13.CourseDto> getCourseById(int courseId) =>
      caller.callServerEndpoint<_i13.CourseDto>(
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
  /// Sau khi giang vien da dung luot gia han, Admin phai dung [decideGradeReopen].
  _i2.Future<_i14.CourseSectionDto> setGradeEntryWindow(
    int sectionId,
    DateTime startAt,
    DateTime endAt,
  ) => caller.callServerEndpoint<_i14.CourseSectionDto>(
    'courseSection',
    'setGradeEntryWindow',
    {
      'sectionId': sectionId,
      'startAt': startAt,
      'endAt': endAt,
    },
  );

  /// Giang vien tu kich hoat gia han 3 ngay, chi mot lan, khi da het han nhap
  /// diem hoac da khoa diem; lop dang khoa duoc mo khoa de sua tiep. Khong can
  /// Admin duyet. Chi ap dung cho hoc ky gan nhat; lop cua ky cu hon phai cho
  /// Admin mo lai.
  _i2.Future<_i14.CourseSectionDto> requestGradeExtension(int sectionId) =>
      caller.callServerEndpoint<_i14.CourseSectionDto>(
        'courseSection',
        'requestGradeExtension',
        {'sectionId': sectionId},
      );

  /// Admin cho phep (approve=true, can startAt/endAt) hoac khong cho phep
  /// mo lai nhap diem khi lop da khoa diem, giang vien da het gia han, hoac lop
  /// thuoc ky cu nen giang vien khong tu gia han duoc. Bat buoc co ly do.
  _i2.Future<_i15.GradeWindowStatusDto> decideGradeReopen(
    int sectionId,
    bool approve,
    String reason,
    DateTime? startAt,
    DateTime? endAt,
  ) => caller.callServerEndpoint<_i15.GradeWindowStatusDto>(
    'courseSection',
    'decideGradeReopen',
    {
      'sectionId': sectionId,
      'approve': approve,
      'reason': reason,
      'startAt': startAt,
      'endAt': endAt,
    },
  );

  /// Trang thai thoi han nhap diem (Admin hoac giang vien cua lop).
  _i2.Future<_i15.GradeWindowStatusDto> getGradeWindowStatus(int sectionId) =>
      caller.callServerEndpoint<_i15.GradeWindowStatusDto>(
        'courseSection',
        'getGradeWindowStatus',
        {'sectionId': sectionId},
      );

  /// Trang thai thoi han nhap diem cua moi lop trong hoc ky (chi Admin), sap
  /// theo id lop. Thay cho viec goi [getGradeWindowStatus] tung lop.
  _i2.Future<List<_i15.GradeWindowStatusDto>> getTermGradeWindowStatuses(
    int termId,
  ) => caller.callServerEndpoint<List<_i15.GradeWindowStatusDto>>(
    'courseSection',
    'getTermGradeWindowStatuses',
    {'termId': termId},
  );

  /// Lich su nhap diem cua lop (Admin hoac giang vien cua lop).
  _i2.Future<List<_i16.GradeHistoryDto>> getGradeHistory(int sectionId) =>
      caller.callServerEndpoint<List<_i16.GradeHistoryDto>>(
        'courseSection',
        'getGradeHistory',
        {'sectionId': sectionId},
      );

  /// Tra ve noi dung XLSX; client luu bytes thanh file .xlsx.
  _i2.Future<List<int>> downloadGradeTemplate(int sectionId) =>
      caller.callServerEndpoint<List<int>>(
        'courseSection',
        'downloadGradeTemplate',
        {'sectionId': sectionId},
      );

  /// Kiem tra file diem truoc khi tai len, khong luu du lieu.
  _i2.Future<_i17.GradePreviewDto> validateGradeFile(
    int sectionId,
    List<int> fileBytes,
  ) => caller.callServerEndpoint<_i17.GradePreviewDto>(
    'courseSection',
    'validateGradeFile',
    {
      'sectionId': sectionId,
      'fileBytes': fileBytes,
    },
  );

  /// F19 - Nhan bytes cua file .xlsx, moi lop chi mot lan. Diem chi luu tam:
  /// giang vien sua tiep bang [saveGradeDrafts] roi cong bo bang [lockGrades].
  /// Tra ve so sinh vien trong file.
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

  /// F19 - Luu tam diem giang vien sua tren ung dung; sinh vien chua thay.
  /// Tra ve bang diem moi nhat.
  _i2.Future<_i18.SectionGradeSheetDto> saveGradeDrafts(
    int sectionId,
    List<_i19.GradeDraftInput> rows,
  ) => caller.callServerEndpoint<_i18.SectionGradeSheetDto>(
    'courseSection',
    'saveGradeDrafts',
    {
      'sectionId': sectionId,
      'rows': rows,
    },
  );

  /// F19 - Luu chinh thuc: cong bo diem cho sinh vien va khoa diem cua lop.
  /// Tra ve so sinh vien cua lop.
  _i2.Future<int> lockGrades(int sectionId) => caller.callServerEndpoint<int>(
    'courseSection',
    'lockGrades',
    {'sectionId': sectionId},
  );

  /// F21 - Bang diem cua lop (Admin hoac giang vien phu trach). Admin khong
  /// thay diem giang vien dang luu tam.
  _i2.Future<_i18.SectionGradeSheetDto> getSectionGrades(int sectionId) =>
      caller.callServerEndpoint<_i18.SectionGradeSheetDto>(
        'courseSection',
        'getSectionGrades',
        {'sectionId': sectionId},
      );

  /// Danh sach sinh vien cua lop, gom ca sinh vien da co diem cong bo
  /// (Admin hoac giang vien phu trach).
  _i2.Future<List<_i20.RegisteredStudentDto>> getRegisteredStudents(
    int sectionId,
  ) => caller.callServerEndpoint<List<_i20.RegisteredStudentDto>>(
    'courseSection',
    'getRegisteredStudents',
    {'sectionId': sectionId},
  );

  _i2.Future<_i14.CourseSectionDto> createSection(
    _i21.CourseSectionInput input,
  ) => caller.callServerEndpoint<_i14.CourseSectionDto>(
    'courseSection',
    'createSection',
    {'input': input},
  );

  /// Tao nhieu lop DRAFT (chua co lich) cung mon/hoc ky/dot trong mot lan.
  /// Ma lop tu sinh `<tien to>-NN`; giang vien do Admin chon, gan xoay vong.
  /// Sau do sua tung lop bang [updateSection] (them lich, doi giang vien...) roi mo lop.
  _i2.Future<List<_i14.CourseSectionDto>> createSectionsBatch(
    _i22.CourseSectionBatchInput input,
  ) => caller.callServerEndpoint<List<_i14.CourseSectionDto>>(
    'courseSection',
    'createSectionsBatch',
    {'input': input},
  );

  _i2.Future<_i14.CourseSectionDto> updateSection(
    _i21.CourseSectionInput input,
  ) => caller.callServerEndpoint<_i14.CourseSectionDto>(
    'courseSection',
    'updateSection',
    {'input': input},
  );

  /// [query] tim theo ma lop, ma mon hoac ten mon; khong phan biet hoa thuong
  /// va dau tieng Viet. Rong = khong loc.
  _i2.Future<_i23.CourseSectionPageDto> getSections({
    int? termId,
    int? teachingPhase,
    int? courseId,
    int? lecturerId,
    String? status,
    String? query,
    required int page,
    required int pageSize,
  }) => caller.callServerEndpoint<_i23.CourseSectionPageDto>(
    'courseSection',
    'getSections',
    {
      'termId': termId,
      'teachingPhase': teachingPhase,
      'courseId': courseId,
      'lecturerId': lecturerId,
      'status': status,
      'query': query,
      'page': page,
      'pageSize': pageSize,
    },
  );

  _i2.Future<_i14.CourseSectionDto> getSectionDetails(int sectionId) =>
      caller.callServerEndpoint<_i14.CourseSectionDto>(
        'courseSection',
        'getSectionDetails',
        {'sectionId': sectionId},
      );

  _i2.Future<_i14.CourseSectionDto> openSection(int sectionId) =>
      caller.callServerEndpoint<_i14.CourseSectionDto>(
        'courseSection',
        'openSection',
        {'sectionId': sectionId},
      );

  _i2.Future<_i14.CourseSectionDto> closeSection(int sectionId) =>
      caller.callServerEndpoint<_i14.CourseSectionDto>(
        'courseSection',
        'closeSection',
        {'sectionId': sectionId},
      );

  /// Huy lop; [reason] (tuy chon, toi da 500 ky tu) duoc luu va hien thi cho
  /// sinh vien co dang ky bi huy theo lop (SECTION_CANCELLED).
  _i2.Future<_i14.CourseSectionDto> cancelSection(
    int sectionId, {
    String? reason,
  }) => caller.callServerEndpoint<_i14.CourseSectionDto>(
    'courseSection',
    'cancelSection',
    {
      'sectionId': sectionId,
      'reason': reason,
    },
  );

  /// Mo nhieu lop nhap cua hoc ky; [sectionIds] rong = moi lop DRAFT. Lop chua
  /// du dieu kien (lich, phong, giang vien) duoc bo qua kem ly do.
  _i2.Future<_i24.BulkStatusResult> openSections(
    int termId,
    List<int> sectionIds,
  ) => caller.callServerEndpoint<_i24.BulkStatusResult>(
    'courseSection',
    'openSections',
    {
      'termId': termId,
      'sectionIds': sectionIds,
    },
  );

  /// Phong hoc dang su dung, de chon khi nhap lich (chi doc).
  _i2.Future<List<_i25.Room>> getRooms() =>
      caller.callServerEndpoint<List<_i25.Room>>(
        'courseSection',
        'getRooms',
        {},
      );

  /// Xep lich, phong va giang vien cho ke hoach; khong ghi DB.
  _i2.Future<_i26.TermSectionPlanResult> previewTermSections(
    _i27.TermSectionPlanInput input,
  ) => caller.callServerEndpoint<_i26.TermSectionPlanResult>(
    'courseSection',
    'previewTermSections',
    {'input': input},
  );

  /// Kiem tra lai ban nhap da sua; khong ghi DB.
  _i2.Future<_i26.TermSectionPlanResult> validateTermSections(
    _i28.TermSectionDraftInput draft,
  ) => caller.callServerEndpoint<_i26.TermSectionPlanResult>(
    'courseSection',
    'validateTermSections',
    {'draft': draft},
  );

  /// Giang vien co the thay cho lop [planKey] cua ban nhap, va nguoi dang ban.
  _i2.Future<_i29.DraftLecturerOptionsDto> getDraftLecturerOptions(
    _i28.TermSectionDraftInput draft,
    String planKey,
  ) => caller.callServerEndpoint<_i29.DraftLecturerOptionsDto>(
    'courseSection',
    'getDraftLecturerOptions',
    {
      'draft': draft,
      'planKey': planKey,
    },
  );

  /// Tao cac lop DRAFT dung nhu ban nhap. Xem `committed` va `issues`: con loi
  /// chan hoac canh bao chua chap nhan thi khong ghi gi.
  _i2.Future<_i26.TermSectionPlanResult> createTermSections(
    _i28.TermSectionDraftInput draft,
  ) => caller.callServerEndpoint<_i26.TermSectionPlanResult>(
    'courseSection',
    'createTermSections',
    {'draft': draft},
  );

  /// Xem truoc phan lop tu dong cho moi khoa va moi mon ke hoach cua hoc ky.
  _i2.Future<_i30.TermAutoAssignmentResult> previewTermAutoAssignment(
    int termId,
  ) => caller.callServerEndpoint<_i30.TermAutoAssignmentResult>(
    'courseSection',
    'previewTermAutoAssignment',
    {'termId': termId},
  );

  /// Xac nhan phan lop tu dong ca ky; chi truoc khi dot dang ky 1 mo.
  _i2.Future<_i30.TermAutoAssignmentResult> confirmTermAutoAssignment(
    int termId,
  ) => caller.callServerEndpoint<_i30.TermAutoAssignmentResult>(
    'courseSection',
    'confirmTermAutoAssignment',
    {'termId': termId},
  );

  _i2.Future<_i31.AutoAssignmentResult> previewAutoAssignment(
    _i32.AutoAssignmentRequest request,
  ) => caller.callServerEndpoint<_i31.AutoAssignmentResult>(
    'courseSection',
    'previewAutoAssignment',
    {'request': request},
  );

  _i2.Future<_i31.AutoAssignmentResult> confirmAutoAssignment(
    _i32.AutoAssignmentRequest request,
  ) => caller.callServerEndpoint<_i31.AutoAssignmentResult>(
    'courseSection',
    'confirmAutoAssignment',
    {'request': request},
  );

  /// F18 - Lop giang vien duoc phan cong (kem lich day); loc theo [termId]
  /// neu co. Khong truyen [termId] thi tra ve moi hoc ky nhu truoc.
  _i2.Future<List<_i14.CourseSectionDto>> getMyTeachingSections({
    int? termId,
  }) => caller.callServerEndpoint<List<_i14.CourseSectionDto>>(
    'courseSection',
    'getMyTeachingSections',
    {'termId': termId},
  );

  /// F05 - Tra cuu lop hoc phan cua mot hoc ky: si so, cho trong, lich hoc,
  /// giang vien. Khong phu thuoc dot dang ky va khong tra danh sach sinh vien.
  /// Student chi thay lop cua mon thuoc CTDT chinh thuc cua minh (F37);
  /// Lecturer thay moi lop da cong khai.
  _i2.Future<List<_i14.CourseSectionDto>> browseSections(
    int termId, {
    int? courseId,
  }) => caller.callServerEndpoint<List<_i14.CourseSectionDto>>(
    'courseSection',
    'browseSections',
    {
      'termId': termId,
      'courseId': courseId,
    },
  );

  _i2.Future<List<_i14.CourseSectionDto>> getAvailableSections({int? termId}) =>
      caller.callServerEndpoint<List<_i14.CourseSectionDto>>(
        'courseSection',
        'getAvailableSections',
        {'termId': termId},
      );

  /// Tìm lớp đang mở đăng ký của học kỳ [termId] theo mã/tên học phần hoặc
  /// mã lớp, không phân biệt dấu. [scope]: IN_CURRICULUM, OUTSIDE_CURRICULUM
  /// (mặc định) hoặc ALL. "Trong CTĐT" là học phần chung và học phần của
  /// chuyên ngành sinh viên đã chọn, đúng với kế hoạch đăng ký; học phần của
  /// chuyên ngành khác nằm ở OUTSIDE_CURRICULUM.
  /// Chỉ trả lớp OPEN, thuộc đợt giảng dạy được sửa trong đợt đăng ký hiện
  /// tại. Lớp đầy vẫn trả để tham khảo nhưng canAttemptRegistration = false.
  _i2.Future<_i33.RegistrationSectionSearchPageDto> searchAvailableSections({
    required int termId,
    required String query,
    required String scope,
    required int page,
    required int pageSize,
  }) => caller.callServerEndpoint<_i33.RegistrationSectionSearchPageDto>(
    'courseSection',
    'searchAvailableSections',
    {
      'termId': termId,
      'query': query,
      'scope': scope,
      'page': page,
      'pageSize': pageSize,
    },
  );
}

/// API Admin CTDT: doc va luu ban nhap (saveDraftVersion). Khong cung cap
/// tao/cong bo/luu tru/xoa phien ban hay gan CTDT cho sinh vien.
/// {@category Endpoint}
class EndpointCurriculumAdmin extends _i1.EndpointRef {
  EndpointCurriculumAdmin(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'curriculumAdmin';

  _i2.Future<List<_i34.AdminCurriculumDto>> listCurriculums(String query) =>
      caller.callServerEndpoint<List<_i34.AdminCurriculumDto>>(
        'curriculumAdmin',
        'listCurriculums',
        {'query': query},
      );

  _i2.Future<_i35.AdminCurriculumVersionDetailDto> getVersion(int versionId) =>
      caller.callServerEndpoint<_i35.AdminCurriculumVersionDetailDto>(
        'curriculumAdmin',
        'getVersion',
        {'versionId': versionId},
      );

  /// Luu ban nhap CTDT: thay toan bo khoi kien thuc va hoc phan cua phien
  /// ban DRAFT. Chong ghi de bang `expectedRevision` (sai -> VERSION_CONFLICT);
  /// phien ban da cong bo/luu tru khong duoc sua.
  _i2.Future<_i35.AdminCurriculumVersionDetailDto> saveDraftVersion(
    _i36.CurriculumDraftInput input,
  ) => caller.callServerEndpoint<_i35.AdminCurriculumVersionDetailDto>(
    'curriculumAdmin',
    'saveDraftVersion',
    {'input': input},
  );

  /// Chi xem phien ban phu hop theo khoa, khong thuc hien gan.
  _i2.Future<_i37.AdminCurriculumVersionSummaryDto?> previewVersionForAdmission(
    String curriculumCode,
    int admissionYear,
  ) => caller.callServerEndpoint<_i37.AdminCurriculumVersionSummaryDto?>(
    'curriculumAdmin',
    'previewVersionForAdmission',
    {
      'curriculumCode': curriculumCode,
      'admissionYear': admissionYear,
    },
  );

  /// Chi xem phien ban dang gan cho sinh vien.
  _i2.Future<_i38.StudentCurriculumAssignmentDto> getStudentAssignment(
    String studentCode,
  ) => caller.callServerEndpoint<_i38.StudentCurriculumAssignmentDto>(
    'curriculumAdmin',
    'getStudentAssignment',
    {'studentCode': studentCode},
  );
}

/// Bo mon: gan giang vien va mon hoc vao bo mon de phan cong giang vien
/// dung chuyen mon khi mo lop (xem [DepartmentService]). Chi Admin.
/// {@category Endpoint}
class EndpointDepartment extends _i1.EndpointRef {
  EndpointDepartment(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'department';

  /// Toan bo bo mon kem so giang vien va so mon.
  _i2.Future<List<_i39.DepartmentDto>> getDepartments() =>
      caller.callServerEndpoint<List<_i39.DepartmentDto>>(
        'department',
        'getDepartments',
        {},
      );

  /// Gan giang vien vao bo mon; [departmentId] = null de bo phan bo mon.
  /// Khong doi cac lop da phan cong truoc do.
  _i2.Future<_i40.LecturerDto> setLecturerDepartment(
    int lecturerId,
    int? departmentId,
  ) => caller.callServerEndpoint<_i40.LecturerDto>(
    'department',
    'setLecturerDepartment',
    {
      'lecturerId': lecturerId,
      'departmentId': departmentId,
    },
  );

  /// Bo mon phu trach mon hoc.
  _i2.Future<List<_i39.DepartmentDto>> getCourseDepartments(int courseId) =>
      caller.callServerEndpoint<List<_i39.DepartmentDto>>(
        'department',
        'getCourseDepartments',
        {'courseId': courseId},
      );

  /// Dat lai danh sach bo mon phu trach mon. Danh sach rong = mon dung chung,
  /// giang vien nao cung duoc day. Khong doi cac lop da phan cong truoc do.
  _i2.Future<List<_i39.DepartmentDto>> setCourseDepartments(
    int courseId,
    List<int> departmentIds,
  ) => caller.callServerEndpoint<List<_i39.DepartmentDto>>(
    'department',
    'setCourseDepartments',
    {
      'courseId': courseId,
      'departmentIds': departmentIds,
    },
  );

  /// Giang vien duoc phep day mon [courseId] trong hoc ky [termId], theo thu
  /// tu uu tien: it tiet/tuan nhat o dot [teachingPhase] (khong truyen thi tinh
  /// tong hai dot), roi ma giang vien.
  _i2.Future<List<_i41.EligibleLecturerDto>> getEligibleLecturers(
    int courseId,
    int termId, {
    int? teachingPhase,
  }) => caller.callServerEndpoint<List<_i41.EligibleLecturerDto>>(
    'department',
    'getEligibleLecturers',
    {
      'courseId': courseId,
      'termId': termId,
      'teachingPhase': teachingPhase,
    },
  );
}

/// Only accounts provisioned by the school may use email/password login.
/// Keep the inherited RPC signatures so older clients receive a clear error.
/// {@category Endpoint}
class EndpointEmailIdp extends _i42.EndpointEmailIdpBase {
  EndpointEmailIdp(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  @override
  _i2.Future<_i1.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_i1.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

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

  @override
  _i2.Future<_i43.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_i43.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  @override
  _i2.Future<_i1.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_i1.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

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
  _i2.Future<_i43.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_i43.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  @override
  _i2.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// {@category Endpoint}
class EndpointLecturer extends _i1.EndpointRef {
  EndpointLecturer(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'lecturer';

  /// Tong hop diem cho cac lop duoc phan cong trong mot hoc ky.
  _i2.Future<_i44.LecturerGradeSummaryDto> getMyGradeSummary({
    required int termId,
  }) => caller.callServerEndpoint<_i44.LecturerGradeSummaryDto>(
    'lecturer',
    'getMyGradeSummary',
    {'termId': termId},
  );

  /// Danh muc phan cong cua Admin. Trang bat dau tu 1, toi da 100 dong.
  _i2.Future<_i45.LecturerPageDto> getLecturersPage(
    String? query,
    int page,
    int pageSize,
  ) => caller.callServerEndpoint<_i45.LecturerPageDto>(
    'lecturer',
    'getLecturersPage',
    {
      'query': query,
      'page': page,
      'pageSize': pageSize,
    },
  );
}

/// Chi sinh vien duoc doc CTDT dang duoc gan cho tai khoan cua minh.
/// {@category Endpoint}
class EndpointStudent extends _i1.EndpointRef {
  EndpointStudent(_i1.EndpointCaller caller) : super(caller);

  @override
  String get name => 'student';

  _i2.Future<_i46.StudyRoadmapResponse?> getMyStudyRoadmap() =>
      caller.callServerEndpoint<_i46.StudyRoadmapResponse?>(
        'student',
        'getMyStudyRoadmap',
        {},
      );

  _i2.Future<_i47.RegistrationContextDto> getRegistrationContext() =>
      caller.callServerEndpoint<_i47.RegistrationContextDto>(
        'student',
        'getRegistrationContext',
        {},
      );

  _i2.Future<_i48.StudentEnrollmentDto> registerSection(
    int sectionId, {
    String? enrollmentType,
  }) => caller.callServerEndpoint<_i48.StudentEnrollmentDto>(
    'student',
    'registerSection',
    {
      'sectionId': sectionId,
      'enrollmentType': enrollmentType,
    },
  );

  _i2.Future<_i49.StudentRegistrationPlanDto> getRegistrationPlan(int termId) =>
      caller.callServerEndpoint<_i49.StudentRegistrationPlanDto>(
        'student',
        'getRegistrationPlan',
        {'termId': termId},
      );

  _i2.Future<_i50.RegistrationEligibilityDto> checkRegistrationEligibility(
    int sectionId, {
    String? enrollmentType,
  }) => caller.callServerEndpoint<_i50.RegistrationEligibilityDto>(
    'student',
    'checkRegistrationEligibility',
    {
      'sectionId': sectionId,
      'enrollmentType': enrollmentType,
    },
  );

  _i2.Future<_i48.StudentEnrollmentDto> cancelRegistration(int enrollmentId) =>
      caller.callServerEndpoint<_i48.StudentEnrollmentDto>(
        'student',
        'cancelRegistration',
        {'enrollmentId': enrollmentId},
      );

  _i2.Future<_i48.StudentEnrollmentDto> switchSection(
    int enrollmentId,
    int targetSectionId,
  ) => caller.callServerEndpoint<_i48.StudentEnrollmentDto>(
    'student',
    'switchSection',
    {
      'enrollmentId': enrollmentId,
      'targetSectionId': targetSectionId,
    },
  );

  _i2.Future<List<_i48.StudentEnrollmentDto>> getMyRegistrations({
    int? termId,
  }) => caller.callServerEndpoint<List<_i48.StudentEnrollmentDto>>(
    'student',
    'getMyRegistrations',
    {'termId': termId},
  );

  /// Lop hoc phan bi huy (SECTION_CANCELLED) cua sinh vien kem ly do neu co.
  /// Chi doc, dung duoc ca khi dot dang ky da dong (canh bao tren Dashboard).
  /// [termId] null = moi hoc ky, moi nhat truoc.
  _i2.Future<List<_i48.StudentEnrollmentDto>> getMyCancelledSections({
    int? termId,
  }) => caller.callServerEndpoint<List<_i48.StudentEnrollmentDto>>(
    'student',
    'getMyCancelledSections',
    {'termId': termId},
  );

  _i2.Future<List<_i48.StudentEnrollmentDto>> getMyTimetable(int termId) =>
      caller.callServerEndpoint<List<_i48.StudentEnrollmentDto>>(
        'student',
        'getMyTimetable',
        {'termId': termId},
      );

  _i2.Future<List<_i51.RegistrationRecommendationDto>>
  getRegistrationRecommendations(int termId) =>
      caller.callServerEndpoint<List<_i51.RegistrationRecommendationDto>>(
        'student',
        'getRegistrationRecommendations',
        {'termId': termId},
      );

  /// F27: gom ca mon bi chan; F24 van chi tra mon co lop du dieu kien.
  _i2.Future<_i52.RegistrationAdvisoryDto> getRegistrationAdvisory(
    int termId,
  ) => caller.callServerEndpoint<_i52.RegistrationAdvisoryDto>(
    'student',
    'getRegistrationAdvisory',
    {'termId': termId},
  );

  _i2.Future<_i53.CurriculumDetailsDto?> getMyCurriculum() =>
      caller.callServerEndpoint<_i53.CurriculumDetailsDto?>(
        'student',
        'getMyCurriculum',
        {},
      );
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _i42.Caller(client);
    serverpod_auth_core = _i43.Caller(client);
  }

  late final _i42.Caller serverpod_auth_idp;

  late final _i43.Caller serverpod_auth_core;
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
         _i54.Protocol(),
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
    adminDashboard = EndpointAdminDashboard(this);
    auditLog = EndpointAuditLog(this);
    chatbot = EndpointChatbot(this);
    course = EndpointCourse(this);
    courseSection = EndpointCourseSection(this);
    curriculumAdmin = EndpointCurriculumAdmin(this);
    department = EndpointDepartment(this);
    emailIdp = EndpointEmailIdp(this);
    lecturer = EndpointLecturer(this);
    student = EndpointStudent(this);
    modules = Modules(this);
  }

  late final EndpointAcademic academic;

  late final EndpointAcademicTerm academicTerm;

  late final EndpointAccount account;

  late final EndpointAdminAccount adminAccount;

  late final EndpointAdminDashboard adminDashboard;

  late final EndpointAuditLog auditLog;

  late final EndpointChatbot chatbot;

  late final EndpointCourse course;

  late final EndpointCourseSection courseSection;

  late final EndpointCurriculumAdmin curriculumAdmin;

  late final EndpointDepartment department;

  late final EndpointEmailIdp emailIdp;

  late final EndpointLecturer lecturer;

  late final EndpointStudent student;

  late final Modules modules;

  @override
  Map<String, _i1.EndpointRef> get endpointRefLookup => {
    'academic': academic,
    'academicTerm': academicTerm,
    'account': account,
    'adminAccount': adminAccount,
    'adminDashboard': adminDashboard,
    'auditLog': auditLog,
    'chatbot': chatbot,
    'course': course,
    'courseSection': courseSection,
    'curriculumAdmin': curriculumAdmin,
    'department': department,
    'emailIdp': emailIdp,
    'lecturer': lecturer,
    'student': student,
  };

  @override
  Map<String, _i1.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}

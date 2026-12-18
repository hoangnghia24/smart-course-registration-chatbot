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
import 'academic_course_attempt_dto.dart' as _i2;
import 'academic_course_progress_dto.dart' as _i3;
import 'academic_progress_dto.dart' as _i4;
import 'academic_term.dart' as _i5;
import 'academic_term_course_dto.dart' as _i6;
import 'academic_term_input.dart' as _i7;
import 'account_role.dart' as _i8;
import 'account_status.dart' as _i9;
import 'admin_curriculum_dto.dart' as _i10;
import 'admin_curriculum_group_dto.dart' as _i11;
import 'admin_curriculum_item_dto.dart' as _i12;
import 'admin_curriculum_version_detail_dto.dart' as _i13;
import 'admin_curriculum_version_summary_dto.dart' as _i14;
import 'admin_dashboard_academic_summary_dto.dart' as _i15;
import 'admin_dashboard_account_summary_dto.dart' as _i16;
import 'admin_dashboard_summary_dto.dart' as _i17;
import 'admin_dashboard_term_summary_dto.dart' as _i18;
import 'app_exception.dart' as _i19;
import 'audit_log_dto.dart' as _i20;
import 'audit_log_page_dto.dart' as _i21;
import 'auto_assignment_request.dart' as _i22;
import 'auto_assignment_result.dart' as _i23;
import 'auto_assignment_section_result.dart' as _i24;
import 'auto_assignment_student_result.dart' as _i25;
import 'chatbot_message_role.dart' as _i26;
import 'chatbot_reply_dto.dart' as _i27;
import 'course_dto.dart' as _i28;
import 'course_item_dto.dart' as _i29;
import 'course_section.dart' as _i30;
import 'course_section_batch_input.dart' as _i31;
import 'course_section_dto.dart' as _i32;
import 'course_section_input.dart' as _i33;
import 'course_section_page_dto.dart' as _i34;
import 'current_user_dto.dart' as _i35;
import 'curriculum_details_dto.dart' as _i36;
import 'curriculum_draft_input.dart' as _i37;
import 'curriculum_dto.dart' as _i38;
import 'curriculum_group.dart' as _i39;
import 'curriculum_item_detail_dto.dart' as _i40;
import 'curriculum_version_dto.dart' as _i41;
import 'department_dto.dart' as _i42;
import 'eligible_lecturer_dto.dart' as _i43;
import 'enrollment_source.dart' as _i44;
import 'grade_history_dto.dart' as _i45;
import 'grade_preview_dto.dart' as _i46;
import 'grade_preview_row_dto.dart' as _i47;
import 'grade_validation_error_dto.dart' as _i48;
import 'grade_window_status_dto.dart' as _i49;
import 'greetings/greeting.dart' as _i50;
import 'lecturer_dto.dart' as _i51;
import 'lecturer_grade_summary_dto.dart' as _i52;
import 'lecturer_page_dto.dart' as _i53;
import 'lecturer_section_grade_summary_dto.dart' as _i54;
import 'lecturer_status.dart' as _i55;
import 'occupancy_distribution_dto.dart' as _i56;
import 'registered_student_dto.dart' as _i57;
import 'registration_advisory_dto.dart' as _i58;
import 'registration_condition_dto.dart' as _i59;
import 'registration_context_dto.dart' as _i60;
import 'registration_eligibility_dto.dart' as _i61;
import 'registration_evidence_dto.dart' as _i62;
import 'registration_origin.dart' as _i63;
import 'registration_plan_course_dto.dart' as _i64;
import 'registration_recommendation_dto.dart' as _i65;
import 'registration_section_check_dto.dart' as _i66;
import 'registration_section_search_item_dto.dart' as _i67;
import 'registration_section_search_page_dto.dart' as _i68;
import 'registration_window_summary_dto.dart' as _i69;
import 'section_grade_row_dto.dart' as _i70;
import 'section_grade_sheet_dto.dart' as _i71;
import 'section_status_count_dto.dart' as _i72;
import 'student_curriculum_assignment_dto.dart' as _i73;
import 'student_enrollment_dto.dart' as _i74;
import 'student_registration_plan_dto.dart' as _i75;
import 'student_term_analytics_dto.dart' as _i76;
import 'student_term_result_dto.dart' as _i77;
import 'study_roadmap_course.dart' as _i78;
import 'study_roadmap_course_reference.dart' as _i79;
import 'study_roadmap_elective_group.dart' as _i80;
import 'study_roadmap_program.dart' as _i81;
import 'study_roadmap_response.dart' as _i82;
import 'study_roadmap_semester.dart' as _i83;
import 'timetable_slot.dart' as _i84;
import 'timetable_slot_dto.dart' as _i85;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term_course_dto.dart'
    as _i86;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term.dart'
    as _i87;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_dto.dart'
    as _i88;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_history_dto.dart'
    as _i89;
import 'package:smart_course_registration_chatbot_client/src/protocol/registered_student_dto.dart'
    as _i90;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_dto.dart'
    as _i91;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_dto.dart'
    as _i92;
import 'package:smart_course_registration_chatbot_client/src/protocol/department_dto.dart'
    as _i93;
import 'package:smart_course_registration_chatbot_client/src/protocol/eligible_lecturer_dto.dart'
    as _i94;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_enrollment_dto.dart'
    as _i95;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_recommendation_dto.dart'
    as _i96;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i97;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i98;
export 'academic_course_attempt_dto.dart';
export 'academic_course_progress_dto.dart';
export 'academic_progress_dto.dart';
export 'academic_term.dart';
export 'academic_term_course_dto.dart';
export 'academic_term_input.dart';
export 'account_role.dart';
export 'account_status.dart';
export 'admin_curriculum_dto.dart';
export 'admin_curriculum_group_dto.dart';
export 'admin_curriculum_item_dto.dart';
export 'admin_curriculum_version_detail_dto.dart';
export 'admin_curriculum_version_summary_dto.dart';
export 'admin_dashboard_academic_summary_dto.dart';
export 'admin_dashboard_account_summary_dto.dart';
export 'admin_dashboard_summary_dto.dart';
export 'admin_dashboard_term_summary_dto.dart';
export 'app_exception.dart';
export 'audit_log_dto.dart';
export 'audit_log_page_dto.dart';
export 'auto_assignment_request.dart';
export 'auto_assignment_result.dart';
export 'auto_assignment_section_result.dart';
export 'auto_assignment_student_result.dart';
export 'chatbot_message_role.dart';
export 'chatbot_reply_dto.dart';
export 'course_dto.dart';
export 'course_item_dto.dart';
export 'course_section.dart';
export 'course_section_batch_input.dart';
export 'course_section_dto.dart';
export 'course_section_input.dart';
export 'course_section_page_dto.dart';
export 'current_user_dto.dart';
export 'curriculum_details_dto.dart';
export 'curriculum_draft_input.dart';
export 'curriculum_dto.dart';
export 'curriculum_group.dart';
export 'curriculum_item_detail_dto.dart';
export 'curriculum_version_dto.dart';
export 'department_dto.dart';
export 'eligible_lecturer_dto.dart';
export 'enrollment_source.dart';
export 'grade_history_dto.dart';
export 'grade_preview_dto.dart';
export 'grade_preview_row_dto.dart';
export 'grade_validation_error_dto.dart';
export 'grade_window_status_dto.dart';
export 'greetings/greeting.dart';
export 'lecturer_dto.dart';
export 'lecturer_grade_summary_dto.dart';
export 'lecturer_page_dto.dart';
export 'lecturer_section_grade_summary_dto.dart';
export 'lecturer_status.dart';
export 'occupancy_distribution_dto.dart';
export 'registered_student_dto.dart';
export 'registration_advisory_dto.dart';
export 'registration_condition_dto.dart';
export 'registration_context_dto.dart';
export 'registration_eligibility_dto.dart';
export 'registration_evidence_dto.dart';
export 'registration_origin.dart';
export 'registration_plan_course_dto.dart';
export 'registration_recommendation_dto.dart';
export 'registration_section_check_dto.dart';
export 'registration_section_search_item_dto.dart';
export 'registration_section_search_page_dto.dart';
export 'registration_window_summary_dto.dart';
export 'section_grade_row_dto.dart';
export 'section_grade_sheet_dto.dart';
export 'section_status_count_dto.dart';
export 'student_curriculum_assignment_dto.dart';
export 'student_enrollment_dto.dart';
export 'student_registration_plan_dto.dart';
export 'student_term_analytics_dto.dart';
export 'student_term_result_dto.dart';
export 'study_roadmap_course.dart';
export 'study_roadmap_course_reference.dart';
export 'study_roadmap_elective_group.dart';
export 'study_roadmap_program.dart';
export 'study_roadmap_response.dart';
export 'study_roadmap_semester.dart';
export 'timetable_slot.dart';
export 'timetable_slot_dto.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AcademicCourseAttemptDto) {
      return _i2.AcademicCourseAttemptDto.fromJson(data) as T;
    }
    if (t == _i3.AcademicCourseProgressDto) {
      return _i3.AcademicCourseProgressDto.fromJson(data) as T;
    }
    if (t == _i4.AcademicProgressDto) {
      return _i4.AcademicProgressDto.fromJson(data) as T;
    }
    if (t == _i5.AcademicTerm) {
      return _i5.AcademicTerm.fromJson(data) as T;
    }
    if (t == _i6.AcademicTermCourseDto) {
      return _i6.AcademicTermCourseDto.fromJson(data) as T;
    }
    if (t == _i7.AcademicTermInput) {
      return _i7.AcademicTermInput.fromJson(data) as T;
    }
    if (t == _i8.AccountRole) {
      return _i8.AccountRole.fromJson(data) as T;
    }
    if (t == _i9.AccountStatus) {
      return _i9.AccountStatus.fromJson(data) as T;
    }
    if (t == _i10.AdminCurriculumDto) {
      return _i10.AdminCurriculumDto.fromJson(data) as T;
    }
    if (t == _i11.AdminCurriculumGroupDto) {
      return _i11.AdminCurriculumGroupDto.fromJson(data) as T;
    }
    if (t == _i12.AdminCurriculumItemDto) {
      return _i12.AdminCurriculumItemDto.fromJson(data) as T;
    }
    if (t == _i13.AdminCurriculumVersionDetailDto) {
      return _i13.AdminCurriculumVersionDetailDto.fromJson(data) as T;
    }
    if (t == _i14.AdminCurriculumVersionSummaryDto) {
      return _i14.AdminCurriculumVersionSummaryDto.fromJson(data) as T;
    }
    if (t == _i15.AdminDashboardAcademicSummaryDto) {
      return _i15.AdminDashboardAcademicSummaryDto.fromJson(data) as T;
    }
    if (t == _i16.AdminDashboardAccountSummaryDto) {
      return _i16.AdminDashboardAccountSummaryDto.fromJson(data) as T;
    }
    if (t == _i17.AdminDashboardSummaryDto) {
      return _i17.AdminDashboardSummaryDto.fromJson(data) as T;
    }
    if (t == _i18.AdminDashboardTermSummaryDto) {
      return _i18.AdminDashboardTermSummaryDto.fromJson(data) as T;
    }
    if (t == _i19.AppException) {
      return _i19.AppException.fromJson(data) as T;
    }
    if (t == _i20.AuditLogDto) {
      return _i20.AuditLogDto.fromJson(data) as T;
    }
    if (t == _i21.AuditLogPageDto) {
      return _i21.AuditLogPageDto.fromJson(data) as T;
    }
    if (t == _i22.AutoAssignmentRequest) {
      return _i22.AutoAssignmentRequest.fromJson(data) as T;
    }
    if (t == _i23.AutoAssignmentResult) {
      return _i23.AutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i24.AutoAssignmentSectionResult) {
      return _i24.AutoAssignmentSectionResult.fromJson(data) as T;
    }
    if (t == _i25.AutoAssignmentStudentResult) {
      return _i25.AutoAssignmentStudentResult.fromJson(data) as T;
    }
    if (t == _i26.ChatbotMessageRole) {
      return _i26.ChatbotMessageRole.fromJson(data) as T;
    }
    if (t == _i27.ChatbotReplyDto) {
      return _i27.ChatbotReplyDto.fromJson(data) as T;
    }
    if (t == _i28.CourseDto) {
      return _i28.CourseDto.fromJson(data) as T;
    }
    if (t == _i29.CourseItemDto) {
      return _i29.CourseItemDto.fromJson(data) as T;
    }
    if (t == _i30.CourseSection) {
      return _i30.CourseSection.fromJson(data) as T;
    }
    if (t == _i31.CourseSectionBatchInput) {
      return _i31.CourseSectionBatchInput.fromJson(data) as T;
    }
    if (t == _i32.CourseSectionDto) {
      return _i32.CourseSectionDto.fromJson(data) as T;
    }
    if (t == _i33.CourseSectionInput) {
      return _i33.CourseSectionInput.fromJson(data) as T;
    }
    if (t == _i34.CourseSectionPageDto) {
      return _i34.CourseSectionPageDto.fromJson(data) as T;
    }
    if (t == _i35.CurrentUserDto) {
      return _i35.CurrentUserDto.fromJson(data) as T;
    }
    if (t == _i36.CurriculumDetailsDto) {
      return _i36.CurriculumDetailsDto.fromJson(data) as T;
    }
    if (t == _i37.CurriculumDraftInput) {
      return _i37.CurriculumDraftInput.fromJson(data) as T;
    }
    if (t == _i38.CurriculumDto) {
      return _i38.CurriculumDto.fromJson(data) as T;
    }
    if (t == _i39.CurriculumGroup) {
      return _i39.CurriculumGroup.fromJson(data) as T;
    }
    if (t == _i40.CurriculumItemDetailDto) {
      return _i40.CurriculumItemDetailDto.fromJson(data) as T;
    }
    if (t == _i41.CurriculumVersionDto) {
      return _i41.CurriculumVersionDto.fromJson(data) as T;
    }
    if (t == _i42.DepartmentDto) {
      return _i42.DepartmentDto.fromJson(data) as T;
    }
    if (t == _i43.EligibleLecturerDto) {
      return _i43.EligibleLecturerDto.fromJson(data) as T;
    }
    if (t == _i44.EnrollmentSource) {
      return _i44.EnrollmentSource.fromJson(data) as T;
    }
    if (t == _i45.GradeHistoryDto) {
      return _i45.GradeHistoryDto.fromJson(data) as T;
    }
    if (t == _i46.GradePreviewDto) {
      return _i46.GradePreviewDto.fromJson(data) as T;
    }
    if (t == _i47.GradePreviewRowDto) {
      return _i47.GradePreviewRowDto.fromJson(data) as T;
    }
    if (t == _i48.GradeValidationErrorDto) {
      return _i48.GradeValidationErrorDto.fromJson(data) as T;
    }
    if (t == _i49.GradeWindowStatusDto) {
      return _i49.GradeWindowStatusDto.fromJson(data) as T;
    }
    if (t == _i50.Greeting) {
      return _i50.Greeting.fromJson(data) as T;
    }
    if (t == _i51.LecturerDto) {
      return _i51.LecturerDto.fromJson(data) as T;
    }
    if (t == _i52.LecturerGradeSummaryDto) {
      return _i52.LecturerGradeSummaryDto.fromJson(data) as T;
    }
    if (t == _i53.LecturerPageDto) {
      return _i53.LecturerPageDto.fromJson(data) as T;
    }
    if (t == _i54.LecturerSectionGradeSummaryDto) {
      return _i54.LecturerSectionGradeSummaryDto.fromJson(data) as T;
    }
    if (t == _i55.LecturerStatus) {
      return _i55.LecturerStatus.fromJson(data) as T;
    }
    if (t == _i56.OccupancyDistributionDto) {
      return _i56.OccupancyDistributionDto.fromJson(data) as T;
    }
    if (t == _i57.RegisteredStudentDto) {
      return _i57.RegisteredStudentDto.fromJson(data) as T;
    }
    if (t == _i58.RegistrationAdvisoryDto) {
      return _i58.RegistrationAdvisoryDto.fromJson(data) as T;
    }
    if (t == _i59.RegistrationConditionDto) {
      return _i59.RegistrationConditionDto.fromJson(data) as T;
    }
    if (t == _i60.RegistrationContextDto) {
      return _i60.RegistrationContextDto.fromJson(data) as T;
    }
    if (t == _i61.RegistrationEligibilityDto) {
      return _i61.RegistrationEligibilityDto.fromJson(data) as T;
    }
    if (t == _i62.RegistrationEvidenceDto) {
      return _i62.RegistrationEvidenceDto.fromJson(data) as T;
    }
    if (t == _i63.RegistrationOrigin) {
      return _i63.RegistrationOrigin.fromJson(data) as T;
    }
    if (t == _i64.RegistrationPlanCourseDto) {
      return _i64.RegistrationPlanCourseDto.fromJson(data) as T;
    }
    if (t == _i65.RegistrationRecommendationDto) {
      return _i65.RegistrationRecommendationDto.fromJson(data) as T;
    }
    if (t == _i66.RegistrationSectionCheckDto) {
      return _i66.RegistrationSectionCheckDto.fromJson(data) as T;
    }
    if (t == _i67.RegistrationSectionSearchItemDto) {
      return _i67.RegistrationSectionSearchItemDto.fromJson(data) as T;
    }
    if (t == _i68.RegistrationSectionSearchPageDto) {
      return _i68.RegistrationSectionSearchPageDto.fromJson(data) as T;
    }
    if (t == _i69.RegistrationWindowSummaryDto) {
      return _i69.RegistrationWindowSummaryDto.fromJson(data) as T;
    }
    if (t == _i70.SectionGradeRowDto) {
      return _i70.SectionGradeRowDto.fromJson(data) as T;
    }
    if (t == _i71.SectionGradeSheetDto) {
      return _i71.SectionGradeSheetDto.fromJson(data) as T;
    }
    if (t == _i72.SectionStatusCountDto) {
      return _i72.SectionStatusCountDto.fromJson(data) as T;
    }
    if (t == _i73.StudentCurriculumAssignmentDto) {
      return _i73.StudentCurriculumAssignmentDto.fromJson(data) as T;
    }
    if (t == _i74.StudentEnrollmentDto) {
      return _i74.StudentEnrollmentDto.fromJson(data) as T;
    }
    if (t == _i75.StudentRegistrationPlanDto) {
      return _i75.StudentRegistrationPlanDto.fromJson(data) as T;
    }
    if (t == _i76.StudentTermAnalyticsDto) {
      return _i76.StudentTermAnalyticsDto.fromJson(data) as T;
    }
    if (t == _i77.StudentTermResultDto) {
      return _i77.StudentTermResultDto.fromJson(data) as T;
    }
    if (t == _i78.StudyRoadmapCourse) {
      return _i78.StudyRoadmapCourse.fromJson(data) as T;
    }
    if (t == _i79.StudyRoadmapCourseReference) {
      return _i79.StudyRoadmapCourseReference.fromJson(data) as T;
    }
    if (t == _i80.StudyRoadmapElectiveGroup) {
      return _i80.StudyRoadmapElectiveGroup.fromJson(data) as T;
    }
    if (t == _i81.StudyRoadmapProgram) {
      return _i81.StudyRoadmapProgram.fromJson(data) as T;
    }
    if (t == _i82.StudyRoadmapResponse) {
      return _i82.StudyRoadmapResponse.fromJson(data) as T;
    }
    if (t == _i83.StudyRoadmapSemester) {
      return _i83.StudyRoadmapSemester.fromJson(data) as T;
    }
    if (t == _i84.TimetableSlot) {
      return _i84.TimetableSlot.fromJson(data) as T;
    }
    if (t == _i85.TimetableSlotDto) {
      return _i85.TimetableSlotDto.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AcademicCourseAttemptDto?>()) {
      return (data != null ? _i2.AcademicCourseAttemptDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i3.AcademicCourseProgressDto?>()) {
      return (data != null
              ? _i3.AcademicCourseProgressDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i4.AcademicProgressDto?>()) {
      return (data != null ? _i4.AcademicProgressDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i5.AcademicTerm?>()) {
      return (data != null ? _i5.AcademicTerm.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.AcademicTermCourseDto?>()) {
      return (data != null ? _i6.AcademicTermCourseDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i7.AcademicTermInput?>()) {
      return (data != null ? _i7.AcademicTermInput.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.AccountRole?>()) {
      return (data != null ? _i8.AccountRole.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.AccountStatus?>()) {
      return (data != null ? _i9.AccountStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.AdminCurriculumDto?>()) {
      return (data != null ? _i10.AdminCurriculumDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i11.AdminCurriculumGroupDto?>()) {
      return (data != null ? _i11.AdminCurriculumGroupDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i12.AdminCurriculumItemDto?>()) {
      return (data != null ? _i12.AdminCurriculumItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.AdminCurriculumVersionDetailDto?>()) {
      return (data != null
              ? _i13.AdminCurriculumVersionDetailDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i14.AdminCurriculumVersionSummaryDto?>()) {
      return (data != null
              ? _i14.AdminCurriculumVersionSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i15.AdminDashboardAcademicSummaryDto?>()) {
      return (data != null
              ? _i15.AdminDashboardAcademicSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i16.AdminDashboardAccountSummaryDto?>()) {
      return (data != null
              ? _i16.AdminDashboardAccountSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i17.AdminDashboardSummaryDto?>()) {
      return (data != null
              ? _i17.AdminDashboardSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i18.AdminDashboardTermSummaryDto?>()) {
      return (data != null
              ? _i18.AdminDashboardTermSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i19.AppException?>()) {
      return (data != null ? _i19.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.AuditLogDto?>()) {
      return (data != null ? _i20.AuditLogDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.AuditLogPageDto?>()) {
      return (data != null ? _i21.AuditLogPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.AutoAssignmentRequest?>()) {
      return (data != null ? _i22.AutoAssignmentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i23.AutoAssignmentResult?>()) {
      return (data != null ? _i23.AutoAssignmentResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i24.AutoAssignmentSectionResult?>()) {
      return (data != null
              ? _i24.AutoAssignmentSectionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i25.AutoAssignmentStudentResult?>()) {
      return (data != null
              ? _i25.AutoAssignmentStudentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i26.ChatbotMessageRole?>()) {
      return (data != null ? _i26.ChatbotMessageRole.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i27.ChatbotReplyDto?>()) {
      return (data != null ? _i27.ChatbotReplyDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.CourseDto?>()) {
      return (data != null ? _i28.CourseDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.CourseItemDto?>()) {
      return (data != null ? _i29.CourseItemDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.CourseSection?>()) {
      return (data != null ? _i30.CourseSection.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.CourseSectionBatchInput?>()) {
      return (data != null ? _i31.CourseSectionBatchInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i32.CourseSectionDto?>()) {
      return (data != null ? _i32.CourseSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.CourseSectionInput?>()) {
      return (data != null ? _i33.CourseSectionInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i34.CourseSectionPageDto?>()) {
      return (data != null ? _i34.CourseSectionPageDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i35.CurrentUserDto?>()) {
      return (data != null ? _i35.CurrentUserDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.CurriculumDetailsDto?>()) {
      return (data != null ? _i36.CurriculumDetailsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i37.CurriculumDraftInput?>()) {
      return (data != null ? _i37.CurriculumDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i38.CurriculumDto?>()) {
      return (data != null ? _i38.CurriculumDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.CurriculumGroup?>()) {
      return (data != null ? _i39.CurriculumGroup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i40.CurriculumItemDetailDto?>()) {
      return (data != null ? _i40.CurriculumItemDetailDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i41.CurriculumVersionDto?>()) {
      return (data != null ? _i41.CurriculumVersionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i42.DepartmentDto?>()) {
      return (data != null ? _i42.DepartmentDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.EligibleLecturerDto?>()) {
      return (data != null ? _i43.EligibleLecturerDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i44.EnrollmentSource?>()) {
      return (data != null ? _i44.EnrollmentSource.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.GradeHistoryDto?>()) {
      return (data != null ? _i45.GradeHistoryDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.GradePreviewDto?>()) {
      return (data != null ? _i46.GradePreviewDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i47.GradePreviewRowDto?>()) {
      return (data != null ? _i47.GradePreviewRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i48.GradeValidationErrorDto?>()) {
      return (data != null ? _i48.GradeValidationErrorDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i49.GradeWindowStatusDto?>()) {
      return (data != null ? _i49.GradeWindowStatusDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i50.Greeting?>()) {
      return (data != null ? _i50.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i51.LecturerDto?>()) {
      return (data != null ? _i51.LecturerDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i52.LecturerGradeSummaryDto?>()) {
      return (data != null ? _i52.LecturerGradeSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i53.LecturerPageDto?>()) {
      return (data != null ? _i53.LecturerPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i54.LecturerSectionGradeSummaryDto?>()) {
      return (data != null
              ? _i54.LecturerSectionGradeSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i55.LecturerStatus?>()) {
      return (data != null ? _i55.LecturerStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i56.OccupancyDistributionDto?>()) {
      return (data != null
              ? _i56.OccupancyDistributionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i57.RegisteredStudentDto?>()) {
      return (data != null ? _i57.RegisteredStudentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i58.RegistrationAdvisoryDto?>()) {
      return (data != null ? _i58.RegistrationAdvisoryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i59.RegistrationConditionDto?>()) {
      return (data != null
              ? _i59.RegistrationConditionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i60.RegistrationContextDto?>()) {
      return (data != null ? _i60.RegistrationContextDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i61.RegistrationEligibilityDto?>()) {
      return (data != null
              ? _i61.RegistrationEligibilityDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i62.RegistrationEvidenceDto?>()) {
      return (data != null ? _i62.RegistrationEvidenceDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i63.RegistrationOrigin?>()) {
      return (data != null ? _i63.RegistrationOrigin.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i64.RegistrationPlanCourseDto?>()) {
      return (data != null
              ? _i64.RegistrationPlanCourseDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i65.RegistrationRecommendationDto?>()) {
      return (data != null
              ? _i65.RegistrationRecommendationDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i66.RegistrationSectionCheckDto?>()) {
      return (data != null
              ? _i66.RegistrationSectionCheckDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i67.RegistrationSectionSearchItemDto?>()) {
      return (data != null
              ? _i67.RegistrationSectionSearchItemDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i68.RegistrationSectionSearchPageDto?>()) {
      return (data != null
              ? _i68.RegistrationSectionSearchPageDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i69.RegistrationWindowSummaryDto?>()) {
      return (data != null
              ? _i69.RegistrationWindowSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i70.SectionGradeRowDto?>()) {
      return (data != null ? _i70.SectionGradeRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i71.SectionGradeSheetDto?>()) {
      return (data != null ? _i71.SectionGradeSheetDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i72.SectionStatusCountDto?>()) {
      return (data != null ? _i72.SectionStatusCountDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i73.StudentCurriculumAssignmentDto?>()) {
      return (data != null
              ? _i73.StudentCurriculumAssignmentDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i74.StudentEnrollmentDto?>()) {
      return (data != null ? _i74.StudentEnrollmentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i75.StudentRegistrationPlanDto?>()) {
      return (data != null
              ? _i75.StudentRegistrationPlanDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i76.StudentTermAnalyticsDto?>()) {
      return (data != null ? _i76.StudentTermAnalyticsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i77.StudentTermResultDto?>()) {
      return (data != null ? _i77.StudentTermResultDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i78.StudyRoadmapCourse?>()) {
      return (data != null ? _i78.StudyRoadmapCourse.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i79.StudyRoadmapCourseReference?>()) {
      return (data != null
              ? _i79.StudyRoadmapCourseReference.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i80.StudyRoadmapElectiveGroup?>()) {
      return (data != null
              ? _i80.StudyRoadmapElectiveGroup.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i81.StudyRoadmapProgram?>()) {
      return (data != null ? _i81.StudyRoadmapProgram.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i82.StudyRoadmapResponse?>()) {
      return (data != null ? _i82.StudyRoadmapResponse.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i83.StudyRoadmapSemester?>()) {
      return (data != null ? _i83.StudyRoadmapSemester.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i84.TimetableSlot?>()) {
      return (data != null ? _i84.TimetableSlot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i85.TimetableSlotDto?>()) {
      return (data != null ? _i85.TimetableSlotDto.fromJson(data) : null) as T;
    }
    if (t == List<_i2.AcademicCourseAttemptDto>) {
      return (data as List)
              .map((e) => deserialize<_i2.AcademicCourseAttemptDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i2.AcademicCourseAttemptDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i2.AcademicCourseAttemptDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i3.AcademicCourseProgressDto>) {
      return (data as List)
              .map((e) => deserialize<_i3.AcademicCourseProgressDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == _i1.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i14.AdminCurriculumVersionSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i14.AdminCurriculumVersionSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i11.AdminCurriculumGroupDto>) {
      return (data as List)
              .map((e) => deserialize<_i11.AdminCurriculumGroupDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i12.AdminCurriculumItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i12.AdminCurriculumItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i72.SectionStatusCountDto>) {
      return (data as List)
              .map((e) => deserialize<_i72.SectionStatusCountDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i20.AuditLogDto>) {
      return (data as List)
              .map((e) => deserialize<_i20.AuditLogDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i24.AutoAssignmentSectionResult>) {
      return (data as List)
              .map((e) => deserialize<_i24.AutoAssignmentSectionResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i25.AutoAssignmentStudentResult>) {
      return (data as List)
              .map((e) => deserialize<_i25.AutoAssignmentStudentResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i85.TimetableSlotDto>) {
      return (data as List)
              .map((e) => deserialize<_i85.TimetableSlotDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i32.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i32.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i40.CurriculumItemDetailDto>) {
      return (data as List)
              .map((e) => deserialize<_i40.CurriculumItemDetailDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i47.GradePreviewRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i47.GradePreviewRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i48.GradeValidationErrorDto>) {
      return (data as List)
              .map((e) => deserialize<_i48.GradeValidationErrorDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i54.LecturerSectionGradeSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i54.LecturerSectionGradeSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i51.LecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i51.LecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i65.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i65.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i59.RegistrationConditionDto>) {
      return (data as List)
              .map((e) => deserialize<_i59.RegistrationConditionDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i59.RegistrationConditionDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i59.RegistrationConditionDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i62.RegistrationEvidenceDto>) {
      return (data as List)
              .map((e) => deserialize<_i62.RegistrationEvidenceDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i62.RegistrationEvidenceDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i62.RegistrationEvidenceDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i66.RegistrationSectionCheckDto>) {
      return (data as List)
              .map((e) => deserialize<_i66.RegistrationSectionCheckDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i66.RegistrationSectionCheckDto>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<_i66.RegistrationSectionCheckDto>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i67.RegistrationSectionSearchItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i67.RegistrationSectionSearchItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i70.SectionGradeRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i70.SectionGradeRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i64.RegistrationPlanCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i64.RegistrationPlanCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i5.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i5.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i77.StudentTermResultDto>) {
      return (data as List)
              .map((e) => deserialize<_i77.StudentTermResultDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i79.StudyRoadmapCourseReference>) {
      return (data as List)
              .map((e) => deserialize<_i79.StudyRoadmapCourseReference>(e))
              .toList()
          as T;
    }
    if (t == List<_i78.StudyRoadmapCourse>) {
      return (data as List)
              .map((e) => deserialize<_i78.StudyRoadmapCourse>(e))
              .toList()
          as T;
    }
    if (t == List<_i83.StudyRoadmapSemester>) {
      return (data as List)
              .map((e) => deserialize<_i83.StudyRoadmapSemester>(e))
              .toList()
          as T;
    }
    if (t == List<_i80.StudyRoadmapElectiveGroup>) {
      return (data as List)
              .map((e) => deserialize<_i80.StudyRoadmapElectiveGroup>(e))
              .toList()
          as T;
    }
    if (t == List<_i86.AcademicTermCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i86.AcademicTermCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i87.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i87.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i88.CourseDto>) {
      return (data as List).map((e) => deserialize<_i88.CourseDto>(e)).toList()
          as T;
    }
    if (t == List<_i89.GradeHistoryDto>) {
      return (data as List)
              .map((e) => deserialize<_i89.GradeHistoryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i90.RegisteredStudentDto>) {
      return (data as List)
              .map((e) => deserialize<_i90.RegisteredStudentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i91.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i91.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i92.AdminCurriculumDto>) {
      return (data as List)
              .map((e) => deserialize<_i92.AdminCurriculumDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i93.DepartmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i93.DepartmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i94.EligibleLecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i94.EligibleLecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i95.StudentEnrollmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i95.StudentEnrollmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i96.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i96.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    try {
      return _i97.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i98.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AcademicCourseAttemptDto => 'AcademicCourseAttemptDto',
      _i3.AcademicCourseProgressDto => 'AcademicCourseProgressDto',
      _i4.AcademicProgressDto => 'AcademicProgressDto',
      _i5.AcademicTerm => 'AcademicTerm',
      _i6.AcademicTermCourseDto => 'AcademicTermCourseDto',
      _i7.AcademicTermInput => 'AcademicTermInput',
      _i8.AccountRole => 'AccountRole',
      _i9.AccountStatus => 'AccountStatus',
      _i10.AdminCurriculumDto => 'AdminCurriculumDto',
      _i11.AdminCurriculumGroupDto => 'AdminCurriculumGroupDto',
      _i12.AdminCurriculumItemDto => 'AdminCurriculumItemDto',
      _i13.AdminCurriculumVersionDetailDto => 'AdminCurriculumVersionDetailDto',
      _i14.AdminCurriculumVersionSummaryDto =>
        'AdminCurriculumVersionSummaryDto',
      _i15.AdminDashboardAcademicSummaryDto =>
        'AdminDashboardAcademicSummaryDto',
      _i16.AdminDashboardAccountSummaryDto => 'AdminDashboardAccountSummaryDto',
      _i17.AdminDashboardSummaryDto => 'AdminDashboardSummaryDto',
      _i18.AdminDashboardTermSummaryDto => 'AdminDashboardTermSummaryDto',
      _i19.AppException => 'AppException',
      _i20.AuditLogDto => 'AuditLogDto',
      _i21.AuditLogPageDto => 'AuditLogPageDto',
      _i22.AutoAssignmentRequest => 'AutoAssignmentRequest',
      _i23.AutoAssignmentResult => 'AutoAssignmentResult',
      _i24.AutoAssignmentSectionResult => 'AutoAssignmentSectionResult',
      _i25.AutoAssignmentStudentResult => 'AutoAssignmentStudentResult',
      _i26.ChatbotMessageRole => 'ChatbotMessageRole',
      _i27.ChatbotReplyDto => 'ChatbotReplyDto',
      _i28.CourseDto => 'CourseDto',
      _i29.CourseItemDto => 'CourseItemDto',
      _i30.CourseSection => 'CourseSection',
      _i31.CourseSectionBatchInput => 'CourseSectionBatchInput',
      _i32.CourseSectionDto => 'CourseSectionDto',
      _i33.CourseSectionInput => 'CourseSectionInput',
      _i34.CourseSectionPageDto => 'CourseSectionPageDto',
      _i35.CurrentUserDto => 'CurrentUserDto',
      _i36.CurriculumDetailsDto => 'CurriculumDetailsDto',
      _i37.CurriculumDraftInput => 'CurriculumDraftInput',
      _i38.CurriculumDto => 'CurriculumDto',
      _i39.CurriculumGroup => 'CurriculumGroup',
      _i40.CurriculumItemDetailDto => 'CurriculumItemDetailDto',
      _i41.CurriculumVersionDto => 'CurriculumVersionDto',
      _i42.DepartmentDto => 'DepartmentDto',
      _i43.EligibleLecturerDto => 'EligibleLecturerDto',
      _i44.EnrollmentSource => 'EnrollmentSource',
      _i45.GradeHistoryDto => 'GradeHistoryDto',
      _i46.GradePreviewDto => 'GradePreviewDto',
      _i47.GradePreviewRowDto => 'GradePreviewRowDto',
      _i48.GradeValidationErrorDto => 'GradeValidationErrorDto',
      _i49.GradeWindowStatusDto => 'GradeWindowStatusDto',
      _i50.Greeting => 'Greeting',
      _i51.LecturerDto => 'LecturerDto',
      _i52.LecturerGradeSummaryDto => 'LecturerGradeSummaryDto',
      _i53.LecturerPageDto => 'LecturerPageDto',
      _i54.LecturerSectionGradeSummaryDto => 'LecturerSectionGradeSummaryDto',
      _i55.LecturerStatus => 'LecturerStatus',
      _i56.OccupancyDistributionDto => 'OccupancyDistributionDto',
      _i57.RegisteredStudentDto => 'RegisteredStudentDto',
      _i58.RegistrationAdvisoryDto => 'RegistrationAdvisoryDto',
      _i59.RegistrationConditionDto => 'RegistrationConditionDto',
      _i60.RegistrationContextDto => 'RegistrationContextDto',
      _i61.RegistrationEligibilityDto => 'RegistrationEligibilityDto',
      _i62.RegistrationEvidenceDto => 'RegistrationEvidenceDto',
      _i63.RegistrationOrigin => 'RegistrationOrigin',
      _i64.RegistrationPlanCourseDto => 'RegistrationPlanCourseDto',
      _i65.RegistrationRecommendationDto => 'RegistrationRecommendationDto',
      _i66.RegistrationSectionCheckDto => 'RegistrationSectionCheckDto',
      _i67.RegistrationSectionSearchItemDto =>
        'RegistrationSectionSearchItemDto',
      _i68.RegistrationSectionSearchPageDto =>
        'RegistrationSectionSearchPageDto',
      _i69.RegistrationWindowSummaryDto => 'RegistrationWindowSummaryDto',
      _i70.SectionGradeRowDto => 'SectionGradeRowDto',
      _i71.SectionGradeSheetDto => 'SectionGradeSheetDto',
      _i72.SectionStatusCountDto => 'SectionStatusCountDto',
      _i73.StudentCurriculumAssignmentDto => 'StudentCurriculumAssignmentDto',
      _i74.StudentEnrollmentDto => 'StudentEnrollmentDto',
      _i75.StudentRegistrationPlanDto => 'StudentRegistrationPlanDto',
      _i76.StudentTermAnalyticsDto => 'StudentTermAnalyticsDto',
      _i77.StudentTermResultDto => 'StudentTermResultDto',
      _i78.StudyRoadmapCourse => 'StudyRoadmapCourse',
      _i79.StudyRoadmapCourseReference => 'StudyRoadmapCourseReference',
      _i80.StudyRoadmapElectiveGroup => 'StudyRoadmapElectiveGroup',
      _i81.StudyRoadmapProgram => 'StudyRoadmapProgram',
      _i82.StudyRoadmapResponse => 'StudyRoadmapResponse',
      _i83.StudyRoadmapSemester => 'StudyRoadmapSemester',
      _i84.TimetableSlot => 'TimetableSlot',
      _i85.TimetableSlotDto => 'TimetableSlotDto',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'smart_course_registration_chatbot.',
        '',
      );
    }

    switch (data) {
      case _i2.AcademicCourseAttemptDto():
        return 'AcademicCourseAttemptDto';
      case _i3.AcademicCourseProgressDto():
        return 'AcademicCourseProgressDto';
      case _i4.AcademicProgressDto():
        return 'AcademicProgressDto';
      case _i5.AcademicTerm():
        return 'AcademicTerm';
      case _i6.AcademicTermCourseDto():
        return 'AcademicTermCourseDto';
      case _i7.AcademicTermInput():
        return 'AcademicTermInput';
      case _i8.AccountRole():
        return 'AccountRole';
      case _i9.AccountStatus():
        return 'AccountStatus';
      case _i10.AdminCurriculumDto():
        return 'AdminCurriculumDto';
      case _i11.AdminCurriculumGroupDto():
        return 'AdminCurriculumGroupDto';
      case _i12.AdminCurriculumItemDto():
        return 'AdminCurriculumItemDto';
      case _i13.AdminCurriculumVersionDetailDto():
        return 'AdminCurriculumVersionDetailDto';
      case _i14.AdminCurriculumVersionSummaryDto():
        return 'AdminCurriculumVersionSummaryDto';
      case _i15.AdminDashboardAcademicSummaryDto():
        return 'AdminDashboardAcademicSummaryDto';
      case _i16.AdminDashboardAccountSummaryDto():
        return 'AdminDashboardAccountSummaryDto';
      case _i17.AdminDashboardSummaryDto():
        return 'AdminDashboardSummaryDto';
      case _i18.AdminDashboardTermSummaryDto():
        return 'AdminDashboardTermSummaryDto';
      case _i19.AppException():
        return 'AppException';
      case _i20.AuditLogDto():
        return 'AuditLogDto';
      case _i21.AuditLogPageDto():
        return 'AuditLogPageDto';
      case _i22.AutoAssignmentRequest():
        return 'AutoAssignmentRequest';
      case _i23.AutoAssignmentResult():
        return 'AutoAssignmentResult';
      case _i24.AutoAssignmentSectionResult():
        return 'AutoAssignmentSectionResult';
      case _i25.AutoAssignmentStudentResult():
        return 'AutoAssignmentStudentResult';
      case _i26.ChatbotMessageRole():
        return 'ChatbotMessageRole';
      case _i27.ChatbotReplyDto():
        return 'ChatbotReplyDto';
      case _i28.CourseDto():
        return 'CourseDto';
      case _i29.CourseItemDto():
        return 'CourseItemDto';
      case _i30.CourseSection():
        return 'CourseSection';
      case _i31.CourseSectionBatchInput():
        return 'CourseSectionBatchInput';
      case _i32.CourseSectionDto():
        return 'CourseSectionDto';
      case _i33.CourseSectionInput():
        return 'CourseSectionInput';
      case _i34.CourseSectionPageDto():
        return 'CourseSectionPageDto';
      case _i35.CurrentUserDto():
        return 'CurrentUserDto';
      case _i36.CurriculumDetailsDto():
        return 'CurriculumDetailsDto';
      case _i37.CurriculumDraftInput():
        return 'CurriculumDraftInput';
      case _i38.CurriculumDto():
        return 'CurriculumDto';
      case _i39.CurriculumGroup():
        return 'CurriculumGroup';
      case _i40.CurriculumItemDetailDto():
        return 'CurriculumItemDetailDto';
      case _i41.CurriculumVersionDto():
        return 'CurriculumVersionDto';
      case _i42.DepartmentDto():
        return 'DepartmentDto';
      case _i43.EligibleLecturerDto():
        return 'EligibleLecturerDto';
      case _i44.EnrollmentSource():
        return 'EnrollmentSource';
      case _i45.GradeHistoryDto():
        return 'GradeHistoryDto';
      case _i46.GradePreviewDto():
        return 'GradePreviewDto';
      case _i47.GradePreviewRowDto():
        return 'GradePreviewRowDto';
      case _i48.GradeValidationErrorDto():
        return 'GradeValidationErrorDto';
      case _i49.GradeWindowStatusDto():
        return 'GradeWindowStatusDto';
      case _i50.Greeting():
        return 'Greeting';
      case _i51.LecturerDto():
        return 'LecturerDto';
      case _i52.LecturerGradeSummaryDto():
        return 'LecturerGradeSummaryDto';
      case _i53.LecturerPageDto():
        return 'LecturerPageDto';
      case _i54.LecturerSectionGradeSummaryDto():
        return 'LecturerSectionGradeSummaryDto';
      case _i55.LecturerStatus():
        return 'LecturerStatus';
      case _i56.OccupancyDistributionDto():
        return 'OccupancyDistributionDto';
      case _i57.RegisteredStudentDto():
        return 'RegisteredStudentDto';
      case _i58.RegistrationAdvisoryDto():
        return 'RegistrationAdvisoryDto';
      case _i59.RegistrationConditionDto():
        return 'RegistrationConditionDto';
      case _i60.RegistrationContextDto():
        return 'RegistrationContextDto';
      case _i61.RegistrationEligibilityDto():
        return 'RegistrationEligibilityDto';
      case _i62.RegistrationEvidenceDto():
        return 'RegistrationEvidenceDto';
      case _i63.RegistrationOrigin():
        return 'RegistrationOrigin';
      case _i64.RegistrationPlanCourseDto():
        return 'RegistrationPlanCourseDto';
      case _i65.RegistrationRecommendationDto():
        return 'RegistrationRecommendationDto';
      case _i66.RegistrationSectionCheckDto():
        return 'RegistrationSectionCheckDto';
      case _i67.RegistrationSectionSearchItemDto():
        return 'RegistrationSectionSearchItemDto';
      case _i68.RegistrationSectionSearchPageDto():
        return 'RegistrationSectionSearchPageDto';
      case _i69.RegistrationWindowSummaryDto():
        return 'RegistrationWindowSummaryDto';
      case _i70.SectionGradeRowDto():
        return 'SectionGradeRowDto';
      case _i71.SectionGradeSheetDto():
        return 'SectionGradeSheetDto';
      case _i72.SectionStatusCountDto():
        return 'SectionStatusCountDto';
      case _i73.StudentCurriculumAssignmentDto():
        return 'StudentCurriculumAssignmentDto';
      case _i74.StudentEnrollmentDto():
        return 'StudentEnrollmentDto';
      case _i75.StudentRegistrationPlanDto():
        return 'StudentRegistrationPlanDto';
      case _i76.StudentTermAnalyticsDto():
        return 'StudentTermAnalyticsDto';
      case _i77.StudentTermResultDto():
        return 'StudentTermResultDto';
      case _i78.StudyRoadmapCourse():
        return 'StudyRoadmapCourse';
      case _i79.StudyRoadmapCourseReference():
        return 'StudyRoadmapCourseReference';
      case _i80.StudyRoadmapElectiveGroup():
        return 'StudyRoadmapElectiveGroup';
      case _i81.StudyRoadmapProgram():
        return 'StudyRoadmapProgram';
      case _i82.StudyRoadmapResponse():
        return 'StudyRoadmapResponse';
      case _i83.StudyRoadmapSemester():
        return 'StudyRoadmapSemester';
      case _i84.TimetableSlot():
        return 'TimetableSlot';
      case _i85.TimetableSlotDto():
        return 'TimetableSlotDto';
    }
    className = _i97.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i98.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AcademicCourseAttemptDto') {
      return deserialize<_i2.AcademicCourseAttemptDto>(data['data']);
    }
    if (dataClassName == 'AcademicCourseProgressDto') {
      return deserialize<_i3.AcademicCourseProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicProgressDto') {
      return deserialize<_i4.AcademicProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicTerm') {
      return deserialize<_i5.AcademicTerm>(data['data']);
    }
    if (dataClassName == 'AcademicTermCourseDto') {
      return deserialize<_i6.AcademicTermCourseDto>(data['data']);
    }
    if (dataClassName == 'AcademicTermInput') {
      return deserialize<_i7.AcademicTermInput>(data['data']);
    }
    if (dataClassName == 'AccountRole') {
      return deserialize<_i8.AccountRole>(data['data']);
    }
    if (dataClassName == 'AccountStatus') {
      return deserialize<_i9.AccountStatus>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumDto') {
      return deserialize<_i10.AdminCurriculumDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumGroupDto') {
      return deserialize<_i11.AdminCurriculumGroupDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumItemDto') {
      return deserialize<_i12.AdminCurriculumItemDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionDetailDto') {
      return deserialize<_i13.AdminCurriculumVersionDetailDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionSummaryDto') {
      return deserialize<_i14.AdminCurriculumVersionSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardAcademicSummaryDto') {
      return deserialize<_i15.AdminDashboardAcademicSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardAccountSummaryDto') {
      return deserialize<_i16.AdminDashboardAccountSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardSummaryDto') {
      return deserialize<_i17.AdminDashboardSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardTermSummaryDto') {
      return deserialize<_i18.AdminDashboardTermSummaryDto>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i19.AppException>(data['data']);
    }
    if (dataClassName == 'AuditLogDto') {
      return deserialize<_i20.AuditLogDto>(data['data']);
    }
    if (dataClassName == 'AuditLogPageDto') {
      return deserialize<_i21.AuditLogPageDto>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentRequest') {
      return deserialize<_i22.AutoAssignmentRequest>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentResult') {
      return deserialize<_i23.AutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSectionResult') {
      return deserialize<_i24.AutoAssignmentSectionResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentStudentResult') {
      return deserialize<_i25.AutoAssignmentStudentResult>(data['data']);
    }
    if (dataClassName == 'ChatbotMessageRole') {
      return deserialize<_i26.ChatbotMessageRole>(data['data']);
    }
    if (dataClassName == 'ChatbotReplyDto') {
      return deserialize<_i27.ChatbotReplyDto>(data['data']);
    }
    if (dataClassName == 'CourseDto') {
      return deserialize<_i28.CourseDto>(data['data']);
    }
    if (dataClassName == 'CourseItemDto') {
      return deserialize<_i29.CourseItemDto>(data['data']);
    }
    if (dataClassName == 'CourseSection') {
      return deserialize<_i30.CourseSection>(data['data']);
    }
    if (dataClassName == 'CourseSectionBatchInput') {
      return deserialize<_i31.CourseSectionBatchInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionDto') {
      return deserialize<_i32.CourseSectionDto>(data['data']);
    }
    if (dataClassName == 'CourseSectionInput') {
      return deserialize<_i33.CourseSectionInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionPageDto') {
      return deserialize<_i34.CourseSectionPageDto>(data['data']);
    }
    if (dataClassName == 'CurrentUserDto') {
      return deserialize<_i35.CurrentUserDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDetailsDto') {
      return deserialize<_i36.CurriculumDetailsDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDraftInput') {
      return deserialize<_i37.CurriculumDraftInput>(data['data']);
    }
    if (dataClassName == 'CurriculumDto') {
      return deserialize<_i38.CurriculumDto>(data['data']);
    }
    if (dataClassName == 'CurriculumGroup') {
      return deserialize<_i39.CurriculumGroup>(data['data']);
    }
    if (dataClassName == 'CurriculumItemDetailDto') {
      return deserialize<_i40.CurriculumItemDetailDto>(data['data']);
    }
    if (dataClassName == 'CurriculumVersionDto') {
      return deserialize<_i41.CurriculumVersionDto>(data['data']);
    }
    if (dataClassName == 'DepartmentDto') {
      return deserialize<_i42.DepartmentDto>(data['data']);
    }
    if (dataClassName == 'EligibleLecturerDto') {
      return deserialize<_i43.EligibleLecturerDto>(data['data']);
    }
    if (dataClassName == 'EnrollmentSource') {
      return deserialize<_i44.EnrollmentSource>(data['data']);
    }
    if (dataClassName == 'GradeHistoryDto') {
      return deserialize<_i45.GradeHistoryDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewDto') {
      return deserialize<_i46.GradePreviewDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewRowDto') {
      return deserialize<_i47.GradePreviewRowDto>(data['data']);
    }
    if (dataClassName == 'GradeValidationErrorDto') {
      return deserialize<_i48.GradeValidationErrorDto>(data['data']);
    }
    if (dataClassName == 'GradeWindowStatusDto') {
      return deserialize<_i49.GradeWindowStatusDto>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i50.Greeting>(data['data']);
    }
    if (dataClassName == 'LecturerDto') {
      return deserialize<_i51.LecturerDto>(data['data']);
    }
    if (dataClassName == 'LecturerGradeSummaryDto') {
      return deserialize<_i52.LecturerGradeSummaryDto>(data['data']);
    }
    if (dataClassName == 'LecturerPageDto') {
      return deserialize<_i53.LecturerPageDto>(data['data']);
    }
    if (dataClassName == 'LecturerSectionGradeSummaryDto') {
      return deserialize<_i54.LecturerSectionGradeSummaryDto>(data['data']);
    }
    if (dataClassName == 'LecturerStatus') {
      return deserialize<_i55.LecturerStatus>(data['data']);
    }
    if (dataClassName == 'OccupancyDistributionDto') {
      return deserialize<_i56.OccupancyDistributionDto>(data['data']);
    }
    if (dataClassName == 'RegisteredStudentDto') {
      return deserialize<_i57.RegisteredStudentDto>(data['data']);
    }
    if (dataClassName == 'RegistrationAdvisoryDto') {
      return deserialize<_i58.RegistrationAdvisoryDto>(data['data']);
    }
    if (dataClassName == 'RegistrationConditionDto') {
      return deserialize<_i59.RegistrationConditionDto>(data['data']);
    }
    if (dataClassName == 'RegistrationContextDto') {
      return deserialize<_i60.RegistrationContextDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEligibilityDto') {
      return deserialize<_i61.RegistrationEligibilityDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEvidenceDto') {
      return deserialize<_i62.RegistrationEvidenceDto>(data['data']);
    }
    if (dataClassName == 'RegistrationOrigin') {
      return deserialize<_i63.RegistrationOrigin>(data['data']);
    }
    if (dataClassName == 'RegistrationPlanCourseDto') {
      return deserialize<_i64.RegistrationPlanCourseDto>(data['data']);
    }
    if (dataClassName == 'RegistrationRecommendationDto') {
      return deserialize<_i65.RegistrationRecommendationDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionCheckDto') {
      return deserialize<_i66.RegistrationSectionCheckDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionSearchItemDto') {
      return deserialize<_i67.RegistrationSectionSearchItemDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionSearchPageDto') {
      return deserialize<_i68.RegistrationSectionSearchPageDto>(data['data']);
    }
    if (dataClassName == 'RegistrationWindowSummaryDto') {
      return deserialize<_i69.RegistrationWindowSummaryDto>(data['data']);
    }
    if (dataClassName == 'SectionGradeRowDto') {
      return deserialize<_i70.SectionGradeRowDto>(data['data']);
    }
    if (dataClassName == 'SectionGradeSheetDto') {
      return deserialize<_i71.SectionGradeSheetDto>(data['data']);
    }
    if (dataClassName == 'SectionStatusCountDto') {
      return deserialize<_i72.SectionStatusCountDto>(data['data']);
    }
    if (dataClassName == 'StudentCurriculumAssignmentDto') {
      return deserialize<_i73.StudentCurriculumAssignmentDto>(data['data']);
    }
    if (dataClassName == 'StudentEnrollmentDto') {
      return deserialize<_i74.StudentEnrollmentDto>(data['data']);
    }
    if (dataClassName == 'StudentRegistrationPlanDto') {
      return deserialize<_i75.StudentRegistrationPlanDto>(data['data']);
    }
    if (dataClassName == 'StudentTermAnalyticsDto') {
      return deserialize<_i76.StudentTermAnalyticsDto>(data['data']);
    }
    if (dataClassName == 'StudentTermResultDto') {
      return deserialize<_i77.StudentTermResultDto>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapCourse') {
      return deserialize<_i78.StudyRoadmapCourse>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapCourseReference') {
      return deserialize<_i79.StudyRoadmapCourseReference>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapElectiveGroup') {
      return deserialize<_i80.StudyRoadmapElectiveGroup>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapProgram') {
      return deserialize<_i81.StudyRoadmapProgram>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapResponse') {
      return deserialize<_i82.StudyRoadmapResponse>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapSemester') {
      return deserialize<_i83.StudyRoadmapSemester>(data['data']);
    }
    if (dataClassName == 'TimetableSlot') {
      return deserialize<_i84.TimetableSlot>(data['data']);
    }
    if (dataClassName == 'TimetableSlotDto') {
      return deserialize<_i85.TimetableSlotDto>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i97.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i98.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _i97.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i98.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

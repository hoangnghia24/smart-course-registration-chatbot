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
import 'academic_term_summary_dto.dart' as _i8;
import 'academic_year_summary_dto.dart' as _i9;
import 'account_role.dart' as _i10;
import 'account_status.dart' as _i11;
import 'admin_curriculum_dto.dart' as _i12;
import 'admin_curriculum_group_dto.dart' as _i13;
import 'admin_curriculum_item_dto.dart' as _i14;
import 'admin_curriculum_version_detail_dto.dart' as _i15;
import 'admin_curriculum_version_summary_dto.dart' as _i16;
import 'admin_dashboard_academic_summary_dto.dart' as _i17;
import 'admin_dashboard_account_summary_dto.dart' as _i18;
import 'admin_dashboard_summary_dto.dart' as _i19;
import 'admin_dashboard_term_summary_dto.dart' as _i20;
import 'app_exception.dart' as _i21;
import 'audit_log_dto.dart' as _i22;
import 'audit_log_page_dto.dart' as _i23;
import 'auto_assignment_request.dart' as _i24;
import 'auto_assignment_result.dart' as _i25;
import 'auto_assignment_section_result.dart' as _i26;
import 'auto_assignment_skipped_section.dart' as _i27;
import 'auto_assignment_student_result.dart' as _i28;
import 'bulk_status_result.dart' as _i29;
import 'bulk_status_skipped.dart' as _i30;
import 'busy_lecturer_dto.dart' as _i31;
import 'chatbot_message_role.dart' as _i32;
import 'chatbot_reply_dto.dart' as _i33;
import 'course_dto.dart' as _i34;
import 'course_item_dto.dart' as _i35;
import 'course_section.dart' as _i36;
import 'course_section_batch_input.dart' as _i37;
import 'course_section_dto.dart' as _i38;
import 'course_section_input.dart' as _i39;
import 'course_section_page_dto.dart' as _i40;
import 'current_user_dto.dart' as _i41;
import 'curriculum_details_dto.dart' as _i42;
import 'curriculum_draft_input.dart' as _i43;
import 'curriculum_dto.dart' as _i44;
import 'curriculum_group.dart' as _i45;
import 'curriculum_item_detail_dto.dart' as _i46;
import 'curriculum_version_dto.dart' as _i47;
import 'department_dto.dart' as _i48;
import 'draft_lecturer_option_dto.dart' as _i49;
import 'draft_lecturer_options_dto.dart' as _i50;
import 'eligible_lecturer_dto.dart' as _i51;
import 'enrollment_source.dart' as _i52;
import 'grade_draft_input.dart' as _i53;
import 'grade_history_dto.dart' as _i54;
import 'grade_preview_dto.dart' as _i55;
import 'grade_preview_row_dto.dart' as _i56;
import 'grade_validation_error_dto.dart' as _i57;
import 'grade_window_status_dto.dart' as _i58;
import 'greetings/greeting.dart' as _i59;
import 'incomplete_section_dto.dart' as _i60;
import 'lecturer_dto.dart' as _i61;
import 'lecturer_grade_summary_dto.dart' as _i62;
import 'lecturer_page_dto.dart' as _i63;
import 'lecturer_phase_load_dto.dart' as _i64;
import 'lecturer_section_grade_summary_dto.dart' as _i65;
import 'lecturer_status.dart' as _i66;
import 'lecturer_workload_dto.dart' as _i67;
import 'occupancy_distribution_dto.dart' as _i68;
import 'planned_section_dto.dart' as _i69;
import 'registered_student_dto.dart' as _i70;
import 'registration_advisory_dto.dart' as _i71;
import 'registration_condition_dto.dart' as _i72;
import 'registration_context_dto.dart' as _i73;
import 'registration_eligibility_dto.dart' as _i74;
import 'registration_evidence_dto.dart' as _i75;
import 'registration_origin.dart' as _i76;
import 'registration_plan_course_dto.dart' as _i77;
import 'registration_recommendation_dto.dart' as _i78;
import 'registration_section_check_dto.dart' as _i79;
import 'registration_section_search_item_dto.dart' as _i80;
import 'registration_section_search_page_dto.dart' as _i81;
import 'registration_window_summary_dto.dart' as _i82;
import 'room.dart' as _i83;
import 'section_grade_row_dto.dart' as _i84;
import 'section_grade_sheet_dto.dart' as _i85;
import 'section_status_count_dto.dart' as _i86;
import 'student_curriculum_assignment_dto.dart' as _i87;
import 'student_enrollment_dto.dart' as _i88;
import 'student_registration_plan_dto.dart' as _i89;
import 'student_term_analytics_dto.dart' as _i90;
import 'student_term_result_dto.dart' as _i91;
import 'study_roadmap_course.dart' as _i92;
import 'study_roadmap_course_reference.dart' as _i93;
import 'study_roadmap_elective_group.dart' as _i94;
import 'study_roadmap_program.dart' as _i95;
import 'study_roadmap_response.dart' as _i96;
import 'study_roadmap_semester.dart' as _i97;
import 'term_auto_assignment_course_row.dart' as _i98;
import 'term_auto_assignment_result.dart' as _i99;
import 'term_auto_assignment_unassigned.dart' as _i100;
import 'term_offering_cohort_dto.dart' as _i101;
import 'term_offering_item_dto.dart' as _i102;
import 'term_offering_phase_dto.dart' as _i103;
import 'term_offering_suggestion_dto.dart' as _i104;
import 'term_plan_issue_dto.dart' as _i105;
import 'term_section_draft_input.dart' as _i106;
import 'term_section_plan_input.dart' as _i107;
import 'term_section_plan_item.dart' as _i108;
import 'term_section_plan_result.dart' as _i109;
import 'timetable_slot.dart' as _i110;
import 'timetable_slot_dto.dart' as _i111;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term_course_dto.dart'
    as _i112;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term.dart'
    as _i113;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_dto.dart'
    as _i114;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_window_status_dto.dart'
    as _i115;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_history_dto.dart'
    as _i116;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_draft_input.dart'
    as _i117;
import 'package:smart_course_registration_chatbot_client/src/protocol/registered_student_dto.dart'
    as _i118;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_dto.dart'
    as _i119;
import 'package:smart_course_registration_chatbot_client/src/protocol/room.dart'
    as _i120;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_dto.dart'
    as _i121;
import 'package:smart_course_registration_chatbot_client/src/protocol/department_dto.dart'
    as _i122;
import 'package:smart_course_registration_chatbot_client/src/protocol/eligible_lecturer_dto.dart'
    as _i123;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_enrollment_dto.dart'
    as _i124;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_recommendation_dto.dart'
    as _i125;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i126;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i127;
export 'academic_course_attempt_dto.dart';
export 'academic_course_progress_dto.dart';
export 'academic_progress_dto.dart';
export 'academic_term.dart';
export 'academic_term_course_dto.dart';
export 'academic_term_input.dart';
export 'academic_term_summary_dto.dart';
export 'academic_year_summary_dto.dart';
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
export 'auto_assignment_skipped_section.dart';
export 'auto_assignment_student_result.dart';
export 'bulk_status_result.dart';
export 'bulk_status_skipped.dart';
export 'busy_lecturer_dto.dart';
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
export 'draft_lecturer_option_dto.dart';
export 'draft_lecturer_options_dto.dart';
export 'eligible_lecturer_dto.dart';
export 'enrollment_source.dart';
export 'grade_draft_input.dart';
export 'grade_history_dto.dart';
export 'grade_preview_dto.dart';
export 'grade_preview_row_dto.dart';
export 'grade_validation_error_dto.dart';
export 'grade_window_status_dto.dart';
export 'greetings/greeting.dart';
export 'incomplete_section_dto.dart';
export 'lecturer_dto.dart';
export 'lecturer_grade_summary_dto.dart';
export 'lecturer_page_dto.dart';
export 'lecturer_phase_load_dto.dart';
export 'lecturer_section_grade_summary_dto.dart';
export 'lecturer_status.dart';
export 'lecturer_workload_dto.dart';
export 'occupancy_distribution_dto.dart';
export 'planned_section_dto.dart';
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
export 'room.dart';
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
export 'term_auto_assignment_course_row.dart';
export 'term_auto_assignment_result.dart';
export 'term_auto_assignment_unassigned.dart';
export 'term_offering_cohort_dto.dart';
export 'term_offering_item_dto.dart';
export 'term_offering_phase_dto.dart';
export 'term_offering_suggestion_dto.dart';
export 'term_plan_issue_dto.dart';
export 'term_section_draft_input.dart';
export 'term_section_plan_input.dart';
export 'term_section_plan_item.dart';
export 'term_section_plan_result.dart';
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
    if (t == _i8.AcademicTermSummaryDto) {
      return _i8.AcademicTermSummaryDto.fromJson(data) as T;
    }
    if (t == _i9.AcademicYearSummaryDto) {
      return _i9.AcademicYearSummaryDto.fromJson(data) as T;
    }
    if (t == _i10.AccountRole) {
      return _i10.AccountRole.fromJson(data) as T;
    }
    if (t == _i11.AccountStatus) {
      return _i11.AccountStatus.fromJson(data) as T;
    }
    if (t == _i12.AdminCurriculumDto) {
      return _i12.AdminCurriculumDto.fromJson(data) as T;
    }
    if (t == _i13.AdminCurriculumGroupDto) {
      return _i13.AdminCurriculumGroupDto.fromJson(data) as T;
    }
    if (t == _i14.AdminCurriculumItemDto) {
      return _i14.AdminCurriculumItemDto.fromJson(data) as T;
    }
    if (t == _i15.AdminCurriculumVersionDetailDto) {
      return _i15.AdminCurriculumVersionDetailDto.fromJson(data) as T;
    }
    if (t == _i16.AdminCurriculumVersionSummaryDto) {
      return _i16.AdminCurriculumVersionSummaryDto.fromJson(data) as T;
    }
    if (t == _i17.AdminDashboardAcademicSummaryDto) {
      return _i17.AdminDashboardAcademicSummaryDto.fromJson(data) as T;
    }
    if (t == _i18.AdminDashboardAccountSummaryDto) {
      return _i18.AdminDashboardAccountSummaryDto.fromJson(data) as T;
    }
    if (t == _i19.AdminDashboardSummaryDto) {
      return _i19.AdminDashboardSummaryDto.fromJson(data) as T;
    }
    if (t == _i20.AdminDashboardTermSummaryDto) {
      return _i20.AdminDashboardTermSummaryDto.fromJson(data) as T;
    }
    if (t == _i21.AppException) {
      return _i21.AppException.fromJson(data) as T;
    }
    if (t == _i22.AuditLogDto) {
      return _i22.AuditLogDto.fromJson(data) as T;
    }
    if (t == _i23.AuditLogPageDto) {
      return _i23.AuditLogPageDto.fromJson(data) as T;
    }
    if (t == _i24.AutoAssignmentRequest) {
      return _i24.AutoAssignmentRequest.fromJson(data) as T;
    }
    if (t == _i25.AutoAssignmentResult) {
      return _i25.AutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i26.AutoAssignmentSectionResult) {
      return _i26.AutoAssignmentSectionResult.fromJson(data) as T;
    }
    if (t == _i27.AutoAssignmentSkippedSection) {
      return _i27.AutoAssignmentSkippedSection.fromJson(data) as T;
    }
    if (t == _i28.AutoAssignmentStudentResult) {
      return _i28.AutoAssignmentStudentResult.fromJson(data) as T;
    }
    if (t == _i29.BulkStatusResult) {
      return _i29.BulkStatusResult.fromJson(data) as T;
    }
    if (t == _i30.BulkStatusSkipped) {
      return _i30.BulkStatusSkipped.fromJson(data) as T;
    }
    if (t == _i31.BusyLecturerDto) {
      return _i31.BusyLecturerDto.fromJson(data) as T;
    }
    if (t == _i32.ChatbotMessageRole) {
      return _i32.ChatbotMessageRole.fromJson(data) as T;
    }
    if (t == _i33.ChatbotReplyDto) {
      return _i33.ChatbotReplyDto.fromJson(data) as T;
    }
    if (t == _i34.CourseDto) {
      return _i34.CourseDto.fromJson(data) as T;
    }
    if (t == _i35.CourseItemDto) {
      return _i35.CourseItemDto.fromJson(data) as T;
    }
    if (t == _i36.CourseSection) {
      return _i36.CourseSection.fromJson(data) as T;
    }
    if (t == _i37.CourseSectionBatchInput) {
      return _i37.CourseSectionBatchInput.fromJson(data) as T;
    }
    if (t == _i38.CourseSectionDto) {
      return _i38.CourseSectionDto.fromJson(data) as T;
    }
    if (t == _i39.CourseSectionInput) {
      return _i39.CourseSectionInput.fromJson(data) as T;
    }
    if (t == _i40.CourseSectionPageDto) {
      return _i40.CourseSectionPageDto.fromJson(data) as T;
    }
    if (t == _i41.CurrentUserDto) {
      return _i41.CurrentUserDto.fromJson(data) as T;
    }
    if (t == _i42.CurriculumDetailsDto) {
      return _i42.CurriculumDetailsDto.fromJson(data) as T;
    }
    if (t == _i43.CurriculumDraftInput) {
      return _i43.CurriculumDraftInput.fromJson(data) as T;
    }
    if (t == _i44.CurriculumDto) {
      return _i44.CurriculumDto.fromJson(data) as T;
    }
    if (t == _i45.CurriculumGroup) {
      return _i45.CurriculumGroup.fromJson(data) as T;
    }
    if (t == _i46.CurriculumItemDetailDto) {
      return _i46.CurriculumItemDetailDto.fromJson(data) as T;
    }
    if (t == _i47.CurriculumVersionDto) {
      return _i47.CurriculumVersionDto.fromJson(data) as T;
    }
    if (t == _i48.DepartmentDto) {
      return _i48.DepartmentDto.fromJson(data) as T;
    }
    if (t == _i49.DraftLecturerOptionDto) {
      return _i49.DraftLecturerOptionDto.fromJson(data) as T;
    }
    if (t == _i50.DraftLecturerOptionsDto) {
      return _i50.DraftLecturerOptionsDto.fromJson(data) as T;
    }
    if (t == _i51.EligibleLecturerDto) {
      return _i51.EligibleLecturerDto.fromJson(data) as T;
    }
    if (t == _i52.EnrollmentSource) {
      return _i52.EnrollmentSource.fromJson(data) as T;
    }
    if (t == _i53.GradeDraftInput) {
      return _i53.GradeDraftInput.fromJson(data) as T;
    }
    if (t == _i54.GradeHistoryDto) {
      return _i54.GradeHistoryDto.fromJson(data) as T;
    }
    if (t == _i55.GradePreviewDto) {
      return _i55.GradePreviewDto.fromJson(data) as T;
    }
    if (t == _i56.GradePreviewRowDto) {
      return _i56.GradePreviewRowDto.fromJson(data) as T;
    }
    if (t == _i57.GradeValidationErrorDto) {
      return _i57.GradeValidationErrorDto.fromJson(data) as T;
    }
    if (t == _i58.GradeWindowStatusDto) {
      return _i58.GradeWindowStatusDto.fromJson(data) as T;
    }
    if (t == _i59.Greeting) {
      return _i59.Greeting.fromJson(data) as T;
    }
    if (t == _i60.IncompleteSectionDto) {
      return _i60.IncompleteSectionDto.fromJson(data) as T;
    }
    if (t == _i61.LecturerDto) {
      return _i61.LecturerDto.fromJson(data) as T;
    }
    if (t == _i62.LecturerGradeSummaryDto) {
      return _i62.LecturerGradeSummaryDto.fromJson(data) as T;
    }
    if (t == _i63.LecturerPageDto) {
      return _i63.LecturerPageDto.fromJson(data) as T;
    }
    if (t == _i64.LecturerPhaseLoadDto) {
      return _i64.LecturerPhaseLoadDto.fromJson(data) as T;
    }
    if (t == _i65.LecturerSectionGradeSummaryDto) {
      return _i65.LecturerSectionGradeSummaryDto.fromJson(data) as T;
    }
    if (t == _i66.LecturerStatus) {
      return _i66.LecturerStatus.fromJson(data) as T;
    }
    if (t == _i67.LecturerWorkloadDto) {
      return _i67.LecturerWorkloadDto.fromJson(data) as T;
    }
    if (t == _i68.OccupancyDistributionDto) {
      return _i68.OccupancyDistributionDto.fromJson(data) as T;
    }
    if (t == _i69.PlannedSectionDto) {
      return _i69.PlannedSectionDto.fromJson(data) as T;
    }
    if (t == _i70.RegisteredStudentDto) {
      return _i70.RegisteredStudentDto.fromJson(data) as T;
    }
    if (t == _i71.RegistrationAdvisoryDto) {
      return _i71.RegistrationAdvisoryDto.fromJson(data) as T;
    }
    if (t == _i72.RegistrationConditionDto) {
      return _i72.RegistrationConditionDto.fromJson(data) as T;
    }
    if (t == _i73.RegistrationContextDto) {
      return _i73.RegistrationContextDto.fromJson(data) as T;
    }
    if (t == _i74.RegistrationEligibilityDto) {
      return _i74.RegistrationEligibilityDto.fromJson(data) as T;
    }
    if (t == _i75.RegistrationEvidenceDto) {
      return _i75.RegistrationEvidenceDto.fromJson(data) as T;
    }
    if (t == _i76.RegistrationOrigin) {
      return _i76.RegistrationOrigin.fromJson(data) as T;
    }
    if (t == _i77.RegistrationPlanCourseDto) {
      return _i77.RegistrationPlanCourseDto.fromJson(data) as T;
    }
    if (t == _i78.RegistrationRecommendationDto) {
      return _i78.RegistrationRecommendationDto.fromJson(data) as T;
    }
    if (t == _i79.RegistrationSectionCheckDto) {
      return _i79.RegistrationSectionCheckDto.fromJson(data) as T;
    }
    if (t == _i80.RegistrationSectionSearchItemDto) {
      return _i80.RegistrationSectionSearchItemDto.fromJson(data) as T;
    }
    if (t == _i81.RegistrationSectionSearchPageDto) {
      return _i81.RegistrationSectionSearchPageDto.fromJson(data) as T;
    }
    if (t == _i82.RegistrationWindowSummaryDto) {
      return _i82.RegistrationWindowSummaryDto.fromJson(data) as T;
    }
    if (t == _i83.Room) {
      return _i83.Room.fromJson(data) as T;
    }
    if (t == _i84.SectionGradeRowDto) {
      return _i84.SectionGradeRowDto.fromJson(data) as T;
    }
    if (t == _i85.SectionGradeSheetDto) {
      return _i85.SectionGradeSheetDto.fromJson(data) as T;
    }
    if (t == _i86.SectionStatusCountDto) {
      return _i86.SectionStatusCountDto.fromJson(data) as T;
    }
    if (t == _i87.StudentCurriculumAssignmentDto) {
      return _i87.StudentCurriculumAssignmentDto.fromJson(data) as T;
    }
    if (t == _i88.StudentEnrollmentDto) {
      return _i88.StudentEnrollmentDto.fromJson(data) as T;
    }
    if (t == _i89.StudentRegistrationPlanDto) {
      return _i89.StudentRegistrationPlanDto.fromJson(data) as T;
    }
    if (t == _i90.StudentTermAnalyticsDto) {
      return _i90.StudentTermAnalyticsDto.fromJson(data) as T;
    }
    if (t == _i91.StudentTermResultDto) {
      return _i91.StudentTermResultDto.fromJson(data) as T;
    }
    if (t == _i92.StudyRoadmapCourse) {
      return _i92.StudyRoadmapCourse.fromJson(data) as T;
    }
    if (t == _i93.StudyRoadmapCourseReference) {
      return _i93.StudyRoadmapCourseReference.fromJson(data) as T;
    }
    if (t == _i94.StudyRoadmapElectiveGroup) {
      return _i94.StudyRoadmapElectiveGroup.fromJson(data) as T;
    }
    if (t == _i95.StudyRoadmapProgram) {
      return _i95.StudyRoadmapProgram.fromJson(data) as T;
    }
    if (t == _i96.StudyRoadmapResponse) {
      return _i96.StudyRoadmapResponse.fromJson(data) as T;
    }
    if (t == _i97.StudyRoadmapSemester) {
      return _i97.StudyRoadmapSemester.fromJson(data) as T;
    }
    if (t == _i98.TermAutoAssignmentCourseRow) {
      return _i98.TermAutoAssignmentCourseRow.fromJson(data) as T;
    }
    if (t == _i99.TermAutoAssignmentResult) {
      return _i99.TermAutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i100.TermAutoAssignmentUnassigned) {
      return _i100.TermAutoAssignmentUnassigned.fromJson(data) as T;
    }
    if (t == _i101.TermOfferingCohortDto) {
      return _i101.TermOfferingCohortDto.fromJson(data) as T;
    }
    if (t == _i102.TermOfferingItemDto) {
      return _i102.TermOfferingItemDto.fromJson(data) as T;
    }
    if (t == _i103.TermOfferingPhaseDto) {
      return _i103.TermOfferingPhaseDto.fromJson(data) as T;
    }
    if (t == _i104.TermOfferingSuggestionDto) {
      return _i104.TermOfferingSuggestionDto.fromJson(data) as T;
    }
    if (t == _i105.TermPlanIssueDto) {
      return _i105.TermPlanIssueDto.fromJson(data) as T;
    }
    if (t == _i106.TermSectionDraftInput) {
      return _i106.TermSectionDraftInput.fromJson(data) as T;
    }
    if (t == _i107.TermSectionPlanInput) {
      return _i107.TermSectionPlanInput.fromJson(data) as T;
    }
    if (t == _i108.TermSectionPlanItem) {
      return _i108.TermSectionPlanItem.fromJson(data) as T;
    }
    if (t == _i109.TermSectionPlanResult) {
      return _i109.TermSectionPlanResult.fromJson(data) as T;
    }
    if (t == _i110.TimetableSlot) {
      return _i110.TimetableSlot.fromJson(data) as T;
    }
    if (t == _i111.TimetableSlotDto) {
      return _i111.TimetableSlotDto.fromJson(data) as T;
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
    if (t == _i1.getType<_i8.AcademicTermSummaryDto?>()) {
      return (data != null ? _i8.AcademicTermSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i9.AcademicYearSummaryDto?>()) {
      return (data != null ? _i9.AcademicYearSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i10.AccountRole?>()) {
      return (data != null ? _i10.AccountRole.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.AccountStatus?>()) {
      return (data != null ? _i11.AccountStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.AdminCurriculumDto?>()) {
      return (data != null ? _i12.AdminCurriculumDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.AdminCurriculumGroupDto?>()) {
      return (data != null ? _i13.AdminCurriculumGroupDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i14.AdminCurriculumItemDto?>()) {
      return (data != null ? _i14.AdminCurriculumItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i15.AdminCurriculumVersionDetailDto?>()) {
      return (data != null
              ? _i15.AdminCurriculumVersionDetailDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i16.AdminCurriculumVersionSummaryDto?>()) {
      return (data != null
              ? _i16.AdminCurriculumVersionSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i17.AdminDashboardAcademicSummaryDto?>()) {
      return (data != null
              ? _i17.AdminDashboardAcademicSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i18.AdminDashboardAccountSummaryDto?>()) {
      return (data != null
              ? _i18.AdminDashboardAccountSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i19.AdminDashboardSummaryDto?>()) {
      return (data != null
              ? _i19.AdminDashboardSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i20.AdminDashboardTermSummaryDto?>()) {
      return (data != null
              ? _i20.AdminDashboardTermSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i21.AppException?>()) {
      return (data != null ? _i21.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.AuditLogDto?>()) {
      return (data != null ? _i22.AuditLogDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.AuditLogPageDto?>()) {
      return (data != null ? _i23.AuditLogPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.AutoAssignmentRequest?>()) {
      return (data != null ? _i24.AutoAssignmentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.AutoAssignmentResult?>()) {
      return (data != null ? _i25.AutoAssignmentResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i26.AutoAssignmentSectionResult?>()) {
      return (data != null
              ? _i26.AutoAssignmentSectionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i27.AutoAssignmentSkippedSection?>()) {
      return (data != null
              ? _i27.AutoAssignmentSkippedSection.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i28.AutoAssignmentStudentResult?>()) {
      return (data != null
              ? _i28.AutoAssignmentStudentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i29.BulkStatusResult?>()) {
      return (data != null ? _i29.BulkStatusResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.BulkStatusSkipped?>()) {
      return (data != null ? _i30.BulkStatusSkipped.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.BusyLecturerDto?>()) {
      return (data != null ? _i31.BusyLecturerDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.ChatbotMessageRole?>()) {
      return (data != null ? _i32.ChatbotMessageRole.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i33.ChatbotReplyDto?>()) {
      return (data != null ? _i33.ChatbotReplyDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.CourseDto?>()) {
      return (data != null ? _i34.CourseDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.CourseItemDto?>()) {
      return (data != null ? _i35.CourseItemDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.CourseSection?>()) {
      return (data != null ? _i36.CourseSection.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.CourseSectionBatchInput?>()) {
      return (data != null ? _i37.CourseSectionBatchInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i38.CourseSectionDto?>()) {
      return (data != null ? _i38.CourseSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.CourseSectionInput?>()) {
      return (data != null ? _i39.CourseSectionInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i40.CourseSectionPageDto?>()) {
      return (data != null ? _i40.CourseSectionPageDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i41.CurrentUserDto?>()) {
      return (data != null ? _i41.CurrentUserDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.CurriculumDetailsDto?>()) {
      return (data != null ? _i42.CurriculumDetailsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i43.CurriculumDraftInput?>()) {
      return (data != null ? _i43.CurriculumDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i44.CurriculumDto?>()) {
      return (data != null ? _i44.CurriculumDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.CurriculumGroup?>()) {
      return (data != null ? _i45.CurriculumGroup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.CurriculumItemDetailDto?>()) {
      return (data != null ? _i46.CurriculumItemDetailDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i47.CurriculumVersionDto?>()) {
      return (data != null ? _i47.CurriculumVersionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i48.DepartmentDto?>()) {
      return (data != null ? _i48.DepartmentDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i49.DraftLecturerOptionDto?>()) {
      return (data != null ? _i49.DraftLecturerOptionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i50.DraftLecturerOptionsDto?>()) {
      return (data != null ? _i50.DraftLecturerOptionsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i51.EligibleLecturerDto?>()) {
      return (data != null ? _i51.EligibleLecturerDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i52.EnrollmentSource?>()) {
      return (data != null ? _i52.EnrollmentSource.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i53.GradeDraftInput?>()) {
      return (data != null ? _i53.GradeDraftInput.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i54.GradeHistoryDto?>()) {
      return (data != null ? _i54.GradeHistoryDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i55.GradePreviewDto?>()) {
      return (data != null ? _i55.GradePreviewDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i56.GradePreviewRowDto?>()) {
      return (data != null ? _i56.GradePreviewRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i57.GradeValidationErrorDto?>()) {
      return (data != null ? _i57.GradeValidationErrorDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i58.GradeWindowStatusDto?>()) {
      return (data != null ? _i58.GradeWindowStatusDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i59.Greeting?>()) {
      return (data != null ? _i59.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i60.IncompleteSectionDto?>()) {
      return (data != null ? _i60.IncompleteSectionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i61.LecturerDto?>()) {
      return (data != null ? _i61.LecturerDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i62.LecturerGradeSummaryDto?>()) {
      return (data != null ? _i62.LecturerGradeSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i63.LecturerPageDto?>()) {
      return (data != null ? _i63.LecturerPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i64.LecturerPhaseLoadDto?>()) {
      return (data != null ? _i64.LecturerPhaseLoadDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i65.LecturerSectionGradeSummaryDto?>()) {
      return (data != null
              ? _i65.LecturerSectionGradeSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i66.LecturerStatus?>()) {
      return (data != null ? _i66.LecturerStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i67.LecturerWorkloadDto?>()) {
      return (data != null ? _i67.LecturerWorkloadDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i68.OccupancyDistributionDto?>()) {
      return (data != null
              ? _i68.OccupancyDistributionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i69.PlannedSectionDto?>()) {
      return (data != null ? _i69.PlannedSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i70.RegisteredStudentDto?>()) {
      return (data != null ? _i70.RegisteredStudentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i71.RegistrationAdvisoryDto?>()) {
      return (data != null ? _i71.RegistrationAdvisoryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i72.RegistrationConditionDto?>()) {
      return (data != null
              ? _i72.RegistrationConditionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i73.RegistrationContextDto?>()) {
      return (data != null ? _i73.RegistrationContextDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i74.RegistrationEligibilityDto?>()) {
      return (data != null
              ? _i74.RegistrationEligibilityDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i75.RegistrationEvidenceDto?>()) {
      return (data != null ? _i75.RegistrationEvidenceDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i76.RegistrationOrigin?>()) {
      return (data != null ? _i76.RegistrationOrigin.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i77.RegistrationPlanCourseDto?>()) {
      return (data != null
              ? _i77.RegistrationPlanCourseDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i78.RegistrationRecommendationDto?>()) {
      return (data != null
              ? _i78.RegistrationRecommendationDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i79.RegistrationSectionCheckDto?>()) {
      return (data != null
              ? _i79.RegistrationSectionCheckDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i80.RegistrationSectionSearchItemDto?>()) {
      return (data != null
              ? _i80.RegistrationSectionSearchItemDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i81.RegistrationSectionSearchPageDto?>()) {
      return (data != null
              ? _i81.RegistrationSectionSearchPageDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i82.RegistrationWindowSummaryDto?>()) {
      return (data != null
              ? _i82.RegistrationWindowSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i83.Room?>()) {
      return (data != null ? _i83.Room.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i84.SectionGradeRowDto?>()) {
      return (data != null ? _i84.SectionGradeRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i85.SectionGradeSheetDto?>()) {
      return (data != null ? _i85.SectionGradeSheetDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i86.SectionStatusCountDto?>()) {
      return (data != null ? _i86.SectionStatusCountDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i87.StudentCurriculumAssignmentDto?>()) {
      return (data != null
              ? _i87.StudentCurriculumAssignmentDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i88.StudentEnrollmentDto?>()) {
      return (data != null ? _i88.StudentEnrollmentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i89.StudentRegistrationPlanDto?>()) {
      return (data != null
              ? _i89.StudentRegistrationPlanDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i90.StudentTermAnalyticsDto?>()) {
      return (data != null ? _i90.StudentTermAnalyticsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i91.StudentTermResultDto?>()) {
      return (data != null ? _i91.StudentTermResultDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i92.StudyRoadmapCourse?>()) {
      return (data != null ? _i92.StudyRoadmapCourse.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i93.StudyRoadmapCourseReference?>()) {
      return (data != null
              ? _i93.StudyRoadmapCourseReference.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i94.StudyRoadmapElectiveGroup?>()) {
      return (data != null
              ? _i94.StudyRoadmapElectiveGroup.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i95.StudyRoadmapProgram?>()) {
      return (data != null ? _i95.StudyRoadmapProgram.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i96.StudyRoadmapResponse?>()) {
      return (data != null ? _i96.StudyRoadmapResponse.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i97.StudyRoadmapSemester?>()) {
      return (data != null ? _i97.StudyRoadmapSemester.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i98.TermAutoAssignmentCourseRow?>()) {
      return (data != null
              ? _i98.TermAutoAssignmentCourseRow.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i99.TermAutoAssignmentResult?>()) {
      return (data != null
              ? _i99.TermAutoAssignmentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i100.TermAutoAssignmentUnassigned?>()) {
      return (data != null
              ? _i100.TermAutoAssignmentUnassigned.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i101.TermOfferingCohortDto?>()) {
      return (data != null ? _i101.TermOfferingCohortDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i102.TermOfferingItemDto?>()) {
      return (data != null ? _i102.TermOfferingItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i103.TermOfferingPhaseDto?>()) {
      return (data != null ? _i103.TermOfferingPhaseDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i104.TermOfferingSuggestionDto?>()) {
      return (data != null
              ? _i104.TermOfferingSuggestionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i105.TermPlanIssueDto?>()) {
      return (data != null ? _i105.TermPlanIssueDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i106.TermSectionDraftInput?>()) {
      return (data != null ? _i106.TermSectionDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i107.TermSectionPlanInput?>()) {
      return (data != null ? _i107.TermSectionPlanInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i108.TermSectionPlanItem?>()) {
      return (data != null ? _i108.TermSectionPlanItem.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i109.TermSectionPlanResult?>()) {
      return (data != null ? _i109.TermSectionPlanResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i110.TimetableSlot?>()) {
      return (data != null ? _i110.TimetableSlot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i111.TimetableSlotDto?>()) {
      return (data != null ? _i111.TimetableSlotDto.fromJson(data) : null) as T;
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
    if (t == List<_i9.AcademicYearSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i9.AcademicYearSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i9.AcademicYearSummaryDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i9.AcademicYearSummaryDto>(e))
                    .toList()
              : null)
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
    if (t == List<_i8.AcademicTermSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i8.AcademicTermSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i16.AdminCurriculumVersionSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i16.AdminCurriculumVersionSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i13.AdminCurriculumGroupDto>) {
      return (data as List)
              .map((e) => deserialize<_i13.AdminCurriculumGroupDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i14.AdminCurriculumItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i14.AdminCurriculumItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i86.SectionStatusCountDto>) {
      return (data as List)
              .map((e) => deserialize<_i86.SectionStatusCountDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i22.AuditLogDto>) {
      return (data as List)
              .map((e) => deserialize<_i22.AuditLogDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i26.AutoAssignmentSectionResult>) {
      return (data as List)
              .map((e) => deserialize<_i26.AutoAssignmentSectionResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i28.AutoAssignmentStudentResult>) {
      return (data as List)
              .map((e) => deserialize<_i28.AutoAssignmentStudentResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i27.AutoAssignmentSkippedSection>) {
      return (data as List)
              .map((e) => deserialize<_i27.AutoAssignmentSkippedSection>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i30.BulkStatusSkipped>) {
      return (data as List)
              .map((e) => deserialize<_i30.BulkStatusSkipped>(e))
              .toList()
          as T;
    }
    if (t == List<_i111.TimetableSlotDto>) {
      return (data as List)
              .map((e) => deserialize<_i111.TimetableSlotDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i38.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i38.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i46.CurriculumItemDetailDto>) {
      return (data as List)
              .map((e) => deserialize<_i46.CurriculumItemDetailDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i49.DraftLecturerOptionDto>) {
      return (data as List)
              .map((e) => deserialize<_i49.DraftLecturerOptionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i31.BusyLecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i31.BusyLecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i56.GradePreviewRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i56.GradePreviewRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i57.GradeValidationErrorDto>) {
      return (data as List)
              .map((e) => deserialize<_i57.GradeValidationErrorDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i65.LecturerSectionGradeSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i65.LecturerSectionGradeSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i61.LecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i61.LecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i78.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i78.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i72.RegistrationConditionDto>) {
      return (data as List)
              .map((e) => deserialize<_i72.RegistrationConditionDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i72.RegistrationConditionDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i72.RegistrationConditionDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i75.RegistrationEvidenceDto>) {
      return (data as List)
              .map((e) => deserialize<_i75.RegistrationEvidenceDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i75.RegistrationEvidenceDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i75.RegistrationEvidenceDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i79.RegistrationSectionCheckDto>) {
      return (data as List)
              .map((e) => deserialize<_i79.RegistrationSectionCheckDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i79.RegistrationSectionCheckDto>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<_i79.RegistrationSectionCheckDto>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i80.RegistrationSectionSearchItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i80.RegistrationSectionSearchItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i84.SectionGradeRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i84.SectionGradeRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i77.RegistrationPlanCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i77.RegistrationPlanCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i5.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i5.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i91.StudentTermResultDto>) {
      return (data as List)
              .map((e) => deserialize<_i91.StudentTermResultDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i93.StudyRoadmapCourseReference>) {
      return (data as List)
              .map((e) => deserialize<_i93.StudyRoadmapCourseReference>(e))
              .toList()
          as T;
    }
    if (t == List<_i92.StudyRoadmapCourse>) {
      return (data as List)
              .map((e) => deserialize<_i92.StudyRoadmapCourse>(e))
              .toList()
          as T;
    }
    if (t == List<_i97.StudyRoadmapSemester>) {
      return (data as List)
              .map((e) => deserialize<_i97.StudyRoadmapSemester>(e))
              .toList()
          as T;
    }
    if (t == List<_i94.StudyRoadmapElectiveGroup>) {
      return (data as List)
              .map((e) => deserialize<_i94.StudyRoadmapElectiveGroup>(e))
              .toList()
          as T;
    }
    if (t == List<_i98.TermAutoAssignmentCourseRow>) {
      return (data as List)
              .map((e) => deserialize<_i98.TermAutoAssignmentCourseRow>(e))
              .toList()
          as T;
    }
    if (t == List<_i100.TermAutoAssignmentUnassigned>) {
      return (data as List)
              .map((e) => deserialize<_i100.TermAutoAssignmentUnassigned>(e))
              .toList()
          as T;
    }
    if (t == List<_i103.TermOfferingPhaseDto>) {
      return (data as List)
              .map((e) => deserialize<_i103.TermOfferingPhaseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i101.TermOfferingCohortDto>) {
      return (data as List)
              .map((e) => deserialize<_i101.TermOfferingCohortDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i102.TermOfferingItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i102.TermOfferingItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i69.PlannedSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i69.PlannedSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i108.TermSectionPlanItem>) {
      return (data as List)
              .map((e) => deserialize<_i108.TermSectionPlanItem>(e))
              .toList()
          as T;
    }
    if (t == List<_i60.IncompleteSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i60.IncompleteSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i67.LecturerWorkloadDto>) {
      return (data as List)
              .map((e) => deserialize<_i67.LecturerWorkloadDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i105.TermPlanIssueDto>) {
      return (data as List)
              .map((e) => deserialize<_i105.TermPlanIssueDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i112.AcademicTermCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i112.AcademicTermCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i113.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i113.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i114.CourseDto>) {
      return (data as List).map((e) => deserialize<_i114.CourseDto>(e)).toList()
          as T;
    }
    if (t == List<_i115.GradeWindowStatusDto>) {
      return (data as List)
              .map((e) => deserialize<_i115.GradeWindowStatusDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i116.GradeHistoryDto>) {
      return (data as List)
              .map((e) => deserialize<_i116.GradeHistoryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i117.GradeDraftInput>) {
      return (data as List)
              .map((e) => deserialize<_i117.GradeDraftInput>(e))
              .toList()
          as T;
    }
    if (t == List<_i118.RegisteredStudentDto>) {
      return (data as List)
              .map((e) => deserialize<_i118.RegisteredStudentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i119.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i119.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i120.Room>) {
      return (data as List).map((e) => deserialize<_i120.Room>(e)).toList()
          as T;
    }
    if (t == List<_i121.AdminCurriculumDto>) {
      return (data as List)
              .map((e) => deserialize<_i121.AdminCurriculumDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i122.DepartmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i122.DepartmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i123.EligibleLecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i123.EligibleLecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i124.StudentEnrollmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i124.StudentEnrollmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i125.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i125.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    try {
      return _i126.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i127.Protocol().deserialize<T>(data, t);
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
      _i8.AcademicTermSummaryDto => 'AcademicTermSummaryDto',
      _i9.AcademicYearSummaryDto => 'AcademicYearSummaryDto',
      _i10.AccountRole => 'AccountRole',
      _i11.AccountStatus => 'AccountStatus',
      _i12.AdminCurriculumDto => 'AdminCurriculumDto',
      _i13.AdminCurriculumGroupDto => 'AdminCurriculumGroupDto',
      _i14.AdminCurriculumItemDto => 'AdminCurriculumItemDto',
      _i15.AdminCurriculumVersionDetailDto => 'AdminCurriculumVersionDetailDto',
      _i16.AdminCurriculumVersionSummaryDto =>
        'AdminCurriculumVersionSummaryDto',
      _i17.AdminDashboardAcademicSummaryDto =>
        'AdminDashboardAcademicSummaryDto',
      _i18.AdminDashboardAccountSummaryDto => 'AdminDashboardAccountSummaryDto',
      _i19.AdminDashboardSummaryDto => 'AdminDashboardSummaryDto',
      _i20.AdminDashboardTermSummaryDto => 'AdminDashboardTermSummaryDto',
      _i21.AppException => 'AppException',
      _i22.AuditLogDto => 'AuditLogDto',
      _i23.AuditLogPageDto => 'AuditLogPageDto',
      _i24.AutoAssignmentRequest => 'AutoAssignmentRequest',
      _i25.AutoAssignmentResult => 'AutoAssignmentResult',
      _i26.AutoAssignmentSectionResult => 'AutoAssignmentSectionResult',
      _i27.AutoAssignmentSkippedSection => 'AutoAssignmentSkippedSection',
      _i28.AutoAssignmentStudentResult => 'AutoAssignmentStudentResult',
      _i29.BulkStatusResult => 'BulkStatusResult',
      _i30.BulkStatusSkipped => 'BulkStatusSkipped',
      _i31.BusyLecturerDto => 'BusyLecturerDto',
      _i32.ChatbotMessageRole => 'ChatbotMessageRole',
      _i33.ChatbotReplyDto => 'ChatbotReplyDto',
      _i34.CourseDto => 'CourseDto',
      _i35.CourseItemDto => 'CourseItemDto',
      _i36.CourseSection => 'CourseSection',
      _i37.CourseSectionBatchInput => 'CourseSectionBatchInput',
      _i38.CourseSectionDto => 'CourseSectionDto',
      _i39.CourseSectionInput => 'CourseSectionInput',
      _i40.CourseSectionPageDto => 'CourseSectionPageDto',
      _i41.CurrentUserDto => 'CurrentUserDto',
      _i42.CurriculumDetailsDto => 'CurriculumDetailsDto',
      _i43.CurriculumDraftInput => 'CurriculumDraftInput',
      _i44.CurriculumDto => 'CurriculumDto',
      _i45.CurriculumGroup => 'CurriculumGroup',
      _i46.CurriculumItemDetailDto => 'CurriculumItemDetailDto',
      _i47.CurriculumVersionDto => 'CurriculumVersionDto',
      _i48.DepartmentDto => 'DepartmentDto',
      _i49.DraftLecturerOptionDto => 'DraftLecturerOptionDto',
      _i50.DraftLecturerOptionsDto => 'DraftLecturerOptionsDto',
      _i51.EligibleLecturerDto => 'EligibleLecturerDto',
      _i52.EnrollmentSource => 'EnrollmentSource',
      _i53.GradeDraftInput => 'GradeDraftInput',
      _i54.GradeHistoryDto => 'GradeHistoryDto',
      _i55.GradePreviewDto => 'GradePreviewDto',
      _i56.GradePreviewRowDto => 'GradePreviewRowDto',
      _i57.GradeValidationErrorDto => 'GradeValidationErrorDto',
      _i58.GradeWindowStatusDto => 'GradeWindowStatusDto',
      _i59.Greeting => 'Greeting',
      _i60.IncompleteSectionDto => 'IncompleteSectionDto',
      _i61.LecturerDto => 'LecturerDto',
      _i62.LecturerGradeSummaryDto => 'LecturerGradeSummaryDto',
      _i63.LecturerPageDto => 'LecturerPageDto',
      _i64.LecturerPhaseLoadDto => 'LecturerPhaseLoadDto',
      _i65.LecturerSectionGradeSummaryDto => 'LecturerSectionGradeSummaryDto',
      _i66.LecturerStatus => 'LecturerStatus',
      _i67.LecturerWorkloadDto => 'LecturerWorkloadDto',
      _i68.OccupancyDistributionDto => 'OccupancyDistributionDto',
      _i69.PlannedSectionDto => 'PlannedSectionDto',
      _i70.RegisteredStudentDto => 'RegisteredStudentDto',
      _i71.RegistrationAdvisoryDto => 'RegistrationAdvisoryDto',
      _i72.RegistrationConditionDto => 'RegistrationConditionDto',
      _i73.RegistrationContextDto => 'RegistrationContextDto',
      _i74.RegistrationEligibilityDto => 'RegistrationEligibilityDto',
      _i75.RegistrationEvidenceDto => 'RegistrationEvidenceDto',
      _i76.RegistrationOrigin => 'RegistrationOrigin',
      _i77.RegistrationPlanCourseDto => 'RegistrationPlanCourseDto',
      _i78.RegistrationRecommendationDto => 'RegistrationRecommendationDto',
      _i79.RegistrationSectionCheckDto => 'RegistrationSectionCheckDto',
      _i80.RegistrationSectionSearchItemDto =>
        'RegistrationSectionSearchItemDto',
      _i81.RegistrationSectionSearchPageDto =>
        'RegistrationSectionSearchPageDto',
      _i82.RegistrationWindowSummaryDto => 'RegistrationWindowSummaryDto',
      _i83.Room => 'Room',
      _i84.SectionGradeRowDto => 'SectionGradeRowDto',
      _i85.SectionGradeSheetDto => 'SectionGradeSheetDto',
      _i86.SectionStatusCountDto => 'SectionStatusCountDto',
      _i87.StudentCurriculumAssignmentDto => 'StudentCurriculumAssignmentDto',
      _i88.StudentEnrollmentDto => 'StudentEnrollmentDto',
      _i89.StudentRegistrationPlanDto => 'StudentRegistrationPlanDto',
      _i90.StudentTermAnalyticsDto => 'StudentTermAnalyticsDto',
      _i91.StudentTermResultDto => 'StudentTermResultDto',
      _i92.StudyRoadmapCourse => 'StudyRoadmapCourse',
      _i93.StudyRoadmapCourseReference => 'StudyRoadmapCourseReference',
      _i94.StudyRoadmapElectiveGroup => 'StudyRoadmapElectiveGroup',
      _i95.StudyRoadmapProgram => 'StudyRoadmapProgram',
      _i96.StudyRoadmapResponse => 'StudyRoadmapResponse',
      _i97.StudyRoadmapSemester => 'StudyRoadmapSemester',
      _i98.TermAutoAssignmentCourseRow => 'TermAutoAssignmentCourseRow',
      _i99.TermAutoAssignmentResult => 'TermAutoAssignmentResult',
      _i100.TermAutoAssignmentUnassigned => 'TermAutoAssignmentUnassigned',
      _i101.TermOfferingCohortDto => 'TermOfferingCohortDto',
      _i102.TermOfferingItemDto => 'TermOfferingItemDto',
      _i103.TermOfferingPhaseDto => 'TermOfferingPhaseDto',
      _i104.TermOfferingSuggestionDto => 'TermOfferingSuggestionDto',
      _i105.TermPlanIssueDto => 'TermPlanIssueDto',
      _i106.TermSectionDraftInput => 'TermSectionDraftInput',
      _i107.TermSectionPlanInput => 'TermSectionPlanInput',
      _i108.TermSectionPlanItem => 'TermSectionPlanItem',
      _i109.TermSectionPlanResult => 'TermSectionPlanResult',
      _i110.TimetableSlot => 'TimetableSlot',
      _i111.TimetableSlotDto => 'TimetableSlotDto',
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
      case _i8.AcademicTermSummaryDto():
        return 'AcademicTermSummaryDto';
      case _i9.AcademicYearSummaryDto():
        return 'AcademicYearSummaryDto';
      case _i10.AccountRole():
        return 'AccountRole';
      case _i11.AccountStatus():
        return 'AccountStatus';
      case _i12.AdminCurriculumDto():
        return 'AdminCurriculumDto';
      case _i13.AdminCurriculumGroupDto():
        return 'AdminCurriculumGroupDto';
      case _i14.AdminCurriculumItemDto():
        return 'AdminCurriculumItemDto';
      case _i15.AdminCurriculumVersionDetailDto():
        return 'AdminCurriculumVersionDetailDto';
      case _i16.AdminCurriculumVersionSummaryDto():
        return 'AdminCurriculumVersionSummaryDto';
      case _i17.AdminDashboardAcademicSummaryDto():
        return 'AdminDashboardAcademicSummaryDto';
      case _i18.AdminDashboardAccountSummaryDto():
        return 'AdminDashboardAccountSummaryDto';
      case _i19.AdminDashboardSummaryDto():
        return 'AdminDashboardSummaryDto';
      case _i20.AdminDashboardTermSummaryDto():
        return 'AdminDashboardTermSummaryDto';
      case _i21.AppException():
        return 'AppException';
      case _i22.AuditLogDto():
        return 'AuditLogDto';
      case _i23.AuditLogPageDto():
        return 'AuditLogPageDto';
      case _i24.AutoAssignmentRequest():
        return 'AutoAssignmentRequest';
      case _i25.AutoAssignmentResult():
        return 'AutoAssignmentResult';
      case _i26.AutoAssignmentSectionResult():
        return 'AutoAssignmentSectionResult';
      case _i27.AutoAssignmentSkippedSection():
        return 'AutoAssignmentSkippedSection';
      case _i28.AutoAssignmentStudentResult():
        return 'AutoAssignmentStudentResult';
      case _i29.BulkStatusResult():
        return 'BulkStatusResult';
      case _i30.BulkStatusSkipped():
        return 'BulkStatusSkipped';
      case _i31.BusyLecturerDto():
        return 'BusyLecturerDto';
      case _i32.ChatbotMessageRole():
        return 'ChatbotMessageRole';
      case _i33.ChatbotReplyDto():
        return 'ChatbotReplyDto';
      case _i34.CourseDto():
        return 'CourseDto';
      case _i35.CourseItemDto():
        return 'CourseItemDto';
      case _i36.CourseSection():
        return 'CourseSection';
      case _i37.CourseSectionBatchInput():
        return 'CourseSectionBatchInput';
      case _i38.CourseSectionDto():
        return 'CourseSectionDto';
      case _i39.CourseSectionInput():
        return 'CourseSectionInput';
      case _i40.CourseSectionPageDto():
        return 'CourseSectionPageDto';
      case _i41.CurrentUserDto():
        return 'CurrentUserDto';
      case _i42.CurriculumDetailsDto():
        return 'CurriculumDetailsDto';
      case _i43.CurriculumDraftInput():
        return 'CurriculumDraftInput';
      case _i44.CurriculumDto():
        return 'CurriculumDto';
      case _i45.CurriculumGroup():
        return 'CurriculumGroup';
      case _i46.CurriculumItemDetailDto():
        return 'CurriculumItemDetailDto';
      case _i47.CurriculumVersionDto():
        return 'CurriculumVersionDto';
      case _i48.DepartmentDto():
        return 'DepartmentDto';
      case _i49.DraftLecturerOptionDto():
        return 'DraftLecturerOptionDto';
      case _i50.DraftLecturerOptionsDto():
        return 'DraftLecturerOptionsDto';
      case _i51.EligibleLecturerDto():
        return 'EligibleLecturerDto';
      case _i52.EnrollmentSource():
        return 'EnrollmentSource';
      case _i53.GradeDraftInput():
        return 'GradeDraftInput';
      case _i54.GradeHistoryDto():
        return 'GradeHistoryDto';
      case _i55.GradePreviewDto():
        return 'GradePreviewDto';
      case _i56.GradePreviewRowDto():
        return 'GradePreviewRowDto';
      case _i57.GradeValidationErrorDto():
        return 'GradeValidationErrorDto';
      case _i58.GradeWindowStatusDto():
        return 'GradeWindowStatusDto';
      case _i59.Greeting():
        return 'Greeting';
      case _i60.IncompleteSectionDto():
        return 'IncompleteSectionDto';
      case _i61.LecturerDto():
        return 'LecturerDto';
      case _i62.LecturerGradeSummaryDto():
        return 'LecturerGradeSummaryDto';
      case _i63.LecturerPageDto():
        return 'LecturerPageDto';
      case _i64.LecturerPhaseLoadDto():
        return 'LecturerPhaseLoadDto';
      case _i65.LecturerSectionGradeSummaryDto():
        return 'LecturerSectionGradeSummaryDto';
      case _i66.LecturerStatus():
        return 'LecturerStatus';
      case _i67.LecturerWorkloadDto():
        return 'LecturerWorkloadDto';
      case _i68.OccupancyDistributionDto():
        return 'OccupancyDistributionDto';
      case _i69.PlannedSectionDto():
        return 'PlannedSectionDto';
      case _i70.RegisteredStudentDto():
        return 'RegisteredStudentDto';
      case _i71.RegistrationAdvisoryDto():
        return 'RegistrationAdvisoryDto';
      case _i72.RegistrationConditionDto():
        return 'RegistrationConditionDto';
      case _i73.RegistrationContextDto():
        return 'RegistrationContextDto';
      case _i74.RegistrationEligibilityDto():
        return 'RegistrationEligibilityDto';
      case _i75.RegistrationEvidenceDto():
        return 'RegistrationEvidenceDto';
      case _i76.RegistrationOrigin():
        return 'RegistrationOrigin';
      case _i77.RegistrationPlanCourseDto():
        return 'RegistrationPlanCourseDto';
      case _i78.RegistrationRecommendationDto():
        return 'RegistrationRecommendationDto';
      case _i79.RegistrationSectionCheckDto():
        return 'RegistrationSectionCheckDto';
      case _i80.RegistrationSectionSearchItemDto():
        return 'RegistrationSectionSearchItemDto';
      case _i81.RegistrationSectionSearchPageDto():
        return 'RegistrationSectionSearchPageDto';
      case _i82.RegistrationWindowSummaryDto():
        return 'RegistrationWindowSummaryDto';
      case _i83.Room():
        return 'Room';
      case _i84.SectionGradeRowDto():
        return 'SectionGradeRowDto';
      case _i85.SectionGradeSheetDto():
        return 'SectionGradeSheetDto';
      case _i86.SectionStatusCountDto():
        return 'SectionStatusCountDto';
      case _i87.StudentCurriculumAssignmentDto():
        return 'StudentCurriculumAssignmentDto';
      case _i88.StudentEnrollmentDto():
        return 'StudentEnrollmentDto';
      case _i89.StudentRegistrationPlanDto():
        return 'StudentRegistrationPlanDto';
      case _i90.StudentTermAnalyticsDto():
        return 'StudentTermAnalyticsDto';
      case _i91.StudentTermResultDto():
        return 'StudentTermResultDto';
      case _i92.StudyRoadmapCourse():
        return 'StudyRoadmapCourse';
      case _i93.StudyRoadmapCourseReference():
        return 'StudyRoadmapCourseReference';
      case _i94.StudyRoadmapElectiveGroup():
        return 'StudyRoadmapElectiveGroup';
      case _i95.StudyRoadmapProgram():
        return 'StudyRoadmapProgram';
      case _i96.StudyRoadmapResponse():
        return 'StudyRoadmapResponse';
      case _i97.StudyRoadmapSemester():
        return 'StudyRoadmapSemester';
      case _i98.TermAutoAssignmentCourseRow():
        return 'TermAutoAssignmentCourseRow';
      case _i99.TermAutoAssignmentResult():
        return 'TermAutoAssignmentResult';
      case _i100.TermAutoAssignmentUnassigned():
        return 'TermAutoAssignmentUnassigned';
      case _i101.TermOfferingCohortDto():
        return 'TermOfferingCohortDto';
      case _i102.TermOfferingItemDto():
        return 'TermOfferingItemDto';
      case _i103.TermOfferingPhaseDto():
        return 'TermOfferingPhaseDto';
      case _i104.TermOfferingSuggestionDto():
        return 'TermOfferingSuggestionDto';
      case _i105.TermPlanIssueDto():
        return 'TermPlanIssueDto';
      case _i106.TermSectionDraftInput():
        return 'TermSectionDraftInput';
      case _i107.TermSectionPlanInput():
        return 'TermSectionPlanInput';
      case _i108.TermSectionPlanItem():
        return 'TermSectionPlanItem';
      case _i109.TermSectionPlanResult():
        return 'TermSectionPlanResult';
      case _i110.TimetableSlot():
        return 'TimetableSlot';
      case _i111.TimetableSlotDto():
        return 'TimetableSlotDto';
    }
    className = _i126.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i127.Protocol().getClassNameForObject(data);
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
    if (dataClassName == 'AcademicTermSummaryDto') {
      return deserialize<_i8.AcademicTermSummaryDto>(data['data']);
    }
    if (dataClassName == 'AcademicYearSummaryDto') {
      return deserialize<_i9.AcademicYearSummaryDto>(data['data']);
    }
    if (dataClassName == 'AccountRole') {
      return deserialize<_i10.AccountRole>(data['data']);
    }
    if (dataClassName == 'AccountStatus') {
      return deserialize<_i11.AccountStatus>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumDto') {
      return deserialize<_i12.AdminCurriculumDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumGroupDto') {
      return deserialize<_i13.AdminCurriculumGroupDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumItemDto') {
      return deserialize<_i14.AdminCurriculumItemDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionDetailDto') {
      return deserialize<_i15.AdminCurriculumVersionDetailDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionSummaryDto') {
      return deserialize<_i16.AdminCurriculumVersionSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardAcademicSummaryDto') {
      return deserialize<_i17.AdminDashboardAcademicSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardAccountSummaryDto') {
      return deserialize<_i18.AdminDashboardAccountSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardSummaryDto') {
      return deserialize<_i19.AdminDashboardSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardTermSummaryDto') {
      return deserialize<_i20.AdminDashboardTermSummaryDto>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i21.AppException>(data['data']);
    }
    if (dataClassName == 'AuditLogDto') {
      return deserialize<_i22.AuditLogDto>(data['data']);
    }
    if (dataClassName == 'AuditLogPageDto') {
      return deserialize<_i23.AuditLogPageDto>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentRequest') {
      return deserialize<_i24.AutoAssignmentRequest>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentResult') {
      return deserialize<_i25.AutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSectionResult') {
      return deserialize<_i26.AutoAssignmentSectionResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSkippedSection') {
      return deserialize<_i27.AutoAssignmentSkippedSection>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentStudentResult') {
      return deserialize<_i28.AutoAssignmentStudentResult>(data['data']);
    }
    if (dataClassName == 'BulkStatusResult') {
      return deserialize<_i29.BulkStatusResult>(data['data']);
    }
    if (dataClassName == 'BulkStatusSkipped') {
      return deserialize<_i30.BulkStatusSkipped>(data['data']);
    }
    if (dataClassName == 'BusyLecturerDto') {
      return deserialize<_i31.BusyLecturerDto>(data['data']);
    }
    if (dataClassName == 'ChatbotMessageRole') {
      return deserialize<_i32.ChatbotMessageRole>(data['data']);
    }
    if (dataClassName == 'ChatbotReplyDto') {
      return deserialize<_i33.ChatbotReplyDto>(data['data']);
    }
    if (dataClassName == 'CourseDto') {
      return deserialize<_i34.CourseDto>(data['data']);
    }
    if (dataClassName == 'CourseItemDto') {
      return deserialize<_i35.CourseItemDto>(data['data']);
    }
    if (dataClassName == 'CourseSection') {
      return deserialize<_i36.CourseSection>(data['data']);
    }
    if (dataClassName == 'CourseSectionBatchInput') {
      return deserialize<_i37.CourseSectionBatchInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionDto') {
      return deserialize<_i38.CourseSectionDto>(data['data']);
    }
    if (dataClassName == 'CourseSectionInput') {
      return deserialize<_i39.CourseSectionInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionPageDto') {
      return deserialize<_i40.CourseSectionPageDto>(data['data']);
    }
    if (dataClassName == 'CurrentUserDto') {
      return deserialize<_i41.CurrentUserDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDetailsDto') {
      return deserialize<_i42.CurriculumDetailsDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDraftInput') {
      return deserialize<_i43.CurriculumDraftInput>(data['data']);
    }
    if (dataClassName == 'CurriculumDto') {
      return deserialize<_i44.CurriculumDto>(data['data']);
    }
    if (dataClassName == 'CurriculumGroup') {
      return deserialize<_i45.CurriculumGroup>(data['data']);
    }
    if (dataClassName == 'CurriculumItemDetailDto') {
      return deserialize<_i46.CurriculumItemDetailDto>(data['data']);
    }
    if (dataClassName == 'CurriculumVersionDto') {
      return deserialize<_i47.CurriculumVersionDto>(data['data']);
    }
    if (dataClassName == 'DepartmentDto') {
      return deserialize<_i48.DepartmentDto>(data['data']);
    }
    if (dataClassName == 'DraftLecturerOptionDto') {
      return deserialize<_i49.DraftLecturerOptionDto>(data['data']);
    }
    if (dataClassName == 'DraftLecturerOptionsDto') {
      return deserialize<_i50.DraftLecturerOptionsDto>(data['data']);
    }
    if (dataClassName == 'EligibleLecturerDto') {
      return deserialize<_i51.EligibleLecturerDto>(data['data']);
    }
    if (dataClassName == 'EnrollmentSource') {
      return deserialize<_i52.EnrollmentSource>(data['data']);
    }
    if (dataClassName == 'GradeDraftInput') {
      return deserialize<_i53.GradeDraftInput>(data['data']);
    }
    if (dataClassName == 'GradeHistoryDto') {
      return deserialize<_i54.GradeHistoryDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewDto') {
      return deserialize<_i55.GradePreviewDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewRowDto') {
      return deserialize<_i56.GradePreviewRowDto>(data['data']);
    }
    if (dataClassName == 'GradeValidationErrorDto') {
      return deserialize<_i57.GradeValidationErrorDto>(data['data']);
    }
    if (dataClassName == 'GradeWindowStatusDto') {
      return deserialize<_i58.GradeWindowStatusDto>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i59.Greeting>(data['data']);
    }
    if (dataClassName == 'IncompleteSectionDto') {
      return deserialize<_i60.IncompleteSectionDto>(data['data']);
    }
    if (dataClassName == 'LecturerDto') {
      return deserialize<_i61.LecturerDto>(data['data']);
    }
    if (dataClassName == 'LecturerGradeSummaryDto') {
      return deserialize<_i62.LecturerGradeSummaryDto>(data['data']);
    }
    if (dataClassName == 'LecturerPageDto') {
      return deserialize<_i63.LecturerPageDto>(data['data']);
    }
    if (dataClassName == 'LecturerPhaseLoadDto') {
      return deserialize<_i64.LecturerPhaseLoadDto>(data['data']);
    }
    if (dataClassName == 'LecturerSectionGradeSummaryDto') {
      return deserialize<_i65.LecturerSectionGradeSummaryDto>(data['data']);
    }
    if (dataClassName == 'LecturerStatus') {
      return deserialize<_i66.LecturerStatus>(data['data']);
    }
    if (dataClassName == 'LecturerWorkloadDto') {
      return deserialize<_i67.LecturerWorkloadDto>(data['data']);
    }
    if (dataClassName == 'OccupancyDistributionDto') {
      return deserialize<_i68.OccupancyDistributionDto>(data['data']);
    }
    if (dataClassName == 'PlannedSectionDto') {
      return deserialize<_i69.PlannedSectionDto>(data['data']);
    }
    if (dataClassName == 'RegisteredStudentDto') {
      return deserialize<_i70.RegisteredStudentDto>(data['data']);
    }
    if (dataClassName == 'RegistrationAdvisoryDto') {
      return deserialize<_i71.RegistrationAdvisoryDto>(data['data']);
    }
    if (dataClassName == 'RegistrationConditionDto') {
      return deserialize<_i72.RegistrationConditionDto>(data['data']);
    }
    if (dataClassName == 'RegistrationContextDto') {
      return deserialize<_i73.RegistrationContextDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEligibilityDto') {
      return deserialize<_i74.RegistrationEligibilityDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEvidenceDto') {
      return deserialize<_i75.RegistrationEvidenceDto>(data['data']);
    }
    if (dataClassName == 'RegistrationOrigin') {
      return deserialize<_i76.RegistrationOrigin>(data['data']);
    }
    if (dataClassName == 'RegistrationPlanCourseDto') {
      return deserialize<_i77.RegistrationPlanCourseDto>(data['data']);
    }
    if (dataClassName == 'RegistrationRecommendationDto') {
      return deserialize<_i78.RegistrationRecommendationDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionCheckDto') {
      return deserialize<_i79.RegistrationSectionCheckDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionSearchItemDto') {
      return deserialize<_i80.RegistrationSectionSearchItemDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionSearchPageDto') {
      return deserialize<_i81.RegistrationSectionSearchPageDto>(data['data']);
    }
    if (dataClassName == 'RegistrationWindowSummaryDto') {
      return deserialize<_i82.RegistrationWindowSummaryDto>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_i83.Room>(data['data']);
    }
    if (dataClassName == 'SectionGradeRowDto') {
      return deserialize<_i84.SectionGradeRowDto>(data['data']);
    }
    if (dataClassName == 'SectionGradeSheetDto') {
      return deserialize<_i85.SectionGradeSheetDto>(data['data']);
    }
    if (dataClassName == 'SectionStatusCountDto') {
      return deserialize<_i86.SectionStatusCountDto>(data['data']);
    }
    if (dataClassName == 'StudentCurriculumAssignmentDto') {
      return deserialize<_i87.StudentCurriculumAssignmentDto>(data['data']);
    }
    if (dataClassName == 'StudentEnrollmentDto') {
      return deserialize<_i88.StudentEnrollmentDto>(data['data']);
    }
    if (dataClassName == 'StudentRegistrationPlanDto') {
      return deserialize<_i89.StudentRegistrationPlanDto>(data['data']);
    }
    if (dataClassName == 'StudentTermAnalyticsDto') {
      return deserialize<_i90.StudentTermAnalyticsDto>(data['data']);
    }
    if (dataClassName == 'StudentTermResultDto') {
      return deserialize<_i91.StudentTermResultDto>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapCourse') {
      return deserialize<_i92.StudyRoadmapCourse>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapCourseReference') {
      return deserialize<_i93.StudyRoadmapCourseReference>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapElectiveGroup') {
      return deserialize<_i94.StudyRoadmapElectiveGroup>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapProgram') {
      return deserialize<_i95.StudyRoadmapProgram>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapResponse') {
      return deserialize<_i96.StudyRoadmapResponse>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapSemester') {
      return deserialize<_i97.StudyRoadmapSemester>(data['data']);
    }
    if (dataClassName == 'TermAutoAssignmentCourseRow') {
      return deserialize<_i98.TermAutoAssignmentCourseRow>(data['data']);
    }
    if (dataClassName == 'TermAutoAssignmentResult') {
      return deserialize<_i99.TermAutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'TermAutoAssignmentUnassigned') {
      return deserialize<_i100.TermAutoAssignmentUnassigned>(data['data']);
    }
    if (dataClassName == 'TermOfferingCohortDto') {
      return deserialize<_i101.TermOfferingCohortDto>(data['data']);
    }
    if (dataClassName == 'TermOfferingItemDto') {
      return deserialize<_i102.TermOfferingItemDto>(data['data']);
    }
    if (dataClassName == 'TermOfferingPhaseDto') {
      return deserialize<_i103.TermOfferingPhaseDto>(data['data']);
    }
    if (dataClassName == 'TermOfferingSuggestionDto') {
      return deserialize<_i104.TermOfferingSuggestionDto>(data['data']);
    }
    if (dataClassName == 'TermPlanIssueDto') {
      return deserialize<_i105.TermPlanIssueDto>(data['data']);
    }
    if (dataClassName == 'TermSectionDraftInput') {
      return deserialize<_i106.TermSectionDraftInput>(data['data']);
    }
    if (dataClassName == 'TermSectionPlanInput') {
      return deserialize<_i107.TermSectionPlanInput>(data['data']);
    }
    if (dataClassName == 'TermSectionPlanItem') {
      return deserialize<_i108.TermSectionPlanItem>(data['data']);
    }
    if (dataClassName == 'TermSectionPlanResult') {
      return deserialize<_i109.TermSectionPlanResult>(data['data']);
    }
    if (dataClassName == 'TimetableSlot') {
      return deserialize<_i110.TimetableSlot>(data['data']);
    }
    if (dataClassName == 'TimetableSlotDto') {
      return deserialize<_i111.TimetableSlotDto>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i126.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i127.Protocol().deserializeByClassName(data);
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
      return _i126.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i127.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

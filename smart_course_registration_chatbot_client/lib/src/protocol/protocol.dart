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
import 'academic_course_progress_dto.dart' as _i2;
import 'academic_progress_dto.dart' as _i3;
import 'academic_term.dart' as _i4;
import 'academic_term_input.dart' as _i5;
import 'account_role.dart' as _i6;
import 'account_status.dart' as _i7;
import 'admin_curriculum_dto.dart' as _i8;
import 'admin_curriculum_group_dto.dart' as _i9;
import 'admin_curriculum_item_dto.dart' as _i10;
import 'admin_curriculum_version_detail_dto.dart' as _i11;
import 'admin_curriculum_version_summary_dto.dart' as _i12;
import 'app_exception.dart' as _i13;
import 'audit_log_dto.dart' as _i14;
import 'audit_log_page_dto.dart' as _i15;
import 'auto_assignment_request.dart' as _i16;
import 'auto_assignment_result.dart' as _i17;
import 'auto_assignment_section_result.dart' as _i18;
import 'auto_assignment_student_result.dart' as _i19;
import 'chatbot_message_role.dart' as _i20;
import 'chatbot_reply_dto.dart' as _i21;
import 'course_dto.dart' as _i22;
import 'course_item_dto.dart' as _i23;
import 'course_section.dart' as _i24;
import 'course_section_dto.dart' as _i25;
import 'course_section_input.dart' as _i26;
import 'course_section_page_dto.dart' as _i27;
import 'current_user_dto.dart' as _i28;
import 'curriculum_details_dto.dart' as _i29;
import 'curriculum_draft_input.dart' as _i30;
import 'curriculum_dto.dart' as _i31;
import 'curriculum_group.dart' as _i32;
import 'curriculum_item_detail_dto.dart' as _i33;
import 'curriculum_version_dto.dart' as _i34;
import 'enrollment_source.dart' as _i35;
import 'grade_history_dto.dart' as _i36;
import 'grade_preview_dto.dart' as _i37;
import 'grade_preview_row_dto.dart' as _i38;
import 'grade_validation_error_dto.dart' as _i39;
import 'grade_window_status_dto.dart' as _i40;
import 'greetings/greeting.dart' as _i41;
import 'lecturer_status.dart' as _i42;
import 'registered_student_dto.dart' as _i43;
import 'registration_condition_dto.dart' as _i44;
import 'registration_context_dto.dart' as _i45;
import 'registration_eligibility_dto.dart' as _i46;
import 'registration_origin.dart' as _i47;
import 'registration_plan_course_dto.dart' as _i48;
import 'registration_recommendation_dto.dart' as _i49;
import 'student_curriculum_assignment_dto.dart' as _i50;
import 'student_enrollment_dto.dart' as _i51;
import 'student_registration_plan_dto.dart' as _i52;
import 'timetable_slot.dart' as _i53;
import 'timetable_slot_dto.dart' as _i54;
import 'package:smart_course_registration_chatbot_client/src/protocol/academic_term.dart'
    as _i55;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_dto.dart'
    as _i56;
import 'package:smart_course_registration_chatbot_client/src/protocol/grade_history_dto.dart'
    as _i57;
import 'package:smart_course_registration_chatbot_client/src/protocol/registered_student_dto.dart'
    as _i58;
import 'package:smart_course_registration_chatbot_client/src/protocol/course_section_dto.dart'
    as _i59;
import 'package:smart_course_registration_chatbot_client/src/protocol/admin_curriculum_dto.dart'
    as _i60;
import 'package:smart_course_registration_chatbot_client/src/protocol/student_enrollment_dto.dart'
    as _i61;
import 'package:smart_course_registration_chatbot_client/src/protocol/registration_recommendation_dto.dart'
    as _i62;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i63;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i64;
export 'academic_course_progress_dto.dart';
export 'academic_progress_dto.dart';
export 'academic_term.dart';
export 'academic_term_input.dart';
export 'account_role.dart';
export 'account_status.dart';
export 'admin_curriculum_dto.dart';
export 'admin_curriculum_group_dto.dart';
export 'admin_curriculum_item_dto.dart';
export 'admin_curriculum_version_detail_dto.dart';
export 'admin_curriculum_version_summary_dto.dart';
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
export 'enrollment_source.dart';
export 'grade_history_dto.dart';
export 'grade_preview_dto.dart';
export 'grade_preview_row_dto.dart';
export 'grade_validation_error_dto.dart';
export 'grade_window_status_dto.dart';
export 'greetings/greeting.dart';
export 'lecturer_status.dart';
export 'registered_student_dto.dart';
export 'registration_condition_dto.dart';
export 'registration_context_dto.dart';
export 'registration_eligibility_dto.dart';
export 'registration_origin.dart';
export 'registration_plan_course_dto.dart';
export 'registration_recommendation_dto.dart';
export 'student_curriculum_assignment_dto.dart';
export 'student_enrollment_dto.dart';
export 'student_registration_plan_dto.dart';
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

    if (t == _i2.AcademicCourseProgressDto) {
      return _i2.AcademicCourseProgressDto.fromJson(data) as T;
    }
    if (t == _i3.AcademicProgressDto) {
      return _i3.AcademicProgressDto.fromJson(data) as T;
    }
    if (t == _i4.AcademicTerm) {
      return _i4.AcademicTerm.fromJson(data) as T;
    }
    if (t == _i5.AcademicTermInput) {
      return _i5.AcademicTermInput.fromJson(data) as T;
    }
    if (t == _i6.AccountRole) {
      return _i6.AccountRole.fromJson(data) as T;
    }
    if (t == _i7.AccountStatus) {
      return _i7.AccountStatus.fromJson(data) as T;
    }
    if (t == _i8.AdminCurriculumDto) {
      return _i8.AdminCurriculumDto.fromJson(data) as T;
    }
    if (t == _i9.AdminCurriculumGroupDto) {
      return _i9.AdminCurriculumGroupDto.fromJson(data) as T;
    }
    if (t == _i10.AdminCurriculumItemDto) {
      return _i10.AdminCurriculumItemDto.fromJson(data) as T;
    }
    if (t == _i11.AdminCurriculumVersionDetailDto) {
      return _i11.AdminCurriculumVersionDetailDto.fromJson(data) as T;
    }
    if (t == _i12.AdminCurriculumVersionSummaryDto) {
      return _i12.AdminCurriculumVersionSummaryDto.fromJson(data) as T;
    }
    if (t == _i13.AppException) {
      return _i13.AppException.fromJson(data) as T;
    }
    if (t == _i14.AuditLogDto) {
      return _i14.AuditLogDto.fromJson(data) as T;
    }
    if (t == _i15.AuditLogPageDto) {
      return _i15.AuditLogPageDto.fromJson(data) as T;
    }
    if (t == _i16.AutoAssignmentRequest) {
      return _i16.AutoAssignmentRequest.fromJson(data) as T;
    }
    if (t == _i17.AutoAssignmentResult) {
      return _i17.AutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i18.AutoAssignmentSectionResult) {
      return _i18.AutoAssignmentSectionResult.fromJson(data) as T;
    }
    if (t == _i19.AutoAssignmentStudentResult) {
      return _i19.AutoAssignmentStudentResult.fromJson(data) as T;
    }
    if (t == _i20.ChatbotMessageRole) {
      return _i20.ChatbotMessageRole.fromJson(data) as T;
    }
    if (t == _i21.ChatbotReplyDto) {
      return _i21.ChatbotReplyDto.fromJson(data) as T;
    }
    if (t == _i22.CourseDto) {
      return _i22.CourseDto.fromJson(data) as T;
    }
    if (t == _i23.CourseItemDto) {
      return _i23.CourseItemDto.fromJson(data) as T;
    }
    if (t == _i24.CourseSection) {
      return _i24.CourseSection.fromJson(data) as T;
    }
    if (t == _i25.CourseSectionDto) {
      return _i25.CourseSectionDto.fromJson(data) as T;
    }
    if (t == _i26.CourseSectionInput) {
      return _i26.CourseSectionInput.fromJson(data) as T;
    }
    if (t == _i27.CourseSectionPageDto) {
      return _i27.CourseSectionPageDto.fromJson(data) as T;
    }
    if (t == _i28.CurrentUserDto) {
      return _i28.CurrentUserDto.fromJson(data) as T;
    }
    if (t == _i29.CurriculumDetailsDto) {
      return _i29.CurriculumDetailsDto.fromJson(data) as T;
    }
    if (t == _i30.CurriculumDraftInput) {
      return _i30.CurriculumDraftInput.fromJson(data) as T;
    }
    if (t == _i31.CurriculumDto) {
      return _i31.CurriculumDto.fromJson(data) as T;
    }
    if (t == _i32.CurriculumGroup) {
      return _i32.CurriculumGroup.fromJson(data) as T;
    }
    if (t == _i33.CurriculumItemDetailDto) {
      return _i33.CurriculumItemDetailDto.fromJson(data) as T;
    }
    if (t == _i34.CurriculumVersionDto) {
      return _i34.CurriculumVersionDto.fromJson(data) as T;
    }
    if (t == _i35.EnrollmentSource) {
      return _i35.EnrollmentSource.fromJson(data) as T;
    }
    if (t == _i36.GradeHistoryDto) {
      return _i36.GradeHistoryDto.fromJson(data) as T;
    }
    if (t == _i37.GradePreviewDto) {
      return _i37.GradePreviewDto.fromJson(data) as T;
    }
    if (t == _i38.GradePreviewRowDto) {
      return _i38.GradePreviewRowDto.fromJson(data) as T;
    }
    if (t == _i39.GradeValidationErrorDto) {
      return _i39.GradeValidationErrorDto.fromJson(data) as T;
    }
    if (t == _i40.GradeWindowStatusDto) {
      return _i40.GradeWindowStatusDto.fromJson(data) as T;
    }
    if (t == _i41.Greeting) {
      return _i41.Greeting.fromJson(data) as T;
    }
    if (t == _i42.LecturerStatus) {
      return _i42.LecturerStatus.fromJson(data) as T;
    }
    if (t == _i43.RegisteredStudentDto) {
      return _i43.RegisteredStudentDto.fromJson(data) as T;
    }
    if (t == _i44.RegistrationConditionDto) {
      return _i44.RegistrationConditionDto.fromJson(data) as T;
    }
    if (t == _i45.RegistrationContextDto) {
      return _i45.RegistrationContextDto.fromJson(data) as T;
    }
    if (t == _i46.RegistrationEligibilityDto) {
      return _i46.RegistrationEligibilityDto.fromJson(data) as T;
    }
    if (t == _i47.RegistrationOrigin) {
      return _i47.RegistrationOrigin.fromJson(data) as T;
    }
    if (t == _i48.RegistrationPlanCourseDto) {
      return _i48.RegistrationPlanCourseDto.fromJson(data) as T;
    }
    if (t == _i49.RegistrationRecommendationDto) {
      return _i49.RegistrationRecommendationDto.fromJson(data) as T;
    }
    if (t == _i50.StudentCurriculumAssignmentDto) {
      return _i50.StudentCurriculumAssignmentDto.fromJson(data) as T;
    }
    if (t == _i51.StudentEnrollmentDto) {
      return _i51.StudentEnrollmentDto.fromJson(data) as T;
    }
    if (t == _i52.StudentRegistrationPlanDto) {
      return _i52.StudentRegistrationPlanDto.fromJson(data) as T;
    }
    if (t == _i53.TimetableSlot) {
      return _i53.TimetableSlot.fromJson(data) as T;
    }
    if (t == _i54.TimetableSlotDto) {
      return _i54.TimetableSlotDto.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AcademicCourseProgressDto?>()) {
      return (data != null
              ? _i2.AcademicCourseProgressDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i3.AcademicProgressDto?>()) {
      return (data != null ? _i3.AcademicProgressDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i4.AcademicTerm?>()) {
      return (data != null ? _i4.AcademicTerm.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.AcademicTermInput?>()) {
      return (data != null ? _i5.AcademicTermInput.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.AccountRole?>()) {
      return (data != null ? _i6.AccountRole.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.AccountStatus?>()) {
      return (data != null ? _i7.AccountStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.AdminCurriculumDto?>()) {
      return (data != null ? _i8.AdminCurriculumDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.AdminCurriculumGroupDto?>()) {
      return (data != null ? _i9.AdminCurriculumGroupDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i10.AdminCurriculumItemDto?>()) {
      return (data != null ? _i10.AdminCurriculumItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i11.AdminCurriculumVersionDetailDto?>()) {
      return (data != null
              ? _i11.AdminCurriculumVersionDetailDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i12.AdminCurriculumVersionSummaryDto?>()) {
      return (data != null
              ? _i12.AdminCurriculumVersionSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i13.AppException?>()) {
      return (data != null ? _i13.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.AuditLogDto?>()) {
      return (data != null ? _i14.AuditLogDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.AuditLogPageDto?>()) {
      return (data != null ? _i15.AuditLogPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.AutoAssignmentRequest?>()) {
      return (data != null ? _i16.AutoAssignmentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i17.AutoAssignmentResult?>()) {
      return (data != null ? _i17.AutoAssignmentResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i18.AutoAssignmentSectionResult?>()) {
      return (data != null
              ? _i18.AutoAssignmentSectionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i19.AutoAssignmentStudentResult?>()) {
      return (data != null
              ? _i19.AutoAssignmentStudentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i20.ChatbotMessageRole?>()) {
      return (data != null ? _i20.ChatbotMessageRole.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i21.ChatbotReplyDto?>()) {
      return (data != null ? _i21.ChatbotReplyDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.CourseDto?>()) {
      return (data != null ? _i22.CourseDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.CourseItemDto?>()) {
      return (data != null ? _i23.CourseItemDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.CourseSection?>()) {
      return (data != null ? _i24.CourseSection.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i25.CourseSectionDto?>()) {
      return (data != null ? _i25.CourseSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.CourseSectionInput?>()) {
      return (data != null ? _i26.CourseSectionInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i27.CourseSectionPageDto?>()) {
      return (data != null ? _i27.CourseSectionPageDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i28.CurrentUserDto?>()) {
      return (data != null ? _i28.CurrentUserDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.CurriculumDetailsDto?>()) {
      return (data != null ? _i29.CurriculumDetailsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i30.CurriculumDraftInput?>()) {
      return (data != null ? _i30.CurriculumDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i31.CurriculumDto?>()) {
      return (data != null ? _i31.CurriculumDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.CurriculumGroup?>()) {
      return (data != null ? _i32.CurriculumGroup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.CurriculumItemDetailDto?>()) {
      return (data != null ? _i33.CurriculumItemDetailDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i34.CurriculumVersionDto?>()) {
      return (data != null ? _i34.CurriculumVersionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i35.EnrollmentSource?>()) {
      return (data != null ? _i35.EnrollmentSource.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.GradeHistoryDto?>()) {
      return (data != null ? _i36.GradeHistoryDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.GradePreviewDto?>()) {
      return (data != null ? _i37.GradePreviewDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.GradePreviewRowDto?>()) {
      return (data != null ? _i38.GradePreviewRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i39.GradeValidationErrorDto?>()) {
      return (data != null ? _i39.GradeValidationErrorDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i40.GradeWindowStatusDto?>()) {
      return (data != null ? _i40.GradeWindowStatusDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i41.Greeting?>()) {
      return (data != null ? _i41.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.LecturerStatus?>()) {
      return (data != null ? _i42.LecturerStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.RegisteredStudentDto?>()) {
      return (data != null ? _i43.RegisteredStudentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i44.RegistrationConditionDto?>()) {
      return (data != null
              ? _i44.RegistrationConditionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i45.RegistrationContextDto?>()) {
      return (data != null ? _i45.RegistrationContextDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i46.RegistrationEligibilityDto?>()) {
      return (data != null
              ? _i46.RegistrationEligibilityDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i47.RegistrationOrigin?>()) {
      return (data != null ? _i47.RegistrationOrigin.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i48.RegistrationPlanCourseDto?>()) {
      return (data != null
              ? _i48.RegistrationPlanCourseDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i49.RegistrationRecommendationDto?>()) {
      return (data != null
              ? _i49.RegistrationRecommendationDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i50.StudentCurriculumAssignmentDto?>()) {
      return (data != null
              ? _i50.StudentCurriculumAssignmentDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i51.StudentEnrollmentDto?>()) {
      return (data != null ? _i51.StudentEnrollmentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i52.StudentRegistrationPlanDto?>()) {
      return (data != null
              ? _i52.StudentRegistrationPlanDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i53.TimetableSlot?>()) {
      return (data != null ? _i53.TimetableSlot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i54.TimetableSlotDto?>()) {
      return (data != null ? _i54.TimetableSlotDto.fromJson(data) : null) as T;
    }
    if (t == List<_i2.AcademicCourseProgressDto>) {
      return (data as List)
              .map((e) => deserialize<_i2.AcademicCourseProgressDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i12.AdminCurriculumVersionSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i12.AdminCurriculumVersionSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i9.AdminCurriculumGroupDto>) {
      return (data as List)
              .map((e) => deserialize<_i9.AdminCurriculumGroupDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i10.AdminCurriculumItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i10.AdminCurriculumItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i14.AuditLogDto>) {
      return (data as List)
              .map((e) => deserialize<_i14.AuditLogDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i18.AutoAssignmentSectionResult>) {
      return (data as List)
              .map((e) => deserialize<_i18.AutoAssignmentSectionResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i19.AutoAssignmentStudentResult>) {
      return (data as List)
              .map((e) => deserialize<_i19.AutoAssignmentStudentResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i54.TimetableSlotDto>) {
      return (data as List)
              .map((e) => deserialize<_i54.TimetableSlotDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i25.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i25.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i33.CurriculumItemDetailDto>) {
      return (data as List)
              .map((e) => deserialize<_i33.CurriculumItemDetailDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i38.GradePreviewRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i38.GradePreviewRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i39.GradeValidationErrorDto>) {
      return (data as List)
              .map((e) => deserialize<_i39.GradeValidationErrorDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i44.RegistrationConditionDto>) {
      return (data as List)
              .map((e) => deserialize<_i44.RegistrationConditionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i48.RegistrationPlanCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i48.RegistrationPlanCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i55.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i55.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i56.CourseDto>) {
      return (data as List).map((e) => deserialize<_i56.CourseDto>(e)).toList()
          as T;
    }
    if (t == List<_i57.GradeHistoryDto>) {
      return (data as List)
              .map((e) => deserialize<_i57.GradeHistoryDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i58.RegisteredStudentDto>) {
      return (data as List)
              .map((e) => deserialize<_i58.RegisteredStudentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i59.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i59.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i60.AdminCurriculumDto>) {
      return (data as List)
              .map((e) => deserialize<_i60.AdminCurriculumDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i61.StudentEnrollmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i61.StudentEnrollmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i62.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i62.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    try {
      return _i63.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i64.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AcademicCourseProgressDto => 'AcademicCourseProgressDto',
      _i3.AcademicProgressDto => 'AcademicProgressDto',
      _i4.AcademicTerm => 'AcademicTerm',
      _i5.AcademicTermInput => 'AcademicTermInput',
      _i6.AccountRole => 'AccountRole',
      _i7.AccountStatus => 'AccountStatus',
      _i8.AdminCurriculumDto => 'AdminCurriculumDto',
      _i9.AdminCurriculumGroupDto => 'AdminCurriculumGroupDto',
      _i10.AdminCurriculumItemDto => 'AdminCurriculumItemDto',
      _i11.AdminCurriculumVersionDetailDto => 'AdminCurriculumVersionDetailDto',
      _i12.AdminCurriculumVersionSummaryDto =>
        'AdminCurriculumVersionSummaryDto',
      _i13.AppException => 'AppException',
      _i14.AuditLogDto => 'AuditLogDto',
      _i15.AuditLogPageDto => 'AuditLogPageDto',
      _i16.AutoAssignmentRequest => 'AutoAssignmentRequest',
      _i17.AutoAssignmentResult => 'AutoAssignmentResult',
      _i18.AutoAssignmentSectionResult => 'AutoAssignmentSectionResult',
      _i19.AutoAssignmentStudentResult => 'AutoAssignmentStudentResult',
      _i20.ChatbotMessageRole => 'ChatbotMessageRole',
      _i21.ChatbotReplyDto => 'ChatbotReplyDto',
      _i22.CourseDto => 'CourseDto',
      _i23.CourseItemDto => 'CourseItemDto',
      _i24.CourseSection => 'CourseSection',
      _i25.CourseSectionDto => 'CourseSectionDto',
      _i26.CourseSectionInput => 'CourseSectionInput',
      _i27.CourseSectionPageDto => 'CourseSectionPageDto',
      _i28.CurrentUserDto => 'CurrentUserDto',
      _i29.CurriculumDetailsDto => 'CurriculumDetailsDto',
      _i30.CurriculumDraftInput => 'CurriculumDraftInput',
      _i31.CurriculumDto => 'CurriculumDto',
      _i32.CurriculumGroup => 'CurriculumGroup',
      _i33.CurriculumItemDetailDto => 'CurriculumItemDetailDto',
      _i34.CurriculumVersionDto => 'CurriculumVersionDto',
      _i35.EnrollmentSource => 'EnrollmentSource',
      _i36.GradeHistoryDto => 'GradeHistoryDto',
      _i37.GradePreviewDto => 'GradePreviewDto',
      _i38.GradePreviewRowDto => 'GradePreviewRowDto',
      _i39.GradeValidationErrorDto => 'GradeValidationErrorDto',
      _i40.GradeWindowStatusDto => 'GradeWindowStatusDto',
      _i41.Greeting => 'Greeting',
      _i42.LecturerStatus => 'LecturerStatus',
      _i43.RegisteredStudentDto => 'RegisteredStudentDto',
      _i44.RegistrationConditionDto => 'RegistrationConditionDto',
      _i45.RegistrationContextDto => 'RegistrationContextDto',
      _i46.RegistrationEligibilityDto => 'RegistrationEligibilityDto',
      _i47.RegistrationOrigin => 'RegistrationOrigin',
      _i48.RegistrationPlanCourseDto => 'RegistrationPlanCourseDto',
      _i49.RegistrationRecommendationDto => 'RegistrationRecommendationDto',
      _i50.StudentCurriculumAssignmentDto => 'StudentCurriculumAssignmentDto',
      _i51.StudentEnrollmentDto => 'StudentEnrollmentDto',
      _i52.StudentRegistrationPlanDto => 'StudentRegistrationPlanDto',
      _i53.TimetableSlot => 'TimetableSlot',
      _i54.TimetableSlotDto => 'TimetableSlotDto',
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
      case _i2.AcademicCourseProgressDto():
        return 'AcademicCourseProgressDto';
      case _i3.AcademicProgressDto():
        return 'AcademicProgressDto';
      case _i4.AcademicTerm():
        return 'AcademicTerm';
      case _i5.AcademicTermInput():
        return 'AcademicTermInput';
      case _i6.AccountRole():
        return 'AccountRole';
      case _i7.AccountStatus():
        return 'AccountStatus';
      case _i8.AdminCurriculumDto():
        return 'AdminCurriculumDto';
      case _i9.AdminCurriculumGroupDto():
        return 'AdminCurriculumGroupDto';
      case _i10.AdminCurriculumItemDto():
        return 'AdminCurriculumItemDto';
      case _i11.AdminCurriculumVersionDetailDto():
        return 'AdminCurriculumVersionDetailDto';
      case _i12.AdminCurriculumVersionSummaryDto():
        return 'AdminCurriculumVersionSummaryDto';
      case _i13.AppException():
        return 'AppException';
      case _i14.AuditLogDto():
        return 'AuditLogDto';
      case _i15.AuditLogPageDto():
        return 'AuditLogPageDto';
      case _i16.AutoAssignmentRequest():
        return 'AutoAssignmentRequest';
      case _i17.AutoAssignmentResult():
        return 'AutoAssignmentResult';
      case _i18.AutoAssignmentSectionResult():
        return 'AutoAssignmentSectionResult';
      case _i19.AutoAssignmentStudentResult():
        return 'AutoAssignmentStudentResult';
      case _i20.ChatbotMessageRole():
        return 'ChatbotMessageRole';
      case _i21.ChatbotReplyDto():
        return 'ChatbotReplyDto';
      case _i22.CourseDto():
        return 'CourseDto';
      case _i23.CourseItemDto():
        return 'CourseItemDto';
      case _i24.CourseSection():
        return 'CourseSection';
      case _i25.CourseSectionDto():
        return 'CourseSectionDto';
      case _i26.CourseSectionInput():
        return 'CourseSectionInput';
      case _i27.CourseSectionPageDto():
        return 'CourseSectionPageDto';
      case _i28.CurrentUserDto():
        return 'CurrentUserDto';
      case _i29.CurriculumDetailsDto():
        return 'CurriculumDetailsDto';
      case _i30.CurriculumDraftInput():
        return 'CurriculumDraftInput';
      case _i31.CurriculumDto():
        return 'CurriculumDto';
      case _i32.CurriculumGroup():
        return 'CurriculumGroup';
      case _i33.CurriculumItemDetailDto():
        return 'CurriculumItemDetailDto';
      case _i34.CurriculumVersionDto():
        return 'CurriculumVersionDto';
      case _i35.EnrollmentSource():
        return 'EnrollmentSource';
      case _i36.GradeHistoryDto():
        return 'GradeHistoryDto';
      case _i37.GradePreviewDto():
        return 'GradePreviewDto';
      case _i38.GradePreviewRowDto():
        return 'GradePreviewRowDto';
      case _i39.GradeValidationErrorDto():
        return 'GradeValidationErrorDto';
      case _i40.GradeWindowStatusDto():
        return 'GradeWindowStatusDto';
      case _i41.Greeting():
        return 'Greeting';
      case _i42.LecturerStatus():
        return 'LecturerStatus';
      case _i43.RegisteredStudentDto():
        return 'RegisteredStudentDto';
      case _i44.RegistrationConditionDto():
        return 'RegistrationConditionDto';
      case _i45.RegistrationContextDto():
        return 'RegistrationContextDto';
      case _i46.RegistrationEligibilityDto():
        return 'RegistrationEligibilityDto';
      case _i47.RegistrationOrigin():
        return 'RegistrationOrigin';
      case _i48.RegistrationPlanCourseDto():
        return 'RegistrationPlanCourseDto';
      case _i49.RegistrationRecommendationDto():
        return 'RegistrationRecommendationDto';
      case _i50.StudentCurriculumAssignmentDto():
        return 'StudentCurriculumAssignmentDto';
      case _i51.StudentEnrollmentDto():
        return 'StudentEnrollmentDto';
      case _i52.StudentRegistrationPlanDto():
        return 'StudentRegistrationPlanDto';
      case _i53.TimetableSlot():
        return 'TimetableSlot';
      case _i54.TimetableSlotDto():
        return 'TimetableSlotDto';
    }
    className = _i63.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i64.Protocol().getClassNameForObject(data);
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
    if (dataClassName == 'AcademicCourseProgressDto') {
      return deserialize<_i2.AcademicCourseProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicProgressDto') {
      return deserialize<_i3.AcademicProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicTerm') {
      return deserialize<_i4.AcademicTerm>(data['data']);
    }
    if (dataClassName == 'AcademicTermInput') {
      return deserialize<_i5.AcademicTermInput>(data['data']);
    }
    if (dataClassName == 'AccountRole') {
      return deserialize<_i6.AccountRole>(data['data']);
    }
    if (dataClassName == 'AccountStatus') {
      return deserialize<_i7.AccountStatus>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumDto') {
      return deserialize<_i8.AdminCurriculumDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumGroupDto') {
      return deserialize<_i9.AdminCurriculumGroupDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumItemDto') {
      return deserialize<_i10.AdminCurriculumItemDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionDetailDto') {
      return deserialize<_i11.AdminCurriculumVersionDetailDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionSummaryDto') {
      return deserialize<_i12.AdminCurriculumVersionSummaryDto>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i13.AppException>(data['data']);
    }
    if (dataClassName == 'AuditLogDto') {
      return deserialize<_i14.AuditLogDto>(data['data']);
    }
    if (dataClassName == 'AuditLogPageDto') {
      return deserialize<_i15.AuditLogPageDto>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentRequest') {
      return deserialize<_i16.AutoAssignmentRequest>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentResult') {
      return deserialize<_i17.AutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSectionResult') {
      return deserialize<_i18.AutoAssignmentSectionResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentStudentResult') {
      return deserialize<_i19.AutoAssignmentStudentResult>(data['data']);
    }
    if (dataClassName == 'ChatbotMessageRole') {
      return deserialize<_i20.ChatbotMessageRole>(data['data']);
    }
    if (dataClassName == 'ChatbotReplyDto') {
      return deserialize<_i21.ChatbotReplyDto>(data['data']);
    }
    if (dataClassName == 'CourseDto') {
      return deserialize<_i22.CourseDto>(data['data']);
    }
    if (dataClassName == 'CourseItemDto') {
      return deserialize<_i23.CourseItemDto>(data['data']);
    }
    if (dataClassName == 'CourseSection') {
      return deserialize<_i24.CourseSection>(data['data']);
    }
    if (dataClassName == 'CourseSectionDto') {
      return deserialize<_i25.CourseSectionDto>(data['data']);
    }
    if (dataClassName == 'CourseSectionInput') {
      return deserialize<_i26.CourseSectionInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionPageDto') {
      return deserialize<_i27.CourseSectionPageDto>(data['data']);
    }
    if (dataClassName == 'CurrentUserDto') {
      return deserialize<_i28.CurrentUserDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDetailsDto') {
      return deserialize<_i29.CurriculumDetailsDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDraftInput') {
      return deserialize<_i30.CurriculumDraftInput>(data['data']);
    }
    if (dataClassName == 'CurriculumDto') {
      return deserialize<_i31.CurriculumDto>(data['data']);
    }
    if (dataClassName == 'CurriculumGroup') {
      return deserialize<_i32.CurriculumGroup>(data['data']);
    }
    if (dataClassName == 'CurriculumItemDetailDto') {
      return deserialize<_i33.CurriculumItemDetailDto>(data['data']);
    }
    if (dataClassName == 'CurriculumVersionDto') {
      return deserialize<_i34.CurriculumVersionDto>(data['data']);
    }
    if (dataClassName == 'EnrollmentSource') {
      return deserialize<_i35.EnrollmentSource>(data['data']);
    }
    if (dataClassName == 'GradeHistoryDto') {
      return deserialize<_i36.GradeHistoryDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewDto') {
      return deserialize<_i37.GradePreviewDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewRowDto') {
      return deserialize<_i38.GradePreviewRowDto>(data['data']);
    }
    if (dataClassName == 'GradeValidationErrorDto') {
      return deserialize<_i39.GradeValidationErrorDto>(data['data']);
    }
    if (dataClassName == 'GradeWindowStatusDto') {
      return deserialize<_i40.GradeWindowStatusDto>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i41.Greeting>(data['data']);
    }
    if (dataClassName == 'LecturerStatus') {
      return deserialize<_i42.LecturerStatus>(data['data']);
    }
    if (dataClassName == 'RegisteredStudentDto') {
      return deserialize<_i43.RegisteredStudentDto>(data['data']);
    }
    if (dataClassName == 'RegistrationConditionDto') {
      return deserialize<_i44.RegistrationConditionDto>(data['data']);
    }
    if (dataClassName == 'RegistrationContextDto') {
      return deserialize<_i45.RegistrationContextDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEligibilityDto') {
      return deserialize<_i46.RegistrationEligibilityDto>(data['data']);
    }
    if (dataClassName == 'RegistrationOrigin') {
      return deserialize<_i47.RegistrationOrigin>(data['data']);
    }
    if (dataClassName == 'RegistrationPlanCourseDto') {
      return deserialize<_i48.RegistrationPlanCourseDto>(data['data']);
    }
    if (dataClassName == 'RegistrationRecommendationDto') {
      return deserialize<_i49.RegistrationRecommendationDto>(data['data']);
    }
    if (dataClassName == 'StudentCurriculumAssignmentDto') {
      return deserialize<_i50.StudentCurriculumAssignmentDto>(data['data']);
    }
    if (dataClassName == 'StudentEnrollmentDto') {
      return deserialize<_i51.StudentEnrollmentDto>(data['data']);
    }
    if (dataClassName == 'StudentRegistrationPlanDto') {
      return deserialize<_i52.StudentRegistrationPlanDto>(data['data']);
    }
    if (dataClassName == 'TimetableSlot') {
      return deserialize<_i53.TimetableSlot>(data['data']);
    }
    if (dataClassName == 'TimetableSlotDto') {
      return deserialize<_i54.TimetableSlotDto>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i63.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i64.Protocol().deserializeByClassName(data);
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
      return _i63.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i64.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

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

import 'package:serverpod/serverpod.dart' as _i1;
import 'package:serverpod/protocol.dart' as _i2;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i3;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i4;
import 'academic_course_attempt_dto.dart' as _i5;
import 'academic_course_progress_dto.dart' as _i6;
import 'academic_progress_dto.dart' as _i7;
import 'academic_term.dart' as _i8;
import 'academic_term_course.dart' as _i9;
import 'academic_term_course_dto.dart' as _i10;
import 'academic_term_input.dart' as _i11;
import 'academic_term_summary_dto.dart' as _i12;
import 'academic_year_summary_dto.dart' as _i13;
import 'account_role.dart' as _i14;
import 'account_status.dart' as _i15;
import 'admin_curriculum_dto.dart' as _i16;
import 'admin_curriculum_group_dto.dart' as _i17;
import 'admin_curriculum_item_dto.dart' as _i18;
import 'admin_curriculum_version_detail_dto.dart' as _i19;
import 'admin_curriculum_version_summary_dto.dart' as _i20;
import 'admin_dashboard_academic_summary_dto.dart' as _i21;
import 'admin_dashboard_account_summary_dto.dart' as _i22;
import 'admin_dashboard_summary_dto.dart' as _i23;
import 'admin_dashboard_term_summary_dto.dart' as _i24;
import 'app_exception.dart' as _i25;
import 'audit_log.dart' as _i26;
import 'audit_log_dto.dart' as _i27;
import 'audit_log_page_dto.dart' as _i28;
import 'auto_assignment_request.dart' as _i29;
import 'auto_assignment_result.dart' as _i30;
import 'auto_assignment_section_result.dart' as _i31;
import 'auto_assignment_skipped_section.dart' as _i32;
import 'auto_assignment_student_result.dart' as _i33;
import 'bulk_status_result.dart' as _i34;
import 'bulk_status_skipped.dart' as _i35;
import 'busy_lecturer_dto.dart' as _i36;
import 'chatbot_conversation.dart' as _i37;
import 'chatbot_message.dart' as _i38;
import 'chatbot_message_role.dart' as _i39;
import 'chatbot_reply_dto.dart' as _i40;
import 'chatbot_request.dart' as _i41;
import 'course.dart' as _i42;
import 'course_department.dart' as _i43;
import 'course_dto.dart' as _i44;
import 'course_item_dto.dart' as _i45;
import 'course_section.dart' as _i46;
import 'course_section_batch_input.dart' as _i47;
import 'course_section_dto.dart' as _i48;
import 'course_section_input.dart' as _i49;
import 'course_section_page_dto.dart' as _i50;
import 'current_user_dto.dart' as _i51;
import 'curriculum.dart' as _i52;
import 'curriculum_course_relation.dart' as _i53;
import 'curriculum_details_dto.dart' as _i54;
import 'curriculum_draft_input.dart' as _i55;
import 'curriculum_dto.dart' as _i56;
import 'curriculum_group.dart' as _i57;
import 'curriculum_item.dart' as _i58;
import 'curriculum_item_detail_dto.dart' as _i59;
import 'curriculum_item_membership.dart' as _i60;
import 'curriculum_plan_slot.dart' as _i61;
import 'curriculum_semester.dart' as _i62;
import 'curriculum_version.dart' as _i63;
import 'curriculum_version_dto.dart' as _i64;
import 'department.dart' as _i65;
import 'department_dto.dart' as _i66;
import 'draft_lecturer_option_dto.dart' as _i67;
import 'draft_lecturer_options_dto.dart' as _i68;
import 'eligible_lecturer_dto.dart' as _i69;
import 'enrollment.dart' as _i70;
import 'enrollment_source.dart' as _i71;
import 'faculty.dart' as _i72;
import 'grade_draft_input.dart' as _i73;
import 'grade_entry_event.dart' as _i74;
import 'grade_history_dto.dart' as _i75;
import 'grade_preview_dto.dart' as _i76;
import 'grade_preview_row_dto.dart' as _i77;
import 'grade_validation_error_dto.dart' as _i78;
import 'grade_window_status_dto.dart' as _i79;
import 'greetings/greeting.dart' as _i80;
import 'incomplete_section_dto.dart' as _i81;
import 'lecturer.dart' as _i82;
import 'lecturer_dto.dart' as _i83;
import 'lecturer_grade_summary_dto.dart' as _i84;
import 'lecturer_page_dto.dart' as _i85;
import 'lecturer_phase_load_dto.dart' as _i86;
import 'lecturer_section_grade_summary_dto.dart' as _i87;
import 'lecturer_status.dart' as _i88;
import 'lecturer_workload_dto.dart' as _i89;
import 'occupancy_distribution_dto.dart' as _i90;
import 'planned_section_dto.dart' as _i91;
import 'prerequisite.dart' as _i92;
import 'registered_student_dto.dart' as _i93;
import 'registration_advisory_dto.dart' as _i94;
import 'registration_condition_dto.dart' as _i95;
import 'registration_context_dto.dart' as _i96;
import 'registration_eligibility_dto.dart' as _i97;
import 'registration_evidence_dto.dart' as _i98;
import 'registration_origin.dart' as _i99;
import 'registration_plan_course_dto.dart' as _i100;
import 'registration_recommendation_dto.dart' as _i101;
import 'registration_section_check_dto.dart' as _i102;
import 'registration_section_search_item_dto.dart' as _i103;
import 'registration_section_search_page_dto.dart' as _i104;
import 'registration_window_summary_dto.dart' as _i105;
import 'room.dart' as _i106;
import 'section_grade_row_dto.dart' as _i107;
import 'section_grade_sheet_dto.dart' as _i108;
import 'section_status_count_dto.dart' as _i109;
import 'specialization.dart' as _i110;
import 'student.dart' as _i111;
import 'student_curriculum_assignment_dto.dart' as _i112;
import 'student_enrollment_dto.dart' as _i113;
import 'student_registration_plan_dto.dart' as _i114;
import 'student_term_analytics_dto.dart' as _i115;
import 'student_term_result_dto.dart' as _i116;
import 'study_roadmap_course.dart' as _i117;
import 'study_roadmap_course_reference.dart' as _i118;
import 'study_roadmap_elective_group.dart' as _i119;
import 'study_roadmap_program.dart' as _i120;
import 'study_roadmap_response.dart' as _i121;
import 'study_roadmap_semester.dart' as _i122;
import 'term_auto_assignment_course_row.dart' as _i123;
import 'term_auto_assignment_result.dart' as _i124;
import 'term_auto_assignment_unassigned.dart' as _i125;
import 'term_offering_cohort_dto.dart' as _i126;
import 'term_offering_item_dto.dart' as _i127;
import 'term_offering_phase_dto.dart' as _i128;
import 'term_offering_suggestion_dto.dart' as _i129;
import 'term_plan_issue_dto.dart' as _i130;
import 'term_section_draft_input.dart' as _i131;
import 'term_section_plan_input.dart' as _i132;
import 'term_section_plan_item.dart' as _i133;
import 'term_section_plan_result.dart' as _i134;
import 'timetable_slot.dart' as _i135;
import 'timetable_slot_dto.dart' as _i136;
import 'user_account.dart' as _i137;
import 'package:smart_course_registration_chatbot_server/src/generated/academic_term_course_dto.dart'
    as _i138;
import 'package:smart_course_registration_chatbot_server/src/generated/academic_term.dart'
    as _i139;
import 'package:smart_course_registration_chatbot_server/src/generated/course_dto.dart'
    as _i140;
import 'package:smart_course_registration_chatbot_server/src/generated/grade_window_status_dto.dart'
    as _i141;
import 'package:smart_course_registration_chatbot_server/src/generated/grade_history_dto.dart'
    as _i142;
import 'package:smart_course_registration_chatbot_server/src/generated/grade_draft_input.dart'
    as _i143;
import 'package:smart_course_registration_chatbot_server/src/generated/registered_student_dto.dart'
    as _i144;
import 'package:smart_course_registration_chatbot_server/src/generated/course_section_dto.dart'
    as _i145;
import 'package:smart_course_registration_chatbot_server/src/generated/room.dart'
    as _i146;
import 'package:smart_course_registration_chatbot_server/src/generated/admin_curriculum_dto.dart'
    as _i147;
import 'package:smart_course_registration_chatbot_server/src/generated/department_dto.dart'
    as _i148;
import 'package:smart_course_registration_chatbot_server/src/generated/eligible_lecturer_dto.dart'
    as _i149;
import 'package:smart_course_registration_chatbot_server/src/generated/student_enrollment_dto.dart'
    as _i150;
import 'package:smart_course_registration_chatbot_server/src/generated/registration_recommendation_dto.dart'
    as _i151;
export 'academic_course_attempt_dto.dart';
export 'academic_course_progress_dto.dart';
export 'academic_progress_dto.dart';
export 'academic_term.dart';
export 'academic_term_course.dart';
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
export 'audit_log.dart';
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
export 'chatbot_conversation.dart';
export 'chatbot_message.dart';
export 'chatbot_message_role.dart';
export 'chatbot_reply_dto.dart';
export 'chatbot_request.dart';
export 'course.dart';
export 'course_department.dart';
export 'course_dto.dart';
export 'course_item_dto.dart';
export 'course_section.dart';
export 'course_section_batch_input.dart';
export 'course_section_dto.dart';
export 'course_section_input.dart';
export 'course_section_page_dto.dart';
export 'current_user_dto.dart';
export 'curriculum.dart';
export 'curriculum_course_relation.dart';
export 'curriculum_details_dto.dart';
export 'curriculum_draft_input.dart';
export 'curriculum_dto.dart';
export 'curriculum_group.dart';
export 'curriculum_item.dart';
export 'curriculum_item_detail_dto.dart';
export 'curriculum_item_membership.dart';
export 'curriculum_plan_slot.dart';
export 'curriculum_semester.dart';
export 'curriculum_version.dart';
export 'curriculum_version_dto.dart';
export 'department.dart';
export 'department_dto.dart';
export 'draft_lecturer_option_dto.dart';
export 'draft_lecturer_options_dto.dart';
export 'eligible_lecturer_dto.dart';
export 'enrollment.dart';
export 'enrollment_source.dart';
export 'faculty.dart';
export 'grade_draft_input.dart';
export 'grade_entry_event.dart';
export 'grade_history_dto.dart';
export 'grade_preview_dto.dart';
export 'grade_preview_row_dto.dart';
export 'grade_validation_error_dto.dart';
export 'grade_window_status_dto.dart';
export 'greetings/greeting.dart';
export 'incomplete_section_dto.dart';
export 'lecturer.dart';
export 'lecturer_dto.dart';
export 'lecturer_grade_summary_dto.dart';
export 'lecturer_page_dto.dart';
export 'lecturer_phase_load_dto.dart';
export 'lecturer_section_grade_summary_dto.dart';
export 'lecturer_status.dart';
export 'lecturer_workload_dto.dart';
export 'occupancy_distribution_dto.dart';
export 'planned_section_dto.dart';
export 'prerequisite.dart';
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
export 'specialization.dart';
export 'student.dart';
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
export 'user_account.dart';

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
    _i2.TableDefinition(
      name: 'app_academic_term',
      dartName: 'AcademicTerm',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_academic_term_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'academicYear',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'termName',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'maxCreditsPerTerm',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _i2.ColumnDefinition(
          name: 'startAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'endAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'phase1StartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'phase1EndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'phase2StartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'phase2EndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'round1SeniorStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'round1JuniorStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'round1EndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'round2SeniorStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'round2JuniorStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'round2EndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'autoAssignmentConfirmedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_academic_term_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'academic_term_year_name_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'academicYear',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'termName',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_academic_term_course',
      dartName: 'AcademicTermCourse',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault:
              'nextval(\'app_academic_term_course_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'termId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'courseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_academic_term_course_fk_0',
          columns: ['termId'],
          referenceTable: 'app_academic_term',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_academic_term_course_fk_1',
          columns: ['courseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_academic_term_course_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'academic_term_course_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'termId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'academic_term_course_course_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_audit_log',
      dartName: 'AuditLog',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_audit_log_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'actorUserAccountId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'targetUserAccountId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'action',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'details',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_audit_log_fk_0',
          columns: ['actorUserAccountId'],
          referenceTable: 'app_user_account',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_audit_log_fk_1',
          columns: ['targetUserAccountId'],
          referenceTable: 'app_user_account',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_audit_log_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_chatbot_conversation',
      dartName: 'ChatbotConversation',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault:
              'nextval(\'app_chatbot_conversation_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'studentId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'title',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'updatedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_chatbot_conversation_fk_0',
          columns: ['studentId'],
          referenceTable: 'app_student',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_chatbot_conversation_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'chatbot_conversation_student_updated_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'studentId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'updatedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_chatbot_message',
      dartName: 'ChatbotMessage',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_chatbot_message_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'conversationId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'role',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ChatbotMessageRole',
        ),
        _i2.ColumnDefinition(
          name: 'content',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_chatbot_message_fk_0',
          columns: ['conversationId'],
          referenceTable: 'app_chatbot_conversation',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_chatbot_message_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'chatbot_message_conversation_created_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'conversationId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_chatbot_request',
      dartName: 'ChatbotRequest',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_chatbot_request_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'studentId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'conversationId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'clientRequestId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'requestedConversationId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'question',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'answer',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_chatbot_request_fk_0',
          columns: ['studentId'],
          referenceTable: 'app_student',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_chatbot_request_fk_1',
          columns: ['conversationId'],
          referenceTable: 'app_chatbot_conversation',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_chatbot_request_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'chatbot_request_student_request_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'studentId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'clientRequestId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_course',
      dartName: 'Course',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_course_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'code',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'credits',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'description',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'isActive',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _i2.ColumnDefinition(
          name: 'onlineAllowed',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_course_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_course_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_course_department',
      dartName: 'CourseDepartment',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_course_department_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'courseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'departmentId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_course_department_fk_0',
          columns: ['courseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_course_department_fk_1',
          columns: ['departmentId'],
          referenceTable: 'app_department',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_course_department_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_course_department_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'departmentId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_course_department_department_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'departmentId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_course_section',
      dartName: 'CourseSection',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_course_section_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'courseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'termId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'teachingPhase',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'lecturerId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'sectionCode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'capacity',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'minimumEnrollment',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'reservedSeats',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _i2.ColumnDefinition(
          name: 'deliveryMode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'ONSITE\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'cancelReason',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'updatedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeEntryStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeEntryEndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeExtensionRequestedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeExtensionActivatedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeExtensionEndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeReopenStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeReopenEndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeFileUploadedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeLockedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_course_section_fk_0',
          columns: ['courseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_course_section_fk_1',
          columns: ['termId'],
          referenceTable: 'app_academic_term',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_course_section_fk_2',
          columns: ['lecturerId'],
          referenceTable: 'app_lecturer',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_course_section_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'course_section_term_code_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'termId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'sectionCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'course_section_course_term_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'termId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'course_section_lecturer_term_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'lecturerId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'termId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum',
      dartName: 'Curriculum',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_curriculum_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'code',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'majorCode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'majorName',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'facultyId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'trainingType',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_fk_0',
          columns: ['facultyId'],
          referenceTable: 'app_faculty',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_curriculum_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum_course_relation',
      dartName: 'CurriculumCourseRelation',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault:
              'nextval(\'app_curriculum_course_relation_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'courseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'relatedCourseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'relationType',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'displayOrder',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'sourcePage',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_course_relation_fk_0',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_course_relation_fk_1',
          columns: ['courseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_course_relation_fk_2',
          columns: ['relatedCourseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_course_relation_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'curriculum_course_relation_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'relatedCourseId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'relationType',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum_group',
      dartName: 'CurriculumGroup',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_curriculum_group_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'groupCode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'groupName',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'groupOrder',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'parentGroupId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'groupType',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'REQUIRED\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'requiredCredits',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'minCourses',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'selectionNote',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'specializationId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_group_fk_0',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_group_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'curriculum_group_version_code_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'groupCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'curriculum_group_version_order_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'groupOrder',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum_item',
      dartName: 'CurriculumItem',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_curriculum_item_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'courseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'semester',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'isRequired',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _i2.ColumnDefinition(
          name: 'groupId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'itemOrder',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'credits',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'theoryCredits',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'practiceCredits',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'theoryPeriods',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'practicePeriods',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'countsTowardDegree',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _i2.ColumnDefinition(
          name: 'teachingPhase',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'isScheduled',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _i2.ColumnDefinition(
          name: 'courseName',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_item_fk_0',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_item_fk_1',
          columns: ['courseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_item_fk_2',
          columns: ['groupId'],
          referenceTable: 'app_curriculum_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_item_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_curriculum_item_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum_item_membership',
      dartName: 'CurriculumItemMembership',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault:
              'nextval(\'app_curriculum_item_membership_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumItemId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'groupId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_item_membership_fk_0',
          columns: ['curriculumItemId'],
          referenceTable: 'app_curriculum_item',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_item_membership_fk_1',
          columns: ['groupId'],
          referenceTable: 'app_curriculum_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_item_membership_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_curriculum_item_membership_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumItemId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'groupId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_curriculum_item_membership_group_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'groupId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum_plan_slot',
      dartName: 'CurriculumPlanSlot',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault:
              'nextval(\'app_curriculum_plan_slot_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'semester',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'teachingPhase',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'label',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'credits',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'groupId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'specializationId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'slotOrder',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'slotType',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'courseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_plan_slot_fk_0',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_plan_slot_fk_1',
          columns: ['groupId'],
          referenceTable: 'app_curriculum_group',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_plan_slot_fk_2',
          columns: ['specializationId'],
          referenceTable: 'app_specialization',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.setNull,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_plan_slot_fk_3',
          columns: ['courseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_plan_slot_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_curriculum_plan_slot_version_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'semester',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum_semester',
      dartName: 'CurriculumSemester',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault:
              'nextval(\'app_curriculum_semester_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'semesterNumber',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'semesterCode',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'semesterTitle',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_semester_fk_0',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_semester_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'curriculum_semester_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'semesterNumber',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_curriculum_version',
      dartName: 'CurriculumVersion',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_curriculum_version_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'versionCode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'effectiveYear',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'totalCreditsRequired',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'revision',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '1',
        ),
        _i2.ColumnDefinition(
          name: 'publishedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'admissionYearFrom',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'admissionYearTo',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'sourceFile',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'specializationStartSemester',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_curriculum_version_fk_0',
          columns: ['curriculumId'],
          referenceTable: 'app_curriculum',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_curriculum_version_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_curriculum_version_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'versionCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_curriculum_version_lookup_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'status',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'effectiveYear',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_department',
      dartName: 'Department',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_department_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'code',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'facultyId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_department_fk_0',
          columns: ['facultyId'],
          referenceTable: 'app_faculty',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_department_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_department_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_enrollment',
      dartName: 'Enrollment',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_enrollment_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'studentId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'sectionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'enrollmentType',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'registrationOrigin',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:RegistrationOrigin',
        ),
        _i2.ColumnDefinition(
          name: 'source',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:EnrollmentSource',
          columnDefault: '\'selfRegistered\'::text',
        ),
        _i2.ColumnDefinition(
          name: 'registeredAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'cancelledAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'submittedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'score',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'processScore',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'finalExamScore',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'draftProcessScore',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'draftFinalExamScore',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'draftScore',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeStatus',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'resultStatus',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'publishedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'enteredByLecturerId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_enrollment_fk_0',
          columns: ['studentId'],
          referenceTable: 'app_student',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_enrollment_fk_1',
          columns: ['sectionId'],
          referenceTable: 'app_course_section',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_enrollment_fk_2',
          columns: ['enteredByLecturerId'],
          referenceTable: 'app_lecturer',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_enrollment_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'enrollment_student_status_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'studentId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'enrollment_section_status_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'sectionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'enrollment_student_section_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'studentId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'sectionId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'enrollment_student_grade_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'studentId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'gradeStatus',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'publishedAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_faculty',
      dartName: 'Faculty',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_faculty_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'code',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_faculty_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_faculty_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_grade_entry_event',
      dartName: 'GradeEntryEvent',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_grade_entry_event_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'sectionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'actorUserAccountId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'action',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'details',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_grade_entry_event_fk_0',
          columns: ['sectionId'],
          referenceTable: 'app_course_section',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_grade_entry_event_fk_1',
          columns: ['actorUserAccountId'],
          referenceTable: 'app_user_account',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_grade_entry_event_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'grade_entry_event_section_time_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'sectionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_lecturer',
      dartName: 'Lecturer',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_lecturer_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'userAccountId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'lecturerCode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'teachingStatus',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:LecturerStatus',
        ),
        _i2.ColumnDefinition(
          name: 'departmentId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_lecturer_fk_0',
          columns: ['userAccountId'],
          referenceTable: 'app_user_account',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_lecturer_fk_1',
          columns: ['departmentId'],
          referenceTable: 'app_department',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_lecturer_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_lecturer_account_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'userAccountId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_lecturer_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'lecturerCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_prerequisite',
      dartName: 'Prerequisite',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_prerequisite_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'courseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'prerequisiteCourseId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'relationType',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'PREREQUISITE\'::text',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_prerequisite_fk_0',
          columns: ['courseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_prerequisite_fk_1',
          columns: ['prerequisiteCourseId'],
          referenceTable: 'app_course',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_prerequisite_fk_2',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_prerequisite_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'prerequisite_course_pair_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'prerequisiteCourseId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'prerequisite_version_course_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'prerequisite_reverse_lookup_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'prerequisiteCourseId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_room',
      dartName: 'Room',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_room_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'code',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'building',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'capacity',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'isActive',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_room_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_room_code_unique_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_specialization',
      dartName: 'Specialization',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_specialization_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'code',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'startSemester',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_specialization_fk_0',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_specialization_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_specialization_version_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'curriculumVersionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_student',
      dartName: 'Student',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_student_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'userAccountId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'studentCode',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'curriculumVersionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'academicStatus',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'admissionYear',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'specializationId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_student_fk_0',
          columns: ['userAccountId'],
          referenceTable: 'app_user_account',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_student_fk_1',
          columns: ['curriculumVersionId'],
          referenceTable: 'app_curriculum_version',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'app_student_fk_2',
          columns: ['specializationId'],
          referenceTable: 'app_specialization',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.setNull,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_student_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_student_account_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'userAccountId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_student_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'studentCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_timetable_slot',
      dartName: 'TimetableSlot',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_timetable_slot_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'courseSectionId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'dayOfWeek',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'startPeriod',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'endPeriod',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'room',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'app_timetable_slot_fk_0',
          columns: ['courseSectionId'],
          referenceTable: 'app_course_section',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_timetable_slot_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'timetable_slot_section_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseSectionId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'timetable_slot_section_time_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'courseSectionId',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'dayOfWeek',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'startPeriod',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'endPeriod',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'app_user_account',
      dartName: 'UserAccount',
      schema: 'public',
      module: 'smart_course_registration_chatbot',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'app_user_account_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'authUserId',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'schoolEmail',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'adminCode',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'role',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AccountRole',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AccountStatus',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'updatedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'statusChangedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'app_user_account_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'app_user_account_auth_user_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_user_account_email_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'schoolEmail',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'app_user_account_admin_code_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'adminCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    ..._i3.Protocol.targetTableDefinitions,
    ..._i4.Protocol.targetTableDefinitions,
    ..._i2.Protocol.targetTableDefinitions,
  ];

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

    if (t == _i5.AcademicCourseAttemptDto) {
      return _i5.AcademicCourseAttemptDto.fromJson(data) as T;
    }
    if (t == _i6.AcademicCourseProgressDto) {
      return _i6.AcademicCourseProgressDto.fromJson(data) as T;
    }
    if (t == _i7.AcademicProgressDto) {
      return _i7.AcademicProgressDto.fromJson(data) as T;
    }
    if (t == _i8.AcademicTerm) {
      return _i8.AcademicTerm.fromJson(data) as T;
    }
    if (t == _i9.AcademicTermCourse) {
      return _i9.AcademicTermCourse.fromJson(data) as T;
    }
    if (t == _i10.AcademicTermCourseDto) {
      return _i10.AcademicTermCourseDto.fromJson(data) as T;
    }
    if (t == _i11.AcademicTermInput) {
      return _i11.AcademicTermInput.fromJson(data) as T;
    }
    if (t == _i12.AcademicTermSummaryDto) {
      return _i12.AcademicTermSummaryDto.fromJson(data) as T;
    }
    if (t == _i13.AcademicYearSummaryDto) {
      return _i13.AcademicYearSummaryDto.fromJson(data) as T;
    }
    if (t == _i14.AccountRole) {
      return _i14.AccountRole.fromJson(data) as T;
    }
    if (t == _i15.AccountStatus) {
      return _i15.AccountStatus.fromJson(data) as T;
    }
    if (t == _i16.AdminCurriculumDto) {
      return _i16.AdminCurriculumDto.fromJson(data) as T;
    }
    if (t == _i17.AdminCurriculumGroupDto) {
      return _i17.AdminCurriculumGroupDto.fromJson(data) as T;
    }
    if (t == _i18.AdminCurriculumItemDto) {
      return _i18.AdminCurriculumItemDto.fromJson(data) as T;
    }
    if (t == _i19.AdminCurriculumVersionDetailDto) {
      return _i19.AdminCurriculumVersionDetailDto.fromJson(data) as T;
    }
    if (t == _i20.AdminCurriculumVersionSummaryDto) {
      return _i20.AdminCurriculumVersionSummaryDto.fromJson(data) as T;
    }
    if (t == _i21.AdminDashboardAcademicSummaryDto) {
      return _i21.AdminDashboardAcademicSummaryDto.fromJson(data) as T;
    }
    if (t == _i22.AdminDashboardAccountSummaryDto) {
      return _i22.AdminDashboardAccountSummaryDto.fromJson(data) as T;
    }
    if (t == _i23.AdminDashboardSummaryDto) {
      return _i23.AdminDashboardSummaryDto.fromJson(data) as T;
    }
    if (t == _i24.AdminDashboardTermSummaryDto) {
      return _i24.AdminDashboardTermSummaryDto.fromJson(data) as T;
    }
    if (t == _i25.AppException) {
      return _i25.AppException.fromJson(data) as T;
    }
    if (t == _i26.AuditLog) {
      return _i26.AuditLog.fromJson(data) as T;
    }
    if (t == _i27.AuditLogDto) {
      return _i27.AuditLogDto.fromJson(data) as T;
    }
    if (t == _i28.AuditLogPageDto) {
      return _i28.AuditLogPageDto.fromJson(data) as T;
    }
    if (t == _i29.AutoAssignmentRequest) {
      return _i29.AutoAssignmentRequest.fromJson(data) as T;
    }
    if (t == _i30.AutoAssignmentResult) {
      return _i30.AutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i31.AutoAssignmentSectionResult) {
      return _i31.AutoAssignmentSectionResult.fromJson(data) as T;
    }
    if (t == _i32.AutoAssignmentSkippedSection) {
      return _i32.AutoAssignmentSkippedSection.fromJson(data) as T;
    }
    if (t == _i33.AutoAssignmentStudentResult) {
      return _i33.AutoAssignmentStudentResult.fromJson(data) as T;
    }
    if (t == _i34.BulkStatusResult) {
      return _i34.BulkStatusResult.fromJson(data) as T;
    }
    if (t == _i35.BulkStatusSkipped) {
      return _i35.BulkStatusSkipped.fromJson(data) as T;
    }
    if (t == _i36.BusyLecturerDto) {
      return _i36.BusyLecturerDto.fromJson(data) as T;
    }
    if (t == _i37.ChatbotConversation) {
      return _i37.ChatbotConversation.fromJson(data) as T;
    }
    if (t == _i38.ChatbotMessage) {
      return _i38.ChatbotMessage.fromJson(data) as T;
    }
    if (t == _i39.ChatbotMessageRole) {
      return _i39.ChatbotMessageRole.fromJson(data) as T;
    }
    if (t == _i40.ChatbotReplyDto) {
      return _i40.ChatbotReplyDto.fromJson(data) as T;
    }
    if (t == _i41.ChatbotRequest) {
      return _i41.ChatbotRequest.fromJson(data) as T;
    }
    if (t == _i42.Course) {
      return _i42.Course.fromJson(data) as T;
    }
    if (t == _i43.CourseDepartment) {
      return _i43.CourseDepartment.fromJson(data) as T;
    }
    if (t == _i44.CourseDto) {
      return _i44.CourseDto.fromJson(data) as T;
    }
    if (t == _i45.CourseItemDto) {
      return _i45.CourseItemDto.fromJson(data) as T;
    }
    if (t == _i46.CourseSection) {
      return _i46.CourseSection.fromJson(data) as T;
    }
    if (t == _i47.CourseSectionBatchInput) {
      return _i47.CourseSectionBatchInput.fromJson(data) as T;
    }
    if (t == _i48.CourseSectionDto) {
      return _i48.CourseSectionDto.fromJson(data) as T;
    }
    if (t == _i49.CourseSectionInput) {
      return _i49.CourseSectionInput.fromJson(data) as T;
    }
    if (t == _i50.CourseSectionPageDto) {
      return _i50.CourseSectionPageDto.fromJson(data) as T;
    }
    if (t == _i51.CurrentUserDto) {
      return _i51.CurrentUserDto.fromJson(data) as T;
    }
    if (t == _i52.Curriculum) {
      return _i52.Curriculum.fromJson(data) as T;
    }
    if (t == _i53.CurriculumCourseRelation) {
      return _i53.CurriculumCourseRelation.fromJson(data) as T;
    }
    if (t == _i54.CurriculumDetailsDto) {
      return _i54.CurriculumDetailsDto.fromJson(data) as T;
    }
    if (t == _i55.CurriculumDraftInput) {
      return _i55.CurriculumDraftInput.fromJson(data) as T;
    }
    if (t == _i56.CurriculumDto) {
      return _i56.CurriculumDto.fromJson(data) as T;
    }
    if (t == _i57.CurriculumGroup) {
      return _i57.CurriculumGroup.fromJson(data) as T;
    }
    if (t == _i58.CurriculumItem) {
      return _i58.CurriculumItem.fromJson(data) as T;
    }
    if (t == _i59.CurriculumItemDetailDto) {
      return _i59.CurriculumItemDetailDto.fromJson(data) as T;
    }
    if (t == _i60.CurriculumItemMembership) {
      return _i60.CurriculumItemMembership.fromJson(data) as T;
    }
    if (t == _i61.CurriculumPlanSlot) {
      return _i61.CurriculumPlanSlot.fromJson(data) as T;
    }
    if (t == _i62.CurriculumSemester) {
      return _i62.CurriculumSemester.fromJson(data) as T;
    }
    if (t == _i63.CurriculumVersion) {
      return _i63.CurriculumVersion.fromJson(data) as T;
    }
    if (t == _i64.CurriculumVersionDto) {
      return _i64.CurriculumVersionDto.fromJson(data) as T;
    }
    if (t == _i65.Department) {
      return _i65.Department.fromJson(data) as T;
    }
    if (t == _i66.DepartmentDto) {
      return _i66.DepartmentDto.fromJson(data) as T;
    }
    if (t == _i67.DraftLecturerOptionDto) {
      return _i67.DraftLecturerOptionDto.fromJson(data) as T;
    }
    if (t == _i68.DraftLecturerOptionsDto) {
      return _i68.DraftLecturerOptionsDto.fromJson(data) as T;
    }
    if (t == _i69.EligibleLecturerDto) {
      return _i69.EligibleLecturerDto.fromJson(data) as T;
    }
    if (t == _i70.Enrollment) {
      return _i70.Enrollment.fromJson(data) as T;
    }
    if (t == _i71.EnrollmentSource) {
      return _i71.EnrollmentSource.fromJson(data) as T;
    }
    if (t == _i72.Faculty) {
      return _i72.Faculty.fromJson(data) as T;
    }
    if (t == _i73.GradeDraftInput) {
      return _i73.GradeDraftInput.fromJson(data) as T;
    }
    if (t == _i74.GradeEntryEvent) {
      return _i74.GradeEntryEvent.fromJson(data) as T;
    }
    if (t == _i75.GradeHistoryDto) {
      return _i75.GradeHistoryDto.fromJson(data) as T;
    }
    if (t == _i76.GradePreviewDto) {
      return _i76.GradePreviewDto.fromJson(data) as T;
    }
    if (t == _i77.GradePreviewRowDto) {
      return _i77.GradePreviewRowDto.fromJson(data) as T;
    }
    if (t == _i78.GradeValidationErrorDto) {
      return _i78.GradeValidationErrorDto.fromJson(data) as T;
    }
    if (t == _i79.GradeWindowStatusDto) {
      return _i79.GradeWindowStatusDto.fromJson(data) as T;
    }
    if (t == _i80.Greeting) {
      return _i80.Greeting.fromJson(data) as T;
    }
    if (t == _i81.IncompleteSectionDto) {
      return _i81.IncompleteSectionDto.fromJson(data) as T;
    }
    if (t == _i82.Lecturer) {
      return _i82.Lecturer.fromJson(data) as T;
    }
    if (t == _i83.LecturerDto) {
      return _i83.LecturerDto.fromJson(data) as T;
    }
    if (t == _i84.LecturerGradeSummaryDto) {
      return _i84.LecturerGradeSummaryDto.fromJson(data) as T;
    }
    if (t == _i85.LecturerPageDto) {
      return _i85.LecturerPageDto.fromJson(data) as T;
    }
    if (t == _i86.LecturerPhaseLoadDto) {
      return _i86.LecturerPhaseLoadDto.fromJson(data) as T;
    }
    if (t == _i87.LecturerSectionGradeSummaryDto) {
      return _i87.LecturerSectionGradeSummaryDto.fromJson(data) as T;
    }
    if (t == _i88.LecturerStatus) {
      return _i88.LecturerStatus.fromJson(data) as T;
    }
    if (t == _i89.LecturerWorkloadDto) {
      return _i89.LecturerWorkloadDto.fromJson(data) as T;
    }
    if (t == _i90.OccupancyDistributionDto) {
      return _i90.OccupancyDistributionDto.fromJson(data) as T;
    }
    if (t == _i91.PlannedSectionDto) {
      return _i91.PlannedSectionDto.fromJson(data) as T;
    }
    if (t == _i92.Prerequisite) {
      return _i92.Prerequisite.fromJson(data) as T;
    }
    if (t == _i93.RegisteredStudentDto) {
      return _i93.RegisteredStudentDto.fromJson(data) as T;
    }
    if (t == _i94.RegistrationAdvisoryDto) {
      return _i94.RegistrationAdvisoryDto.fromJson(data) as T;
    }
    if (t == _i95.RegistrationConditionDto) {
      return _i95.RegistrationConditionDto.fromJson(data) as T;
    }
    if (t == _i96.RegistrationContextDto) {
      return _i96.RegistrationContextDto.fromJson(data) as T;
    }
    if (t == _i97.RegistrationEligibilityDto) {
      return _i97.RegistrationEligibilityDto.fromJson(data) as T;
    }
    if (t == _i98.RegistrationEvidenceDto) {
      return _i98.RegistrationEvidenceDto.fromJson(data) as T;
    }
    if (t == _i99.RegistrationOrigin) {
      return _i99.RegistrationOrigin.fromJson(data) as T;
    }
    if (t == _i100.RegistrationPlanCourseDto) {
      return _i100.RegistrationPlanCourseDto.fromJson(data) as T;
    }
    if (t == _i101.RegistrationRecommendationDto) {
      return _i101.RegistrationRecommendationDto.fromJson(data) as T;
    }
    if (t == _i102.RegistrationSectionCheckDto) {
      return _i102.RegistrationSectionCheckDto.fromJson(data) as T;
    }
    if (t == _i103.RegistrationSectionSearchItemDto) {
      return _i103.RegistrationSectionSearchItemDto.fromJson(data) as T;
    }
    if (t == _i104.RegistrationSectionSearchPageDto) {
      return _i104.RegistrationSectionSearchPageDto.fromJson(data) as T;
    }
    if (t == _i105.RegistrationWindowSummaryDto) {
      return _i105.RegistrationWindowSummaryDto.fromJson(data) as T;
    }
    if (t == _i106.Room) {
      return _i106.Room.fromJson(data) as T;
    }
    if (t == _i107.SectionGradeRowDto) {
      return _i107.SectionGradeRowDto.fromJson(data) as T;
    }
    if (t == _i108.SectionGradeSheetDto) {
      return _i108.SectionGradeSheetDto.fromJson(data) as T;
    }
    if (t == _i109.SectionStatusCountDto) {
      return _i109.SectionStatusCountDto.fromJson(data) as T;
    }
    if (t == _i110.Specialization) {
      return _i110.Specialization.fromJson(data) as T;
    }
    if (t == _i111.Student) {
      return _i111.Student.fromJson(data) as T;
    }
    if (t == _i112.StudentCurriculumAssignmentDto) {
      return _i112.StudentCurriculumAssignmentDto.fromJson(data) as T;
    }
    if (t == _i113.StudentEnrollmentDto) {
      return _i113.StudentEnrollmentDto.fromJson(data) as T;
    }
    if (t == _i114.StudentRegistrationPlanDto) {
      return _i114.StudentRegistrationPlanDto.fromJson(data) as T;
    }
    if (t == _i115.StudentTermAnalyticsDto) {
      return _i115.StudentTermAnalyticsDto.fromJson(data) as T;
    }
    if (t == _i116.StudentTermResultDto) {
      return _i116.StudentTermResultDto.fromJson(data) as T;
    }
    if (t == _i117.StudyRoadmapCourse) {
      return _i117.StudyRoadmapCourse.fromJson(data) as T;
    }
    if (t == _i118.StudyRoadmapCourseReference) {
      return _i118.StudyRoadmapCourseReference.fromJson(data) as T;
    }
    if (t == _i119.StudyRoadmapElectiveGroup) {
      return _i119.StudyRoadmapElectiveGroup.fromJson(data) as T;
    }
    if (t == _i120.StudyRoadmapProgram) {
      return _i120.StudyRoadmapProgram.fromJson(data) as T;
    }
    if (t == _i121.StudyRoadmapResponse) {
      return _i121.StudyRoadmapResponse.fromJson(data) as T;
    }
    if (t == _i122.StudyRoadmapSemester) {
      return _i122.StudyRoadmapSemester.fromJson(data) as T;
    }
    if (t == _i123.TermAutoAssignmentCourseRow) {
      return _i123.TermAutoAssignmentCourseRow.fromJson(data) as T;
    }
    if (t == _i124.TermAutoAssignmentResult) {
      return _i124.TermAutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i125.TermAutoAssignmentUnassigned) {
      return _i125.TermAutoAssignmentUnassigned.fromJson(data) as T;
    }
    if (t == _i126.TermOfferingCohortDto) {
      return _i126.TermOfferingCohortDto.fromJson(data) as T;
    }
    if (t == _i127.TermOfferingItemDto) {
      return _i127.TermOfferingItemDto.fromJson(data) as T;
    }
    if (t == _i128.TermOfferingPhaseDto) {
      return _i128.TermOfferingPhaseDto.fromJson(data) as T;
    }
    if (t == _i129.TermOfferingSuggestionDto) {
      return _i129.TermOfferingSuggestionDto.fromJson(data) as T;
    }
    if (t == _i130.TermPlanIssueDto) {
      return _i130.TermPlanIssueDto.fromJson(data) as T;
    }
    if (t == _i131.TermSectionDraftInput) {
      return _i131.TermSectionDraftInput.fromJson(data) as T;
    }
    if (t == _i132.TermSectionPlanInput) {
      return _i132.TermSectionPlanInput.fromJson(data) as T;
    }
    if (t == _i133.TermSectionPlanItem) {
      return _i133.TermSectionPlanItem.fromJson(data) as T;
    }
    if (t == _i134.TermSectionPlanResult) {
      return _i134.TermSectionPlanResult.fromJson(data) as T;
    }
    if (t == _i135.TimetableSlot) {
      return _i135.TimetableSlot.fromJson(data) as T;
    }
    if (t == _i136.TimetableSlotDto) {
      return _i136.TimetableSlotDto.fromJson(data) as T;
    }
    if (t == _i137.UserAccount) {
      return _i137.UserAccount.fromJson(data) as T;
    }
    if (t == _i1.getType<_i5.AcademicCourseAttemptDto?>()) {
      return (data != null ? _i5.AcademicCourseAttemptDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i6.AcademicCourseProgressDto?>()) {
      return (data != null
              ? _i6.AcademicCourseProgressDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i7.AcademicProgressDto?>()) {
      return (data != null ? _i7.AcademicProgressDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i8.AcademicTerm?>()) {
      return (data != null ? _i8.AcademicTerm.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.AcademicTermCourse?>()) {
      return (data != null ? _i9.AcademicTermCourse.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.AcademicTermCourseDto?>()) {
      return (data != null ? _i10.AcademicTermCourseDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i11.AcademicTermInput?>()) {
      return (data != null ? _i11.AcademicTermInput.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.AcademicTermSummaryDto?>()) {
      return (data != null ? _i12.AcademicTermSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.AcademicYearSummaryDto?>()) {
      return (data != null ? _i13.AcademicYearSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i14.AccountRole?>()) {
      return (data != null ? _i14.AccountRole.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.AccountStatus?>()) {
      return (data != null ? _i15.AccountStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.AdminCurriculumDto?>()) {
      return (data != null ? _i16.AdminCurriculumDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i17.AdminCurriculumGroupDto?>()) {
      return (data != null ? _i17.AdminCurriculumGroupDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i18.AdminCurriculumItemDto?>()) {
      return (data != null ? _i18.AdminCurriculumItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i19.AdminCurriculumVersionDetailDto?>()) {
      return (data != null
              ? _i19.AdminCurriculumVersionDetailDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i20.AdminCurriculumVersionSummaryDto?>()) {
      return (data != null
              ? _i20.AdminCurriculumVersionSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i21.AdminDashboardAcademicSummaryDto?>()) {
      return (data != null
              ? _i21.AdminDashboardAcademicSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i22.AdminDashboardAccountSummaryDto?>()) {
      return (data != null
              ? _i22.AdminDashboardAccountSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i23.AdminDashboardSummaryDto?>()) {
      return (data != null
              ? _i23.AdminDashboardSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i24.AdminDashboardTermSummaryDto?>()) {
      return (data != null
              ? _i24.AdminDashboardTermSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i25.AppException?>()) {
      return (data != null ? _i25.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.AuditLog?>()) {
      return (data != null ? _i26.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.AuditLogDto?>()) {
      return (data != null ? _i27.AuditLogDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.AuditLogPageDto?>()) {
      return (data != null ? _i28.AuditLogPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.AutoAssignmentRequest?>()) {
      return (data != null ? _i29.AutoAssignmentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i30.AutoAssignmentResult?>()) {
      return (data != null ? _i30.AutoAssignmentResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i31.AutoAssignmentSectionResult?>()) {
      return (data != null
              ? _i31.AutoAssignmentSectionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i32.AutoAssignmentSkippedSection?>()) {
      return (data != null
              ? _i32.AutoAssignmentSkippedSection.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i33.AutoAssignmentStudentResult?>()) {
      return (data != null
              ? _i33.AutoAssignmentStudentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i34.BulkStatusResult?>()) {
      return (data != null ? _i34.BulkStatusResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.BulkStatusSkipped?>()) {
      return (data != null ? _i35.BulkStatusSkipped.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.BusyLecturerDto?>()) {
      return (data != null ? _i36.BusyLecturerDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.ChatbotConversation?>()) {
      return (data != null ? _i37.ChatbotConversation.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i38.ChatbotMessage?>()) {
      return (data != null ? _i38.ChatbotMessage.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.ChatbotMessageRole?>()) {
      return (data != null ? _i39.ChatbotMessageRole.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i40.ChatbotReplyDto?>()) {
      return (data != null ? _i40.ChatbotReplyDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.ChatbotRequest?>()) {
      return (data != null ? _i41.ChatbotRequest.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.Course?>()) {
      return (data != null ? _i42.Course.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.CourseDepartment?>()) {
      return (data != null ? _i43.CourseDepartment.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i44.CourseDto?>()) {
      return (data != null ? _i44.CourseDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.CourseItemDto?>()) {
      return (data != null ? _i45.CourseItemDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.CourseSection?>()) {
      return (data != null ? _i46.CourseSection.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i47.CourseSectionBatchInput?>()) {
      return (data != null ? _i47.CourseSectionBatchInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i48.CourseSectionDto?>()) {
      return (data != null ? _i48.CourseSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i49.CourseSectionInput?>()) {
      return (data != null ? _i49.CourseSectionInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i50.CourseSectionPageDto?>()) {
      return (data != null ? _i50.CourseSectionPageDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i51.CurrentUserDto?>()) {
      return (data != null ? _i51.CurrentUserDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i52.Curriculum?>()) {
      return (data != null ? _i52.Curriculum.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i53.CurriculumCourseRelation?>()) {
      return (data != null
              ? _i53.CurriculumCourseRelation.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i54.CurriculumDetailsDto?>()) {
      return (data != null ? _i54.CurriculumDetailsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i55.CurriculumDraftInput?>()) {
      return (data != null ? _i55.CurriculumDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i56.CurriculumDto?>()) {
      return (data != null ? _i56.CurriculumDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i57.CurriculumGroup?>()) {
      return (data != null ? _i57.CurriculumGroup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i58.CurriculumItem?>()) {
      return (data != null ? _i58.CurriculumItem.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i59.CurriculumItemDetailDto?>()) {
      return (data != null ? _i59.CurriculumItemDetailDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i60.CurriculumItemMembership?>()) {
      return (data != null
              ? _i60.CurriculumItemMembership.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i61.CurriculumPlanSlot?>()) {
      return (data != null ? _i61.CurriculumPlanSlot.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i62.CurriculumSemester?>()) {
      return (data != null ? _i62.CurriculumSemester.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i63.CurriculumVersion?>()) {
      return (data != null ? _i63.CurriculumVersion.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i64.CurriculumVersionDto?>()) {
      return (data != null ? _i64.CurriculumVersionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i65.Department?>()) {
      return (data != null ? _i65.Department.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i66.DepartmentDto?>()) {
      return (data != null ? _i66.DepartmentDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i67.DraftLecturerOptionDto?>()) {
      return (data != null ? _i67.DraftLecturerOptionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i68.DraftLecturerOptionsDto?>()) {
      return (data != null ? _i68.DraftLecturerOptionsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i69.EligibleLecturerDto?>()) {
      return (data != null ? _i69.EligibleLecturerDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i70.Enrollment?>()) {
      return (data != null ? _i70.Enrollment.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i71.EnrollmentSource?>()) {
      return (data != null ? _i71.EnrollmentSource.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i72.Faculty?>()) {
      return (data != null ? _i72.Faculty.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i73.GradeDraftInput?>()) {
      return (data != null ? _i73.GradeDraftInput.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i74.GradeEntryEvent?>()) {
      return (data != null ? _i74.GradeEntryEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i75.GradeHistoryDto?>()) {
      return (data != null ? _i75.GradeHistoryDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i76.GradePreviewDto?>()) {
      return (data != null ? _i76.GradePreviewDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i77.GradePreviewRowDto?>()) {
      return (data != null ? _i77.GradePreviewRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i78.GradeValidationErrorDto?>()) {
      return (data != null ? _i78.GradeValidationErrorDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i79.GradeWindowStatusDto?>()) {
      return (data != null ? _i79.GradeWindowStatusDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i80.Greeting?>()) {
      return (data != null ? _i80.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i81.IncompleteSectionDto?>()) {
      return (data != null ? _i81.IncompleteSectionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i82.Lecturer?>()) {
      return (data != null ? _i82.Lecturer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i83.LecturerDto?>()) {
      return (data != null ? _i83.LecturerDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i84.LecturerGradeSummaryDto?>()) {
      return (data != null ? _i84.LecturerGradeSummaryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i85.LecturerPageDto?>()) {
      return (data != null ? _i85.LecturerPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i86.LecturerPhaseLoadDto?>()) {
      return (data != null ? _i86.LecturerPhaseLoadDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i87.LecturerSectionGradeSummaryDto?>()) {
      return (data != null
              ? _i87.LecturerSectionGradeSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i88.LecturerStatus?>()) {
      return (data != null ? _i88.LecturerStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i89.LecturerWorkloadDto?>()) {
      return (data != null ? _i89.LecturerWorkloadDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i90.OccupancyDistributionDto?>()) {
      return (data != null
              ? _i90.OccupancyDistributionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i91.PlannedSectionDto?>()) {
      return (data != null ? _i91.PlannedSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i92.Prerequisite?>()) {
      return (data != null ? _i92.Prerequisite.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i93.RegisteredStudentDto?>()) {
      return (data != null ? _i93.RegisteredStudentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i94.RegistrationAdvisoryDto?>()) {
      return (data != null ? _i94.RegistrationAdvisoryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i95.RegistrationConditionDto?>()) {
      return (data != null
              ? _i95.RegistrationConditionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i96.RegistrationContextDto?>()) {
      return (data != null ? _i96.RegistrationContextDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i97.RegistrationEligibilityDto?>()) {
      return (data != null
              ? _i97.RegistrationEligibilityDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i98.RegistrationEvidenceDto?>()) {
      return (data != null ? _i98.RegistrationEvidenceDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i99.RegistrationOrigin?>()) {
      return (data != null ? _i99.RegistrationOrigin.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i100.RegistrationPlanCourseDto?>()) {
      return (data != null
              ? _i100.RegistrationPlanCourseDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i101.RegistrationRecommendationDto?>()) {
      return (data != null
              ? _i101.RegistrationRecommendationDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i102.RegistrationSectionCheckDto?>()) {
      return (data != null
              ? _i102.RegistrationSectionCheckDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i103.RegistrationSectionSearchItemDto?>()) {
      return (data != null
              ? _i103.RegistrationSectionSearchItemDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i104.RegistrationSectionSearchPageDto?>()) {
      return (data != null
              ? _i104.RegistrationSectionSearchPageDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i105.RegistrationWindowSummaryDto?>()) {
      return (data != null
              ? _i105.RegistrationWindowSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i106.Room?>()) {
      return (data != null ? _i106.Room.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i107.SectionGradeRowDto?>()) {
      return (data != null ? _i107.SectionGradeRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i108.SectionGradeSheetDto?>()) {
      return (data != null ? _i108.SectionGradeSheetDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i109.SectionStatusCountDto?>()) {
      return (data != null ? _i109.SectionStatusCountDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i110.Specialization?>()) {
      return (data != null ? _i110.Specialization.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i111.Student?>()) {
      return (data != null ? _i111.Student.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i112.StudentCurriculumAssignmentDto?>()) {
      return (data != null
              ? _i112.StudentCurriculumAssignmentDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i113.StudentEnrollmentDto?>()) {
      return (data != null ? _i113.StudentEnrollmentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i114.StudentRegistrationPlanDto?>()) {
      return (data != null
              ? _i114.StudentRegistrationPlanDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i115.StudentTermAnalyticsDto?>()) {
      return (data != null
              ? _i115.StudentTermAnalyticsDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i116.StudentTermResultDto?>()) {
      return (data != null ? _i116.StudentTermResultDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i117.StudyRoadmapCourse?>()) {
      return (data != null ? _i117.StudyRoadmapCourse.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i118.StudyRoadmapCourseReference?>()) {
      return (data != null
              ? _i118.StudyRoadmapCourseReference.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i119.StudyRoadmapElectiveGroup?>()) {
      return (data != null
              ? _i119.StudyRoadmapElectiveGroup.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i120.StudyRoadmapProgram?>()) {
      return (data != null ? _i120.StudyRoadmapProgram.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i121.StudyRoadmapResponse?>()) {
      return (data != null ? _i121.StudyRoadmapResponse.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i122.StudyRoadmapSemester?>()) {
      return (data != null ? _i122.StudyRoadmapSemester.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i123.TermAutoAssignmentCourseRow?>()) {
      return (data != null
              ? _i123.TermAutoAssignmentCourseRow.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i124.TermAutoAssignmentResult?>()) {
      return (data != null
              ? _i124.TermAutoAssignmentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i125.TermAutoAssignmentUnassigned?>()) {
      return (data != null
              ? _i125.TermAutoAssignmentUnassigned.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i126.TermOfferingCohortDto?>()) {
      return (data != null ? _i126.TermOfferingCohortDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i127.TermOfferingItemDto?>()) {
      return (data != null ? _i127.TermOfferingItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i128.TermOfferingPhaseDto?>()) {
      return (data != null ? _i128.TermOfferingPhaseDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i129.TermOfferingSuggestionDto?>()) {
      return (data != null
              ? _i129.TermOfferingSuggestionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i130.TermPlanIssueDto?>()) {
      return (data != null ? _i130.TermPlanIssueDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i131.TermSectionDraftInput?>()) {
      return (data != null ? _i131.TermSectionDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i132.TermSectionPlanInput?>()) {
      return (data != null ? _i132.TermSectionPlanInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i133.TermSectionPlanItem?>()) {
      return (data != null ? _i133.TermSectionPlanItem.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i134.TermSectionPlanResult?>()) {
      return (data != null ? _i134.TermSectionPlanResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i135.TimetableSlot?>()) {
      return (data != null ? _i135.TimetableSlot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i136.TimetableSlotDto?>()) {
      return (data != null ? _i136.TimetableSlotDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i137.UserAccount?>()) {
      return (data != null ? _i137.UserAccount.fromJson(data) : null) as T;
    }
    if (t == List<_i5.AcademicCourseAttemptDto>) {
      return (data as List)
              .map((e) => deserialize<_i5.AcademicCourseAttemptDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i5.AcademicCourseAttemptDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i5.AcademicCourseAttemptDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i6.AcademicCourseProgressDto>) {
      return (data as List)
              .map((e) => deserialize<_i6.AcademicCourseProgressDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i13.AcademicYearSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i13.AcademicYearSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i13.AcademicYearSummaryDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i13.AcademicYearSummaryDto>(e))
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
    if (t == List<_i12.AcademicTermSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i12.AcademicTermSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i20.AdminCurriculumVersionSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i20.AdminCurriculumVersionSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i17.AdminCurriculumGroupDto>) {
      return (data as List)
              .map((e) => deserialize<_i17.AdminCurriculumGroupDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i18.AdminCurriculumItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i18.AdminCurriculumItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i109.SectionStatusCountDto>) {
      return (data as List)
              .map((e) => deserialize<_i109.SectionStatusCountDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i27.AuditLogDto>) {
      return (data as List)
              .map((e) => deserialize<_i27.AuditLogDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i31.AutoAssignmentSectionResult>) {
      return (data as List)
              .map((e) => deserialize<_i31.AutoAssignmentSectionResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i33.AutoAssignmentStudentResult>) {
      return (data as List)
              .map((e) => deserialize<_i33.AutoAssignmentStudentResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i32.AutoAssignmentSkippedSection>) {
      return (data as List)
              .map((e) => deserialize<_i32.AutoAssignmentSkippedSection>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i35.BulkStatusSkipped>) {
      return (data as List)
              .map((e) => deserialize<_i35.BulkStatusSkipped>(e))
              .toList()
          as T;
    }
    if (t == List<_i136.TimetableSlotDto>) {
      return (data as List)
              .map((e) => deserialize<_i136.TimetableSlotDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i48.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i48.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i59.CurriculumItemDetailDto>) {
      return (data as List)
              .map((e) => deserialize<_i59.CurriculumItemDetailDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i67.DraftLecturerOptionDto>) {
      return (data as List)
              .map((e) => deserialize<_i67.DraftLecturerOptionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i36.BusyLecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i36.BusyLecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i77.GradePreviewRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i77.GradePreviewRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i78.GradeValidationErrorDto>) {
      return (data as List)
              .map((e) => deserialize<_i78.GradeValidationErrorDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i87.LecturerSectionGradeSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i87.LecturerSectionGradeSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i83.LecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i83.LecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i101.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i101.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i95.RegistrationConditionDto>) {
      return (data as List)
              .map((e) => deserialize<_i95.RegistrationConditionDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i95.RegistrationConditionDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i95.RegistrationConditionDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i98.RegistrationEvidenceDto>) {
      return (data as List)
              .map((e) => deserialize<_i98.RegistrationEvidenceDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i98.RegistrationEvidenceDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i98.RegistrationEvidenceDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i102.RegistrationSectionCheckDto>) {
      return (data as List)
              .map((e) => deserialize<_i102.RegistrationSectionCheckDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i102.RegistrationSectionCheckDto>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<_i102.RegistrationSectionCheckDto>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i103.RegistrationSectionSearchItemDto>) {
      return (data as List)
              .map(
                (e) => deserialize<_i103.RegistrationSectionSearchItemDto>(e),
              )
              .toList()
          as T;
    }
    if (t == List<_i107.SectionGradeRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i107.SectionGradeRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i100.RegistrationPlanCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i100.RegistrationPlanCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i8.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i8.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i116.StudentTermResultDto>) {
      return (data as List)
              .map((e) => deserialize<_i116.StudentTermResultDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i118.StudyRoadmapCourseReference>) {
      return (data as List)
              .map((e) => deserialize<_i118.StudyRoadmapCourseReference>(e))
              .toList()
          as T;
    }
    if (t == List<_i117.StudyRoadmapCourse>) {
      return (data as List)
              .map((e) => deserialize<_i117.StudyRoadmapCourse>(e))
              .toList()
          as T;
    }
    if (t == List<_i122.StudyRoadmapSemester>) {
      return (data as List)
              .map((e) => deserialize<_i122.StudyRoadmapSemester>(e))
              .toList()
          as T;
    }
    if (t == List<_i119.StudyRoadmapElectiveGroup>) {
      return (data as List)
              .map((e) => deserialize<_i119.StudyRoadmapElectiveGroup>(e))
              .toList()
          as T;
    }
    if (t == List<_i123.TermAutoAssignmentCourseRow>) {
      return (data as List)
              .map((e) => deserialize<_i123.TermAutoAssignmentCourseRow>(e))
              .toList()
          as T;
    }
    if (t == List<_i125.TermAutoAssignmentUnassigned>) {
      return (data as List)
              .map((e) => deserialize<_i125.TermAutoAssignmentUnassigned>(e))
              .toList()
          as T;
    }
    if (t == List<_i128.TermOfferingPhaseDto>) {
      return (data as List)
              .map((e) => deserialize<_i128.TermOfferingPhaseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i126.TermOfferingCohortDto>) {
      return (data as List)
              .map((e) => deserialize<_i126.TermOfferingCohortDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i127.TermOfferingItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i127.TermOfferingItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i91.PlannedSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i91.PlannedSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i133.TermSectionPlanItem>) {
      return (data as List)
              .map((e) => deserialize<_i133.TermSectionPlanItem>(e))
              .toList()
          as T;
    }
    if (t == List<_i81.IncompleteSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i81.IncompleteSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i89.LecturerWorkloadDto>) {
      return (data as List)
              .map((e) => deserialize<_i89.LecturerWorkloadDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i130.TermPlanIssueDto>) {
      return (data as List)
              .map((e) => deserialize<_i130.TermPlanIssueDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i138.AcademicTermCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i138.AcademicTermCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i139.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i139.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i140.CourseDto>) {
      return (data as List).map((e) => deserialize<_i140.CourseDto>(e)).toList()
          as T;
    }
    if (t == List<_i141.GradeWindowStatusDto>) {
      return (data as List)
              .map((e) => deserialize<_i141.GradeWindowStatusDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i142.GradeHistoryDto>) {
      return (data as List)
              .map((e) => deserialize<_i142.GradeHistoryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i143.GradeDraftInput>) {
      return (data as List)
              .map((e) => deserialize<_i143.GradeDraftInput>(e))
              .toList()
          as T;
    }
    if (t == List<_i144.RegisteredStudentDto>) {
      return (data as List)
              .map((e) => deserialize<_i144.RegisteredStudentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i145.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i145.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i146.Room>) {
      return (data as List).map((e) => deserialize<_i146.Room>(e)).toList()
          as T;
    }
    if (t == List<_i147.AdminCurriculumDto>) {
      return (data as List)
              .map((e) => deserialize<_i147.AdminCurriculumDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i148.DepartmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i148.DepartmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i149.EligibleLecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i149.EligibleLecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i150.StudentEnrollmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i150.StudentEnrollmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i151.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i151.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    try {
      return _i3.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i4.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i5.AcademicCourseAttemptDto => 'AcademicCourseAttemptDto',
      _i6.AcademicCourseProgressDto => 'AcademicCourseProgressDto',
      _i7.AcademicProgressDto => 'AcademicProgressDto',
      _i8.AcademicTerm => 'AcademicTerm',
      _i9.AcademicTermCourse => 'AcademicTermCourse',
      _i10.AcademicTermCourseDto => 'AcademicTermCourseDto',
      _i11.AcademicTermInput => 'AcademicTermInput',
      _i12.AcademicTermSummaryDto => 'AcademicTermSummaryDto',
      _i13.AcademicYearSummaryDto => 'AcademicYearSummaryDto',
      _i14.AccountRole => 'AccountRole',
      _i15.AccountStatus => 'AccountStatus',
      _i16.AdminCurriculumDto => 'AdminCurriculumDto',
      _i17.AdminCurriculumGroupDto => 'AdminCurriculumGroupDto',
      _i18.AdminCurriculumItemDto => 'AdminCurriculumItemDto',
      _i19.AdminCurriculumVersionDetailDto => 'AdminCurriculumVersionDetailDto',
      _i20.AdminCurriculumVersionSummaryDto =>
        'AdminCurriculumVersionSummaryDto',
      _i21.AdminDashboardAcademicSummaryDto =>
        'AdminDashboardAcademicSummaryDto',
      _i22.AdminDashboardAccountSummaryDto => 'AdminDashboardAccountSummaryDto',
      _i23.AdminDashboardSummaryDto => 'AdminDashboardSummaryDto',
      _i24.AdminDashboardTermSummaryDto => 'AdminDashboardTermSummaryDto',
      _i25.AppException => 'AppException',
      _i26.AuditLog => 'AuditLog',
      _i27.AuditLogDto => 'AuditLogDto',
      _i28.AuditLogPageDto => 'AuditLogPageDto',
      _i29.AutoAssignmentRequest => 'AutoAssignmentRequest',
      _i30.AutoAssignmentResult => 'AutoAssignmentResult',
      _i31.AutoAssignmentSectionResult => 'AutoAssignmentSectionResult',
      _i32.AutoAssignmentSkippedSection => 'AutoAssignmentSkippedSection',
      _i33.AutoAssignmentStudentResult => 'AutoAssignmentStudentResult',
      _i34.BulkStatusResult => 'BulkStatusResult',
      _i35.BulkStatusSkipped => 'BulkStatusSkipped',
      _i36.BusyLecturerDto => 'BusyLecturerDto',
      _i37.ChatbotConversation => 'ChatbotConversation',
      _i38.ChatbotMessage => 'ChatbotMessage',
      _i39.ChatbotMessageRole => 'ChatbotMessageRole',
      _i40.ChatbotReplyDto => 'ChatbotReplyDto',
      _i41.ChatbotRequest => 'ChatbotRequest',
      _i42.Course => 'Course',
      _i43.CourseDepartment => 'CourseDepartment',
      _i44.CourseDto => 'CourseDto',
      _i45.CourseItemDto => 'CourseItemDto',
      _i46.CourseSection => 'CourseSection',
      _i47.CourseSectionBatchInput => 'CourseSectionBatchInput',
      _i48.CourseSectionDto => 'CourseSectionDto',
      _i49.CourseSectionInput => 'CourseSectionInput',
      _i50.CourseSectionPageDto => 'CourseSectionPageDto',
      _i51.CurrentUserDto => 'CurrentUserDto',
      _i52.Curriculum => 'Curriculum',
      _i53.CurriculumCourseRelation => 'CurriculumCourseRelation',
      _i54.CurriculumDetailsDto => 'CurriculumDetailsDto',
      _i55.CurriculumDraftInput => 'CurriculumDraftInput',
      _i56.CurriculumDto => 'CurriculumDto',
      _i57.CurriculumGroup => 'CurriculumGroup',
      _i58.CurriculumItem => 'CurriculumItem',
      _i59.CurriculumItemDetailDto => 'CurriculumItemDetailDto',
      _i60.CurriculumItemMembership => 'CurriculumItemMembership',
      _i61.CurriculumPlanSlot => 'CurriculumPlanSlot',
      _i62.CurriculumSemester => 'CurriculumSemester',
      _i63.CurriculumVersion => 'CurriculumVersion',
      _i64.CurriculumVersionDto => 'CurriculumVersionDto',
      _i65.Department => 'Department',
      _i66.DepartmentDto => 'DepartmentDto',
      _i67.DraftLecturerOptionDto => 'DraftLecturerOptionDto',
      _i68.DraftLecturerOptionsDto => 'DraftLecturerOptionsDto',
      _i69.EligibleLecturerDto => 'EligibleLecturerDto',
      _i70.Enrollment => 'Enrollment',
      _i71.EnrollmentSource => 'EnrollmentSource',
      _i72.Faculty => 'Faculty',
      _i73.GradeDraftInput => 'GradeDraftInput',
      _i74.GradeEntryEvent => 'GradeEntryEvent',
      _i75.GradeHistoryDto => 'GradeHistoryDto',
      _i76.GradePreviewDto => 'GradePreviewDto',
      _i77.GradePreviewRowDto => 'GradePreviewRowDto',
      _i78.GradeValidationErrorDto => 'GradeValidationErrorDto',
      _i79.GradeWindowStatusDto => 'GradeWindowStatusDto',
      _i80.Greeting => 'Greeting',
      _i81.IncompleteSectionDto => 'IncompleteSectionDto',
      _i82.Lecturer => 'Lecturer',
      _i83.LecturerDto => 'LecturerDto',
      _i84.LecturerGradeSummaryDto => 'LecturerGradeSummaryDto',
      _i85.LecturerPageDto => 'LecturerPageDto',
      _i86.LecturerPhaseLoadDto => 'LecturerPhaseLoadDto',
      _i87.LecturerSectionGradeSummaryDto => 'LecturerSectionGradeSummaryDto',
      _i88.LecturerStatus => 'LecturerStatus',
      _i89.LecturerWorkloadDto => 'LecturerWorkloadDto',
      _i90.OccupancyDistributionDto => 'OccupancyDistributionDto',
      _i91.PlannedSectionDto => 'PlannedSectionDto',
      _i92.Prerequisite => 'Prerequisite',
      _i93.RegisteredStudentDto => 'RegisteredStudentDto',
      _i94.RegistrationAdvisoryDto => 'RegistrationAdvisoryDto',
      _i95.RegistrationConditionDto => 'RegistrationConditionDto',
      _i96.RegistrationContextDto => 'RegistrationContextDto',
      _i97.RegistrationEligibilityDto => 'RegistrationEligibilityDto',
      _i98.RegistrationEvidenceDto => 'RegistrationEvidenceDto',
      _i99.RegistrationOrigin => 'RegistrationOrigin',
      _i100.RegistrationPlanCourseDto => 'RegistrationPlanCourseDto',
      _i101.RegistrationRecommendationDto => 'RegistrationRecommendationDto',
      _i102.RegistrationSectionCheckDto => 'RegistrationSectionCheckDto',
      _i103.RegistrationSectionSearchItemDto =>
        'RegistrationSectionSearchItemDto',
      _i104.RegistrationSectionSearchPageDto =>
        'RegistrationSectionSearchPageDto',
      _i105.RegistrationWindowSummaryDto => 'RegistrationWindowSummaryDto',
      _i106.Room => 'Room',
      _i107.SectionGradeRowDto => 'SectionGradeRowDto',
      _i108.SectionGradeSheetDto => 'SectionGradeSheetDto',
      _i109.SectionStatusCountDto => 'SectionStatusCountDto',
      _i110.Specialization => 'Specialization',
      _i111.Student => 'Student',
      _i112.StudentCurriculumAssignmentDto => 'StudentCurriculumAssignmentDto',
      _i113.StudentEnrollmentDto => 'StudentEnrollmentDto',
      _i114.StudentRegistrationPlanDto => 'StudentRegistrationPlanDto',
      _i115.StudentTermAnalyticsDto => 'StudentTermAnalyticsDto',
      _i116.StudentTermResultDto => 'StudentTermResultDto',
      _i117.StudyRoadmapCourse => 'StudyRoadmapCourse',
      _i118.StudyRoadmapCourseReference => 'StudyRoadmapCourseReference',
      _i119.StudyRoadmapElectiveGroup => 'StudyRoadmapElectiveGroup',
      _i120.StudyRoadmapProgram => 'StudyRoadmapProgram',
      _i121.StudyRoadmapResponse => 'StudyRoadmapResponse',
      _i122.StudyRoadmapSemester => 'StudyRoadmapSemester',
      _i123.TermAutoAssignmentCourseRow => 'TermAutoAssignmentCourseRow',
      _i124.TermAutoAssignmentResult => 'TermAutoAssignmentResult',
      _i125.TermAutoAssignmentUnassigned => 'TermAutoAssignmentUnassigned',
      _i126.TermOfferingCohortDto => 'TermOfferingCohortDto',
      _i127.TermOfferingItemDto => 'TermOfferingItemDto',
      _i128.TermOfferingPhaseDto => 'TermOfferingPhaseDto',
      _i129.TermOfferingSuggestionDto => 'TermOfferingSuggestionDto',
      _i130.TermPlanIssueDto => 'TermPlanIssueDto',
      _i131.TermSectionDraftInput => 'TermSectionDraftInput',
      _i132.TermSectionPlanInput => 'TermSectionPlanInput',
      _i133.TermSectionPlanItem => 'TermSectionPlanItem',
      _i134.TermSectionPlanResult => 'TermSectionPlanResult',
      _i135.TimetableSlot => 'TimetableSlot',
      _i136.TimetableSlotDto => 'TimetableSlotDto',
      _i137.UserAccount => 'UserAccount',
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
      case _i5.AcademicCourseAttemptDto():
        return 'AcademicCourseAttemptDto';
      case _i6.AcademicCourseProgressDto():
        return 'AcademicCourseProgressDto';
      case _i7.AcademicProgressDto():
        return 'AcademicProgressDto';
      case _i8.AcademicTerm():
        return 'AcademicTerm';
      case _i9.AcademicTermCourse():
        return 'AcademicTermCourse';
      case _i10.AcademicTermCourseDto():
        return 'AcademicTermCourseDto';
      case _i11.AcademicTermInput():
        return 'AcademicTermInput';
      case _i12.AcademicTermSummaryDto():
        return 'AcademicTermSummaryDto';
      case _i13.AcademicYearSummaryDto():
        return 'AcademicYearSummaryDto';
      case _i14.AccountRole():
        return 'AccountRole';
      case _i15.AccountStatus():
        return 'AccountStatus';
      case _i16.AdminCurriculumDto():
        return 'AdminCurriculumDto';
      case _i17.AdminCurriculumGroupDto():
        return 'AdminCurriculumGroupDto';
      case _i18.AdminCurriculumItemDto():
        return 'AdminCurriculumItemDto';
      case _i19.AdminCurriculumVersionDetailDto():
        return 'AdminCurriculumVersionDetailDto';
      case _i20.AdminCurriculumVersionSummaryDto():
        return 'AdminCurriculumVersionSummaryDto';
      case _i21.AdminDashboardAcademicSummaryDto():
        return 'AdminDashboardAcademicSummaryDto';
      case _i22.AdminDashboardAccountSummaryDto():
        return 'AdminDashboardAccountSummaryDto';
      case _i23.AdminDashboardSummaryDto():
        return 'AdminDashboardSummaryDto';
      case _i24.AdminDashboardTermSummaryDto():
        return 'AdminDashboardTermSummaryDto';
      case _i25.AppException():
        return 'AppException';
      case _i26.AuditLog():
        return 'AuditLog';
      case _i27.AuditLogDto():
        return 'AuditLogDto';
      case _i28.AuditLogPageDto():
        return 'AuditLogPageDto';
      case _i29.AutoAssignmentRequest():
        return 'AutoAssignmentRequest';
      case _i30.AutoAssignmentResult():
        return 'AutoAssignmentResult';
      case _i31.AutoAssignmentSectionResult():
        return 'AutoAssignmentSectionResult';
      case _i32.AutoAssignmentSkippedSection():
        return 'AutoAssignmentSkippedSection';
      case _i33.AutoAssignmentStudentResult():
        return 'AutoAssignmentStudentResult';
      case _i34.BulkStatusResult():
        return 'BulkStatusResult';
      case _i35.BulkStatusSkipped():
        return 'BulkStatusSkipped';
      case _i36.BusyLecturerDto():
        return 'BusyLecturerDto';
      case _i37.ChatbotConversation():
        return 'ChatbotConversation';
      case _i38.ChatbotMessage():
        return 'ChatbotMessage';
      case _i39.ChatbotMessageRole():
        return 'ChatbotMessageRole';
      case _i40.ChatbotReplyDto():
        return 'ChatbotReplyDto';
      case _i41.ChatbotRequest():
        return 'ChatbotRequest';
      case _i42.Course():
        return 'Course';
      case _i43.CourseDepartment():
        return 'CourseDepartment';
      case _i44.CourseDto():
        return 'CourseDto';
      case _i45.CourseItemDto():
        return 'CourseItemDto';
      case _i46.CourseSection():
        return 'CourseSection';
      case _i47.CourseSectionBatchInput():
        return 'CourseSectionBatchInput';
      case _i48.CourseSectionDto():
        return 'CourseSectionDto';
      case _i49.CourseSectionInput():
        return 'CourseSectionInput';
      case _i50.CourseSectionPageDto():
        return 'CourseSectionPageDto';
      case _i51.CurrentUserDto():
        return 'CurrentUserDto';
      case _i52.Curriculum():
        return 'Curriculum';
      case _i53.CurriculumCourseRelation():
        return 'CurriculumCourseRelation';
      case _i54.CurriculumDetailsDto():
        return 'CurriculumDetailsDto';
      case _i55.CurriculumDraftInput():
        return 'CurriculumDraftInput';
      case _i56.CurriculumDto():
        return 'CurriculumDto';
      case _i57.CurriculumGroup():
        return 'CurriculumGroup';
      case _i58.CurriculumItem():
        return 'CurriculumItem';
      case _i59.CurriculumItemDetailDto():
        return 'CurriculumItemDetailDto';
      case _i60.CurriculumItemMembership():
        return 'CurriculumItemMembership';
      case _i61.CurriculumPlanSlot():
        return 'CurriculumPlanSlot';
      case _i62.CurriculumSemester():
        return 'CurriculumSemester';
      case _i63.CurriculumVersion():
        return 'CurriculumVersion';
      case _i64.CurriculumVersionDto():
        return 'CurriculumVersionDto';
      case _i65.Department():
        return 'Department';
      case _i66.DepartmentDto():
        return 'DepartmentDto';
      case _i67.DraftLecturerOptionDto():
        return 'DraftLecturerOptionDto';
      case _i68.DraftLecturerOptionsDto():
        return 'DraftLecturerOptionsDto';
      case _i69.EligibleLecturerDto():
        return 'EligibleLecturerDto';
      case _i70.Enrollment():
        return 'Enrollment';
      case _i71.EnrollmentSource():
        return 'EnrollmentSource';
      case _i72.Faculty():
        return 'Faculty';
      case _i73.GradeDraftInput():
        return 'GradeDraftInput';
      case _i74.GradeEntryEvent():
        return 'GradeEntryEvent';
      case _i75.GradeHistoryDto():
        return 'GradeHistoryDto';
      case _i76.GradePreviewDto():
        return 'GradePreviewDto';
      case _i77.GradePreviewRowDto():
        return 'GradePreviewRowDto';
      case _i78.GradeValidationErrorDto():
        return 'GradeValidationErrorDto';
      case _i79.GradeWindowStatusDto():
        return 'GradeWindowStatusDto';
      case _i80.Greeting():
        return 'Greeting';
      case _i81.IncompleteSectionDto():
        return 'IncompleteSectionDto';
      case _i82.Lecturer():
        return 'Lecturer';
      case _i83.LecturerDto():
        return 'LecturerDto';
      case _i84.LecturerGradeSummaryDto():
        return 'LecturerGradeSummaryDto';
      case _i85.LecturerPageDto():
        return 'LecturerPageDto';
      case _i86.LecturerPhaseLoadDto():
        return 'LecturerPhaseLoadDto';
      case _i87.LecturerSectionGradeSummaryDto():
        return 'LecturerSectionGradeSummaryDto';
      case _i88.LecturerStatus():
        return 'LecturerStatus';
      case _i89.LecturerWorkloadDto():
        return 'LecturerWorkloadDto';
      case _i90.OccupancyDistributionDto():
        return 'OccupancyDistributionDto';
      case _i91.PlannedSectionDto():
        return 'PlannedSectionDto';
      case _i92.Prerequisite():
        return 'Prerequisite';
      case _i93.RegisteredStudentDto():
        return 'RegisteredStudentDto';
      case _i94.RegistrationAdvisoryDto():
        return 'RegistrationAdvisoryDto';
      case _i95.RegistrationConditionDto():
        return 'RegistrationConditionDto';
      case _i96.RegistrationContextDto():
        return 'RegistrationContextDto';
      case _i97.RegistrationEligibilityDto():
        return 'RegistrationEligibilityDto';
      case _i98.RegistrationEvidenceDto():
        return 'RegistrationEvidenceDto';
      case _i99.RegistrationOrigin():
        return 'RegistrationOrigin';
      case _i100.RegistrationPlanCourseDto():
        return 'RegistrationPlanCourseDto';
      case _i101.RegistrationRecommendationDto():
        return 'RegistrationRecommendationDto';
      case _i102.RegistrationSectionCheckDto():
        return 'RegistrationSectionCheckDto';
      case _i103.RegistrationSectionSearchItemDto():
        return 'RegistrationSectionSearchItemDto';
      case _i104.RegistrationSectionSearchPageDto():
        return 'RegistrationSectionSearchPageDto';
      case _i105.RegistrationWindowSummaryDto():
        return 'RegistrationWindowSummaryDto';
      case _i106.Room():
        return 'Room';
      case _i107.SectionGradeRowDto():
        return 'SectionGradeRowDto';
      case _i108.SectionGradeSheetDto():
        return 'SectionGradeSheetDto';
      case _i109.SectionStatusCountDto():
        return 'SectionStatusCountDto';
      case _i110.Specialization():
        return 'Specialization';
      case _i111.Student():
        return 'Student';
      case _i112.StudentCurriculumAssignmentDto():
        return 'StudentCurriculumAssignmentDto';
      case _i113.StudentEnrollmentDto():
        return 'StudentEnrollmentDto';
      case _i114.StudentRegistrationPlanDto():
        return 'StudentRegistrationPlanDto';
      case _i115.StudentTermAnalyticsDto():
        return 'StudentTermAnalyticsDto';
      case _i116.StudentTermResultDto():
        return 'StudentTermResultDto';
      case _i117.StudyRoadmapCourse():
        return 'StudyRoadmapCourse';
      case _i118.StudyRoadmapCourseReference():
        return 'StudyRoadmapCourseReference';
      case _i119.StudyRoadmapElectiveGroup():
        return 'StudyRoadmapElectiveGroup';
      case _i120.StudyRoadmapProgram():
        return 'StudyRoadmapProgram';
      case _i121.StudyRoadmapResponse():
        return 'StudyRoadmapResponse';
      case _i122.StudyRoadmapSemester():
        return 'StudyRoadmapSemester';
      case _i123.TermAutoAssignmentCourseRow():
        return 'TermAutoAssignmentCourseRow';
      case _i124.TermAutoAssignmentResult():
        return 'TermAutoAssignmentResult';
      case _i125.TermAutoAssignmentUnassigned():
        return 'TermAutoAssignmentUnassigned';
      case _i126.TermOfferingCohortDto():
        return 'TermOfferingCohortDto';
      case _i127.TermOfferingItemDto():
        return 'TermOfferingItemDto';
      case _i128.TermOfferingPhaseDto():
        return 'TermOfferingPhaseDto';
      case _i129.TermOfferingSuggestionDto():
        return 'TermOfferingSuggestionDto';
      case _i130.TermPlanIssueDto():
        return 'TermPlanIssueDto';
      case _i131.TermSectionDraftInput():
        return 'TermSectionDraftInput';
      case _i132.TermSectionPlanInput():
        return 'TermSectionPlanInput';
      case _i133.TermSectionPlanItem():
        return 'TermSectionPlanItem';
      case _i134.TermSectionPlanResult():
        return 'TermSectionPlanResult';
      case _i135.TimetableSlot():
        return 'TimetableSlot';
      case _i136.TimetableSlotDto():
        return 'TimetableSlotDto';
      case _i137.UserAccount():
        return 'UserAccount';
    }
    className = _i2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod.$className';
    }
    className = _i3.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i4.Protocol().getClassNameForObject(data);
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
      return deserialize<_i5.AcademicCourseAttemptDto>(data['data']);
    }
    if (dataClassName == 'AcademicCourseProgressDto') {
      return deserialize<_i6.AcademicCourseProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicProgressDto') {
      return deserialize<_i7.AcademicProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicTerm') {
      return deserialize<_i8.AcademicTerm>(data['data']);
    }
    if (dataClassName == 'AcademicTermCourse') {
      return deserialize<_i9.AcademicTermCourse>(data['data']);
    }
    if (dataClassName == 'AcademicTermCourseDto') {
      return deserialize<_i10.AcademicTermCourseDto>(data['data']);
    }
    if (dataClassName == 'AcademicTermInput') {
      return deserialize<_i11.AcademicTermInput>(data['data']);
    }
    if (dataClassName == 'AcademicTermSummaryDto') {
      return deserialize<_i12.AcademicTermSummaryDto>(data['data']);
    }
    if (dataClassName == 'AcademicYearSummaryDto') {
      return deserialize<_i13.AcademicYearSummaryDto>(data['data']);
    }
    if (dataClassName == 'AccountRole') {
      return deserialize<_i14.AccountRole>(data['data']);
    }
    if (dataClassName == 'AccountStatus') {
      return deserialize<_i15.AccountStatus>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumDto') {
      return deserialize<_i16.AdminCurriculumDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumGroupDto') {
      return deserialize<_i17.AdminCurriculumGroupDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumItemDto') {
      return deserialize<_i18.AdminCurriculumItemDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionDetailDto') {
      return deserialize<_i19.AdminCurriculumVersionDetailDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionSummaryDto') {
      return deserialize<_i20.AdminCurriculumVersionSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardAcademicSummaryDto') {
      return deserialize<_i21.AdminDashboardAcademicSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardAccountSummaryDto') {
      return deserialize<_i22.AdminDashboardAccountSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardSummaryDto') {
      return deserialize<_i23.AdminDashboardSummaryDto>(data['data']);
    }
    if (dataClassName == 'AdminDashboardTermSummaryDto') {
      return deserialize<_i24.AdminDashboardTermSummaryDto>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i25.AppException>(data['data']);
    }
    if (dataClassName == 'AuditLog') {
      return deserialize<_i26.AuditLog>(data['data']);
    }
    if (dataClassName == 'AuditLogDto') {
      return deserialize<_i27.AuditLogDto>(data['data']);
    }
    if (dataClassName == 'AuditLogPageDto') {
      return deserialize<_i28.AuditLogPageDto>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentRequest') {
      return deserialize<_i29.AutoAssignmentRequest>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentResult') {
      return deserialize<_i30.AutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSectionResult') {
      return deserialize<_i31.AutoAssignmentSectionResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSkippedSection') {
      return deserialize<_i32.AutoAssignmentSkippedSection>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentStudentResult') {
      return deserialize<_i33.AutoAssignmentStudentResult>(data['data']);
    }
    if (dataClassName == 'BulkStatusResult') {
      return deserialize<_i34.BulkStatusResult>(data['data']);
    }
    if (dataClassName == 'BulkStatusSkipped') {
      return deserialize<_i35.BulkStatusSkipped>(data['data']);
    }
    if (dataClassName == 'BusyLecturerDto') {
      return deserialize<_i36.BusyLecturerDto>(data['data']);
    }
    if (dataClassName == 'ChatbotConversation') {
      return deserialize<_i37.ChatbotConversation>(data['data']);
    }
    if (dataClassName == 'ChatbotMessage') {
      return deserialize<_i38.ChatbotMessage>(data['data']);
    }
    if (dataClassName == 'ChatbotMessageRole') {
      return deserialize<_i39.ChatbotMessageRole>(data['data']);
    }
    if (dataClassName == 'ChatbotReplyDto') {
      return deserialize<_i40.ChatbotReplyDto>(data['data']);
    }
    if (dataClassName == 'ChatbotRequest') {
      return deserialize<_i41.ChatbotRequest>(data['data']);
    }
    if (dataClassName == 'Course') {
      return deserialize<_i42.Course>(data['data']);
    }
    if (dataClassName == 'CourseDepartment') {
      return deserialize<_i43.CourseDepartment>(data['data']);
    }
    if (dataClassName == 'CourseDto') {
      return deserialize<_i44.CourseDto>(data['data']);
    }
    if (dataClassName == 'CourseItemDto') {
      return deserialize<_i45.CourseItemDto>(data['data']);
    }
    if (dataClassName == 'CourseSection') {
      return deserialize<_i46.CourseSection>(data['data']);
    }
    if (dataClassName == 'CourseSectionBatchInput') {
      return deserialize<_i47.CourseSectionBatchInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionDto') {
      return deserialize<_i48.CourseSectionDto>(data['data']);
    }
    if (dataClassName == 'CourseSectionInput') {
      return deserialize<_i49.CourseSectionInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionPageDto') {
      return deserialize<_i50.CourseSectionPageDto>(data['data']);
    }
    if (dataClassName == 'CurrentUserDto') {
      return deserialize<_i51.CurrentUserDto>(data['data']);
    }
    if (dataClassName == 'Curriculum') {
      return deserialize<_i52.Curriculum>(data['data']);
    }
    if (dataClassName == 'CurriculumCourseRelation') {
      return deserialize<_i53.CurriculumCourseRelation>(data['data']);
    }
    if (dataClassName == 'CurriculumDetailsDto') {
      return deserialize<_i54.CurriculumDetailsDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDraftInput') {
      return deserialize<_i55.CurriculumDraftInput>(data['data']);
    }
    if (dataClassName == 'CurriculumDto') {
      return deserialize<_i56.CurriculumDto>(data['data']);
    }
    if (dataClassName == 'CurriculumGroup') {
      return deserialize<_i57.CurriculumGroup>(data['data']);
    }
    if (dataClassName == 'CurriculumItem') {
      return deserialize<_i58.CurriculumItem>(data['data']);
    }
    if (dataClassName == 'CurriculumItemDetailDto') {
      return deserialize<_i59.CurriculumItemDetailDto>(data['data']);
    }
    if (dataClassName == 'CurriculumItemMembership') {
      return deserialize<_i60.CurriculumItemMembership>(data['data']);
    }
    if (dataClassName == 'CurriculumPlanSlot') {
      return deserialize<_i61.CurriculumPlanSlot>(data['data']);
    }
    if (dataClassName == 'CurriculumSemester') {
      return deserialize<_i62.CurriculumSemester>(data['data']);
    }
    if (dataClassName == 'CurriculumVersion') {
      return deserialize<_i63.CurriculumVersion>(data['data']);
    }
    if (dataClassName == 'CurriculumVersionDto') {
      return deserialize<_i64.CurriculumVersionDto>(data['data']);
    }
    if (dataClassName == 'Department') {
      return deserialize<_i65.Department>(data['data']);
    }
    if (dataClassName == 'DepartmentDto') {
      return deserialize<_i66.DepartmentDto>(data['data']);
    }
    if (dataClassName == 'DraftLecturerOptionDto') {
      return deserialize<_i67.DraftLecturerOptionDto>(data['data']);
    }
    if (dataClassName == 'DraftLecturerOptionsDto') {
      return deserialize<_i68.DraftLecturerOptionsDto>(data['data']);
    }
    if (dataClassName == 'EligibleLecturerDto') {
      return deserialize<_i69.EligibleLecturerDto>(data['data']);
    }
    if (dataClassName == 'Enrollment') {
      return deserialize<_i70.Enrollment>(data['data']);
    }
    if (dataClassName == 'EnrollmentSource') {
      return deserialize<_i71.EnrollmentSource>(data['data']);
    }
    if (dataClassName == 'Faculty') {
      return deserialize<_i72.Faculty>(data['data']);
    }
    if (dataClassName == 'GradeDraftInput') {
      return deserialize<_i73.GradeDraftInput>(data['data']);
    }
    if (dataClassName == 'GradeEntryEvent') {
      return deserialize<_i74.GradeEntryEvent>(data['data']);
    }
    if (dataClassName == 'GradeHistoryDto') {
      return deserialize<_i75.GradeHistoryDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewDto') {
      return deserialize<_i76.GradePreviewDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewRowDto') {
      return deserialize<_i77.GradePreviewRowDto>(data['data']);
    }
    if (dataClassName == 'GradeValidationErrorDto') {
      return deserialize<_i78.GradeValidationErrorDto>(data['data']);
    }
    if (dataClassName == 'GradeWindowStatusDto') {
      return deserialize<_i79.GradeWindowStatusDto>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i80.Greeting>(data['data']);
    }
    if (dataClassName == 'IncompleteSectionDto') {
      return deserialize<_i81.IncompleteSectionDto>(data['data']);
    }
    if (dataClassName == 'Lecturer') {
      return deserialize<_i82.Lecturer>(data['data']);
    }
    if (dataClassName == 'LecturerDto') {
      return deserialize<_i83.LecturerDto>(data['data']);
    }
    if (dataClassName == 'LecturerGradeSummaryDto') {
      return deserialize<_i84.LecturerGradeSummaryDto>(data['data']);
    }
    if (dataClassName == 'LecturerPageDto') {
      return deserialize<_i85.LecturerPageDto>(data['data']);
    }
    if (dataClassName == 'LecturerPhaseLoadDto') {
      return deserialize<_i86.LecturerPhaseLoadDto>(data['data']);
    }
    if (dataClassName == 'LecturerSectionGradeSummaryDto') {
      return deserialize<_i87.LecturerSectionGradeSummaryDto>(data['data']);
    }
    if (dataClassName == 'LecturerStatus') {
      return deserialize<_i88.LecturerStatus>(data['data']);
    }
    if (dataClassName == 'LecturerWorkloadDto') {
      return deserialize<_i89.LecturerWorkloadDto>(data['data']);
    }
    if (dataClassName == 'OccupancyDistributionDto') {
      return deserialize<_i90.OccupancyDistributionDto>(data['data']);
    }
    if (dataClassName == 'PlannedSectionDto') {
      return deserialize<_i91.PlannedSectionDto>(data['data']);
    }
    if (dataClassName == 'Prerequisite') {
      return deserialize<_i92.Prerequisite>(data['data']);
    }
    if (dataClassName == 'RegisteredStudentDto') {
      return deserialize<_i93.RegisteredStudentDto>(data['data']);
    }
    if (dataClassName == 'RegistrationAdvisoryDto') {
      return deserialize<_i94.RegistrationAdvisoryDto>(data['data']);
    }
    if (dataClassName == 'RegistrationConditionDto') {
      return deserialize<_i95.RegistrationConditionDto>(data['data']);
    }
    if (dataClassName == 'RegistrationContextDto') {
      return deserialize<_i96.RegistrationContextDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEligibilityDto') {
      return deserialize<_i97.RegistrationEligibilityDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEvidenceDto') {
      return deserialize<_i98.RegistrationEvidenceDto>(data['data']);
    }
    if (dataClassName == 'RegistrationOrigin') {
      return deserialize<_i99.RegistrationOrigin>(data['data']);
    }
    if (dataClassName == 'RegistrationPlanCourseDto') {
      return deserialize<_i100.RegistrationPlanCourseDto>(data['data']);
    }
    if (dataClassName == 'RegistrationRecommendationDto') {
      return deserialize<_i101.RegistrationRecommendationDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionCheckDto') {
      return deserialize<_i102.RegistrationSectionCheckDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionSearchItemDto') {
      return deserialize<_i103.RegistrationSectionSearchItemDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionSearchPageDto') {
      return deserialize<_i104.RegistrationSectionSearchPageDto>(data['data']);
    }
    if (dataClassName == 'RegistrationWindowSummaryDto') {
      return deserialize<_i105.RegistrationWindowSummaryDto>(data['data']);
    }
    if (dataClassName == 'Room') {
      return deserialize<_i106.Room>(data['data']);
    }
    if (dataClassName == 'SectionGradeRowDto') {
      return deserialize<_i107.SectionGradeRowDto>(data['data']);
    }
    if (dataClassName == 'SectionGradeSheetDto') {
      return deserialize<_i108.SectionGradeSheetDto>(data['data']);
    }
    if (dataClassName == 'SectionStatusCountDto') {
      return deserialize<_i109.SectionStatusCountDto>(data['data']);
    }
    if (dataClassName == 'Specialization') {
      return deserialize<_i110.Specialization>(data['data']);
    }
    if (dataClassName == 'Student') {
      return deserialize<_i111.Student>(data['data']);
    }
    if (dataClassName == 'StudentCurriculumAssignmentDto') {
      return deserialize<_i112.StudentCurriculumAssignmentDto>(data['data']);
    }
    if (dataClassName == 'StudentEnrollmentDto') {
      return deserialize<_i113.StudentEnrollmentDto>(data['data']);
    }
    if (dataClassName == 'StudentRegistrationPlanDto') {
      return deserialize<_i114.StudentRegistrationPlanDto>(data['data']);
    }
    if (dataClassName == 'StudentTermAnalyticsDto') {
      return deserialize<_i115.StudentTermAnalyticsDto>(data['data']);
    }
    if (dataClassName == 'StudentTermResultDto') {
      return deserialize<_i116.StudentTermResultDto>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapCourse') {
      return deserialize<_i117.StudyRoadmapCourse>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapCourseReference') {
      return deserialize<_i118.StudyRoadmapCourseReference>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapElectiveGroup') {
      return deserialize<_i119.StudyRoadmapElectiveGroup>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapProgram') {
      return deserialize<_i120.StudyRoadmapProgram>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapResponse') {
      return deserialize<_i121.StudyRoadmapResponse>(data['data']);
    }
    if (dataClassName == 'StudyRoadmapSemester') {
      return deserialize<_i122.StudyRoadmapSemester>(data['data']);
    }
    if (dataClassName == 'TermAutoAssignmentCourseRow') {
      return deserialize<_i123.TermAutoAssignmentCourseRow>(data['data']);
    }
    if (dataClassName == 'TermAutoAssignmentResult') {
      return deserialize<_i124.TermAutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'TermAutoAssignmentUnassigned') {
      return deserialize<_i125.TermAutoAssignmentUnassigned>(data['data']);
    }
    if (dataClassName == 'TermOfferingCohortDto') {
      return deserialize<_i126.TermOfferingCohortDto>(data['data']);
    }
    if (dataClassName == 'TermOfferingItemDto') {
      return deserialize<_i127.TermOfferingItemDto>(data['data']);
    }
    if (dataClassName == 'TermOfferingPhaseDto') {
      return deserialize<_i128.TermOfferingPhaseDto>(data['data']);
    }
    if (dataClassName == 'TermOfferingSuggestionDto') {
      return deserialize<_i129.TermOfferingSuggestionDto>(data['data']);
    }
    if (dataClassName == 'TermPlanIssueDto') {
      return deserialize<_i130.TermPlanIssueDto>(data['data']);
    }
    if (dataClassName == 'TermSectionDraftInput') {
      return deserialize<_i131.TermSectionDraftInput>(data['data']);
    }
    if (dataClassName == 'TermSectionPlanInput') {
      return deserialize<_i132.TermSectionPlanInput>(data['data']);
    }
    if (dataClassName == 'TermSectionPlanItem') {
      return deserialize<_i133.TermSectionPlanItem>(data['data']);
    }
    if (dataClassName == 'TermSectionPlanResult') {
      return deserialize<_i134.TermSectionPlanResult>(data['data']);
    }
    if (dataClassName == 'TimetableSlot') {
      return deserialize<_i135.TimetableSlot>(data['data']);
    }
    if (dataClassName == 'TimetableSlotDto') {
      return deserialize<_i136.TimetableSlotDto>(data['data']);
    }
    if (dataClassName == 'UserAccount') {
      return deserialize<_i137.UserAccount>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _i2.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i3.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i4.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _i1.Table? getTableForType(Type t) {
    {
      var table = _i3.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i4.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i2.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i8.AcademicTerm:
        return _i8.AcademicTerm.t;
      case _i9.AcademicTermCourse:
        return _i9.AcademicTermCourse.t;
      case _i26.AuditLog:
        return _i26.AuditLog.t;
      case _i37.ChatbotConversation:
        return _i37.ChatbotConversation.t;
      case _i38.ChatbotMessage:
        return _i38.ChatbotMessage.t;
      case _i41.ChatbotRequest:
        return _i41.ChatbotRequest.t;
      case _i42.Course:
        return _i42.Course.t;
      case _i43.CourseDepartment:
        return _i43.CourseDepartment.t;
      case _i46.CourseSection:
        return _i46.CourseSection.t;
      case _i52.Curriculum:
        return _i52.Curriculum.t;
      case _i53.CurriculumCourseRelation:
        return _i53.CurriculumCourseRelation.t;
      case _i57.CurriculumGroup:
        return _i57.CurriculumGroup.t;
      case _i58.CurriculumItem:
        return _i58.CurriculumItem.t;
      case _i60.CurriculumItemMembership:
        return _i60.CurriculumItemMembership.t;
      case _i61.CurriculumPlanSlot:
        return _i61.CurriculumPlanSlot.t;
      case _i62.CurriculumSemester:
        return _i62.CurriculumSemester.t;
      case _i63.CurriculumVersion:
        return _i63.CurriculumVersion.t;
      case _i65.Department:
        return _i65.Department.t;
      case _i70.Enrollment:
        return _i70.Enrollment.t;
      case _i72.Faculty:
        return _i72.Faculty.t;
      case _i74.GradeEntryEvent:
        return _i74.GradeEntryEvent.t;
      case _i82.Lecturer:
        return _i82.Lecturer.t;
      case _i92.Prerequisite:
        return _i92.Prerequisite.t;
      case _i106.Room:
        return _i106.Room.t;
      case _i110.Specialization:
        return _i110.Specialization.t;
      case _i111.Student:
        return _i111.Student.t;
      case _i135.TimetableSlot:
        return _i135.TimetableSlot.t;
      case _i137.UserAccount:
        return _i137.UserAccount.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'smart_course_registration_chatbot';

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
      return _i3.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _i4.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}

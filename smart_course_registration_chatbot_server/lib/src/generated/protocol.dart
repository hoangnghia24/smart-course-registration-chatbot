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
import 'account_role.dart' as _i12;
import 'account_status.dart' as _i13;
import 'admin_curriculum_dto.dart' as _i14;
import 'admin_curriculum_group_dto.dart' as _i15;
import 'admin_curriculum_item_dto.dart' as _i16;
import 'admin_curriculum_version_detail_dto.dart' as _i17;
import 'admin_curriculum_version_summary_dto.dart' as _i18;
import 'app_exception.dart' as _i19;
import 'audit_log.dart' as _i20;
import 'audit_log_dto.dart' as _i21;
import 'audit_log_page_dto.dart' as _i22;
import 'auto_assignment_request.dart' as _i23;
import 'auto_assignment_result.dart' as _i24;
import 'auto_assignment_section_result.dart' as _i25;
import 'auto_assignment_student_result.dart' as _i26;
import 'chatbot_conversation.dart' as _i27;
import 'chatbot_message.dart' as _i28;
import 'chatbot_message_role.dart' as _i29;
import 'chatbot_reply_dto.dart' as _i30;
import 'chatbot_request.dart' as _i31;
import 'course.dart' as _i32;
import 'course_dto.dart' as _i33;
import 'course_item_dto.dart' as _i34;
import 'course_section.dart' as _i35;
import 'course_section_dto.dart' as _i36;
import 'course_section_input.dart' as _i37;
import 'course_section_page_dto.dart' as _i38;
import 'current_user_dto.dart' as _i39;
import 'curriculum.dart' as _i40;
import 'curriculum_details_dto.dart' as _i41;
import 'curriculum_draft_input.dart' as _i42;
import 'curriculum_dto.dart' as _i43;
import 'curriculum_group.dart' as _i44;
import 'curriculum_item.dart' as _i45;
import 'curriculum_item_detail_dto.dart' as _i46;
import 'curriculum_item_membership.dart' as _i47;
import 'curriculum_plan_slot.dart' as _i48;
import 'curriculum_version.dart' as _i49;
import 'curriculum_version_dto.dart' as _i50;
import 'enrollment.dart' as _i51;
import 'enrollment_source.dart' as _i52;
import 'faculty.dart' as _i53;
import 'grade_entry_event.dart' as _i54;
import 'grade_history_dto.dart' as _i55;
import 'grade_preview_dto.dart' as _i56;
import 'grade_preview_row_dto.dart' as _i57;
import 'grade_validation_error_dto.dart' as _i58;
import 'grade_window_status_dto.dart' as _i59;
import 'greetings/greeting.dart' as _i60;
import 'lecturer.dart' as _i61;
import 'lecturer_dto.dart' as _i62;
import 'lecturer_page_dto.dart' as _i63;
import 'lecturer_status.dart' as _i64;
import 'prerequisite.dart' as _i65;
import 'registered_student_dto.dart' as _i66;
import 'registration_advisory_dto.dart' as _i67;
import 'registration_condition_dto.dart' as _i68;
import 'registration_context_dto.dart' as _i69;
import 'registration_eligibility_dto.dart' as _i70;
import 'registration_evidence_dto.dart' as _i71;
import 'registration_origin.dart' as _i72;
import 'registration_plan_course_dto.dart' as _i73;
import 'registration_recommendation_dto.dart' as _i74;
import 'registration_section_check_dto.dart' as _i75;
import 'specialization.dart' as _i76;
import 'student.dart' as _i77;
import 'student_curriculum_assignment_dto.dart' as _i78;
import 'student_enrollment_dto.dart' as _i79;
import 'student_registration_plan_dto.dart' as _i80;
import 'timetable_slot.dart' as _i81;
import 'timetable_slot_dto.dart' as _i82;
import 'user_account.dart' as _i83;
import 'package:smart_course_registration_chatbot_server/src/generated/academic_term_course_dto.dart'
    as _i84;
import 'package:smart_course_registration_chatbot_server/src/generated/academic_term.dart'
    as _i85;
import 'package:smart_course_registration_chatbot_server/src/generated/course_dto.dart'
    as _i86;
import 'package:smart_course_registration_chatbot_server/src/generated/grade_history_dto.dart'
    as _i87;
import 'package:smart_course_registration_chatbot_server/src/generated/registered_student_dto.dart'
    as _i88;
import 'package:smart_course_registration_chatbot_server/src/generated/course_section_dto.dart'
    as _i89;
import 'package:smart_course_registration_chatbot_server/src/generated/admin_curriculum_dto.dart'
    as _i90;
import 'package:smart_course_registration_chatbot_server/src/generated/student_enrollment_dto.dart'
    as _i91;
import 'package:smart_course_registration_chatbot_server/src/generated/registration_recommendation_dto.dart'
    as _i92;
export 'academic_course_attempt_dto.dart';
export 'academic_course_progress_dto.dart';
export 'academic_progress_dto.dart';
export 'academic_term.dart';
export 'academic_term_course.dart';
export 'academic_term_course_dto.dart';
export 'academic_term_input.dart';
export 'account_role.dart';
export 'account_status.dart';
export 'admin_curriculum_dto.dart';
export 'admin_curriculum_group_dto.dart';
export 'admin_curriculum_item_dto.dart';
export 'admin_curriculum_version_detail_dto.dart';
export 'admin_curriculum_version_summary_dto.dart';
export 'app_exception.dart';
export 'audit_log.dart';
export 'audit_log_dto.dart';
export 'audit_log_page_dto.dart';
export 'auto_assignment_request.dart';
export 'auto_assignment_result.dart';
export 'auto_assignment_section_result.dart';
export 'auto_assignment_student_result.dart';
export 'chatbot_conversation.dart';
export 'chatbot_message.dart';
export 'chatbot_message_role.dart';
export 'chatbot_reply_dto.dart';
export 'chatbot_request.dart';
export 'course.dart';
export 'course_dto.dart';
export 'course_item_dto.dart';
export 'course_section.dart';
export 'course_section_dto.dart';
export 'course_section_input.dart';
export 'course_section_page_dto.dart';
export 'current_user_dto.dart';
export 'curriculum.dart';
export 'curriculum_details_dto.dart';
export 'curriculum_draft_input.dart';
export 'curriculum_dto.dart';
export 'curriculum_group.dart';
export 'curriculum_item.dart';
export 'curriculum_item_detail_dto.dart';
export 'curriculum_item_membership.dart';
export 'curriculum_plan_slot.dart';
export 'curriculum_version.dart';
export 'curriculum_version_dto.dart';
export 'enrollment.dart';
export 'enrollment_source.dart';
export 'faculty.dart';
export 'grade_entry_event.dart';
export 'grade_history_dto.dart';
export 'grade_preview_dto.dart';
export 'grade_preview_row_dto.dart';
export 'grade_validation_error_dto.dart';
export 'grade_window_status_dto.dart';
export 'greetings/greeting.dart';
export 'lecturer.dart';
export 'lecturer_dto.dart';
export 'lecturer_page_dto.dart';
export 'lecturer_status.dart';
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
export 'specialization.dart';
export 'student.dart';
export 'student_curriculum_assignment_dto.dart';
export 'student_enrollment_dto.dart';
export 'student_registration_plan_dto.dart';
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
          name: 'registrationStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'registrationEndAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'adjustmentStartAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'adjustmentEndAt',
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
          name: 'status',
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
          isNullable: false,
          dartType: 'int',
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
    if (t == _i12.AccountRole) {
      return _i12.AccountRole.fromJson(data) as T;
    }
    if (t == _i13.AccountStatus) {
      return _i13.AccountStatus.fromJson(data) as T;
    }
    if (t == _i14.AdminCurriculumDto) {
      return _i14.AdminCurriculumDto.fromJson(data) as T;
    }
    if (t == _i15.AdminCurriculumGroupDto) {
      return _i15.AdminCurriculumGroupDto.fromJson(data) as T;
    }
    if (t == _i16.AdminCurriculumItemDto) {
      return _i16.AdminCurriculumItemDto.fromJson(data) as T;
    }
    if (t == _i17.AdminCurriculumVersionDetailDto) {
      return _i17.AdminCurriculumVersionDetailDto.fromJson(data) as T;
    }
    if (t == _i18.AdminCurriculumVersionSummaryDto) {
      return _i18.AdminCurriculumVersionSummaryDto.fromJson(data) as T;
    }
    if (t == _i19.AppException) {
      return _i19.AppException.fromJson(data) as T;
    }
    if (t == _i20.AuditLog) {
      return _i20.AuditLog.fromJson(data) as T;
    }
    if (t == _i21.AuditLogDto) {
      return _i21.AuditLogDto.fromJson(data) as T;
    }
    if (t == _i22.AuditLogPageDto) {
      return _i22.AuditLogPageDto.fromJson(data) as T;
    }
    if (t == _i23.AutoAssignmentRequest) {
      return _i23.AutoAssignmentRequest.fromJson(data) as T;
    }
    if (t == _i24.AutoAssignmentResult) {
      return _i24.AutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i25.AutoAssignmentSectionResult) {
      return _i25.AutoAssignmentSectionResult.fromJson(data) as T;
    }
    if (t == _i26.AutoAssignmentStudentResult) {
      return _i26.AutoAssignmentStudentResult.fromJson(data) as T;
    }
    if (t == _i27.ChatbotConversation) {
      return _i27.ChatbotConversation.fromJson(data) as T;
    }
    if (t == _i28.ChatbotMessage) {
      return _i28.ChatbotMessage.fromJson(data) as T;
    }
    if (t == _i29.ChatbotMessageRole) {
      return _i29.ChatbotMessageRole.fromJson(data) as T;
    }
    if (t == _i30.ChatbotReplyDto) {
      return _i30.ChatbotReplyDto.fromJson(data) as T;
    }
    if (t == _i31.ChatbotRequest) {
      return _i31.ChatbotRequest.fromJson(data) as T;
    }
    if (t == _i32.Course) {
      return _i32.Course.fromJson(data) as T;
    }
    if (t == _i33.CourseDto) {
      return _i33.CourseDto.fromJson(data) as T;
    }
    if (t == _i34.CourseItemDto) {
      return _i34.CourseItemDto.fromJson(data) as T;
    }
    if (t == _i35.CourseSection) {
      return _i35.CourseSection.fromJson(data) as T;
    }
    if (t == _i36.CourseSectionDto) {
      return _i36.CourseSectionDto.fromJson(data) as T;
    }
    if (t == _i37.CourseSectionInput) {
      return _i37.CourseSectionInput.fromJson(data) as T;
    }
    if (t == _i38.CourseSectionPageDto) {
      return _i38.CourseSectionPageDto.fromJson(data) as T;
    }
    if (t == _i39.CurrentUserDto) {
      return _i39.CurrentUserDto.fromJson(data) as T;
    }
    if (t == _i40.Curriculum) {
      return _i40.Curriculum.fromJson(data) as T;
    }
    if (t == _i41.CurriculumDetailsDto) {
      return _i41.CurriculumDetailsDto.fromJson(data) as T;
    }
    if (t == _i42.CurriculumDraftInput) {
      return _i42.CurriculumDraftInput.fromJson(data) as T;
    }
    if (t == _i43.CurriculumDto) {
      return _i43.CurriculumDto.fromJson(data) as T;
    }
    if (t == _i44.CurriculumGroup) {
      return _i44.CurriculumGroup.fromJson(data) as T;
    }
    if (t == _i45.CurriculumItem) {
      return _i45.CurriculumItem.fromJson(data) as T;
    }
    if (t == _i46.CurriculumItemDetailDto) {
      return _i46.CurriculumItemDetailDto.fromJson(data) as T;
    }
    if (t == _i47.CurriculumItemMembership) {
      return _i47.CurriculumItemMembership.fromJson(data) as T;
    }
    if (t == _i48.CurriculumPlanSlot) {
      return _i48.CurriculumPlanSlot.fromJson(data) as T;
    }
    if (t == _i49.CurriculumVersion) {
      return _i49.CurriculumVersion.fromJson(data) as T;
    }
    if (t == _i50.CurriculumVersionDto) {
      return _i50.CurriculumVersionDto.fromJson(data) as T;
    }
    if (t == _i51.Enrollment) {
      return _i51.Enrollment.fromJson(data) as T;
    }
    if (t == _i52.EnrollmentSource) {
      return _i52.EnrollmentSource.fromJson(data) as T;
    }
    if (t == _i53.Faculty) {
      return _i53.Faculty.fromJson(data) as T;
    }
    if (t == _i54.GradeEntryEvent) {
      return _i54.GradeEntryEvent.fromJson(data) as T;
    }
    if (t == _i55.GradeHistoryDto) {
      return _i55.GradeHistoryDto.fromJson(data) as T;
    }
    if (t == _i56.GradePreviewDto) {
      return _i56.GradePreviewDto.fromJson(data) as T;
    }
    if (t == _i57.GradePreviewRowDto) {
      return _i57.GradePreviewRowDto.fromJson(data) as T;
    }
    if (t == _i58.GradeValidationErrorDto) {
      return _i58.GradeValidationErrorDto.fromJson(data) as T;
    }
    if (t == _i59.GradeWindowStatusDto) {
      return _i59.GradeWindowStatusDto.fromJson(data) as T;
    }
    if (t == _i60.Greeting) {
      return _i60.Greeting.fromJson(data) as T;
    }
    if (t == _i61.Lecturer) {
      return _i61.Lecturer.fromJson(data) as T;
    }
    if (t == _i62.LecturerDto) {
      return _i62.LecturerDto.fromJson(data) as T;
    }
    if (t == _i63.LecturerPageDto) {
      return _i63.LecturerPageDto.fromJson(data) as T;
    }
    if (t == _i64.LecturerStatus) {
      return _i64.LecturerStatus.fromJson(data) as T;
    }
    if (t == _i65.Prerequisite) {
      return _i65.Prerequisite.fromJson(data) as T;
    }
    if (t == _i66.RegisteredStudentDto) {
      return _i66.RegisteredStudentDto.fromJson(data) as T;
    }
    if (t == _i67.RegistrationAdvisoryDto) {
      return _i67.RegistrationAdvisoryDto.fromJson(data) as T;
    }
    if (t == _i68.RegistrationConditionDto) {
      return _i68.RegistrationConditionDto.fromJson(data) as T;
    }
    if (t == _i69.RegistrationContextDto) {
      return _i69.RegistrationContextDto.fromJson(data) as T;
    }
    if (t == _i70.RegistrationEligibilityDto) {
      return _i70.RegistrationEligibilityDto.fromJson(data) as T;
    }
    if (t == _i71.RegistrationEvidenceDto) {
      return _i71.RegistrationEvidenceDto.fromJson(data) as T;
    }
    if (t == _i72.RegistrationOrigin) {
      return _i72.RegistrationOrigin.fromJson(data) as T;
    }
    if (t == _i73.RegistrationPlanCourseDto) {
      return _i73.RegistrationPlanCourseDto.fromJson(data) as T;
    }
    if (t == _i74.RegistrationRecommendationDto) {
      return _i74.RegistrationRecommendationDto.fromJson(data) as T;
    }
    if (t == _i75.RegistrationSectionCheckDto) {
      return _i75.RegistrationSectionCheckDto.fromJson(data) as T;
    }
    if (t == _i76.Specialization) {
      return _i76.Specialization.fromJson(data) as T;
    }
    if (t == _i77.Student) {
      return _i77.Student.fromJson(data) as T;
    }
    if (t == _i78.StudentCurriculumAssignmentDto) {
      return _i78.StudentCurriculumAssignmentDto.fromJson(data) as T;
    }
    if (t == _i79.StudentEnrollmentDto) {
      return _i79.StudentEnrollmentDto.fromJson(data) as T;
    }
    if (t == _i80.StudentRegistrationPlanDto) {
      return _i80.StudentRegistrationPlanDto.fromJson(data) as T;
    }
    if (t == _i81.TimetableSlot) {
      return _i81.TimetableSlot.fromJson(data) as T;
    }
    if (t == _i82.TimetableSlotDto) {
      return _i82.TimetableSlotDto.fromJson(data) as T;
    }
    if (t == _i83.UserAccount) {
      return _i83.UserAccount.fromJson(data) as T;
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
    if (t == _i1.getType<_i12.AccountRole?>()) {
      return (data != null ? _i12.AccountRole.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.AccountStatus?>()) {
      return (data != null ? _i13.AccountStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.AdminCurriculumDto?>()) {
      return (data != null ? _i14.AdminCurriculumDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i15.AdminCurriculumGroupDto?>()) {
      return (data != null ? _i15.AdminCurriculumGroupDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i16.AdminCurriculumItemDto?>()) {
      return (data != null ? _i16.AdminCurriculumItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i17.AdminCurriculumVersionDetailDto?>()) {
      return (data != null
              ? _i17.AdminCurriculumVersionDetailDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i18.AdminCurriculumVersionSummaryDto?>()) {
      return (data != null
              ? _i18.AdminCurriculumVersionSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i19.AppException?>()) {
      return (data != null ? _i19.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.AuditLog?>()) {
      return (data != null ? _i20.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.AuditLogDto?>()) {
      return (data != null ? _i21.AuditLogDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.AuditLogPageDto?>()) {
      return (data != null ? _i22.AuditLogPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.AutoAssignmentRequest?>()) {
      return (data != null ? _i23.AutoAssignmentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i24.AutoAssignmentResult?>()) {
      return (data != null ? _i24.AutoAssignmentResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.AutoAssignmentSectionResult?>()) {
      return (data != null
              ? _i25.AutoAssignmentSectionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i26.AutoAssignmentStudentResult?>()) {
      return (data != null
              ? _i26.AutoAssignmentStudentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i27.ChatbotConversation?>()) {
      return (data != null ? _i27.ChatbotConversation.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i28.ChatbotMessage?>()) {
      return (data != null ? _i28.ChatbotMessage.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.ChatbotMessageRole?>()) {
      return (data != null ? _i29.ChatbotMessageRole.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i30.ChatbotReplyDto?>()) {
      return (data != null ? _i30.ChatbotReplyDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.ChatbotRequest?>()) {
      return (data != null ? _i31.ChatbotRequest.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.Course?>()) {
      return (data != null ? _i32.Course.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.CourseDto?>()) {
      return (data != null ? _i33.CourseDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.CourseItemDto?>()) {
      return (data != null ? _i34.CourseItemDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.CourseSection?>()) {
      return (data != null ? _i35.CourseSection.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.CourseSectionDto?>()) {
      return (data != null ? _i36.CourseSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.CourseSectionInput?>()) {
      return (data != null ? _i37.CourseSectionInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i38.CourseSectionPageDto?>()) {
      return (data != null ? _i38.CourseSectionPageDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i39.CurrentUserDto?>()) {
      return (data != null ? _i39.CurrentUserDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i40.Curriculum?>()) {
      return (data != null ? _i40.Curriculum.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.CurriculumDetailsDto?>()) {
      return (data != null ? _i41.CurriculumDetailsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i42.CurriculumDraftInput?>()) {
      return (data != null ? _i42.CurriculumDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i43.CurriculumDto?>()) {
      return (data != null ? _i43.CurriculumDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i44.CurriculumGroup?>()) {
      return (data != null ? _i44.CurriculumGroup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.CurriculumItem?>()) {
      return (data != null ? _i45.CurriculumItem.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.CurriculumItemDetailDto?>()) {
      return (data != null ? _i46.CurriculumItemDetailDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i47.CurriculumItemMembership?>()) {
      return (data != null
              ? _i47.CurriculumItemMembership.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i48.CurriculumPlanSlot?>()) {
      return (data != null ? _i48.CurriculumPlanSlot.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i49.CurriculumVersion?>()) {
      return (data != null ? _i49.CurriculumVersion.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i50.CurriculumVersionDto?>()) {
      return (data != null ? _i50.CurriculumVersionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i51.Enrollment?>()) {
      return (data != null ? _i51.Enrollment.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i52.EnrollmentSource?>()) {
      return (data != null ? _i52.EnrollmentSource.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i53.Faculty?>()) {
      return (data != null ? _i53.Faculty.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i54.GradeEntryEvent?>()) {
      return (data != null ? _i54.GradeEntryEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i55.GradeHistoryDto?>()) {
      return (data != null ? _i55.GradeHistoryDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i56.GradePreviewDto?>()) {
      return (data != null ? _i56.GradePreviewDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i57.GradePreviewRowDto?>()) {
      return (data != null ? _i57.GradePreviewRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i58.GradeValidationErrorDto?>()) {
      return (data != null ? _i58.GradeValidationErrorDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i59.GradeWindowStatusDto?>()) {
      return (data != null ? _i59.GradeWindowStatusDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i60.Greeting?>()) {
      return (data != null ? _i60.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i61.Lecturer?>()) {
      return (data != null ? _i61.Lecturer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i62.LecturerDto?>()) {
      return (data != null ? _i62.LecturerDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i63.LecturerPageDto?>()) {
      return (data != null ? _i63.LecturerPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i64.LecturerStatus?>()) {
      return (data != null ? _i64.LecturerStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i65.Prerequisite?>()) {
      return (data != null ? _i65.Prerequisite.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i66.RegisteredStudentDto?>()) {
      return (data != null ? _i66.RegisteredStudentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i67.RegistrationAdvisoryDto?>()) {
      return (data != null ? _i67.RegistrationAdvisoryDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i68.RegistrationConditionDto?>()) {
      return (data != null
              ? _i68.RegistrationConditionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i69.RegistrationContextDto?>()) {
      return (data != null ? _i69.RegistrationContextDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i70.RegistrationEligibilityDto?>()) {
      return (data != null
              ? _i70.RegistrationEligibilityDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i71.RegistrationEvidenceDto?>()) {
      return (data != null ? _i71.RegistrationEvidenceDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i72.RegistrationOrigin?>()) {
      return (data != null ? _i72.RegistrationOrigin.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i73.RegistrationPlanCourseDto?>()) {
      return (data != null
              ? _i73.RegistrationPlanCourseDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i74.RegistrationRecommendationDto?>()) {
      return (data != null
              ? _i74.RegistrationRecommendationDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i75.RegistrationSectionCheckDto?>()) {
      return (data != null
              ? _i75.RegistrationSectionCheckDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i76.Specialization?>()) {
      return (data != null ? _i76.Specialization.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i77.Student?>()) {
      return (data != null ? _i77.Student.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i78.StudentCurriculumAssignmentDto?>()) {
      return (data != null
              ? _i78.StudentCurriculumAssignmentDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i79.StudentEnrollmentDto?>()) {
      return (data != null ? _i79.StudentEnrollmentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i80.StudentRegistrationPlanDto?>()) {
      return (data != null
              ? _i80.StudentRegistrationPlanDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i81.TimetableSlot?>()) {
      return (data != null ? _i81.TimetableSlot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i82.TimetableSlotDto?>()) {
      return (data != null ? _i82.TimetableSlotDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i83.UserAccount?>()) {
      return (data != null ? _i83.UserAccount.fromJson(data) : null) as T;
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
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == _i1.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i18.AdminCurriculumVersionSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i18.AdminCurriculumVersionSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i15.AdminCurriculumGroupDto>) {
      return (data as List)
              .map((e) => deserialize<_i15.AdminCurriculumGroupDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i16.AdminCurriculumItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i16.AdminCurriculumItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i21.AuditLogDto>) {
      return (data as List)
              .map((e) => deserialize<_i21.AuditLogDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i25.AutoAssignmentSectionResult>) {
      return (data as List)
              .map((e) => deserialize<_i25.AutoAssignmentSectionResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i26.AutoAssignmentStudentResult>) {
      return (data as List)
              .map((e) => deserialize<_i26.AutoAssignmentStudentResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i82.TimetableSlotDto>) {
      return (data as List)
              .map((e) => deserialize<_i82.TimetableSlotDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i36.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i36.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i46.CurriculumItemDetailDto>) {
      return (data as List)
              .map((e) => deserialize<_i46.CurriculumItemDetailDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i57.GradePreviewRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i57.GradePreviewRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i58.GradeValidationErrorDto>) {
      return (data as List)
              .map((e) => deserialize<_i58.GradeValidationErrorDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i62.LecturerDto>) {
      return (data as List)
              .map((e) => deserialize<_i62.LecturerDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i74.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i74.RegistrationRecommendationDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i68.RegistrationConditionDto>) {
      return (data as List)
              .map((e) => deserialize<_i68.RegistrationConditionDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i68.RegistrationConditionDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i68.RegistrationConditionDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i71.RegistrationEvidenceDto>) {
      return (data as List)
              .map((e) => deserialize<_i71.RegistrationEvidenceDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i71.RegistrationEvidenceDto>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i71.RegistrationEvidenceDto>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i75.RegistrationSectionCheckDto>) {
      return (data as List)
              .map((e) => deserialize<_i75.RegistrationSectionCheckDto>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i75.RegistrationSectionCheckDto>?>()) {
      return (data != null
              ? (data as List)
                    .map(
                      (e) => deserialize<_i75.RegistrationSectionCheckDto>(e),
                    )
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i73.RegistrationPlanCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i73.RegistrationPlanCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i84.AcademicTermCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i84.AcademicTermCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i85.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i85.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i86.CourseDto>) {
      return (data as List).map((e) => deserialize<_i86.CourseDto>(e)).toList()
          as T;
    }
    if (t == List<_i87.GradeHistoryDto>) {
      return (data as List)
              .map((e) => deserialize<_i87.GradeHistoryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i88.RegisteredStudentDto>) {
      return (data as List)
              .map((e) => deserialize<_i88.RegisteredStudentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i89.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i89.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i90.AdminCurriculumDto>) {
      return (data as List)
              .map((e) => deserialize<_i90.AdminCurriculumDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i91.StudentEnrollmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i91.StudentEnrollmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i92.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i92.RegistrationRecommendationDto>(e))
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
      _i12.AccountRole => 'AccountRole',
      _i13.AccountStatus => 'AccountStatus',
      _i14.AdminCurriculumDto => 'AdminCurriculumDto',
      _i15.AdminCurriculumGroupDto => 'AdminCurriculumGroupDto',
      _i16.AdminCurriculumItemDto => 'AdminCurriculumItemDto',
      _i17.AdminCurriculumVersionDetailDto => 'AdminCurriculumVersionDetailDto',
      _i18.AdminCurriculumVersionSummaryDto =>
        'AdminCurriculumVersionSummaryDto',
      _i19.AppException => 'AppException',
      _i20.AuditLog => 'AuditLog',
      _i21.AuditLogDto => 'AuditLogDto',
      _i22.AuditLogPageDto => 'AuditLogPageDto',
      _i23.AutoAssignmentRequest => 'AutoAssignmentRequest',
      _i24.AutoAssignmentResult => 'AutoAssignmentResult',
      _i25.AutoAssignmentSectionResult => 'AutoAssignmentSectionResult',
      _i26.AutoAssignmentStudentResult => 'AutoAssignmentStudentResult',
      _i27.ChatbotConversation => 'ChatbotConversation',
      _i28.ChatbotMessage => 'ChatbotMessage',
      _i29.ChatbotMessageRole => 'ChatbotMessageRole',
      _i30.ChatbotReplyDto => 'ChatbotReplyDto',
      _i31.ChatbotRequest => 'ChatbotRequest',
      _i32.Course => 'Course',
      _i33.CourseDto => 'CourseDto',
      _i34.CourseItemDto => 'CourseItemDto',
      _i35.CourseSection => 'CourseSection',
      _i36.CourseSectionDto => 'CourseSectionDto',
      _i37.CourseSectionInput => 'CourseSectionInput',
      _i38.CourseSectionPageDto => 'CourseSectionPageDto',
      _i39.CurrentUserDto => 'CurrentUserDto',
      _i40.Curriculum => 'Curriculum',
      _i41.CurriculumDetailsDto => 'CurriculumDetailsDto',
      _i42.CurriculumDraftInput => 'CurriculumDraftInput',
      _i43.CurriculumDto => 'CurriculumDto',
      _i44.CurriculumGroup => 'CurriculumGroup',
      _i45.CurriculumItem => 'CurriculumItem',
      _i46.CurriculumItemDetailDto => 'CurriculumItemDetailDto',
      _i47.CurriculumItemMembership => 'CurriculumItemMembership',
      _i48.CurriculumPlanSlot => 'CurriculumPlanSlot',
      _i49.CurriculumVersion => 'CurriculumVersion',
      _i50.CurriculumVersionDto => 'CurriculumVersionDto',
      _i51.Enrollment => 'Enrollment',
      _i52.EnrollmentSource => 'EnrollmentSource',
      _i53.Faculty => 'Faculty',
      _i54.GradeEntryEvent => 'GradeEntryEvent',
      _i55.GradeHistoryDto => 'GradeHistoryDto',
      _i56.GradePreviewDto => 'GradePreviewDto',
      _i57.GradePreviewRowDto => 'GradePreviewRowDto',
      _i58.GradeValidationErrorDto => 'GradeValidationErrorDto',
      _i59.GradeWindowStatusDto => 'GradeWindowStatusDto',
      _i60.Greeting => 'Greeting',
      _i61.Lecturer => 'Lecturer',
      _i62.LecturerDto => 'LecturerDto',
      _i63.LecturerPageDto => 'LecturerPageDto',
      _i64.LecturerStatus => 'LecturerStatus',
      _i65.Prerequisite => 'Prerequisite',
      _i66.RegisteredStudentDto => 'RegisteredStudentDto',
      _i67.RegistrationAdvisoryDto => 'RegistrationAdvisoryDto',
      _i68.RegistrationConditionDto => 'RegistrationConditionDto',
      _i69.RegistrationContextDto => 'RegistrationContextDto',
      _i70.RegistrationEligibilityDto => 'RegistrationEligibilityDto',
      _i71.RegistrationEvidenceDto => 'RegistrationEvidenceDto',
      _i72.RegistrationOrigin => 'RegistrationOrigin',
      _i73.RegistrationPlanCourseDto => 'RegistrationPlanCourseDto',
      _i74.RegistrationRecommendationDto => 'RegistrationRecommendationDto',
      _i75.RegistrationSectionCheckDto => 'RegistrationSectionCheckDto',
      _i76.Specialization => 'Specialization',
      _i77.Student => 'Student',
      _i78.StudentCurriculumAssignmentDto => 'StudentCurriculumAssignmentDto',
      _i79.StudentEnrollmentDto => 'StudentEnrollmentDto',
      _i80.StudentRegistrationPlanDto => 'StudentRegistrationPlanDto',
      _i81.TimetableSlot => 'TimetableSlot',
      _i82.TimetableSlotDto => 'TimetableSlotDto',
      _i83.UserAccount => 'UserAccount',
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
      case _i12.AccountRole():
        return 'AccountRole';
      case _i13.AccountStatus():
        return 'AccountStatus';
      case _i14.AdminCurriculumDto():
        return 'AdminCurriculumDto';
      case _i15.AdminCurriculumGroupDto():
        return 'AdminCurriculumGroupDto';
      case _i16.AdminCurriculumItemDto():
        return 'AdminCurriculumItemDto';
      case _i17.AdminCurriculumVersionDetailDto():
        return 'AdminCurriculumVersionDetailDto';
      case _i18.AdminCurriculumVersionSummaryDto():
        return 'AdminCurriculumVersionSummaryDto';
      case _i19.AppException():
        return 'AppException';
      case _i20.AuditLog():
        return 'AuditLog';
      case _i21.AuditLogDto():
        return 'AuditLogDto';
      case _i22.AuditLogPageDto():
        return 'AuditLogPageDto';
      case _i23.AutoAssignmentRequest():
        return 'AutoAssignmentRequest';
      case _i24.AutoAssignmentResult():
        return 'AutoAssignmentResult';
      case _i25.AutoAssignmentSectionResult():
        return 'AutoAssignmentSectionResult';
      case _i26.AutoAssignmentStudentResult():
        return 'AutoAssignmentStudentResult';
      case _i27.ChatbotConversation():
        return 'ChatbotConversation';
      case _i28.ChatbotMessage():
        return 'ChatbotMessage';
      case _i29.ChatbotMessageRole():
        return 'ChatbotMessageRole';
      case _i30.ChatbotReplyDto():
        return 'ChatbotReplyDto';
      case _i31.ChatbotRequest():
        return 'ChatbotRequest';
      case _i32.Course():
        return 'Course';
      case _i33.CourseDto():
        return 'CourseDto';
      case _i34.CourseItemDto():
        return 'CourseItemDto';
      case _i35.CourseSection():
        return 'CourseSection';
      case _i36.CourseSectionDto():
        return 'CourseSectionDto';
      case _i37.CourseSectionInput():
        return 'CourseSectionInput';
      case _i38.CourseSectionPageDto():
        return 'CourseSectionPageDto';
      case _i39.CurrentUserDto():
        return 'CurrentUserDto';
      case _i40.Curriculum():
        return 'Curriculum';
      case _i41.CurriculumDetailsDto():
        return 'CurriculumDetailsDto';
      case _i42.CurriculumDraftInput():
        return 'CurriculumDraftInput';
      case _i43.CurriculumDto():
        return 'CurriculumDto';
      case _i44.CurriculumGroup():
        return 'CurriculumGroup';
      case _i45.CurriculumItem():
        return 'CurriculumItem';
      case _i46.CurriculumItemDetailDto():
        return 'CurriculumItemDetailDto';
      case _i47.CurriculumItemMembership():
        return 'CurriculumItemMembership';
      case _i48.CurriculumPlanSlot():
        return 'CurriculumPlanSlot';
      case _i49.CurriculumVersion():
        return 'CurriculumVersion';
      case _i50.CurriculumVersionDto():
        return 'CurriculumVersionDto';
      case _i51.Enrollment():
        return 'Enrollment';
      case _i52.EnrollmentSource():
        return 'EnrollmentSource';
      case _i53.Faculty():
        return 'Faculty';
      case _i54.GradeEntryEvent():
        return 'GradeEntryEvent';
      case _i55.GradeHistoryDto():
        return 'GradeHistoryDto';
      case _i56.GradePreviewDto():
        return 'GradePreviewDto';
      case _i57.GradePreviewRowDto():
        return 'GradePreviewRowDto';
      case _i58.GradeValidationErrorDto():
        return 'GradeValidationErrorDto';
      case _i59.GradeWindowStatusDto():
        return 'GradeWindowStatusDto';
      case _i60.Greeting():
        return 'Greeting';
      case _i61.Lecturer():
        return 'Lecturer';
      case _i62.LecturerDto():
        return 'LecturerDto';
      case _i63.LecturerPageDto():
        return 'LecturerPageDto';
      case _i64.LecturerStatus():
        return 'LecturerStatus';
      case _i65.Prerequisite():
        return 'Prerequisite';
      case _i66.RegisteredStudentDto():
        return 'RegisteredStudentDto';
      case _i67.RegistrationAdvisoryDto():
        return 'RegistrationAdvisoryDto';
      case _i68.RegistrationConditionDto():
        return 'RegistrationConditionDto';
      case _i69.RegistrationContextDto():
        return 'RegistrationContextDto';
      case _i70.RegistrationEligibilityDto():
        return 'RegistrationEligibilityDto';
      case _i71.RegistrationEvidenceDto():
        return 'RegistrationEvidenceDto';
      case _i72.RegistrationOrigin():
        return 'RegistrationOrigin';
      case _i73.RegistrationPlanCourseDto():
        return 'RegistrationPlanCourseDto';
      case _i74.RegistrationRecommendationDto():
        return 'RegistrationRecommendationDto';
      case _i75.RegistrationSectionCheckDto():
        return 'RegistrationSectionCheckDto';
      case _i76.Specialization():
        return 'Specialization';
      case _i77.Student():
        return 'Student';
      case _i78.StudentCurriculumAssignmentDto():
        return 'StudentCurriculumAssignmentDto';
      case _i79.StudentEnrollmentDto():
        return 'StudentEnrollmentDto';
      case _i80.StudentRegistrationPlanDto():
        return 'StudentRegistrationPlanDto';
      case _i81.TimetableSlot():
        return 'TimetableSlot';
      case _i82.TimetableSlotDto():
        return 'TimetableSlotDto';
      case _i83.UserAccount():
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
    if (dataClassName == 'AccountRole') {
      return deserialize<_i12.AccountRole>(data['data']);
    }
    if (dataClassName == 'AccountStatus') {
      return deserialize<_i13.AccountStatus>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumDto') {
      return deserialize<_i14.AdminCurriculumDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumGroupDto') {
      return deserialize<_i15.AdminCurriculumGroupDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumItemDto') {
      return deserialize<_i16.AdminCurriculumItemDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionDetailDto') {
      return deserialize<_i17.AdminCurriculumVersionDetailDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionSummaryDto') {
      return deserialize<_i18.AdminCurriculumVersionSummaryDto>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i19.AppException>(data['data']);
    }
    if (dataClassName == 'AuditLog') {
      return deserialize<_i20.AuditLog>(data['data']);
    }
    if (dataClassName == 'AuditLogDto') {
      return deserialize<_i21.AuditLogDto>(data['data']);
    }
    if (dataClassName == 'AuditLogPageDto') {
      return deserialize<_i22.AuditLogPageDto>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentRequest') {
      return deserialize<_i23.AutoAssignmentRequest>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentResult') {
      return deserialize<_i24.AutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSectionResult') {
      return deserialize<_i25.AutoAssignmentSectionResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentStudentResult') {
      return deserialize<_i26.AutoAssignmentStudentResult>(data['data']);
    }
    if (dataClassName == 'ChatbotConversation') {
      return deserialize<_i27.ChatbotConversation>(data['data']);
    }
    if (dataClassName == 'ChatbotMessage') {
      return deserialize<_i28.ChatbotMessage>(data['data']);
    }
    if (dataClassName == 'ChatbotMessageRole') {
      return deserialize<_i29.ChatbotMessageRole>(data['data']);
    }
    if (dataClassName == 'ChatbotReplyDto') {
      return deserialize<_i30.ChatbotReplyDto>(data['data']);
    }
    if (dataClassName == 'ChatbotRequest') {
      return deserialize<_i31.ChatbotRequest>(data['data']);
    }
    if (dataClassName == 'Course') {
      return deserialize<_i32.Course>(data['data']);
    }
    if (dataClassName == 'CourseDto') {
      return deserialize<_i33.CourseDto>(data['data']);
    }
    if (dataClassName == 'CourseItemDto') {
      return deserialize<_i34.CourseItemDto>(data['data']);
    }
    if (dataClassName == 'CourseSection') {
      return deserialize<_i35.CourseSection>(data['data']);
    }
    if (dataClassName == 'CourseSectionDto') {
      return deserialize<_i36.CourseSectionDto>(data['data']);
    }
    if (dataClassName == 'CourseSectionInput') {
      return deserialize<_i37.CourseSectionInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionPageDto') {
      return deserialize<_i38.CourseSectionPageDto>(data['data']);
    }
    if (dataClassName == 'CurrentUserDto') {
      return deserialize<_i39.CurrentUserDto>(data['data']);
    }
    if (dataClassName == 'Curriculum') {
      return deserialize<_i40.Curriculum>(data['data']);
    }
    if (dataClassName == 'CurriculumDetailsDto') {
      return deserialize<_i41.CurriculumDetailsDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDraftInput') {
      return deserialize<_i42.CurriculumDraftInput>(data['data']);
    }
    if (dataClassName == 'CurriculumDto') {
      return deserialize<_i43.CurriculumDto>(data['data']);
    }
    if (dataClassName == 'CurriculumGroup') {
      return deserialize<_i44.CurriculumGroup>(data['data']);
    }
    if (dataClassName == 'CurriculumItem') {
      return deserialize<_i45.CurriculumItem>(data['data']);
    }
    if (dataClassName == 'CurriculumItemDetailDto') {
      return deserialize<_i46.CurriculumItemDetailDto>(data['data']);
    }
    if (dataClassName == 'CurriculumItemMembership') {
      return deserialize<_i47.CurriculumItemMembership>(data['data']);
    }
    if (dataClassName == 'CurriculumPlanSlot') {
      return deserialize<_i48.CurriculumPlanSlot>(data['data']);
    }
    if (dataClassName == 'CurriculumVersion') {
      return deserialize<_i49.CurriculumVersion>(data['data']);
    }
    if (dataClassName == 'CurriculumVersionDto') {
      return deserialize<_i50.CurriculumVersionDto>(data['data']);
    }
    if (dataClassName == 'Enrollment') {
      return deserialize<_i51.Enrollment>(data['data']);
    }
    if (dataClassName == 'EnrollmentSource') {
      return deserialize<_i52.EnrollmentSource>(data['data']);
    }
    if (dataClassName == 'Faculty') {
      return deserialize<_i53.Faculty>(data['data']);
    }
    if (dataClassName == 'GradeEntryEvent') {
      return deserialize<_i54.GradeEntryEvent>(data['data']);
    }
    if (dataClassName == 'GradeHistoryDto') {
      return deserialize<_i55.GradeHistoryDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewDto') {
      return deserialize<_i56.GradePreviewDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewRowDto') {
      return deserialize<_i57.GradePreviewRowDto>(data['data']);
    }
    if (dataClassName == 'GradeValidationErrorDto') {
      return deserialize<_i58.GradeValidationErrorDto>(data['data']);
    }
    if (dataClassName == 'GradeWindowStatusDto') {
      return deserialize<_i59.GradeWindowStatusDto>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i60.Greeting>(data['data']);
    }
    if (dataClassName == 'Lecturer') {
      return deserialize<_i61.Lecturer>(data['data']);
    }
    if (dataClassName == 'LecturerDto') {
      return deserialize<_i62.LecturerDto>(data['data']);
    }
    if (dataClassName == 'LecturerPageDto') {
      return deserialize<_i63.LecturerPageDto>(data['data']);
    }
    if (dataClassName == 'LecturerStatus') {
      return deserialize<_i64.LecturerStatus>(data['data']);
    }
    if (dataClassName == 'Prerequisite') {
      return deserialize<_i65.Prerequisite>(data['data']);
    }
    if (dataClassName == 'RegisteredStudentDto') {
      return deserialize<_i66.RegisteredStudentDto>(data['data']);
    }
    if (dataClassName == 'RegistrationAdvisoryDto') {
      return deserialize<_i67.RegistrationAdvisoryDto>(data['data']);
    }
    if (dataClassName == 'RegistrationConditionDto') {
      return deserialize<_i68.RegistrationConditionDto>(data['data']);
    }
    if (dataClassName == 'RegistrationContextDto') {
      return deserialize<_i69.RegistrationContextDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEligibilityDto') {
      return deserialize<_i70.RegistrationEligibilityDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEvidenceDto') {
      return deserialize<_i71.RegistrationEvidenceDto>(data['data']);
    }
    if (dataClassName == 'RegistrationOrigin') {
      return deserialize<_i72.RegistrationOrigin>(data['data']);
    }
    if (dataClassName == 'RegistrationPlanCourseDto') {
      return deserialize<_i73.RegistrationPlanCourseDto>(data['data']);
    }
    if (dataClassName == 'RegistrationRecommendationDto') {
      return deserialize<_i74.RegistrationRecommendationDto>(data['data']);
    }
    if (dataClassName == 'RegistrationSectionCheckDto') {
      return deserialize<_i75.RegistrationSectionCheckDto>(data['data']);
    }
    if (dataClassName == 'Specialization') {
      return deserialize<_i76.Specialization>(data['data']);
    }
    if (dataClassName == 'Student') {
      return deserialize<_i77.Student>(data['data']);
    }
    if (dataClassName == 'StudentCurriculumAssignmentDto') {
      return deserialize<_i78.StudentCurriculumAssignmentDto>(data['data']);
    }
    if (dataClassName == 'StudentEnrollmentDto') {
      return deserialize<_i79.StudentEnrollmentDto>(data['data']);
    }
    if (dataClassName == 'StudentRegistrationPlanDto') {
      return deserialize<_i80.StudentRegistrationPlanDto>(data['data']);
    }
    if (dataClassName == 'TimetableSlot') {
      return deserialize<_i81.TimetableSlot>(data['data']);
    }
    if (dataClassName == 'TimetableSlotDto') {
      return deserialize<_i82.TimetableSlotDto>(data['data']);
    }
    if (dataClassName == 'UserAccount') {
      return deserialize<_i83.UserAccount>(data['data']);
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
      case _i20.AuditLog:
        return _i20.AuditLog.t;
      case _i27.ChatbotConversation:
        return _i27.ChatbotConversation.t;
      case _i28.ChatbotMessage:
        return _i28.ChatbotMessage.t;
      case _i31.ChatbotRequest:
        return _i31.ChatbotRequest.t;
      case _i32.Course:
        return _i32.Course.t;
      case _i35.CourseSection:
        return _i35.CourseSection.t;
      case _i40.Curriculum:
        return _i40.Curriculum.t;
      case _i44.CurriculumGroup:
        return _i44.CurriculumGroup.t;
      case _i45.CurriculumItem:
        return _i45.CurriculumItem.t;
      case _i47.CurriculumItemMembership:
        return _i47.CurriculumItemMembership.t;
      case _i48.CurriculumPlanSlot:
        return _i48.CurriculumPlanSlot.t;
      case _i49.CurriculumVersion:
        return _i49.CurriculumVersion.t;
      case _i51.Enrollment:
        return _i51.Enrollment.t;
      case _i53.Faculty:
        return _i53.Faculty.t;
      case _i54.GradeEntryEvent:
        return _i54.GradeEntryEvent.t;
      case _i61.Lecturer:
        return _i61.Lecturer.t;
      case _i65.Prerequisite:
        return _i65.Prerequisite.t;
      case _i76.Specialization:
        return _i76.Specialization.t;
      case _i77.Student:
        return _i77.Student.t;
      case _i81.TimetableSlot:
        return _i81.TimetableSlot.t;
      case _i83.UserAccount:
        return _i83.UserAccount.t;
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

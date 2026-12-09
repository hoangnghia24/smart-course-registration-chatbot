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
import 'academic_course_progress_dto.dart' as _i5;
import 'academic_progress_dto.dart' as _i6;
import 'academic_term.dart' as _i7;
import 'academic_term_input.dart' as _i8;
import 'account_role.dart' as _i9;
import 'account_status.dart' as _i10;
import 'admin_curriculum_dto.dart' as _i11;
import 'admin_curriculum_group_dto.dart' as _i12;
import 'admin_curriculum_item_dto.dart' as _i13;
import 'admin_curriculum_version_detail_dto.dart' as _i14;
import 'admin_curriculum_version_summary_dto.dart' as _i15;
import 'app_exception.dart' as _i16;
import 'audit_log.dart' as _i17;
import 'audit_log_dto.dart' as _i18;
import 'audit_log_page_dto.dart' as _i19;
import 'auto_assignment_request.dart' as _i20;
import 'auto_assignment_result.dart' as _i21;
import 'auto_assignment_section_result.dart' as _i22;
import 'auto_assignment_student_result.dart' as _i23;
import 'chatbot_conversation.dart' as _i24;
import 'chatbot_message.dart' as _i25;
import 'chatbot_message_role.dart' as _i26;
import 'chatbot_reply_dto.dart' as _i27;
import 'chatbot_request.dart' as _i28;
import 'course.dart' as _i29;
import 'course_dto.dart' as _i30;
import 'course_item_dto.dart' as _i31;
import 'course_section.dart' as _i32;
import 'course_section_dto.dart' as _i33;
import 'course_section_input.dart' as _i34;
import 'course_section_page_dto.dart' as _i35;
import 'current_user_dto.dart' as _i36;
import 'curriculum.dart' as _i37;
import 'curriculum_details_dto.dart' as _i38;
import 'curriculum_draft_input.dart' as _i39;
import 'curriculum_dto.dart' as _i40;
import 'curriculum_group.dart' as _i41;
import 'curriculum_item.dart' as _i42;
import 'curriculum_item_detail_dto.dart' as _i43;
import 'curriculum_item_membership.dart' as _i44;
import 'curriculum_plan_slot.dart' as _i45;
import 'curriculum_version.dart' as _i46;
import 'curriculum_version_dto.dart' as _i47;
import 'enrollment.dart' as _i48;
import 'enrollment_source.dart' as _i49;
import 'faculty.dart' as _i50;
import 'grade_entry_event.dart' as _i51;
import 'grade_history_dto.dart' as _i52;
import 'grade_preview_dto.dart' as _i53;
import 'grade_preview_row_dto.dart' as _i54;
import 'grade_validation_error_dto.dart' as _i55;
import 'grade_window_status_dto.dart' as _i56;
import 'greetings/greeting.dart' as _i57;
import 'lecturer.dart' as _i58;
import 'lecturer_status.dart' as _i59;
import 'prerequisite.dart' as _i60;
import 'registered_student_dto.dart' as _i61;
import 'registration_condition_dto.dart' as _i62;
import 'registration_context_dto.dart' as _i63;
import 'registration_eligibility_dto.dart' as _i64;
import 'registration_origin.dart' as _i65;
import 'registration_plan_course_dto.dart' as _i66;
import 'registration_recommendation_dto.dart' as _i67;
import 'specialization.dart' as _i68;
import 'student.dart' as _i69;
import 'student_curriculum_assignment_dto.dart' as _i70;
import 'student_enrollment_dto.dart' as _i71;
import 'student_registration_plan_dto.dart' as _i72;
import 'timetable_slot.dart' as _i73;
import 'timetable_slot_dto.dart' as _i74;
import 'user_account.dart' as _i75;
import 'package:smart_course_registration_chatbot_server/src/generated/academic_term.dart'
    as _i76;
import 'package:smart_course_registration_chatbot_server/src/generated/course_dto.dart'
    as _i77;
import 'package:smart_course_registration_chatbot_server/src/generated/grade_history_dto.dart'
    as _i78;
import 'package:smart_course_registration_chatbot_server/src/generated/registered_student_dto.dart'
    as _i79;
import 'package:smart_course_registration_chatbot_server/src/generated/course_section_dto.dart'
    as _i80;
import 'package:smart_course_registration_chatbot_server/src/generated/admin_curriculum_dto.dart'
    as _i81;
import 'package:smart_course_registration_chatbot_server/src/generated/student_enrollment_dto.dart'
    as _i82;
import 'package:smart_course_registration_chatbot_server/src/generated/registration_recommendation_dto.dart'
    as _i83;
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
export 'lecturer_status.dart';
export 'prerequisite.dart';
export 'registered_student_dto.dart';
export 'registration_condition_dto.dart';
export 'registration_context_dto.dart';
export 'registration_eligibility_dto.dart';
export 'registration_origin.dart';
export 'registration_plan_course_dto.dart';
export 'registration_recommendation_dto.dart';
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

    if (t == _i5.AcademicCourseProgressDto) {
      return _i5.AcademicCourseProgressDto.fromJson(data) as T;
    }
    if (t == _i6.AcademicProgressDto) {
      return _i6.AcademicProgressDto.fromJson(data) as T;
    }
    if (t == _i7.AcademicTerm) {
      return _i7.AcademicTerm.fromJson(data) as T;
    }
    if (t == _i8.AcademicTermInput) {
      return _i8.AcademicTermInput.fromJson(data) as T;
    }
    if (t == _i9.AccountRole) {
      return _i9.AccountRole.fromJson(data) as T;
    }
    if (t == _i10.AccountStatus) {
      return _i10.AccountStatus.fromJson(data) as T;
    }
    if (t == _i11.AdminCurriculumDto) {
      return _i11.AdminCurriculumDto.fromJson(data) as T;
    }
    if (t == _i12.AdminCurriculumGroupDto) {
      return _i12.AdminCurriculumGroupDto.fromJson(data) as T;
    }
    if (t == _i13.AdminCurriculumItemDto) {
      return _i13.AdminCurriculumItemDto.fromJson(data) as T;
    }
    if (t == _i14.AdminCurriculumVersionDetailDto) {
      return _i14.AdminCurriculumVersionDetailDto.fromJson(data) as T;
    }
    if (t == _i15.AdminCurriculumVersionSummaryDto) {
      return _i15.AdminCurriculumVersionSummaryDto.fromJson(data) as T;
    }
    if (t == _i16.AppException) {
      return _i16.AppException.fromJson(data) as T;
    }
    if (t == _i17.AuditLog) {
      return _i17.AuditLog.fromJson(data) as T;
    }
    if (t == _i18.AuditLogDto) {
      return _i18.AuditLogDto.fromJson(data) as T;
    }
    if (t == _i19.AuditLogPageDto) {
      return _i19.AuditLogPageDto.fromJson(data) as T;
    }
    if (t == _i20.AutoAssignmentRequest) {
      return _i20.AutoAssignmentRequest.fromJson(data) as T;
    }
    if (t == _i21.AutoAssignmentResult) {
      return _i21.AutoAssignmentResult.fromJson(data) as T;
    }
    if (t == _i22.AutoAssignmentSectionResult) {
      return _i22.AutoAssignmentSectionResult.fromJson(data) as T;
    }
    if (t == _i23.AutoAssignmentStudentResult) {
      return _i23.AutoAssignmentStudentResult.fromJson(data) as T;
    }
    if (t == _i24.ChatbotConversation) {
      return _i24.ChatbotConversation.fromJson(data) as T;
    }
    if (t == _i25.ChatbotMessage) {
      return _i25.ChatbotMessage.fromJson(data) as T;
    }
    if (t == _i26.ChatbotMessageRole) {
      return _i26.ChatbotMessageRole.fromJson(data) as T;
    }
    if (t == _i27.ChatbotReplyDto) {
      return _i27.ChatbotReplyDto.fromJson(data) as T;
    }
    if (t == _i28.ChatbotRequest) {
      return _i28.ChatbotRequest.fromJson(data) as T;
    }
    if (t == _i29.Course) {
      return _i29.Course.fromJson(data) as T;
    }
    if (t == _i30.CourseDto) {
      return _i30.CourseDto.fromJson(data) as T;
    }
    if (t == _i31.CourseItemDto) {
      return _i31.CourseItemDto.fromJson(data) as T;
    }
    if (t == _i32.CourseSection) {
      return _i32.CourseSection.fromJson(data) as T;
    }
    if (t == _i33.CourseSectionDto) {
      return _i33.CourseSectionDto.fromJson(data) as T;
    }
    if (t == _i34.CourseSectionInput) {
      return _i34.CourseSectionInput.fromJson(data) as T;
    }
    if (t == _i35.CourseSectionPageDto) {
      return _i35.CourseSectionPageDto.fromJson(data) as T;
    }
    if (t == _i36.CurrentUserDto) {
      return _i36.CurrentUserDto.fromJson(data) as T;
    }
    if (t == _i37.Curriculum) {
      return _i37.Curriculum.fromJson(data) as T;
    }
    if (t == _i38.CurriculumDetailsDto) {
      return _i38.CurriculumDetailsDto.fromJson(data) as T;
    }
    if (t == _i39.CurriculumDraftInput) {
      return _i39.CurriculumDraftInput.fromJson(data) as T;
    }
    if (t == _i40.CurriculumDto) {
      return _i40.CurriculumDto.fromJson(data) as T;
    }
    if (t == _i41.CurriculumGroup) {
      return _i41.CurriculumGroup.fromJson(data) as T;
    }
    if (t == _i42.CurriculumItem) {
      return _i42.CurriculumItem.fromJson(data) as T;
    }
    if (t == _i43.CurriculumItemDetailDto) {
      return _i43.CurriculumItemDetailDto.fromJson(data) as T;
    }
    if (t == _i44.CurriculumItemMembership) {
      return _i44.CurriculumItemMembership.fromJson(data) as T;
    }
    if (t == _i45.CurriculumPlanSlot) {
      return _i45.CurriculumPlanSlot.fromJson(data) as T;
    }
    if (t == _i46.CurriculumVersion) {
      return _i46.CurriculumVersion.fromJson(data) as T;
    }
    if (t == _i47.CurriculumVersionDto) {
      return _i47.CurriculumVersionDto.fromJson(data) as T;
    }
    if (t == _i48.Enrollment) {
      return _i48.Enrollment.fromJson(data) as T;
    }
    if (t == _i49.EnrollmentSource) {
      return _i49.EnrollmentSource.fromJson(data) as T;
    }
    if (t == _i50.Faculty) {
      return _i50.Faculty.fromJson(data) as T;
    }
    if (t == _i51.GradeEntryEvent) {
      return _i51.GradeEntryEvent.fromJson(data) as T;
    }
    if (t == _i52.GradeHistoryDto) {
      return _i52.GradeHistoryDto.fromJson(data) as T;
    }
    if (t == _i53.GradePreviewDto) {
      return _i53.GradePreviewDto.fromJson(data) as T;
    }
    if (t == _i54.GradePreviewRowDto) {
      return _i54.GradePreviewRowDto.fromJson(data) as T;
    }
    if (t == _i55.GradeValidationErrorDto) {
      return _i55.GradeValidationErrorDto.fromJson(data) as T;
    }
    if (t == _i56.GradeWindowStatusDto) {
      return _i56.GradeWindowStatusDto.fromJson(data) as T;
    }
    if (t == _i57.Greeting) {
      return _i57.Greeting.fromJson(data) as T;
    }
    if (t == _i58.Lecturer) {
      return _i58.Lecturer.fromJson(data) as T;
    }
    if (t == _i59.LecturerStatus) {
      return _i59.LecturerStatus.fromJson(data) as T;
    }
    if (t == _i60.Prerequisite) {
      return _i60.Prerequisite.fromJson(data) as T;
    }
    if (t == _i61.RegisteredStudentDto) {
      return _i61.RegisteredStudentDto.fromJson(data) as T;
    }
    if (t == _i62.RegistrationConditionDto) {
      return _i62.RegistrationConditionDto.fromJson(data) as T;
    }
    if (t == _i63.RegistrationContextDto) {
      return _i63.RegistrationContextDto.fromJson(data) as T;
    }
    if (t == _i64.RegistrationEligibilityDto) {
      return _i64.RegistrationEligibilityDto.fromJson(data) as T;
    }
    if (t == _i65.RegistrationOrigin) {
      return _i65.RegistrationOrigin.fromJson(data) as T;
    }
    if (t == _i66.RegistrationPlanCourseDto) {
      return _i66.RegistrationPlanCourseDto.fromJson(data) as T;
    }
    if (t == _i67.RegistrationRecommendationDto) {
      return _i67.RegistrationRecommendationDto.fromJson(data) as T;
    }
    if (t == _i68.Specialization) {
      return _i68.Specialization.fromJson(data) as T;
    }
    if (t == _i69.Student) {
      return _i69.Student.fromJson(data) as T;
    }
    if (t == _i70.StudentCurriculumAssignmentDto) {
      return _i70.StudentCurriculumAssignmentDto.fromJson(data) as T;
    }
    if (t == _i71.StudentEnrollmentDto) {
      return _i71.StudentEnrollmentDto.fromJson(data) as T;
    }
    if (t == _i72.StudentRegistrationPlanDto) {
      return _i72.StudentRegistrationPlanDto.fromJson(data) as T;
    }
    if (t == _i73.TimetableSlot) {
      return _i73.TimetableSlot.fromJson(data) as T;
    }
    if (t == _i74.TimetableSlotDto) {
      return _i74.TimetableSlotDto.fromJson(data) as T;
    }
    if (t == _i75.UserAccount) {
      return _i75.UserAccount.fromJson(data) as T;
    }
    if (t == _i1.getType<_i5.AcademicCourseProgressDto?>()) {
      return (data != null
              ? _i5.AcademicCourseProgressDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i6.AcademicProgressDto?>()) {
      return (data != null ? _i6.AcademicProgressDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i7.AcademicTerm?>()) {
      return (data != null ? _i7.AcademicTerm.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.AcademicTermInput?>()) {
      return (data != null ? _i8.AcademicTermInput.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.AccountRole?>()) {
      return (data != null ? _i9.AccountRole.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.AccountStatus?>()) {
      return (data != null ? _i10.AccountStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.AdminCurriculumDto?>()) {
      return (data != null ? _i11.AdminCurriculumDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i12.AdminCurriculumGroupDto?>()) {
      return (data != null ? _i12.AdminCurriculumGroupDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i13.AdminCurriculumItemDto?>()) {
      return (data != null ? _i13.AdminCurriculumItemDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i14.AdminCurriculumVersionDetailDto?>()) {
      return (data != null
              ? _i14.AdminCurriculumVersionDetailDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i15.AdminCurriculumVersionSummaryDto?>()) {
      return (data != null
              ? _i15.AdminCurriculumVersionSummaryDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i16.AppException?>()) {
      return (data != null ? _i16.AppException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.AuditLog?>()) {
      return (data != null ? _i17.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.AuditLogDto?>()) {
      return (data != null ? _i18.AuditLogDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.AuditLogPageDto?>()) {
      return (data != null ? _i19.AuditLogPageDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.AutoAssignmentRequest?>()) {
      return (data != null ? _i20.AutoAssignmentRequest.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i21.AutoAssignmentResult?>()) {
      return (data != null ? _i21.AutoAssignmentResult.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i22.AutoAssignmentSectionResult?>()) {
      return (data != null
              ? _i22.AutoAssignmentSectionResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i23.AutoAssignmentStudentResult?>()) {
      return (data != null
              ? _i23.AutoAssignmentStudentResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i24.ChatbotConversation?>()) {
      return (data != null ? _i24.ChatbotConversation.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.ChatbotMessage?>()) {
      return (data != null ? _i25.ChatbotMessage.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.ChatbotMessageRole?>()) {
      return (data != null ? _i26.ChatbotMessageRole.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i27.ChatbotReplyDto?>()) {
      return (data != null ? _i27.ChatbotReplyDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.ChatbotRequest?>()) {
      return (data != null ? _i28.ChatbotRequest.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.Course?>()) {
      return (data != null ? _i29.Course.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.CourseDto?>()) {
      return (data != null ? _i30.CourseDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.CourseItemDto?>()) {
      return (data != null ? _i31.CourseItemDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.CourseSection?>()) {
      return (data != null ? _i32.CourseSection.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.CourseSectionDto?>()) {
      return (data != null ? _i33.CourseSectionDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.CourseSectionInput?>()) {
      return (data != null ? _i34.CourseSectionInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i35.CourseSectionPageDto?>()) {
      return (data != null ? _i35.CourseSectionPageDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i36.CurrentUserDto?>()) {
      return (data != null ? _i36.CurrentUserDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.Curriculum?>()) {
      return (data != null ? _i37.Curriculum.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.CurriculumDetailsDto?>()) {
      return (data != null ? _i38.CurriculumDetailsDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i39.CurriculumDraftInput?>()) {
      return (data != null ? _i39.CurriculumDraftInput.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i40.CurriculumDto?>()) {
      return (data != null ? _i40.CurriculumDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.CurriculumGroup?>()) {
      return (data != null ? _i41.CurriculumGroup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.CurriculumItem?>()) {
      return (data != null ? _i42.CurriculumItem.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.CurriculumItemDetailDto?>()) {
      return (data != null ? _i43.CurriculumItemDetailDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i44.CurriculumItemMembership?>()) {
      return (data != null
              ? _i44.CurriculumItemMembership.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i45.CurriculumPlanSlot?>()) {
      return (data != null ? _i45.CurriculumPlanSlot.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i46.CurriculumVersion?>()) {
      return (data != null ? _i46.CurriculumVersion.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i47.CurriculumVersionDto?>()) {
      return (data != null ? _i47.CurriculumVersionDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i48.Enrollment?>()) {
      return (data != null ? _i48.Enrollment.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i49.EnrollmentSource?>()) {
      return (data != null ? _i49.EnrollmentSource.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i50.Faculty?>()) {
      return (data != null ? _i50.Faculty.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i51.GradeEntryEvent?>()) {
      return (data != null ? _i51.GradeEntryEvent.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i52.GradeHistoryDto?>()) {
      return (data != null ? _i52.GradeHistoryDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i53.GradePreviewDto?>()) {
      return (data != null ? _i53.GradePreviewDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i54.GradePreviewRowDto?>()) {
      return (data != null ? _i54.GradePreviewRowDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i55.GradeValidationErrorDto?>()) {
      return (data != null ? _i55.GradeValidationErrorDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i56.GradeWindowStatusDto?>()) {
      return (data != null ? _i56.GradeWindowStatusDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i57.Greeting?>()) {
      return (data != null ? _i57.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i58.Lecturer?>()) {
      return (data != null ? _i58.Lecturer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i59.LecturerStatus?>()) {
      return (data != null ? _i59.LecturerStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i60.Prerequisite?>()) {
      return (data != null ? _i60.Prerequisite.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i61.RegisteredStudentDto?>()) {
      return (data != null ? _i61.RegisteredStudentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i62.RegistrationConditionDto?>()) {
      return (data != null
              ? _i62.RegistrationConditionDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i63.RegistrationContextDto?>()) {
      return (data != null ? _i63.RegistrationContextDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i64.RegistrationEligibilityDto?>()) {
      return (data != null
              ? _i64.RegistrationEligibilityDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i65.RegistrationOrigin?>()) {
      return (data != null ? _i65.RegistrationOrigin.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i66.RegistrationPlanCourseDto?>()) {
      return (data != null
              ? _i66.RegistrationPlanCourseDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i67.RegistrationRecommendationDto?>()) {
      return (data != null
              ? _i67.RegistrationRecommendationDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i68.Specialization?>()) {
      return (data != null ? _i68.Specialization.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i69.Student?>()) {
      return (data != null ? _i69.Student.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i70.StudentCurriculumAssignmentDto?>()) {
      return (data != null
              ? _i70.StudentCurriculumAssignmentDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i71.StudentEnrollmentDto?>()) {
      return (data != null ? _i71.StudentEnrollmentDto.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i72.StudentRegistrationPlanDto?>()) {
      return (data != null
              ? _i72.StudentRegistrationPlanDto.fromJson(data)
              : null)
          as T;
    }
    if (t == _i1.getType<_i73.TimetableSlot?>()) {
      return (data != null ? _i73.TimetableSlot.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i74.TimetableSlotDto?>()) {
      return (data != null ? _i74.TimetableSlotDto.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i75.UserAccount?>()) {
      return (data != null ? _i75.UserAccount.fromJson(data) : null) as T;
    }
    if (t == List<_i5.AcademicCourseProgressDto>) {
      return (data as List)
              .map((e) => deserialize<_i5.AcademicCourseProgressDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i15.AdminCurriculumVersionSummaryDto>) {
      return (data as List)
              .map((e) => deserialize<_i15.AdminCurriculumVersionSummaryDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i12.AdminCurriculumGroupDto>) {
      return (data as List)
              .map((e) => deserialize<_i12.AdminCurriculumGroupDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i13.AdminCurriculumItemDto>) {
      return (data as List)
              .map((e) => deserialize<_i13.AdminCurriculumItemDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i18.AuditLogDto>) {
      return (data as List)
              .map((e) => deserialize<_i18.AuditLogDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i22.AutoAssignmentSectionResult>) {
      return (data as List)
              .map((e) => deserialize<_i22.AutoAssignmentSectionResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i23.AutoAssignmentStudentResult>) {
      return (data as List)
              .map((e) => deserialize<_i23.AutoAssignmentStudentResult>(e))
              .toList()
          as T;
    }
    if (t == List<_i74.TimetableSlotDto>) {
      return (data as List)
              .map((e) => deserialize<_i74.TimetableSlotDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i33.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i33.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i43.CurriculumItemDetailDto>) {
      return (data as List)
              .map((e) => deserialize<_i43.CurriculumItemDetailDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i54.GradePreviewRowDto>) {
      return (data as List)
              .map((e) => deserialize<_i54.GradePreviewRowDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i55.GradeValidationErrorDto>) {
      return (data as List)
              .map((e) => deserialize<_i55.GradeValidationErrorDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i62.RegistrationConditionDto>) {
      return (data as List)
              .map((e) => deserialize<_i62.RegistrationConditionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i66.RegistrationPlanCourseDto>) {
      return (data as List)
              .map((e) => deserialize<_i66.RegistrationPlanCourseDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i76.AcademicTerm>) {
      return (data as List)
              .map((e) => deserialize<_i76.AcademicTerm>(e))
              .toList()
          as T;
    }
    if (t == List<_i77.CourseDto>) {
      return (data as List).map((e) => deserialize<_i77.CourseDto>(e)).toList()
          as T;
    }
    if (t == List<_i78.GradeHistoryDto>) {
      return (data as List)
              .map((e) => deserialize<_i78.GradeHistoryDto>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i79.RegisteredStudentDto>) {
      return (data as List)
              .map((e) => deserialize<_i79.RegisteredStudentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i80.CourseSectionDto>) {
      return (data as List)
              .map((e) => deserialize<_i80.CourseSectionDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i81.AdminCurriculumDto>) {
      return (data as List)
              .map((e) => deserialize<_i81.AdminCurriculumDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i82.StudentEnrollmentDto>) {
      return (data as List)
              .map((e) => deserialize<_i82.StudentEnrollmentDto>(e))
              .toList()
          as T;
    }
    if (t == List<_i83.RegistrationRecommendationDto>) {
      return (data as List)
              .map((e) => deserialize<_i83.RegistrationRecommendationDto>(e))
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
      _i5.AcademicCourseProgressDto => 'AcademicCourseProgressDto',
      _i6.AcademicProgressDto => 'AcademicProgressDto',
      _i7.AcademicTerm => 'AcademicTerm',
      _i8.AcademicTermInput => 'AcademicTermInput',
      _i9.AccountRole => 'AccountRole',
      _i10.AccountStatus => 'AccountStatus',
      _i11.AdminCurriculumDto => 'AdminCurriculumDto',
      _i12.AdminCurriculumGroupDto => 'AdminCurriculumGroupDto',
      _i13.AdminCurriculumItemDto => 'AdminCurriculumItemDto',
      _i14.AdminCurriculumVersionDetailDto => 'AdminCurriculumVersionDetailDto',
      _i15.AdminCurriculumVersionSummaryDto =>
        'AdminCurriculumVersionSummaryDto',
      _i16.AppException => 'AppException',
      _i17.AuditLog => 'AuditLog',
      _i18.AuditLogDto => 'AuditLogDto',
      _i19.AuditLogPageDto => 'AuditLogPageDto',
      _i20.AutoAssignmentRequest => 'AutoAssignmentRequest',
      _i21.AutoAssignmentResult => 'AutoAssignmentResult',
      _i22.AutoAssignmentSectionResult => 'AutoAssignmentSectionResult',
      _i23.AutoAssignmentStudentResult => 'AutoAssignmentStudentResult',
      _i24.ChatbotConversation => 'ChatbotConversation',
      _i25.ChatbotMessage => 'ChatbotMessage',
      _i26.ChatbotMessageRole => 'ChatbotMessageRole',
      _i27.ChatbotReplyDto => 'ChatbotReplyDto',
      _i28.ChatbotRequest => 'ChatbotRequest',
      _i29.Course => 'Course',
      _i30.CourseDto => 'CourseDto',
      _i31.CourseItemDto => 'CourseItemDto',
      _i32.CourseSection => 'CourseSection',
      _i33.CourseSectionDto => 'CourseSectionDto',
      _i34.CourseSectionInput => 'CourseSectionInput',
      _i35.CourseSectionPageDto => 'CourseSectionPageDto',
      _i36.CurrentUserDto => 'CurrentUserDto',
      _i37.Curriculum => 'Curriculum',
      _i38.CurriculumDetailsDto => 'CurriculumDetailsDto',
      _i39.CurriculumDraftInput => 'CurriculumDraftInput',
      _i40.CurriculumDto => 'CurriculumDto',
      _i41.CurriculumGroup => 'CurriculumGroup',
      _i42.CurriculumItem => 'CurriculumItem',
      _i43.CurriculumItemDetailDto => 'CurriculumItemDetailDto',
      _i44.CurriculumItemMembership => 'CurriculumItemMembership',
      _i45.CurriculumPlanSlot => 'CurriculumPlanSlot',
      _i46.CurriculumVersion => 'CurriculumVersion',
      _i47.CurriculumVersionDto => 'CurriculumVersionDto',
      _i48.Enrollment => 'Enrollment',
      _i49.EnrollmentSource => 'EnrollmentSource',
      _i50.Faculty => 'Faculty',
      _i51.GradeEntryEvent => 'GradeEntryEvent',
      _i52.GradeHistoryDto => 'GradeHistoryDto',
      _i53.GradePreviewDto => 'GradePreviewDto',
      _i54.GradePreviewRowDto => 'GradePreviewRowDto',
      _i55.GradeValidationErrorDto => 'GradeValidationErrorDto',
      _i56.GradeWindowStatusDto => 'GradeWindowStatusDto',
      _i57.Greeting => 'Greeting',
      _i58.Lecturer => 'Lecturer',
      _i59.LecturerStatus => 'LecturerStatus',
      _i60.Prerequisite => 'Prerequisite',
      _i61.RegisteredStudentDto => 'RegisteredStudentDto',
      _i62.RegistrationConditionDto => 'RegistrationConditionDto',
      _i63.RegistrationContextDto => 'RegistrationContextDto',
      _i64.RegistrationEligibilityDto => 'RegistrationEligibilityDto',
      _i65.RegistrationOrigin => 'RegistrationOrigin',
      _i66.RegistrationPlanCourseDto => 'RegistrationPlanCourseDto',
      _i67.RegistrationRecommendationDto => 'RegistrationRecommendationDto',
      _i68.Specialization => 'Specialization',
      _i69.Student => 'Student',
      _i70.StudentCurriculumAssignmentDto => 'StudentCurriculumAssignmentDto',
      _i71.StudentEnrollmentDto => 'StudentEnrollmentDto',
      _i72.StudentRegistrationPlanDto => 'StudentRegistrationPlanDto',
      _i73.TimetableSlot => 'TimetableSlot',
      _i74.TimetableSlotDto => 'TimetableSlotDto',
      _i75.UserAccount => 'UserAccount',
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
      case _i5.AcademicCourseProgressDto():
        return 'AcademicCourseProgressDto';
      case _i6.AcademicProgressDto():
        return 'AcademicProgressDto';
      case _i7.AcademicTerm():
        return 'AcademicTerm';
      case _i8.AcademicTermInput():
        return 'AcademicTermInput';
      case _i9.AccountRole():
        return 'AccountRole';
      case _i10.AccountStatus():
        return 'AccountStatus';
      case _i11.AdminCurriculumDto():
        return 'AdminCurriculumDto';
      case _i12.AdminCurriculumGroupDto():
        return 'AdminCurriculumGroupDto';
      case _i13.AdminCurriculumItemDto():
        return 'AdminCurriculumItemDto';
      case _i14.AdminCurriculumVersionDetailDto():
        return 'AdminCurriculumVersionDetailDto';
      case _i15.AdminCurriculumVersionSummaryDto():
        return 'AdminCurriculumVersionSummaryDto';
      case _i16.AppException():
        return 'AppException';
      case _i17.AuditLog():
        return 'AuditLog';
      case _i18.AuditLogDto():
        return 'AuditLogDto';
      case _i19.AuditLogPageDto():
        return 'AuditLogPageDto';
      case _i20.AutoAssignmentRequest():
        return 'AutoAssignmentRequest';
      case _i21.AutoAssignmentResult():
        return 'AutoAssignmentResult';
      case _i22.AutoAssignmentSectionResult():
        return 'AutoAssignmentSectionResult';
      case _i23.AutoAssignmentStudentResult():
        return 'AutoAssignmentStudentResult';
      case _i24.ChatbotConversation():
        return 'ChatbotConversation';
      case _i25.ChatbotMessage():
        return 'ChatbotMessage';
      case _i26.ChatbotMessageRole():
        return 'ChatbotMessageRole';
      case _i27.ChatbotReplyDto():
        return 'ChatbotReplyDto';
      case _i28.ChatbotRequest():
        return 'ChatbotRequest';
      case _i29.Course():
        return 'Course';
      case _i30.CourseDto():
        return 'CourseDto';
      case _i31.CourseItemDto():
        return 'CourseItemDto';
      case _i32.CourseSection():
        return 'CourseSection';
      case _i33.CourseSectionDto():
        return 'CourseSectionDto';
      case _i34.CourseSectionInput():
        return 'CourseSectionInput';
      case _i35.CourseSectionPageDto():
        return 'CourseSectionPageDto';
      case _i36.CurrentUserDto():
        return 'CurrentUserDto';
      case _i37.Curriculum():
        return 'Curriculum';
      case _i38.CurriculumDetailsDto():
        return 'CurriculumDetailsDto';
      case _i39.CurriculumDraftInput():
        return 'CurriculumDraftInput';
      case _i40.CurriculumDto():
        return 'CurriculumDto';
      case _i41.CurriculumGroup():
        return 'CurriculumGroup';
      case _i42.CurriculumItem():
        return 'CurriculumItem';
      case _i43.CurriculumItemDetailDto():
        return 'CurriculumItemDetailDto';
      case _i44.CurriculumItemMembership():
        return 'CurriculumItemMembership';
      case _i45.CurriculumPlanSlot():
        return 'CurriculumPlanSlot';
      case _i46.CurriculumVersion():
        return 'CurriculumVersion';
      case _i47.CurriculumVersionDto():
        return 'CurriculumVersionDto';
      case _i48.Enrollment():
        return 'Enrollment';
      case _i49.EnrollmentSource():
        return 'EnrollmentSource';
      case _i50.Faculty():
        return 'Faculty';
      case _i51.GradeEntryEvent():
        return 'GradeEntryEvent';
      case _i52.GradeHistoryDto():
        return 'GradeHistoryDto';
      case _i53.GradePreviewDto():
        return 'GradePreviewDto';
      case _i54.GradePreviewRowDto():
        return 'GradePreviewRowDto';
      case _i55.GradeValidationErrorDto():
        return 'GradeValidationErrorDto';
      case _i56.GradeWindowStatusDto():
        return 'GradeWindowStatusDto';
      case _i57.Greeting():
        return 'Greeting';
      case _i58.Lecturer():
        return 'Lecturer';
      case _i59.LecturerStatus():
        return 'LecturerStatus';
      case _i60.Prerequisite():
        return 'Prerequisite';
      case _i61.RegisteredStudentDto():
        return 'RegisteredStudentDto';
      case _i62.RegistrationConditionDto():
        return 'RegistrationConditionDto';
      case _i63.RegistrationContextDto():
        return 'RegistrationContextDto';
      case _i64.RegistrationEligibilityDto():
        return 'RegistrationEligibilityDto';
      case _i65.RegistrationOrigin():
        return 'RegistrationOrigin';
      case _i66.RegistrationPlanCourseDto():
        return 'RegistrationPlanCourseDto';
      case _i67.RegistrationRecommendationDto():
        return 'RegistrationRecommendationDto';
      case _i68.Specialization():
        return 'Specialization';
      case _i69.Student():
        return 'Student';
      case _i70.StudentCurriculumAssignmentDto():
        return 'StudentCurriculumAssignmentDto';
      case _i71.StudentEnrollmentDto():
        return 'StudentEnrollmentDto';
      case _i72.StudentRegistrationPlanDto():
        return 'StudentRegistrationPlanDto';
      case _i73.TimetableSlot():
        return 'TimetableSlot';
      case _i74.TimetableSlotDto():
        return 'TimetableSlotDto';
      case _i75.UserAccount():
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
    if (dataClassName == 'AcademicCourseProgressDto') {
      return deserialize<_i5.AcademicCourseProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicProgressDto') {
      return deserialize<_i6.AcademicProgressDto>(data['data']);
    }
    if (dataClassName == 'AcademicTerm') {
      return deserialize<_i7.AcademicTerm>(data['data']);
    }
    if (dataClassName == 'AcademicTermInput') {
      return deserialize<_i8.AcademicTermInput>(data['data']);
    }
    if (dataClassName == 'AccountRole') {
      return deserialize<_i9.AccountRole>(data['data']);
    }
    if (dataClassName == 'AccountStatus') {
      return deserialize<_i10.AccountStatus>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumDto') {
      return deserialize<_i11.AdminCurriculumDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumGroupDto') {
      return deserialize<_i12.AdminCurriculumGroupDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumItemDto') {
      return deserialize<_i13.AdminCurriculumItemDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionDetailDto') {
      return deserialize<_i14.AdminCurriculumVersionDetailDto>(data['data']);
    }
    if (dataClassName == 'AdminCurriculumVersionSummaryDto') {
      return deserialize<_i15.AdminCurriculumVersionSummaryDto>(data['data']);
    }
    if (dataClassName == 'AppException') {
      return deserialize<_i16.AppException>(data['data']);
    }
    if (dataClassName == 'AuditLog') {
      return deserialize<_i17.AuditLog>(data['data']);
    }
    if (dataClassName == 'AuditLogDto') {
      return deserialize<_i18.AuditLogDto>(data['data']);
    }
    if (dataClassName == 'AuditLogPageDto') {
      return deserialize<_i19.AuditLogPageDto>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentRequest') {
      return deserialize<_i20.AutoAssignmentRequest>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentResult') {
      return deserialize<_i21.AutoAssignmentResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentSectionResult') {
      return deserialize<_i22.AutoAssignmentSectionResult>(data['data']);
    }
    if (dataClassName == 'AutoAssignmentStudentResult') {
      return deserialize<_i23.AutoAssignmentStudentResult>(data['data']);
    }
    if (dataClassName == 'ChatbotConversation') {
      return deserialize<_i24.ChatbotConversation>(data['data']);
    }
    if (dataClassName == 'ChatbotMessage') {
      return deserialize<_i25.ChatbotMessage>(data['data']);
    }
    if (dataClassName == 'ChatbotMessageRole') {
      return deserialize<_i26.ChatbotMessageRole>(data['data']);
    }
    if (dataClassName == 'ChatbotReplyDto') {
      return deserialize<_i27.ChatbotReplyDto>(data['data']);
    }
    if (dataClassName == 'ChatbotRequest') {
      return deserialize<_i28.ChatbotRequest>(data['data']);
    }
    if (dataClassName == 'Course') {
      return deserialize<_i29.Course>(data['data']);
    }
    if (dataClassName == 'CourseDto') {
      return deserialize<_i30.CourseDto>(data['data']);
    }
    if (dataClassName == 'CourseItemDto') {
      return deserialize<_i31.CourseItemDto>(data['data']);
    }
    if (dataClassName == 'CourseSection') {
      return deserialize<_i32.CourseSection>(data['data']);
    }
    if (dataClassName == 'CourseSectionDto') {
      return deserialize<_i33.CourseSectionDto>(data['data']);
    }
    if (dataClassName == 'CourseSectionInput') {
      return deserialize<_i34.CourseSectionInput>(data['data']);
    }
    if (dataClassName == 'CourseSectionPageDto') {
      return deserialize<_i35.CourseSectionPageDto>(data['data']);
    }
    if (dataClassName == 'CurrentUserDto') {
      return deserialize<_i36.CurrentUserDto>(data['data']);
    }
    if (dataClassName == 'Curriculum') {
      return deserialize<_i37.Curriculum>(data['data']);
    }
    if (dataClassName == 'CurriculumDetailsDto') {
      return deserialize<_i38.CurriculumDetailsDto>(data['data']);
    }
    if (dataClassName == 'CurriculumDraftInput') {
      return deserialize<_i39.CurriculumDraftInput>(data['data']);
    }
    if (dataClassName == 'CurriculumDto') {
      return deserialize<_i40.CurriculumDto>(data['data']);
    }
    if (dataClassName == 'CurriculumGroup') {
      return deserialize<_i41.CurriculumGroup>(data['data']);
    }
    if (dataClassName == 'CurriculumItem') {
      return deserialize<_i42.CurriculumItem>(data['data']);
    }
    if (dataClassName == 'CurriculumItemDetailDto') {
      return deserialize<_i43.CurriculumItemDetailDto>(data['data']);
    }
    if (dataClassName == 'CurriculumItemMembership') {
      return deserialize<_i44.CurriculumItemMembership>(data['data']);
    }
    if (dataClassName == 'CurriculumPlanSlot') {
      return deserialize<_i45.CurriculumPlanSlot>(data['data']);
    }
    if (dataClassName == 'CurriculumVersion') {
      return deserialize<_i46.CurriculumVersion>(data['data']);
    }
    if (dataClassName == 'CurriculumVersionDto') {
      return deserialize<_i47.CurriculumVersionDto>(data['data']);
    }
    if (dataClassName == 'Enrollment') {
      return deserialize<_i48.Enrollment>(data['data']);
    }
    if (dataClassName == 'EnrollmentSource') {
      return deserialize<_i49.EnrollmentSource>(data['data']);
    }
    if (dataClassName == 'Faculty') {
      return deserialize<_i50.Faculty>(data['data']);
    }
    if (dataClassName == 'GradeEntryEvent') {
      return deserialize<_i51.GradeEntryEvent>(data['data']);
    }
    if (dataClassName == 'GradeHistoryDto') {
      return deserialize<_i52.GradeHistoryDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewDto') {
      return deserialize<_i53.GradePreviewDto>(data['data']);
    }
    if (dataClassName == 'GradePreviewRowDto') {
      return deserialize<_i54.GradePreviewRowDto>(data['data']);
    }
    if (dataClassName == 'GradeValidationErrorDto') {
      return deserialize<_i55.GradeValidationErrorDto>(data['data']);
    }
    if (dataClassName == 'GradeWindowStatusDto') {
      return deserialize<_i56.GradeWindowStatusDto>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i57.Greeting>(data['data']);
    }
    if (dataClassName == 'Lecturer') {
      return deserialize<_i58.Lecturer>(data['data']);
    }
    if (dataClassName == 'LecturerStatus') {
      return deserialize<_i59.LecturerStatus>(data['data']);
    }
    if (dataClassName == 'Prerequisite') {
      return deserialize<_i60.Prerequisite>(data['data']);
    }
    if (dataClassName == 'RegisteredStudentDto') {
      return deserialize<_i61.RegisteredStudentDto>(data['data']);
    }
    if (dataClassName == 'RegistrationConditionDto') {
      return deserialize<_i62.RegistrationConditionDto>(data['data']);
    }
    if (dataClassName == 'RegistrationContextDto') {
      return deserialize<_i63.RegistrationContextDto>(data['data']);
    }
    if (dataClassName == 'RegistrationEligibilityDto') {
      return deserialize<_i64.RegistrationEligibilityDto>(data['data']);
    }
    if (dataClassName == 'RegistrationOrigin') {
      return deserialize<_i65.RegistrationOrigin>(data['data']);
    }
    if (dataClassName == 'RegistrationPlanCourseDto') {
      return deserialize<_i66.RegistrationPlanCourseDto>(data['data']);
    }
    if (dataClassName == 'RegistrationRecommendationDto') {
      return deserialize<_i67.RegistrationRecommendationDto>(data['data']);
    }
    if (dataClassName == 'Specialization') {
      return deserialize<_i68.Specialization>(data['data']);
    }
    if (dataClassName == 'Student') {
      return deserialize<_i69.Student>(data['data']);
    }
    if (dataClassName == 'StudentCurriculumAssignmentDto') {
      return deserialize<_i70.StudentCurriculumAssignmentDto>(data['data']);
    }
    if (dataClassName == 'StudentEnrollmentDto') {
      return deserialize<_i71.StudentEnrollmentDto>(data['data']);
    }
    if (dataClassName == 'StudentRegistrationPlanDto') {
      return deserialize<_i72.StudentRegistrationPlanDto>(data['data']);
    }
    if (dataClassName == 'TimetableSlot') {
      return deserialize<_i73.TimetableSlot>(data['data']);
    }
    if (dataClassName == 'TimetableSlotDto') {
      return deserialize<_i74.TimetableSlotDto>(data['data']);
    }
    if (dataClassName == 'UserAccount') {
      return deserialize<_i75.UserAccount>(data['data']);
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
      case _i7.AcademicTerm:
        return _i7.AcademicTerm.t;
      case _i17.AuditLog:
        return _i17.AuditLog.t;
      case _i24.ChatbotConversation:
        return _i24.ChatbotConversation.t;
      case _i25.ChatbotMessage:
        return _i25.ChatbotMessage.t;
      case _i28.ChatbotRequest:
        return _i28.ChatbotRequest.t;
      case _i29.Course:
        return _i29.Course.t;
      case _i32.CourseSection:
        return _i32.CourseSection.t;
      case _i37.Curriculum:
        return _i37.Curriculum.t;
      case _i41.CurriculumGroup:
        return _i41.CurriculumGroup.t;
      case _i42.CurriculumItem:
        return _i42.CurriculumItem.t;
      case _i44.CurriculumItemMembership:
        return _i44.CurriculumItemMembership.t;
      case _i45.CurriculumPlanSlot:
        return _i45.CurriculumPlanSlot.t;
      case _i46.CurriculumVersion:
        return _i46.CurriculumVersion.t;
      case _i48.Enrollment:
        return _i48.Enrollment.t;
      case _i50.Faculty:
        return _i50.Faculty.t;
      case _i51.GradeEntryEvent:
        return _i51.GradeEntryEvent.t;
      case _i58.Lecturer:
        return _i58.Lecturer.t;
      case _i60.Prerequisite:
        return _i60.Prerequisite.t;
      case _i68.Specialization:
        return _i68.Specialization.t;
      case _i69.Student:
        return _i69.Student.t;
      case _i73.TimetableSlot:
        return _i73.TimetableSlot.t;
      case _i75.UserAccount:
        return _i75.UserAccount.t;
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

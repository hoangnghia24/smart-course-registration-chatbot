BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- Class AcademicTerm as table app_academic_term
--
CREATE TABLE "app_academic_term" (
    "id" bigserial PRIMARY KEY,
    "academicYear" text NOT NULL,
    "termName" text NOT NULL,
    "status" text NOT NULL,
    "maxCreditsPerTerm" double precision NOT NULL,
    "startAt" timestamp without time zone NOT NULL,
    "endAt" timestamp without time zone NOT NULL,
    "phase1StartAt" timestamp without time zone,
    "phase1EndAt" timestamp without time zone,
    "phase2StartAt" timestamp without time zone,
    "phase2EndAt" timestamp without time zone,
    "round1SeniorStartAt" timestamp without time zone,
    "round1JuniorStartAt" timestamp without time zone,
    "round1EndAt" timestamp without time zone,
    "round2SeniorStartAt" timestamp without time zone,
    "round2JuniorStartAt" timestamp without time zone,
    "round2EndAt" timestamp without time zone,
    "autoAssignmentConfirmedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "academic_term_year_name_unique_idx" ON "app_academic_term" USING btree ("academicYear", "termName");

--
-- Class AcademicTermCourse as table app_academic_term_course
--
CREATE TABLE "app_academic_term_course" (
    "id" bigserial PRIMARY KEY,
    "termId" bigint NOT NULL,
    "courseId" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "academic_term_course_unique_idx" ON "app_academic_term_course" USING btree ("termId", "courseId");
CREATE INDEX "academic_term_course_course_idx" ON "app_academic_term_course" USING btree ("courseId");

--
-- Class AuditLog as table app_audit_log
--
CREATE TABLE "app_audit_log" (
    "id" bigserial PRIMARY KEY,
    "actorUserAccountId" bigint NOT NULL,
    "targetUserAccountId" bigint,
    "action" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "details" text
);

--
-- Class ChatbotConversation as table app_chatbot_conversation
--
CREATE TABLE "app_chatbot_conversation" (
    "id" bigserial PRIMARY KEY,
    "studentId" bigint NOT NULL,
    "title" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "chatbot_conversation_student_updated_idx" ON "app_chatbot_conversation" USING btree ("studentId", "updatedAt");

--
-- Class ChatbotMessage as table app_chatbot_message
--
CREATE TABLE "app_chatbot_message" (
    "id" bigserial PRIMARY KEY,
    "conversationId" bigint NOT NULL,
    "role" text NOT NULL,
    "content" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "chatbot_message_conversation_created_idx" ON "app_chatbot_message" USING btree ("conversationId", "createdAt");

--
-- Class ChatbotRequest as table app_chatbot_request
--
CREATE TABLE "app_chatbot_request" (
    "id" bigserial PRIMARY KEY,
    "studentId" bigint NOT NULL,
    "conversationId" bigint NOT NULL,
    "clientRequestId" text NOT NULL,
    "requestedConversationId" bigint,
    "question" text NOT NULL,
    "answer" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "chatbot_request_student_request_idx" ON "app_chatbot_request" USING btree ("studentId", "clientRequestId");

--
-- Class Course as table app_course
--
CREATE TABLE "app_course" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "name" text NOT NULL,
    "credits" bigint NOT NULL,
    "description" text,
    "isActive" boolean NOT NULL,
    "onlineAllowed" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE UNIQUE INDEX "app_course_code_unique" ON "app_course" USING btree ("code");

--
-- Class CourseDepartment as table app_course_department
--
CREATE TABLE "app_course_department" (
    "id" bigserial PRIMARY KEY,
    "courseId" bigint NOT NULL,
    "departmentId" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_course_department_unique" ON "app_course_department" USING btree ("courseId", "departmentId");
CREATE INDEX "app_course_department_department_idx" ON "app_course_department" USING btree ("departmentId");

--
-- Class CourseSection as table app_course_section
--
CREATE TABLE "app_course_section" (
    "id" bigserial PRIMARY KEY,
    "courseId" bigint NOT NULL,
    "termId" bigint NOT NULL,
    "teachingPhase" bigint NOT NULL,
    "lecturerId" bigint NOT NULL,
    "sectionCode" text NOT NULL,
    "capacity" bigint NOT NULL,
    "minimumEnrollment" bigint,
    "reservedSeats" bigint NOT NULL DEFAULT 0,
    "deliveryMode" text NOT NULL DEFAULT 'ONSITE'::text,
    "status" text NOT NULL,
    "cancelReason" text,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone,
    "gradeEntryStartAt" timestamp without time zone,
    "gradeEntryEndAt" timestamp without time zone,
    "gradeExtensionRequestedAt" timestamp without time zone,
    "gradeExtensionActivatedAt" timestamp without time zone,
    "gradeExtensionEndAt" timestamp without time zone,
    "gradeReopenStartAt" timestamp without time zone,
    "gradeReopenEndAt" timestamp without time zone,
    "gradeFileUploadedAt" timestamp without time zone,
    "gradeLockedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "course_section_term_code_unique_idx" ON "app_course_section" USING btree ("termId", "sectionCode");
CREATE INDEX "course_section_course_term_idx" ON "app_course_section" USING btree ("courseId", "termId");
CREATE INDEX "course_section_lecturer_term_idx" ON "app_course_section" USING btree ("lecturerId", "termId");

--
-- Class Curriculum as table app_curriculum
--
CREATE TABLE "app_curriculum" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "name" text NOT NULL,
    "majorCode" text NOT NULL,
    "majorName" text,
    "status" text NOT NULL,
    "facultyId" bigint,
    "trainingType" text
);

-- Indexes
CREATE UNIQUE INDEX "app_curriculum_code_unique" ON "app_curriculum" USING btree ("code");

--
-- Class CurriculumCourseRelation as table app_curriculum_course_relation
--
CREATE TABLE "app_curriculum_course_relation" (
    "id" bigserial PRIMARY KEY,
    "curriculumVersionId" bigint NOT NULL,
    "courseId" bigint NOT NULL,
    "relatedCourseId" bigint NOT NULL,
    "relationType" text NOT NULL,
    "displayOrder" bigint,
    "sourcePage" bigint
);

-- Indexes
CREATE UNIQUE INDEX "curriculum_course_relation_unique" ON "app_curriculum_course_relation" USING btree ("curriculumVersionId", "courseId", "relatedCourseId", "relationType");

--
-- Class CurriculumGroup as table app_curriculum_group
--
CREATE TABLE "app_curriculum_group" (
    "id" bigserial PRIMARY KEY,
    "curriculumVersionId" bigint NOT NULL,
    "groupCode" text NOT NULL,
    "groupName" text NOT NULL,
    "groupOrder" bigint NOT NULL,
    "parentGroupId" bigint,
    "groupType" text NOT NULL DEFAULT 'REQUIRED'::text,
    "requiredCredits" bigint,
    "minCourses" bigint,
    "selectionNote" text,
    "specializationId" bigint
);

-- Indexes
CREATE UNIQUE INDEX "curriculum_group_version_code_unique_idx" ON "app_curriculum_group" USING btree ("curriculumVersionId", "groupCode");
CREATE INDEX "curriculum_group_version_order_idx" ON "app_curriculum_group" USING btree ("curriculumVersionId", "groupOrder");

--
-- Class CurriculumItem as table app_curriculum_item
--
CREATE TABLE "app_curriculum_item" (
    "id" bigserial PRIMARY KEY,
    "curriculumVersionId" bigint NOT NULL,
    "courseId" bigint NOT NULL,
    "semester" bigint NOT NULL,
    "isRequired" boolean NOT NULL,
    "groupId" bigint,
    "itemOrder" bigint,
    "credits" bigint,
    "theoryCredits" bigint,
    "practiceCredits" bigint,
    "theoryPeriods" bigint,
    "practicePeriods" bigint,
    "countsTowardDegree" boolean NOT NULL DEFAULT true,
    "teachingPhase" bigint,
    "isScheduled" boolean NOT NULL DEFAULT true,
    "courseName" text
);

-- Indexes
CREATE UNIQUE INDEX "app_curriculum_item_unique" ON "app_curriculum_item" USING btree ("curriculumVersionId", "courseId");

--
-- Class CurriculumItemMembership as table app_curriculum_item_membership
--
CREATE TABLE "app_curriculum_item_membership" (
    "id" bigserial PRIMARY KEY,
    "curriculumItemId" bigint NOT NULL,
    "groupId" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_curriculum_item_membership_unique" ON "app_curriculum_item_membership" USING btree ("curriculumItemId", "groupId");
CREATE INDEX "app_curriculum_item_membership_group_idx" ON "app_curriculum_item_membership" USING btree ("groupId");

--
-- Class CurriculumPlanSlot as table app_curriculum_plan_slot
--
CREATE TABLE "app_curriculum_plan_slot" (
    "id" bigserial PRIMARY KEY,
    "curriculumVersionId" bigint NOT NULL,
    "semester" bigint NOT NULL,
    "teachingPhase" bigint,
    "label" text NOT NULL,
    "credits" bigint NOT NULL,
    "groupId" bigint,
    "specializationId" bigint,
    "slotOrder" bigint NOT NULL,
    "slotType" text,
    "courseId" bigint
);

-- Indexes
CREATE INDEX "app_curriculum_plan_slot_version_idx" ON "app_curriculum_plan_slot" USING btree ("curriculumVersionId", "semester");

--
-- Class CurriculumSemester as table app_curriculum_semester
--
CREATE TABLE "app_curriculum_semester" (
    "id" bigserial PRIMARY KEY,
    "curriculumVersionId" bigint NOT NULL,
    "semesterNumber" bigint NOT NULL,
    "semesterCode" text,
    "semesterTitle" text
);

-- Indexes
CREATE UNIQUE INDEX "curriculum_semester_unique" ON "app_curriculum_semester" USING btree ("curriculumVersionId", "semesterNumber");

--
-- Class CurriculumVersion as table app_curriculum_version
--
CREATE TABLE "app_curriculum_version" (
    "id" bigserial PRIMARY KEY,
    "curriculumId" bigint NOT NULL,
    "versionCode" text NOT NULL,
    "effectiveYear" bigint NOT NULL,
    "status" text NOT NULL,
    "totalCreditsRequired" bigint,
    "revision" bigint NOT NULL DEFAULT 1,
    "publishedAt" timestamp without time zone,
    "admissionYearFrom" bigint,
    "admissionYearTo" bigint,
    "sourceFile" text,
    "specializationStartSemester" bigint
);

-- Indexes
CREATE UNIQUE INDEX "app_curriculum_version_unique" ON "app_curriculum_version" USING btree ("curriculumId", "versionCode");
CREATE INDEX "app_curriculum_version_lookup_idx" ON "app_curriculum_version" USING btree ("curriculumId", "status", "effectiveYear");

--
-- Class Department as table app_department
--
CREATE TABLE "app_department" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "name" text NOT NULL,
    "facultyId" bigint
);

-- Indexes
CREATE UNIQUE INDEX "app_department_code_unique" ON "app_department" USING btree ("code");

--
-- Class Enrollment as table app_enrollment
--
CREATE TABLE "app_enrollment" (
    "id" bigserial PRIMARY KEY,
    "studentId" bigint NOT NULL,
    "sectionId" bigint NOT NULL,
    "enrollmentType" text NOT NULL,
    "status" text NOT NULL,
    "registrationOrigin" text NOT NULL,
    "source" text NOT NULL DEFAULT 'selfRegistered'::text,
    "registeredAt" timestamp without time zone NOT NULL,
    "cancelledAt" timestamp without time zone,
    "submittedAt" timestamp without time zone,
    "score" double precision,
    "processScore" double precision,
    "finalExamScore" double precision,
    "draftProcessScore" double precision,
    "draftFinalExamScore" double precision,
    "draftScore" double precision,
    "gradeStatus" text NOT NULL,
    "resultStatus" text NOT NULL,
    "publishedAt" timestamp without time zone,
    "enteredByLecturerId" bigint
);

-- Indexes
CREATE INDEX "enrollment_student_status_idx" ON "app_enrollment" USING btree ("studentId", "status");
CREATE INDEX "enrollment_section_status_idx" ON "app_enrollment" USING btree ("sectionId", "status");
CREATE INDEX "enrollment_student_section_idx" ON "app_enrollment" USING btree ("studentId", "sectionId");
CREATE INDEX "enrollment_student_grade_idx" ON "app_enrollment" USING btree ("studentId", "gradeStatus", "publishedAt");

--
-- Class Faculty as table app_faculty
--
CREATE TABLE "app_faculty" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "name" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_faculty_code_unique" ON "app_faculty" USING btree ("code");

--
-- Class GradeEntryEvent as table app_grade_entry_event
--
CREATE TABLE "app_grade_entry_event" (
    "id" bigserial PRIMARY KEY,
    "sectionId" bigint NOT NULL,
    "actorUserAccountId" bigint NOT NULL,
    "action" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "details" text
);

-- Indexes
CREATE INDEX "grade_entry_event_section_time_idx" ON "app_grade_entry_event" USING btree ("sectionId", "createdAt");

--
-- Class Lecturer as table app_lecturer
--
CREATE TABLE "app_lecturer" (
    "id" bigserial PRIMARY KEY,
    "userAccountId" bigint NOT NULL,
    "lecturerCode" text NOT NULL,
    "teachingStatus" text NOT NULL,
    "departmentId" bigint
);

-- Indexes
CREATE UNIQUE INDEX "app_lecturer_account_unique" ON "app_lecturer" USING btree ("userAccountId");
CREATE UNIQUE INDEX "app_lecturer_code_unique" ON "app_lecturer" USING btree ("lecturerCode");

--
-- Class Prerequisite as table app_prerequisite
--
CREATE TABLE "app_prerequisite" (
    "id" bigserial PRIMARY KEY,
    "courseId" bigint NOT NULL,
    "prerequisiteCourseId" bigint NOT NULL,
    "curriculumVersionId" bigint,
    "relationType" text NOT NULL DEFAULT 'PREREQUISITE'::text
);

-- Indexes
CREATE UNIQUE INDEX "prerequisite_course_pair_unique_idx" ON "app_prerequisite" USING btree ("courseId", "prerequisiteCourseId", "curriculumVersionId");
CREATE INDEX "prerequisite_version_course_idx" ON "app_prerequisite" USING btree ("curriculumVersionId", "courseId");
CREATE INDEX "prerequisite_reverse_lookup_idx" ON "app_prerequisite" USING btree ("prerequisiteCourseId");

--
-- Class Room as table app_room
--
CREATE TABLE "app_room" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "building" text,
    "capacity" bigint NOT NULL,
    "isActive" boolean NOT NULL DEFAULT true
);

-- Indexes
CREATE UNIQUE INDEX "app_room_code_unique_idx" ON "app_room" USING btree ("code");

--
-- Class Specialization as table app_specialization
--
CREATE TABLE "app_specialization" (
    "id" bigserial PRIMARY KEY,
    "curriculumVersionId" bigint NOT NULL,
    "code" text NOT NULL,
    "name" text NOT NULL,
    "startSemester" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_specialization_version_code_unique" ON "app_specialization" USING btree ("curriculumVersionId", "code");

--
-- Class Student as table app_student
--
CREATE TABLE "app_student" (
    "id" bigserial PRIMARY KEY,
    "userAccountId" bigint NOT NULL,
    "studentCode" text NOT NULL,
    "curriculumVersionId" bigint,
    "academicStatus" text NOT NULL,
    "admissionYear" bigint,
    "specializationId" bigint
);

-- Indexes
CREATE UNIQUE INDEX "app_student_account_unique" ON "app_student" USING btree ("userAccountId");
CREATE UNIQUE INDEX "app_student_code_unique" ON "app_student" USING btree ("studentCode");

--
-- Class TimetableSlot as table app_timetable_slot
--
CREATE TABLE "app_timetable_slot" (
    "id" bigserial PRIMARY KEY,
    "courseSectionId" bigint NOT NULL,
    "dayOfWeek" bigint NOT NULL,
    "startPeriod" bigint NOT NULL,
    "endPeriod" bigint NOT NULL,
    "room" text NOT NULL
);

-- Indexes
CREATE INDEX "timetable_slot_section_idx" ON "app_timetable_slot" USING btree ("courseSectionId");
CREATE INDEX "timetable_slot_section_time_idx" ON "app_timetable_slot" USING btree ("courseSectionId", "dayOfWeek", "startPeriod", "endPeriod");

--
-- Class UserAccount as table app_user_account
--
CREATE TABLE "app_user_account" (
    "id" bigserial PRIMARY KEY,
    "authUserId" text NOT NULL,
    "schoolEmail" text NOT NULL,
    "name" text,
    "adminCode" text,
    "role" text NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL,
    "statusChangedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "app_user_account_auth_user_unique" ON "app_user_account" USING btree ("authUserId");
CREATE UNIQUE INDEX "app_user_account_email_unique" ON "app_user_account" USING btree ("schoolEmail");
CREATE UNIQUE INDEX "app_user_account_admin_code_unique" ON "app_user_account" USING btree ("adminCode");

--
-- Class CloudStorageEntry as table serverpod_cloud_storage
--
CREATE TABLE "serverpod_cloud_storage" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "addedTime" timestamp without time zone NOT NULL,
    "expiration" timestamp without time zone,
    "byteData" bytea NOT NULL,
    "verified" boolean NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_path_idx" ON "serverpod_cloud_storage" USING btree ("storageId", "path");
CREATE INDEX "serverpod_cloud_storage_expiration" ON "serverpod_cloud_storage" USING btree ("expiration");

--
-- Class CloudStorageDirectUploadEntry as table serverpod_cloud_storage_direct_upload
--
CREATE TABLE "serverpod_cloud_storage_direct_upload" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "expiration" timestamp without time zone NOT NULL,
    "authKey" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_direct_upload_storage_path" ON "serverpod_cloud_storage_direct_upload" USING btree ("storageId", "path");

--
-- Class FutureCallEntry as table serverpod_future_call
--
CREATE TABLE "serverpod_future_call" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "serializedObject" text,
    "serverId" text NOT NULL,
    "identifier" text
);

-- Indexes
CREATE INDEX "serverpod_future_call_time_idx" ON "serverpod_future_call" USING btree ("time");
CREATE INDEX "serverpod_future_call_serverId_idx" ON "serverpod_future_call" USING btree ("serverId");
CREATE INDEX "serverpod_future_call_identifier_idx" ON "serverpod_future_call" USING btree ("identifier");

--
-- Class ServerHealthConnectionInfo as table serverpod_health_connection_info
--
CREATE TABLE "serverpod_health_connection_info" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "active" bigint NOT NULL,
    "closing" bigint NOT NULL,
    "idle" bigint NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_connection_info_timestamp_idx" ON "serverpod_health_connection_info" USING btree ("timestamp", "serverId", "granularity");

--
-- Class ServerHealthMetric as table serverpod_health_metric
--
CREATE TABLE "serverpod_health_metric" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "isHealthy" boolean NOT NULL,
    "value" double precision NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_metric_timestamp_idx" ON "serverpod_health_metric" USING btree ("timestamp", "serverId", "name", "granularity");

--
-- Class LogEntry as table serverpod_log
--
CREATE TABLE "serverpod_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "reference" text,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "logLevel" bigint NOT NULL,
    "message" text NOT NULL,
    "error" text,
    "stackTrace" text,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_log_sessionLogId_idx" ON "serverpod_log" USING btree ("sessionLogId");

--
-- Class MessageLogEntry as table serverpod_message_log
--
CREATE TABLE "serverpod_message_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "serverId" text NOT NULL,
    "messageId" bigint NOT NULL,
    "endpoint" text NOT NULL,
    "messageName" text NOT NULL,
    "duration" double precision NOT NULL,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

--
-- Class MethodInfo as table serverpod_method
--
CREATE TABLE "serverpod_method" (
    "id" bigserial PRIMARY KEY,
    "endpoint" text NOT NULL,
    "method" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_method_endpoint_method_idx" ON "serverpod_method" USING btree ("endpoint", "method");

--
-- Class DatabaseMigrationVersion as table serverpod_migrations
--
CREATE TABLE "serverpod_migrations" (
    "id" bigserial PRIMARY KEY,
    "module" text NOT NULL,
    "version" text NOT NULL,
    "timestamp" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_migrations_ids" ON "serverpod_migrations" USING btree ("module");

--
-- Class QueryLogEntry as table serverpod_query_log
--
CREATE TABLE "serverpod_query_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "query" text NOT NULL,
    "duration" double precision NOT NULL,
    "numRows" bigint,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_query_log_sessionLogId_idx" ON "serverpod_query_log" USING btree ("sessionLogId");

--
-- Class ReadWriteTestEntry as table serverpod_readwrite_test
--
CREATE TABLE "serverpod_readwrite_test" (
    "id" bigserial PRIMARY KEY,
    "number" bigint NOT NULL
);

--
-- Class RuntimeSettings as table serverpod_runtime_settings
--
CREATE TABLE "serverpod_runtime_settings" (
    "id" bigserial PRIMARY KEY,
    "logSettings" json NOT NULL,
    "logSettingsOverrides" json NOT NULL,
    "logServiceCalls" boolean NOT NULL,
    "logMalformedCalls" boolean NOT NULL
);

--
-- Class SessionLogEntry as table serverpod_session_log
--
CREATE TABLE "serverpod_session_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "module" text,
    "endpoint" text,
    "method" text,
    "duration" double precision,
    "numQueries" bigint,
    "slow" boolean,
    "error" text,
    "stackTrace" text,
    "authenticatedUserId" bigint,
    "userId" text,
    "isOpen" boolean,
    "touched" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_session_log_serverid_idx" ON "serverpod_session_log" USING btree ("serverId");
CREATE INDEX "serverpod_session_log_time_idx" ON "serverpod_session_log" USING btree ("time");
CREATE INDEX "serverpod_session_log_touched_idx" ON "serverpod_session_log" USING btree ("touched");
CREATE INDEX "serverpod_session_log_isopen_idx" ON "serverpod_session_log" USING btree ("isOpen");

--
-- Class AnonymousAccount as table serverpod_auth_idp_anonymous_account
--
CREATE TABLE "serverpod_auth_idp_anonymous_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- Class AppleAccount as table serverpod_auth_idp_apple_account
--
CREATE TABLE "serverpod_auth_idp_apple_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userIdentifier" text NOT NULL,
    "refreshToken" text NOT NULL,
    "refreshTokenRequestedWithBundleIdentifier" boolean NOT NULL,
    "lastRefreshedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "email" text,
    "isEmailVerified" boolean,
    "isPrivateEmail" boolean,
    "firstName" text,
    "lastName" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_apple_account_identifier" ON "serverpod_auth_idp_apple_account" USING btree ("userIdentifier");

--
-- Class EmailAccount as table serverpod_auth_idp_email_account
--
CREATE TABLE "serverpod_auth_idp_email_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "email" text NOT NULL,
    "passwordHash" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_idp_email_account_email" ON "serverpod_auth_idp_email_account" USING btree ("email");

--
-- Class EmailAccountPasswordResetRequest as table serverpod_auth_idp_email_account_password_reset_request
--
CREATE TABLE "serverpod_auth_idp_email_account_password_reset_request" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "emailAccountId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "challengeId" uuid NOT NULL,
    "setPasswordChallengeId" uuid
);

--
-- Class EmailAccountRequest as table serverpod_auth_idp_email_account_request
--
CREATE TABLE "serverpod_auth_idp_email_account_request" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "email" text NOT NULL,
    "challengeId" uuid NOT NULL,
    "createAccountChallengeId" uuid
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_idp_email_account_request_email" ON "serverpod_auth_idp_email_account_request" USING btree ("email");

--
-- Class FacebookAccount as table serverpod_auth_idp_facebook_account
--
CREATE TABLE "serverpod_auth_idp_facebook_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "userIdentifier" text NOT NULL,
    "email" text,
    "fullName" text,
    "firstName" text,
    "lastName" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_facebook_account_user_identifier" ON "serverpod_auth_idp_facebook_account" USING btree ("userIdentifier");

--
-- Class FirebaseAccount as table serverpod_auth_idp_firebase_account
--
CREATE TABLE "serverpod_auth_idp_firebase_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "created" timestamp without time zone NOT NULL,
    "email" text,
    "phone" text,
    "userIdentifier" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_firebase_account_user_identifier" ON "serverpod_auth_idp_firebase_account" USING btree ("userIdentifier");

--
-- Class GitHubAccount as table serverpod_auth_idp_github_account
--
CREATE TABLE "serverpod_auth_idp_github_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "userIdentifier" text NOT NULL,
    "email" text,
    "created" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_github_account_user_identifier" ON "serverpod_auth_idp_github_account" USING btree ("userIdentifier");

--
-- Class GoogleAccount as table serverpod_auth_idp_google_account
--
CREATE TABLE "serverpod_auth_idp_google_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "created" timestamp without time zone NOT NULL,
    "email" text NOT NULL,
    "userIdentifier" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_google_account_user_identifier" ON "serverpod_auth_idp_google_account" USING btree ("userIdentifier");

--
-- Class MicrosoftAccount as table serverpod_auth_idp_microsoft_account
--
CREATE TABLE "serverpod_auth_idp_microsoft_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "userIdentifier" text NOT NULL,
    "email" text,
    "created" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_microsoft_account_user_identifier" ON "serverpod_auth_idp_microsoft_account" USING btree ("userIdentifier");

--
-- Class PasskeyAccount as table serverpod_auth_idp_passkey_account
--
CREATE TABLE "serverpod_auth_idp_passkey_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "keyId" bytea NOT NULL,
    "keyIdBase64" text NOT NULL,
    "clientDataJSON" bytea NOT NULL,
    "attestationObject" bytea NOT NULL,
    "originalChallenge" bytea NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_idp_passkey_account_key_id_base64" ON "serverpod_auth_idp_passkey_account" USING btree ("keyIdBase64");

--
-- Class PasskeyChallenge as table serverpod_auth_idp_passkey_challenge
--
CREATE TABLE "serverpod_auth_idp_passkey_challenge" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "createdAt" timestamp without time zone NOT NULL,
    "challenge" bytea NOT NULL
);

--
-- Class RateLimitedRequestAttempt as table serverpod_auth_idp_rate_limited_request_attempt
--
CREATE TABLE "serverpod_auth_idp_rate_limited_request_attempt" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "domain" text NOT NULL,
    "source" text NOT NULL,
    "nonce" text NOT NULL,
    "ipAddress" text,
    "attemptedAt" timestamp without time zone NOT NULL,
    "extraData" json
);

-- Indexes
CREATE INDEX "serverpod_auth_idp_rate_limited_request_attempt_composite" ON "serverpod_auth_idp_rate_limited_request_attempt" USING btree ("domain", "source", "nonce", "attemptedAt");

--
-- Class SecretChallenge as table serverpod_auth_idp_secret_challenge
--
CREATE TABLE "serverpod_auth_idp_secret_challenge" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "challengeCodeHash" text NOT NULL
);

--
-- Class RefreshToken as table serverpod_auth_core_jwt_refresh_token
--
CREATE TABLE "serverpod_auth_core_jwt_refresh_token" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "scopeNames" json NOT NULL,
    "extraClaims" text,
    "method" text NOT NULL,
    "fixedSecret" bytea NOT NULL,
    "rotatingSecretHash" text NOT NULL,
    "lastUpdatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "serverpod_auth_core_jwt_refresh_token_last_updated_at" ON "serverpod_auth_core_jwt_refresh_token" USING btree ("lastUpdatedAt");

--
-- Class UserProfile as table serverpod_auth_core_profile
--
CREATE TABLE "serverpod_auth_core_profile" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "userName" text,
    "fullName" text,
    "email" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "imageId" uuid
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_profile_user_profile_email_auth_user_id" ON "serverpod_auth_core_profile" USING btree ("authUserId");

--
-- Class UserProfileImage as table serverpod_auth_core_profile_image
--
CREATE TABLE "serverpod_auth_core_profile_image" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userProfileId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "url" text NOT NULL
);

--
-- Class ServerSideSession as table serverpod_auth_core_session
--
CREATE TABLE "serverpod_auth_core_session" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "scopeNames" json NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastUsedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" timestamp without time zone,
    "expireAfterUnusedFor" bigint,
    "sessionKeyHash" bytea NOT NULL,
    "sessionKeySalt" bytea NOT NULL,
    "method" text NOT NULL
);

--
-- Class AuthUser as table serverpod_auth_core_user
--
CREATE TABLE "serverpod_auth_core_user" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "createdAt" timestamp without time zone NOT NULL,
    "scopeNames" json NOT NULL,
    "blocked" boolean NOT NULL
);

--
-- Foreign relations for "app_academic_term_course" table
--
ALTER TABLE ONLY "app_academic_term_course"
    ADD CONSTRAINT "app_academic_term_course_fk_0"
    FOREIGN KEY("termId")
    REFERENCES "app_academic_term"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_academic_term_course"
    ADD CONSTRAINT "app_academic_term_course_fk_1"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_audit_log" table
--
ALTER TABLE ONLY "app_audit_log"
    ADD CONSTRAINT "app_audit_log_fk_0"
    FOREIGN KEY("actorUserAccountId")
    REFERENCES "app_user_account"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_audit_log"
    ADD CONSTRAINT "app_audit_log_fk_1"
    FOREIGN KEY("targetUserAccountId")
    REFERENCES "app_user_account"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_chatbot_conversation" table
--
ALTER TABLE ONLY "app_chatbot_conversation"
    ADD CONSTRAINT "app_chatbot_conversation_fk_0"
    FOREIGN KEY("studentId")
    REFERENCES "app_student"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_chatbot_message" table
--
ALTER TABLE ONLY "app_chatbot_message"
    ADD CONSTRAINT "app_chatbot_message_fk_0"
    FOREIGN KEY("conversationId")
    REFERENCES "app_chatbot_conversation"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_chatbot_request" table
--
ALTER TABLE ONLY "app_chatbot_request"
    ADD CONSTRAINT "app_chatbot_request_fk_0"
    FOREIGN KEY("studentId")
    REFERENCES "app_student"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_chatbot_request"
    ADD CONSTRAINT "app_chatbot_request_fk_1"
    FOREIGN KEY("conversationId")
    REFERENCES "app_chatbot_conversation"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_course_department" table
--
ALTER TABLE ONLY "app_course_department"
    ADD CONSTRAINT "app_course_department_fk_0"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_course_department"
    ADD CONSTRAINT "app_course_department_fk_1"
    FOREIGN KEY("departmentId")
    REFERENCES "app_department"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_course_section" table
--
ALTER TABLE ONLY "app_course_section"
    ADD CONSTRAINT "app_course_section_fk_0"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_course_section"
    ADD CONSTRAINT "app_course_section_fk_1"
    FOREIGN KEY("termId")
    REFERENCES "app_academic_term"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_course_section"
    ADD CONSTRAINT "app_course_section_fk_2"
    FOREIGN KEY("lecturerId")
    REFERENCES "app_lecturer"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum" table
--
ALTER TABLE ONLY "app_curriculum"
    ADD CONSTRAINT "app_curriculum_fk_0"
    FOREIGN KEY("facultyId")
    REFERENCES "app_faculty"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum_course_relation" table
--
ALTER TABLE ONLY "app_curriculum_course_relation"
    ADD CONSTRAINT "app_curriculum_course_relation_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_course_relation"
    ADD CONSTRAINT "app_curriculum_course_relation_fk_1"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_course_relation"
    ADD CONSTRAINT "app_curriculum_course_relation_fk_2"
    FOREIGN KEY("relatedCourseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum_group" table
--
ALTER TABLE ONLY "app_curriculum_group"
    ADD CONSTRAINT "app_curriculum_group_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum_item" table
--
ALTER TABLE ONLY "app_curriculum_item"
    ADD CONSTRAINT "app_curriculum_item_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_item"
    ADD CONSTRAINT "app_curriculum_item_fk_1"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_item"
    ADD CONSTRAINT "app_curriculum_item_fk_2"
    FOREIGN KEY("groupId")
    REFERENCES "app_curriculum_group"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum_item_membership" table
--
ALTER TABLE ONLY "app_curriculum_item_membership"
    ADD CONSTRAINT "app_curriculum_item_membership_fk_0"
    FOREIGN KEY("curriculumItemId")
    REFERENCES "app_curriculum_item"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_item_membership"
    ADD CONSTRAINT "app_curriculum_item_membership_fk_1"
    FOREIGN KEY("groupId")
    REFERENCES "app_curriculum_group"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum_plan_slot" table
--
ALTER TABLE ONLY "app_curriculum_plan_slot"
    ADD CONSTRAINT "app_curriculum_plan_slot_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_plan_slot"
    ADD CONSTRAINT "app_curriculum_plan_slot_fk_1"
    FOREIGN KEY("groupId")
    REFERENCES "app_curriculum_group"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_plan_slot"
    ADD CONSTRAINT "app_curriculum_plan_slot_fk_2"
    FOREIGN KEY("specializationId")
    REFERENCES "app_specialization"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_curriculum_plan_slot"
    ADD CONSTRAINT "app_curriculum_plan_slot_fk_3"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum_semester" table
--
ALTER TABLE ONLY "app_curriculum_semester"
    ADD CONSTRAINT "app_curriculum_semester_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_curriculum_version" table
--
ALTER TABLE ONLY "app_curriculum_version"
    ADD CONSTRAINT "app_curriculum_version_fk_0"
    FOREIGN KEY("curriculumId")
    REFERENCES "app_curriculum"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_department" table
--
ALTER TABLE ONLY "app_department"
    ADD CONSTRAINT "app_department_fk_0"
    FOREIGN KEY("facultyId")
    REFERENCES "app_faculty"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_enrollment" table
--
ALTER TABLE ONLY "app_enrollment"
    ADD CONSTRAINT "app_enrollment_fk_0"
    FOREIGN KEY("studentId")
    REFERENCES "app_student"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_enrollment"
    ADD CONSTRAINT "app_enrollment_fk_1"
    FOREIGN KEY("sectionId")
    REFERENCES "app_course_section"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_enrollment"
    ADD CONSTRAINT "app_enrollment_fk_2"
    FOREIGN KEY("enteredByLecturerId")
    REFERENCES "app_lecturer"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_grade_entry_event" table
--
ALTER TABLE ONLY "app_grade_entry_event"
    ADD CONSTRAINT "app_grade_entry_event_fk_0"
    FOREIGN KEY("sectionId")
    REFERENCES "app_course_section"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_grade_entry_event"
    ADD CONSTRAINT "app_grade_entry_event_fk_1"
    FOREIGN KEY("actorUserAccountId")
    REFERENCES "app_user_account"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_lecturer" table
--
ALTER TABLE ONLY "app_lecturer"
    ADD CONSTRAINT "app_lecturer_fk_0"
    FOREIGN KEY("userAccountId")
    REFERENCES "app_user_account"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_lecturer"
    ADD CONSTRAINT "app_lecturer_fk_1"
    FOREIGN KEY("departmentId")
    REFERENCES "app_department"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_prerequisite" table
--
ALTER TABLE ONLY "app_prerequisite"
    ADD CONSTRAINT "app_prerequisite_fk_0"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_prerequisite"
    ADD CONSTRAINT "app_prerequisite_fk_1"
    FOREIGN KEY("prerequisiteCourseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_prerequisite"
    ADD CONSTRAINT "app_prerequisite_fk_2"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_specialization" table
--
ALTER TABLE ONLY "app_specialization"
    ADD CONSTRAINT "app_specialization_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_student" table
--
ALTER TABLE ONLY "app_student"
    ADD CONSTRAINT "app_student_fk_0"
    FOREIGN KEY("userAccountId")
    REFERENCES "app_user_account"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_student"
    ADD CONSTRAINT "app_student_fk_1"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_student"
    ADD CONSTRAINT "app_student_fk_2"
    FOREIGN KEY("specializationId")
    REFERENCES "app_specialization"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- Foreign relations for "app_timetable_slot" table
--
ALTER TABLE ONLY "app_timetable_slot"
    ADD CONSTRAINT "app_timetable_slot_fk_0"
    FOREIGN KEY("courseSectionId")
    REFERENCES "app_course_section"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_log" table
--
ALTER TABLE ONLY "serverpod_log"
    ADD CONSTRAINT "serverpod_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_message_log" table
--
ALTER TABLE ONLY "serverpod_message_log"
    ADD CONSTRAINT "serverpod_message_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_query_log" table
--
ALTER TABLE ONLY "serverpod_query_log"
    ADD CONSTRAINT "serverpod_query_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_anonymous_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_anonymous_account"
    ADD CONSTRAINT "serverpod_auth_idp_anonymous_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_apple_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_apple_account"
    ADD CONSTRAINT "serverpod_auth_idp_apple_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_email_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_email_account"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_email_account_password_reset_request" table
--
ALTER TABLE ONLY "serverpod_auth_idp_email_account_password_reset_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_password_reset_request_fk_0"
    FOREIGN KEY("emailAccountId")
    REFERENCES "serverpod_auth_idp_email_account"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_idp_email_account_password_reset_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_password_reset_request_fk_1"
    FOREIGN KEY("challengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_idp_email_account_password_reset_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_password_reset_request_fk_2"
    FOREIGN KEY("setPasswordChallengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_email_account_request" table
--
ALTER TABLE ONLY "serverpod_auth_idp_email_account_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_request_fk_0"
    FOREIGN KEY("challengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_idp_email_account_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_request_fk_1"
    FOREIGN KEY("createAccountChallengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_facebook_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_facebook_account"
    ADD CONSTRAINT "serverpod_auth_idp_facebook_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_firebase_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_firebase_account"
    ADD CONSTRAINT "serverpod_auth_idp_firebase_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_github_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_github_account"
    ADD CONSTRAINT "serverpod_auth_idp_github_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_google_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_google_account"
    ADD CONSTRAINT "serverpod_auth_idp_google_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_microsoft_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_microsoft_account"
    ADD CONSTRAINT "serverpod_auth_idp_microsoft_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_passkey_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_passkey_account"
    ADD CONSTRAINT "serverpod_auth_idp_passkey_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_jwt_refresh_token" table
--
ALTER TABLE ONLY "serverpod_auth_core_jwt_refresh_token"
    ADD CONSTRAINT "serverpod_auth_core_jwt_refresh_token_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_profile" table
--
ALTER TABLE ONLY "serverpod_auth_core_profile"
    ADD CONSTRAINT "serverpod_auth_core_profile_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_core_profile"
    ADD CONSTRAINT "serverpod_auth_core_profile_fk_1"
    FOREIGN KEY("imageId")
    REFERENCES "serverpod_auth_core_profile_image"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_profile_image" table
--
ALTER TABLE ONLY "serverpod_auth_core_profile_image"
    ADD CONSTRAINT "serverpod_auth_core_profile_image_fk_0"
    FOREIGN KEY("userProfileId")
    REFERENCES "serverpod_auth_core_profile"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_session" table
--
ALTER TABLE ONLY "serverpod_auth_core_session"
    ADD CONSTRAINT "serverpod_auth_core_session_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261225043919495-grade-draft-lock', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225043919495-grade-draft-lock', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260129180959368', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129180959368', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20260213194423028', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260213194423028', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260129181112269', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260129181112269', "timestamp" = now();


COMMIT;

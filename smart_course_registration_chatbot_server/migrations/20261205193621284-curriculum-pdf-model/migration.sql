BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_curriculum" ADD COLUMN "facultyId" bigint;
ALTER TABLE "app_curriculum" ADD COLUMN "trainingType" text;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_curriculum_group" ADD COLUMN "parentGroupId" bigint;
ALTER TABLE "app_curriculum_group" ADD COLUMN "groupType" text NOT NULL DEFAULT 'REQUIRED'::text;
ALTER TABLE "app_curriculum_group" ADD COLUMN "requiredCredits" bigint;
ALTER TABLE "app_curriculum_group" ADD COLUMN "minCourses" bigint;
ALTER TABLE "app_curriculum_group" ADD COLUMN "selectionNote" text;
ALTER TABLE "app_curriculum_group" ADD COLUMN "specializationId" bigint;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_curriculum_item" ADD COLUMN "theoryCredits" bigint;
ALTER TABLE "app_curriculum_item" ADD COLUMN "practiceCredits" bigint;
ALTER TABLE "app_curriculum_item" ADD COLUMN "countsTowardDegree" boolean NOT NULL DEFAULT true;
ALTER TABLE "app_curriculum_item" ADD COLUMN "teachingPhase" bigint;
ALTER TABLE "app_curriculum_item" ADD COLUMN "isScheduled" boolean NOT NULL DEFAULT true;
ALTER TABLE "app_curriculum_item" ADD COLUMN "courseName" text;
--
-- ACTION CREATE TABLE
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
-- ACTION CREATE TABLE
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
    "slotOrder" bigint NOT NULL
);

-- Indexes
CREATE INDEX "app_curriculum_plan_slot_version_idx" ON "app_curriculum_plan_slot" USING btree ("curriculumVersionId", "semester");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_curriculum_version" ADD COLUMN "admissionYearFrom" bigint;
ALTER TABLE "app_curriculum_version" ADD COLUMN "admissionYearTo" bigint;
ALTER TABLE "app_curriculum_version" ADD COLUMN "sourceFile" text;
ALTER TABLE "app_curriculum_version" ADD COLUMN "specializationStartSemester" bigint;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_faculty" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "name" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_faculty_code_unique" ON "app_faculty" USING btree ("code");

--
-- ACTION ALTER TABLE
--
DROP INDEX "prerequisite_course_pair_unique_idx";
ALTER TABLE "app_prerequisite" ADD COLUMN "curriculumVersionId" bigint;
ALTER TABLE "app_prerequisite" ADD COLUMN "relationType" text NOT NULL DEFAULT 'PREREQUISITE'::text;
CREATE INDEX "prerequisite_version_course_idx" ON "app_prerequisite" USING btree ("curriculumVersionId", "courseId");
CREATE UNIQUE INDEX "prerequisite_course_pair_unique_idx" ON "app_prerequisite" USING btree ("courseId", "prerequisiteCourseId", "curriculumVersionId");
--
-- ACTION CREATE TABLE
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
-- ACTION ALTER TABLE
--
ALTER TABLE "app_student" ADD COLUMN "specializationId" bigint;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_curriculum"
    ADD CONSTRAINT "app_curriculum_fk_0"
    FOREIGN KEY("facultyId")
    REFERENCES "app_faculty"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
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
-- ACTION CREATE FOREIGN KEY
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

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_prerequisite"
    ADD CONSTRAINT "app_prerequisite_fk_2"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_specialization"
    ADD CONSTRAINT "app_specialization_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_student"
    ADD CONSTRAINT "app_student_fk_2"
    FOREIGN KEY("specializationId")
    REFERENCES "app_specialization"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261205193621284-curriculum-pdf-model', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261205193621284-curriculum-pdf-model', "timestamp" = now();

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

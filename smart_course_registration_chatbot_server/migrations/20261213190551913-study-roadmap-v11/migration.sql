BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_curriculum" ADD COLUMN "majorName" text;
--
-- ACTION CREATE TABLE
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
-- ACTION ALTER TABLE
--
ALTER TABLE "app_curriculum_item" ADD COLUMN "theoryPeriods" bigint;
ALTER TABLE "app_curriculum_item" ADD COLUMN "practicePeriods" bigint;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_curriculum_plan_slot" ADD COLUMN "slotType" text;
ALTER TABLE "app_curriculum_plan_slot" ADD COLUMN "courseId" bigint;
--
-- ACTION CREATE TABLE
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
-- ACTION ALTER TABLE
--
ALTER TABLE "app_student" ALTER COLUMN "curriculumVersionId" DROP NOT NULL;
--
-- ACTION CREATE FOREIGN KEY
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
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_curriculum_plan_slot"
    ADD CONSTRAINT "app_curriculum_plan_slot_fk_3"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_curriculum_semester"
    ADD CONSTRAINT "app_curriculum_semester_fk_0"
    FOREIGN KEY("curriculumVersionId")
    REFERENCES "app_curriculum_version"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261213190551913-study-roadmap-v11', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261213190551913-study-roadmap-v11', "timestamp" = now();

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

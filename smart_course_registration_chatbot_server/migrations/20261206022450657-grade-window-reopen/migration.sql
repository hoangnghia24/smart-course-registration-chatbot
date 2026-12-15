BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_course_section" ADD COLUMN "gradeExtensionActivatedAt" timestamp without time zone;
ALTER TABLE "app_course_section" ADD COLUMN "gradeExtensionEndAt" timestamp without time zone;
ALTER TABLE "app_course_section" ADD COLUMN "gradeReopenStartAt" timestamp without time zone;
ALTER TABLE "app_course_section" ADD COLUMN "gradeReopenEndAt" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_enrollment" ADD COLUMN "processScore" double precision;
ALTER TABLE "app_enrollment" ADD COLUMN "finalExamScore" double precision;
--
-- ACTION CREATE TABLE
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
-- ACTION CREATE FOREIGN KEY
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
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261206022450657-grade-window-reopen', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261206022450657-grade-window-reopen', "timestamp" = now();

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

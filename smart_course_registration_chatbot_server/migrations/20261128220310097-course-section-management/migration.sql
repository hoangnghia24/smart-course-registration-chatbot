BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_academic_term" ADD COLUMN "phase1StartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "phase1EndAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "phase2StartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "phase2EndAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "registrationStartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "registrationEndAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "adjustmentStartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "adjustmentEndAt" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_course_section" ADD COLUMN "reservedSeats" bigint NOT NULL DEFAULT 0;
ALTER TABLE "app_course_section" ADD COLUMN "updatedAt" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_enrollment" ADD COLUMN "source" text NOT NULL DEFAULT 'selfRegistered'::text;
--
-- ACTION CREATE TABLE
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
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_timetable_slot"
    ADD CONSTRAINT "app_timetable_slot_fk_0"
    FOREIGN KEY("courseSectionId")
    REFERENCES "app_course_section"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261128220310097-course-section-management', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261128220310097-course-section-management', "timestamp" = now();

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

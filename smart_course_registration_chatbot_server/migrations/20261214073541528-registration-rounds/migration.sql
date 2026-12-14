BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_academic_term" DROP COLUMN "registrationStartAt";
ALTER TABLE "app_academic_term" DROP COLUMN "registrationEndAt";
ALTER TABLE "app_academic_term" DROP COLUMN "adjustmentStartAt";
ALTER TABLE "app_academic_term" DROP COLUMN "adjustmentEndAt";
ALTER TABLE "app_academic_term" ADD COLUMN "round1SeniorStartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "round1JuniorStartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "round1EndAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "round2SeniorStartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "round2JuniorStartAt" timestamp without time zone;
ALTER TABLE "app_academic_term" ADD COLUMN "round2EndAt" timestamp without time zone;

--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261214073541528-registration-rounds', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261214073541528-registration-rounds', "timestamp" = now();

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

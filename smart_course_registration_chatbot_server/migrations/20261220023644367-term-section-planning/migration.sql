BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_academic_term" ADD COLUMN "autoAssignmentConfirmedAt" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_course" ADD COLUMN "onlineAllowed" boolean NOT NULL DEFAULT true;
-- Manual data step: PE, defence and lab courses are taught on site only.
UPDATE "app_course" SET "onlineAllowed" = false WHERE "code" IN (
    'PHED110130', 'PHED110513', 'PHED110613', 'PHED130715',
    'BADM112330', 'BASK112330', 'CHES112330', 'CHIN112330',
    'FOOT112330', 'KARA112330', 'PICK112330', 'TENN112330',
    'VOLL112330', 'GDQP008031', 'GDQP110131', 'GDQP110231',
    'GDQP110331', 'GDQP110431', 'PHYS111202', 'PRBE214262'
);
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_course_section" ADD COLUMN "deliveryMode" text NOT NULL DEFAULT 'ONSITE'::text;
--
-- ACTION CREATE TABLE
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
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261220023644367-term-section-planning', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220023644367-term-section-planning', "timestamp" = now();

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

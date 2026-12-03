BEGIN;

-- The cohort mapping is not used by application code. Stop if it contains
-- data so a populated deployment cannot discard an external assignment.
DO $migration$
BEGIN
    IF EXISTS (SELECT 1 FROM "app_curriculum_cohort") THEN
        RAISE EXCEPTION 'app_curriculum_cohort contains data; review before dropping';
    END IF;
END
$migration$;

-- Preserve existing admin codes before removing the one-to-one profile table.
ALTER TABLE "app_user_account" ADD COLUMN "adminCode" text;
UPDATE "app_user_account" AS account
SET "adminCode" = admin."adminCode"
FROM "app_admin" AS admin
WHERE account."id" = admin."userAccountId";
CREATE UNIQUE INDEX "app_user_account_admin_code_unique"
    ON "app_user_account" USING btree ("adminCode");

DROP TABLE "app_admin";
DROP TABLE "app_curriculum_cohort";

--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261203114104352-merge-admin-remove-cohort', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261203114104352-merge-admin-remove-cohort', "timestamp" = now();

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

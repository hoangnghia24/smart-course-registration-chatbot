BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_user_account" ADD COLUMN "name" text;

-- Preserve existing names from the auth profile when one is available.
UPDATE "app_user_account" AS account
SET "name" = btrim(profile."fullName")
FROM "serverpod_auth_core_profile" AS profile
WHERE profile."authUserId"::text = account."authUserId"
  AND NULLIF(btrim(profile."fullName"), '') IS NOT NULL
  AND (account."name" IS NULL OR btrim(account."name") = '');

--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261202123452108-account-name', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261202123452108-account-name', "timestamp" = now();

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

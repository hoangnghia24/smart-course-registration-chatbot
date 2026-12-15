BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_admin" (
    "id" bigserial PRIMARY KEY,
    "userAccountId" bigint NOT NULL,
    "adminCode" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "app_admin_account_unique" ON "app_admin" USING btree ("userAccountId");
CREATE UNIQUE INDEX "app_admin_code_unique" ON "app_admin" USING btree ("adminCode");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_admin"
    ADD CONSTRAINT "app_admin_fk_0"
    FOREIGN KEY("userAccountId")
    REFERENCES "app_user_account"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261203082116264', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261203082116264', "timestamp" = now();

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

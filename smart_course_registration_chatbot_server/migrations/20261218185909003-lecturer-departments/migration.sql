BEGIN;

--
-- ACTION CREATE TABLE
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
-- ACTION CREATE TABLE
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
-- ACTION ALTER TABLE
--
ALTER TABLE "app_lecturer" ADD COLUMN "departmentId" bigint;
--
-- ACTION CREATE FOREIGN KEY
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
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_department"
    ADD CONSTRAINT "app_department_fk_0"
    FOREIGN KEY("facultyId")
    REFERENCES "app_faculty"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_lecturer"
    ADD CONSTRAINT "app_lecturer_fk_1"
    FOREIGN KEY("departmentId")
    REFERENCES "app_department"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261218185909003-lecturer-departments', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261218185909003-lecturer-departments', "timestamp" = now();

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

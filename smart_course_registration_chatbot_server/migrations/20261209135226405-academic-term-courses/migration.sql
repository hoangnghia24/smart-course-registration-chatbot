BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_academic_term_course" (
    "id" bigserial PRIMARY KEY,
    "termId" bigint NOT NULL,
    "courseId" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "academic_term_course_unique_idx" ON "app_academic_term_course" USING btree ("termId", "courseId");
CREATE INDEX "academic_term_course_course_idx" ON "app_academic_term_course" USING btree ("courseId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "app_academic_term_course"
    ADD CONSTRAINT "app_academic_term_course_fk_0"
    FOREIGN KEY("termId")
    REFERENCES "app_academic_term"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "app_academic_term_course"
    ADD CONSTRAINT "app_academic_term_course_fk_1"
    FOREIGN KEY("courseId")
    REFERENCES "app_course"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- BACKFILL (F10): moi cap (termId, courseId) da co lop hoc phan, ke ca lop
-- lich su va lop da huy. Chi doc app_course_section, khong sua lop/dang ky.
--
INSERT INTO "app_academic_term_course" ("termId", "courseId")
SELECT DISTINCT "termId", "courseId" FROM "app_course_section"
ON CONFLICT ("termId", "courseId") DO NOTHING;


--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261209135226405-academic-term-courses', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261209135226405-academic-term-courses', "timestamp" = now();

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

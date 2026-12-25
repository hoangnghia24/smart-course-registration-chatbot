BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_course_section" ADD COLUMN "gradeFileUploadedAt" timestamp without time zone;
ALTER TABLE "app_course_section" ADD COLUMN "gradeLockedAt" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_enrollment" ADD COLUMN "draftProcessScore" double precision;
ALTER TABLE "app_enrollment" ADD COLUMN "draftFinalExamScore" double precision;
ALTER TABLE "app_enrollment" ADD COLUMN "draftScore" double precision;

--
-- DU LIEU CU
--
-- Diem nhap (DRAFT) truoc day nam o cot chinh thuc: chuyen sang cot luu tam.
UPDATE "app_enrollment"
SET "draftProcessScore" = "processScore",
    "draftFinalExamScore" = "finalExamScore",
    "draftScore" = "score",
    "processScore" = NULL, "finalExamScore" = NULL, "score" = NULL
WHERE "gradeStatus" = 'DRAFT' AND "status" = 'ENROLLED';

-- Lop da co diem thi da dung luot tai file. Lop da cong bo het diem thi khoa,
-- tru lop dang trong thoi gian gia han hoac duoc Admin mo lai.
UPDATE "app_course_section" s
SET "gradeFileUploadedAt" = g."gradedAt",
    "gradeLockedAt" = CASE
      WHEN g."allPublished"
        AND COALESCE(s."gradeExtensionEndAt" <= now() AT TIME ZONE 'UTC', true)
        AND COALESCE(s."gradeReopenEndAt" <= now() AT TIME ZONE 'UTC', true)
      THEN g."gradedAt" END
FROM (
  SELECT "sectionId",
         max(COALESCE("publishedAt", "submittedAt")) AS "gradedAt",
         bool_and("status" = 'COMPLETED' AND "gradeStatus" = 'PUBLISHED'
           AND "publishedAt" IS NOT NULL) AS "allPublished"
  FROM "app_enrollment"
  WHERE "status" IN ('ENROLLED', 'COMPLETED')
  GROUP BY "sectionId"
) g
WHERE g."sectionId" = s."id" AND g."gradedAt" IS NOT NULL;

--
-- MIGRATION VERSION FOR smart_course_registration_chatbot
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('smart_course_registration_chatbot', '20261225043919495-grade-draft-lock', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225043919495-grade-draft-lock', "timestamp" = now();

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

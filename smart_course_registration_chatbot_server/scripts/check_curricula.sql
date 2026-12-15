-- Sanity checks of the curriculum catalog seeded from data/curricula.json.
-- Run: Get-Content .\scripts\check_curricula.sql -Raw | docker compose exec -T postgres psql -U postgres -d smart-course-registration-chatbot -v ON_ERROR_STOP=1

-- One row per version: groups, courses, plan slots, prerequisites.
SELECT c.code AS program, v."versionCode", v.status,
       v."admissionYearFrom" || '-' || v."admissionYearTo" AS admission,
       v."totalCreditsRequired" AS total,
       (SELECT count(*) FROM app_specialization s WHERE s."curriculumVersionId" = v.id) AS specs,
       (SELECT count(*) FROM app_curriculum_group g WHERE g."curriculumVersionId" = v.id) AS groups,
       (SELECT count(*) FROM app_curriculum_item i WHERE i."curriculumVersionId" = v.id) AS items,
       (SELECT count(*) FROM app_curriculum_plan_slot p WHERE p."curriculumVersionId" = v.id) AS slots,
       (SELECT count(*) FROM app_prerequisite r WHERE r."curriculumVersionId" = v.id) AS prereqs
FROM app_curriculum_version v JOIN app_curriculum c ON c.id = v."curriculumId"
ORDER BY c.code, v."versionCode";

-- Top-level blocks of degree credits must add up to the PDF total.
DO $$
DECLARE bad text;
BEGIN
  SELECT string_agg(c.code || '/' || v."versionCode", ', ') INTO bad
  FROM app_curriculum_version v JOIN app_curriculum c ON c.id = v."curriculumId"
  WHERE v."totalCreditsRequired" IS DISTINCT FROM (
    SELECT sum(g."requiredCredits") FROM app_curriculum_group g
    WHERE g."curriculumVersionId" = v.id AND g."parentGroupId" IS NULL
      AND g."groupType" <> 'NON_DEGREE');
  IF bad IS NOT NULL THEN
    RAISE EXCEPTION 'Top-level credits differ from total in %', bad;
  END IF;

  SELECT string_agg(st."studentCode", ', ') INTO bad
  FROM app_student st JOIN app_specialization s ON s.id = st."specializationId"
  WHERE s."curriculumVersionId" <> st."curriculumVersionId";
  IF bad IS NOT NULL THEN
    RAISE EXCEPTION 'Specialization of another version: %', bad;
  END IF;

  SELECT string_agg(i.id::text, ', ') INTO bad
  FROM app_curriculum_item i
  WHERE NOT EXISTS (SELECT 1 FROM app_curriculum_item_membership m WHERE m."curriculumItemId" = i.id);
  IF bad IS NOT NULL THEN
    RAISE EXCEPTION 'Items without a group: %', bad;
  END IF;
END $$;

SELECT 'curriculum catalog OK' AS result;

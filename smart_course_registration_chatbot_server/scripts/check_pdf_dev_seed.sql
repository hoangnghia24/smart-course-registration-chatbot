-- Read-only validation for the portable PDF development seed.
-- Run with psql -v ON_ERROR_STOP=1 -f scripts/check_pdf_dev_seed.sql.
DO $check$
BEGIN
  IF (SELECT count(*) FROM app_curriculum_source) <> 7 OR
     (SELECT count(*) FROM app_curriculum_item_source) <> 370 THEN
    RAISE EXCEPTION 'PDF source provenance is incomplete';
  END IF;
  IF (SELECT count(*) FROM app_curriculum_version
      WHERE "versionCode" LIKE 'DEV-PDF-%') <> 7 THEN
    RAISE EXCEPTION 'Expected seven published DEV-PDF versions';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_curriculum_version v
    JOIN app_curriculum c ON c.id = v."curriculumId"
    WHERE (v."versionCode" IN ('2023','2026') AND v.status <> 'DRAFT')
       OR (v."versionCode" LIKE 'DEV-PDF-%' AND v.status <> 'PUBLISHED')
  ) THEN
    RAISE EXCEPTION 'PDF version status is wrong';
  END IF;
  IF (SELECT count(*) FROM app_student WHERE "studentCode" LIKE 'DEV-PDF-%') <> 26 OR
     (SELECT count(*) FROM app_lecturer WHERE "lecturerCode" LIKE 'DEV-PDF-%') <> 6 OR
     (SELECT count(*) FROM app_user_account WHERE "adminCode" LIKE 'DEV-PDF-%') <> 3 THEN
    RAISE EXCEPTION 'PDF account fixture counts are wrong';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_student s
    JOIN app_user_account a ON a.id = s."userAccountId"
    JOIN app_curriculum_version v ON v.id = s."curriculumVersionId"
    WHERE s."studentCode" LIKE 'DEV-PDF-%'
      AND (a.role <> 'student' OR a.status <> 'active'
           OR v.status <> 'PUBLISHED'
           OR v."effectiveYear" <> CASE WHEN s."admissionYear" <= 2025
                                        THEN 2023 ELSE 2026 END)
  ) THEN
    RAISE EXCEPTION 'Student/account/cohort foreign-key mapping is wrong';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_curriculum_item_group link
    JOIN app_curriculum_item item ON item.id = link."itemId"
    JOIN app_curriculum_group grp ON grp.id = link."groupId"
    WHERE item."curriculumVersionId" <> grp."curriculumVersionId"
  ) THEN
    RAISE EXCEPTION 'Track link crosses curriculum versions';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_course_section section
    LEFT JOIN app_timetable_slot slot ON slot."courseSectionId" = section.id
    WHERE section."sectionCode" LIKE 'DEV-PDF-%'
    GROUP BY section.id HAVING count(slot.id) <> 1
  ) THEN
    RAISE EXCEPTION 'A PDF section lacks exactly one timetable slot';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_enrollment e
    JOIN app_student s ON s.id = e."studentId"
    JOIN app_course_section section ON section.id = e."sectionId"
    WHERE s."studentCode" LIKE 'DEV-PDF-%'
      AND NOT EXISTS (
        SELECT 1 FROM app_curriculum_item item
        WHERE item."curriculumVersionId" = s."curriculumVersionId"
          AND item."courseId" = section."courseId"
          AND item.semester = (2026 - s."admissionYear") * 2 + 1
          AND item."isRequired"
      )
  ) THEN
    RAISE EXCEPTION 'Enrollment is outside the student curriculum';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_enrollment a
    JOIN app_enrollment b ON b."studentId" = a."studentId" AND b.id > a.id
    JOIN app_student student ON student.id = a."studentId"
    JOIN app_course_section sa ON sa.id = a."sectionId"
    JOIN app_course_section sb ON sb.id = b."sectionId"
      AND sb."termId" = sa."termId" AND sb."teachingPhase" = sa."teachingPhase"
    JOIN app_timetable_slot ta ON ta."courseSectionId" = sa.id
    JOIN app_timetable_slot tb ON tb."courseSectionId" = sb.id
      AND tb."dayOfWeek" = ta."dayOfWeek"
      AND ta."startPeriod" <= tb."endPeriod"
      AND tb."startPeriod" <= ta."endPeriod"
    WHERE student."studentCode" LIKE 'DEV-PDF-%'
  ) THEN
    RAISE EXCEPTION 'PDF student has overlapping classes';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_course_section a
    JOIN app_course_section b ON b."lecturerId" = a."lecturerId"
      AND b."termId" = a."termId"
      AND b."teachingPhase" = a."teachingPhase" AND b.id > a.id
    JOIN app_timetable_slot sa ON sa."courseSectionId" = a.id
    JOIN app_timetable_slot sb ON sb."courseSectionId" = b.id
      AND sb."dayOfWeek" = sa."dayOfWeek"
      AND sa."startPeriod" <= sb."endPeriod"
      AND sb."startPeriod" <= sa."endPeriod"
    WHERE a."sectionCode" LIKE 'DEV-PDF-%'
       OR b."sectionCode" LIKE 'DEV-PDF-%'
  ) THEN
    RAISE EXCEPTION 'PDF lecturer has overlapping classes';
  END IF;
  IF EXISTS (
    SELECT 1 FROM app_course_section section
    WHERE section."sectionCode" LIKE 'DEV-PDF-%'
      AND (section.capacity <= section."reservedSeats"
           OR section."minimumEnrollment" > section.capacity)
  ) THEN
    RAISE EXCEPTION 'PDF section capacity is invalid';
  END IF;
END $check$;

SELECT
  (SELECT count(*) FROM app_curriculum_source) AS pdf_sources,
  (SELECT count(*) FROM app_curriculum_item_source) AS pdf_items,
  (SELECT count(*) FROM app_student WHERE "studentCode" LIKE 'DEV-PDF-%') AS students,
  (SELECT count(*) FROM app_lecturer WHERE "lecturerCode" LIKE 'DEV-PDF-%') AS lecturers,
  (SELECT count(*) FROM app_user_account WHERE "adminCode" LIKE 'DEV-PDF-%') AS admins,
  (SELECT count(*) FROM app_course_section WHERE "sectionCode" LIKE 'DEV-PDF-%') AS sections,
  (SELECT count(*) FROM app_enrollment e JOIN app_student s ON s.id=e."studentId"
   WHERE s."studentCode" LIKE 'DEV-PDF-%') AS enrollments;

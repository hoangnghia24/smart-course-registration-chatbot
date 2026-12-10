-- Manual data repair, not an automatically applied migration.
-- Run only after reviewing SELECT count(*) FROM app_student WHERE "academicStatus" = 'ACTIVE';
-- Back up the database, run in a maintenance window, and verify the affected row count.
-- Skip entirely when students already use STUDYING and no legacy ACTIVE rows exist.
-- Other academic statuses (suspended, graduated, etc.) are deliberately preserved.
BEGIN;
UPDATE app_student SET "academicStatus" = 'STUDYING'
WHERE "academicStatus" = 'ACTIVE';
COMMIT;

-- Data-only migration. Run once on existing databases when deploying this change.
-- Other academic statuses (suspended, graduated, etc.) are deliberately preserved.
BEGIN;
UPDATE app_student SET "academicStatus" = 'STUDYING'
WHERE "academicStatus" = 'ACTIVE';
COMMIT;

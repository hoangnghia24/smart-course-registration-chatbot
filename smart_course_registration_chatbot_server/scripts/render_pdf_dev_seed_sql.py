"""Create a non-destructive, repeatable dev bootstrap from the bundled PDF JSON.

The generated SQL is executed by PdfDevSeed after Serverpod migrations. It
never deletes or rewrites an existing academic version or student assignment.
"""

from __future__ import annotations

import json
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "data" / "pdf_curricula_draft.json"
OUTPUT = ROOT / "scripts" / "seed_pdf_curricula.sql"


def render(payload: dict) -> str:
    programs = payload["programs"]
    assert len(programs) == 7
    assert sum(len(p["courses"]) for p in programs) == 370
    data = json.dumps(payload, ensure_ascii=False, separators=(",", ":"))
    if "$pdf_seed$" in data:
        raise ValueError("SQL delimiter occurs in catalog")
    return r'''-- Generated from data/pdf_curricula_draft.json. Do not hand edit.
-- Run inside one Serverpod transaction, without BEGIN/COMMIT here.
CREATE TABLE IF NOT EXISTS app_curriculum_source (
  "curriculumVersionId" integer PRIMARY KEY REFERENCES app_curriculum_version(id) ON DELETE CASCADE,
  "sourceFile" text NOT NULL,
  "sourceSha256" char(64) NOT NULL,
  "majorCodeInSource" text NOT NULL,
  "firstAdmissionYear" integer NOT NULL,
  "lastAdmissionYear" integer NOT NULL,
  "completeness" text NOT NULL CHECK ("completeness" IN ('DRAFT', 'REVIEWED')),
  "reviewNotes" jsonb NOT NULL DEFAULT '[]'::jsonb
);
CREATE TABLE IF NOT EXISTS app_curriculum_item_source (
  "itemId" integer PRIMARY KEY REFERENCES app_curriculum_item(id) ON DELETE CASCADE,
  "sourcePage" integer NOT NULL CHECK ("sourcePage" > 0),
  "sourceName" text NOT NULL,
  "sourceRow" jsonb NOT NULL,
  "countsTowardDegree" boolean NOT NULL
);
CREATE TABLE IF NOT EXISTS app_curriculum_item_group (
  "itemId" integer NOT NULL REFERENCES app_curriculum_item(id) ON DELETE CASCADE,
  "groupId" integer NOT NULL REFERENCES app_curriculum_group(id) ON DELETE CASCADE,
  PRIMARY KEY ("itemId", "groupId")
);
CREATE TEMP TABLE _pdf_seed_catalog(payload jsonb) ON COMMIT DROP;
INSERT INTO _pdf_seed_catalog(payload) VALUES ($pdf_seed$''' + data + r'''$pdf_seed$::jsonb);
CREATE TEMP TABLE _pdf_seed_programs ON COMMIT DROP AS
  SELECT p.value AS data FROM _pdf_seed_catalog c,
       LATERAL jsonb_array_elements(c.payload->'programs') p(value);

-- A code belongs to exactly one major. Never merge unrelated programs.
DO $validate$
BEGIN
  IF EXISTS (
    SELECT 1 FROM _pdf_seed_programs p JOIN app_curriculum c
      ON c.code = p.data->>'programCode'
    WHERE c."majorCode" <> p.data->>'majorCode'
  ) THEN
    RAISE EXCEPTION 'PDF dev seed: curriculum code belongs to another major';
  END IF;
  IF EXISTS (
    SELECT 1 FROM _pdf_seed_programs p
    JOIN app_curriculum c ON c.code = p.data->>'programCode'
    JOIN app_curriculum_version v ON v."curriculumId" = c.id
      AND v."versionCode" = p.data->>'effectiveYear'
    WHERE v."effectiveYear" <> (p.data->>'effectiveYear')::integer
      OR v."totalCreditsRequired" IS DISTINCT FROM
         (p.data->>'totalCreditsRequired')::integer
      OR v.status <> 'DRAFT'
  ) THEN
    RAISE EXCEPTION 'PDF dev seed: existing official version differs; manual migration required';
  END IF;
END $validate$;

INSERT INTO app_curriculum (code, name, "majorCode", status)
SELECT DISTINCT ON (data->>'programCode') data->>'programCode',
       data->>'programName', data->>'majorCode', 'ACTIVE'
FROM _pdf_seed_programs
ORDER BY data->>'programCode', (data->>'effectiveYear')::integer DESC
ON CONFLICT (code) DO NOTHING;

WITH ranked AS (
  SELECT DISTINCT ON (course.value->>'code') course.value AS course
  FROM _pdf_seed_programs p,
       LATERAL jsonb_array_elements(p.data->'courses') course(value)
  ORDER BY course.value->>'code', (p.data->>'effectiveYear')::integer DESC,
           p.data->>'programCode'
)
INSERT INTO app_course (code, name, credits, description, "isActive")
SELECT course->>'code', course->>'name', (course->>'credits')::integer,
       NULL, true FROM ranked
ON CONFLICT (code) DO NOTHING;

INSERT INTO app_curriculum_version
  ("curriculumId", "versionCode", "effectiveYear", status,
   "totalCreditsRequired", revision, "publishedAt")
SELECT c.id, p.data->>'effectiveYear', (p.data->>'effectiveYear')::integer,
       'DRAFT', (p.data->>'totalCreditsRequired')::integer, 1, NULL
FROM _pdf_seed_programs p
JOIN app_curriculum c ON c.code = p.data->>'programCode'
ON CONFLICT ("curriculumId", "versionCode") DO NOTHING;

INSERT INTO app_curriculum_source
  ("curriculumVersionId", "sourceFile", "sourceSha256",
   "majorCodeInSource", "firstAdmissionYear", "lastAdmissionYear",
   completeness, "reviewNotes")
SELECT v.id, p.data->>'source', p.data->>'sourceSha256',
       p.data->>'majorCodeInSource',
       (p.data->'admissionYears'->>0)::integer,
       (p.data->'admissionYears'->>-1)::integer,
       'DRAFT', p.data->'review'
FROM _pdf_seed_programs p
JOIN app_curriculum c ON c.code = p.data->>'programCode'
JOIN app_curriculum_version v ON v."curriculumId" = c.id
  AND v."versionCode" = p.data->>'effectiveYear'
ON CONFLICT ("curriculumVersionId") DO NOTHING;

INSERT INTO app_curriculum_group
  ("curriculumVersionId", "groupCode", "groupName", "groupOrder")
SELECT v.id, 'TRACK-' || (track.value->>'code'), track.value->>'name',
       track.ordinality::integer * 10
FROM _pdf_seed_programs p
JOIN app_curriculum c ON c.code = p.data->>'programCode'
JOIN app_curriculum_version v ON v."curriculumId" = c.id
  AND v."versionCode" = p.data->>'effectiveYear'
CROSS JOIN LATERAL jsonb_array_elements(p.data->'tracks')
  WITH ORDINALITY track(value, ordinality)
ON CONFLICT ("curriculumVersionId", "groupCode") DO NOTHING;

INSERT INTO app_curriculum_item
  ("curriculumVersionId", "courseId", semester, "isRequired",
   "groupId", "itemOrder", credits)
SELECT v.id, course.id, (item.value->>'semester')::integer,
       jsonb_array_length(item.value->'tracks') = 0
         AND (item.value->>'countsTowardDegree')::boolean,
       (SELECT g.id FROM app_curriculum_group g
        WHERE g."curriculumVersionId" = v.id
          AND g."groupCode" = 'TRACK-' || (item.value->'tracks'->>0)),
       item.ordinality::integer, (item.value->>'credits')::integer
FROM _pdf_seed_programs p
JOIN app_curriculum c ON c.code = p.data->>'programCode'
JOIN app_curriculum_version v ON v."curriculumId" = c.id
  AND v."versionCode" = p.data->>'effectiveYear'
CROSS JOIN LATERAL jsonb_array_elements(p.data->'courses')
  WITH ORDINALITY item(value, ordinality)
JOIN app_course course ON course.code = item.value->>'code'
ON CONFLICT ("curriculumVersionId", "courseId") DO NOTHING;

INSERT INTO app_curriculum_item_source
  ("itemId", "sourcePage", "sourceName", "sourceRow", "countsTowardDegree")
SELECT ci.id, (item.value->>'page')::integer, item.value->>'name',
       item.value->'sourceRow', (item.value->>'countsTowardDegree')::boolean
FROM _pdf_seed_programs p
JOIN app_curriculum c ON c.code = p.data->>'programCode'
JOIN app_curriculum_version v ON v."curriculumId" = c.id
  AND v."versionCode" = p.data->>'effectiveYear'
CROSS JOIN LATERAL jsonb_array_elements(p.data->'courses') item(value)
JOIN app_course course ON course.code = item.value->>'code'
JOIN app_curriculum_item ci ON ci."curriculumVersionId" = v.id
  AND ci."courseId" = course.id
ON CONFLICT ("itemId") DO NOTHING;

INSERT INTO app_curriculum_item_group ("itemId", "groupId")
SELECT ci.id, g.id
FROM _pdf_seed_programs p
JOIN app_curriculum c ON c.code = p.data->>'programCode'
JOIN app_curriculum_version v ON v."curriculumId" = c.id
  AND v."versionCode" = p.data->>'effectiveYear'
CROSS JOIN LATERAL jsonb_array_elements(p.data->'courses') item(value)
JOIN app_course course ON course.code = item.value->>'code'
JOIN app_curriculum_item ci ON ci."curriculumVersionId" = v.id
  AND ci."courseId" = course.id
JOIN LATERAL jsonb_array_elements_text(item.value->'tracks') track(code)
  ON true
JOIN app_curriculum_group g ON g."curriculumVersionId" = v.id
  AND g."groupCode" = 'TRACK-' || track.code
ON CONFLICT ("itemId", "groupId") DO NOTHING;

DO $check$
BEGIN
  IF EXISTS (
    SELECT 1 FROM _pdf_seed_programs p
    JOIN app_curriculum c ON c.code = p.data->>'programCode'
    JOIN app_curriculum_version v ON v."curriculumId" = c.id
      AND v."versionCode" = p.data->>'effectiveYear'
    LEFT JOIN LATERAL (
      SELECT count(*) AS n FROM app_curriculum_item i
      WHERE i."curriculumVersionId" = v.id
    ) items ON true
    WHERE items.n <> jsonb_array_length(p.data->'courses')
  ) THEN
    RAISE EXCEPTION 'PDF dev seed: official version has a different item count';
  END IF;
END $check$;
'''


def main() -> None:
    payload = json.loads(SOURCE.read_text(encoding="utf-8"))
    OUTPUT.write_text(render(payload), encoding="utf-8", newline="\n")
    print(f"Wrote {OUTPUT} ({OUTPUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()

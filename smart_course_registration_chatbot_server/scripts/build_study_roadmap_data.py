"""Add verified roadmap metadata without changing any F17 catalog fields.

Run after build_curricula_catalog.py:
    python scripts/build_study_roadmap_data.py F:/TLCN/CTDT
Writes additive catalog fields and an idempotent SQL backfill for existing DBs.
Only explicitly labelled course relations are imported. Bare codes in a mixed
"học trước/tiên quyết" column and partial MOOC equivalences are not classified.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

import pymupdf
from build_curricula_catalog import CODE_ANY, parse_course_row, stream

ROOT = Path(__file__).resolve().parent.parent
LABELS = re.compile(r"(Học\s*trước|Tiên\s*quyết|Song\s*hành|Tương\s*đương)\s*:", re.I)
TYPES = {"học trước": "PRIOR", "tiên quyết": "PREREQUISITE", "tương đương": "EQUIVALENT"}


def extract_relations(path, course_codes):
    result, seen = [], set()
    records = []
    current = None
    for page, kind, row in stream(path):
        # PyMuPDF splits a multiline relationship cell into continuation rows.
        # Only merge when the course/ordinal/name columns are all empty.
        if kind == "row" and not any(row[:3]) and current is not None:
            current[1]["note"] += " " + " ".join(row)
            continue
        if current is not None:
            records.append(current)
        course = parse_course_row(row) if kind == "row" else None
        current = (page, course) if course and course["code"] in course_codes and course["credits"] is not None else None
    if current is not None:
        records.append(current)
    for page, course in records:
        if not course:
            continue
        note = course["note"]
        labels = list(LABELS.finditer(note))
        for i, label in enumerate(labels):
            relation_type = TYPES.get(re.sub(r"\s+", " ", label[1].lower()))
            end = labels[i + 1].start() if i + 1 < len(labels) else len(note)
            text = note[label.end():end]
            if not relation_type or (relation_type == "EQUIVALENT" and "%" in text):
                continue
            for prefix, number in CODE_ANY.findall(text):
                related = prefix + number
                key = (course["code"], related, relation_type)
                if related not in course_codes or related == course["code"] or key in seen:
                    continue
                seen.add(key)
                result.append(dict(courseCode=course["code"], relatedCourseCode=related,
                                   relationType=relation_type, displayOrder=len(result) + 1,
                                   sourcePage=page))
    return result


def main():
    source_dir = Path(sys.argv[1])
    catalog_path = ROOT / "data/curricula.json"
    catalog = json.loads(catalog_path.read_text("utf-8"))
    major_names = {}
    for version in sorted(catalog["versions"], key=lambda v: v["effectiveYear"]):
        path = source_dir / version["sourceFile"]
        if hashlib.sha256(path.read_bytes()).hexdigest() != version["sourceSha256"]:
            raise ValueError(f"PDF changed: {path.name}; review the catalog first")
        with pymupdf.open(path) as doc:
            first_pages = "\n".join(p.get_text() for p in list(doc)[:4])
        match = re.search(r"(?:Tên ngành đào tạo Tiếng Việt|Ngành đào tạo)\s*:\s*([^\n]+)", first_pages)
        if not match:
            raise ValueError(f"Cannot identify official major name in {path.name}")
        major_names[version["program"]] = match[1].strip()
        codes = {c["code"] for c in version["courses"]}
        version["roadmapRelations"] = extract_relations(path, codes)
        print(f"{version['program']}/{version['versionCode']}: {len(version['roadmapRelations'])} explicit relations")
    for program in catalog["programs"]:
        program["majorName"] = major_names[program["code"]]

    catalog_path.write_text(json.dumps(catalog, ensure_ascii=False, indent=1) + "\n", "utf-8")
    # Use the existing plan's courseCode, not a name/code guess from slot labels.
    source = {"programs": [{"code": p["code"], "majorName": p["majorName"]} for p in catalog["programs"]],
              "versions": [{k: v[k] for k in ("program", "versionCode", "sourceFile", "sourceSha256", "plan", "roadmapRelations")}
                           for v in catalog["versions"]]}
    template = (ROOT / "scripts/study_roadmap_backfill.template.sql").read_text("utf-8")
    payload = json.dumps(source, ensure_ascii=False, separators=(",", ":")).replace("'", "''")
    (ROOT / "scripts/backfill_study_roadmap.sql").write_text(template.replace("__SOURCE_JSON__", payload), "utf-8")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()

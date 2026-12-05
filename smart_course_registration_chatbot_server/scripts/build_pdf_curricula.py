"""Extract the seven supplied teaching plans into a reviewable JSON catalog.

Usage: python scripts/build_pdf_curricula.py F:/TLCN/CTDT
Requires PyMuPDF. The output is deliberately a DRAFT: elective choice rules and
some PDF table cells require human review before graduation checks can use it.
"""

from __future__ import annotations

import json
import re
import sys
from collections import defaultdict
from pathlib import Path

import pymupdf


SOURCES = {
    "k23-cntt.pdf": ("CNTT", 2023, "7480201"),
    "k23-attt.pdf": ("ATTT", 2023, "7480202"),
    "k23-KTDL.pdf": ("KTDL", 2023, "7480203"),
    "k26-cntt.pdf": ("CNTT", 2026, "7480201"),
    "k26-attt.pdf": ("ATTT", 2026, "7480202"),
    "k26-ktdl.pdf": ("KTDL", 2026, "7480203"),
    "k26-cntt-JP.pdf": ("CNTT-JP", 2026, "7480201"),
}
SOURCE_MAJOR_CODES = {"k23-KTDL.pdf": "52480105"}
PROGRAM_NAMES = {
    "CNTT": "Công nghệ thông tin (đại trà)",
    "ATTT": "An toàn thông tin",
    "KTDL": "Kỹ thuật dữ liệu",
    "CNTT-JP": "Công nghệ thông tin (Việt–Nhật)",
}
TRACKS = {
    "CNPM": "Công nghệ phần mềm",
    "HTTT": "Hệ thống thông tin",
    "TTNT": "Trí tuệ nhân tạo",
    "MMANM": "Mạng và an ninh mạng",
}
TRACK_PATTERNS = [
    ("CNPM", re.compile(r"công nghệ\s+phần mềm", re.I)),
    ("HTTT", re.compile(r"hệ thống\s+thông tin", re.I)),
    ("TTNT", re.compile(r"trí tuệ\s+nhân tạo", re.I)),
    ("MMANM", re.compile(r"mạng\s+và\s+an ninh mạng", re.I)),
]
SEMESTER = re.compile(r"^Học\s*kỳ\s*([1-8])\s*[:：]?\s*(?:\(.*\))?$", re.I)
CODE = re.compile(r"^[A-Z]{3,5}\d{6}$")
CREDITS = re.compile(r"^\s*(\d{1,2})(?:\s*\(|\s*$)")


def clean(value: object) -> str:
    return re.sub(r"\s+", " ", str(value or "")).strip()


def heading_events(page: pymupdf.Page) -> list[tuple[float, int]]:
    events = []
    for block in page.get_text("blocks"):
        for line in block[4].splitlines():
            match = SEMESTER.match(clean(line))
            if match:
                events.append((block[1], int(match.group(1))))
    return sorted(events)


def track_name(row: list[object]) -> str | None:
    cell = clean(" ".join(clean(value) for value in row[:2]))
    if not cell.lower().startswith("chuyên ngành"):
        return None
    for code, pattern in TRACK_PATTERNS:
        if pattern.search(cell):
            return code
    return None


def extract(path: Path, program: str, year: int, major_code: str) -> dict:
    document = pymupdf.open(path)
    result: dict = {
        "programCode": program,
        "programName": PROGRAM_NAMES[program],
        "majorCode": major_code,
        "majorCodeInSource": SOURCE_MAJOR_CODES.get(path.name, major_code),
        "effectiveYear": year,
        "totalCreditsRequired": 160 if program == "CNTT-JP" else 150,
        "admissionYears": [2023, 2024, 2025] if year == 2023 else [2026],
        "source": path.name,
        "sourceSha256": __import__("hashlib").sha256(path.read_bytes()).hexdigest(),
        "status": "DRAFT",
        "tracks": [],
        "courses": [],
        "review": [],
    }
    items: dict[str, dict] = {}
    current_semester = None
    current_track = None
    seen_eight = False
    for page_number, page in enumerate(document, 1):
        events = heading_events(page)
        if not events and current_semester is None:
            continue
        if seen_eight and not events and page_number > max(x["page"] for x in items.values()):
            break
        tables = sorted(page.find_tables().tables, key=lambda t: t.bbox[1])
        event_index = 0
        for table in tables:
            while event_index < len(events) and events[event_index][0] < table.bbox[1]:
                current_semester = events[event_index][1]
                current_track = None
                seen_eight |= current_semester == 8
                event_index += 1
            if current_semester is None:
                continue
            # Ignore a table preceding the first semester heading on a page.
            if events and table.bbox[1] < events[0][0] and page_number == 1:
                continue
            for raw_row in table.extract():
                row = list(raw_row)
                track = track_name(row)
                if track:
                    current_track = track
                    continue
                if not row or len(row) < 4:
                    continue
                code = ""
                code_index = -1
                for index in (1, 2):
                    if index >= len(row):
                        continue
                    candidate = re.sub(r"\s+", "", clean(row[index])).upper()
                    if CODE.fullmatch(candidate):
                        code, code_index = candidate, index
                        break
                    if index + 1 < len(row) and re.fullmatch(r"[A-Z]{3,5}", candidate):
                        joined = candidate + re.sub(r"\s+", "", clean(row[index + 1]))
                        if CODE.fullmatch(joined):
                            code, code_index = joined, index + 1
                            break
                if not CODE.fullmatch(code):
                    if any("kiến thức tốt nghiệp" in clean(value).lower() for value in row):
                        current_track = None
                    continue
                fields = [clean(value) for value in row[code_index + 1:]]
                credit_index = next((index for index, value in enumerate(fields) if CREDITS.match(value)), -1)
                name = " ".join(value for value in fields[:credit_index] if value) if credit_index >= 0 else ""
                credit_match = CREDITS.match(fields[credit_index]) if credit_index >= 0 else None
                if not name or not credit_match:
                    result["review"].append({"page": page_number, "row": [clean(c) for c in row], "reason": "course name or credits unclear"})
                    continue
                if path.name == "k23-cntt.pdf" and code == "LCT120205":
                    # The semester table drops one L; section 7 lists LLCT120205.
                    code = "LLCT120205"
                if path.name == "k23-KTDL.pdf" and code == "ENCS330537" and name.endswith("Khoa"):
                    # The final words are split into the following PDF table row.
                    name = "Tiếng Anh Chuyên ngành Khoa học Máy tính"
                credits = int(credit_match.group(1))
                if credits == 0:
                    # Zero-credit activities are kept in source review, not Course.
                    result["review"].append({"page": page_number, "row": [clean(c) for c in row], "reason": "zero-credit activity"})
                    continue
                if credits > 12:
                    result["review"].append({"page": page_number, "row": [clean(c) for c in row], "reason": "credits outside model limits"})
                    continue
                item = items.get(code)
                source_row = [clean(c) for c in row]
                counts_toward_degree = not (
                    code.startswith("PHED")
                    or code.startswith("DICO")
                    or code == "SEMI310026"
                    or any("không tính" in cell.lower() for cell in source_row)
                )
                if item is None:
                    item = {"code": code, "name": name, "credits": credits, "semester": current_semester,
                            "tracks": [], "page": page_number, "sourceRow": source_row,
                            "countsTowardDegree": counts_toward_degree}
                    items[code] = item
                elif item["semester"] != current_semester or item["credits"] != credits:
                    result["review"].append({"page": page_number, "code": code, "reason": "course repeated with different semester or credits"})
                if current_track and current_track not in item["tracks"]:
                    item["tracks"].append(current_track)
        for _, semester in events[event_index:]:
            current_semester = semester
            current_track = None
            seen_eight |= semester == 8
    if set(range(1, 9)) - {i["semester"] for i in items.values()}:
        result["review"].append({"reason": "one or more semesters contain no parsed course"})
    result["courses"] = sorted(items.values(), key=lambda i: (i["semester"], i["page"], i["code"]))
    used_tracks = {track for item in items.values() for track in item["tracks"]}
    if program == "CNTT":
        expected = ["CNPM", "HTTT", "TTNT"] + (["MMANM"] if year == 2023 else [])
    elif program == "CNTT-JP":
        expected = ["CNPM", "HTTT", "TTNT"]
    else:
        expected = []
    result["tracks"] = [{"code": code, "name": TRACKS[code], "startsSemester": 6} for code in expected]
    result["review"].append({"reason": "elective menus, choice counts and prerequisites require manual normalization; only teaching-plan course rows imported"})
    if path.name == "k23-cntt.pdf":
        result["review"].append({"reason": "semester 1 prints LCT120205; normalized to LLCT120205 from the section 7 course list; raw row retained"})
    if path.name == "k23-KTDL.pdf":
        result["review"].append({"reason": "source major code 52480105 differs from 2026 code 7480203; canonical catalog uses 7480203"})
        result["review"].append({"reason": "ENCS330537 name continues in the next PDF table row; normalized name retains both parts"})
    if set(expected) - used_tracks:
        result["review"].append({"reason": "specialization heading not parsed", "tracks": sorted(set(expected) - used_tracks)})
    return result


def main() -> None:
    source_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(r"F:\TLCN\CTDT")
    programs = [extract(source_dir / name, *metadata) for name, metadata in SOURCES.items()]
    output = Path(__file__).resolve().parent.parent / "data" / "pdf_curricula_draft.json"
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps({"schemaVersion": 1, "programs": programs}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for p in programs:
        counts = defaultdict(int)
        for item in p["courses"]:
            counts[item["semester"]] += 1
        print(f"{p['source']}: {len(p['courses'])} courses, semesters {dict(sorted(counts.items()))}, {len(p['review'])} review flags")
    print(output)


if __name__ == "__main__":
    main()

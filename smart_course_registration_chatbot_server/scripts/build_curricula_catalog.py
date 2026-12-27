"""Extract the Faculty of IT curricula from the seven PDF programmes.

Usage:
    python scripts/build_curricula_catalog.py F:/TLCN/CTDT [--report]

Writes data/curricula.json, read by AppSeed (lib/src/services/seed/app_seed.dart).
Requires PyMuPDF (`pip install pymupdf`). The PDFs are not needed at runtime.

Model (mirrors the PDFs):
- one faculty (FIT) with four programmes: CNTT, ATTT, KTDL, CNTT-JP;
- one version per programme and PDF year: 2023 (cohorts 2023-2025, the K23
  PDF) and 2026 (cohort 2026, the K26 PDF); CNTT-JP only has 2026;
- knowledge blocks keep the PDF numbering (K26: I.1, II.2.2 ...;
  K23: 7A.1, 7B.2 ...) as a tree; elective blocks carry "choose N";
- CNTT and CNTT-JP have three specializations from year 3: CNPM, HTTT, TTNT;
  the K23 PDF of CNTT also has MANM (networks and network security);
- each course row keeps credits, theory/practice split, prerequisites
  ("học trước"/"tiên quyết"), corequisites ("song hành") and whether it counts
  toward the 150/160 graduation credits ("Không tính");
- the teaching plan (semester 1-8, phase "đợt" 1/2, elective slots).
"""

from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path

import pymupdf

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "data" / "curricula.json"

FACULTY = {"code": "FIT", "name": "Khoa Công nghệ Thông tin"}
PROGRAMS = {
    "CNTT": {"name": "Công nghệ thông tin", "trainingType": "Đại trà",
             "majorCode": "7480201"},
    "ATTT": {"name": "An toàn thông tin", "trainingType": "Đại trà",
             "majorCode": "7480202"},
    "KTDL": {"name": "Kỹ thuật dữ liệu", "trainingType": "Đại trà",
             "majorCode": "7480203"},
    "CNTT-JP": {"name": "Công nghệ thông tin (chất lượng cao tiếng Nhật)",
                "trainingType": "Chất lượng cao tiếng Nhật",
                "majorCode": "7480201"},
}
SOURCES = [
    # file, program, effective year, admission years, graduation credits
    ("k23-cntt.pdf", "CNTT", 2023, [2023, 2024, 2025], 150),
    ("k23-attt.pdf", "ATTT", 2023, [2023, 2024, 2025], 150),
    ("k23-KTDL.pdf", "KTDL", 2023, [2023, 2024, 2025], 150),
    ("k26-cntt.pdf", "CNTT", 2026, [2026], 150),
    ("k26-attt.pdf", "ATTT", 2026, [2026], 150),
    ("k26-ktdl.pdf", "KTDL", 2026, [2026], 150),
    ("k26-cntt-JP.pdf", "CNTT-JP", 2026, [2026], 160),
]
SPECIALIZATIONS = {
    "CNPM": "Công nghệ phần mềm",
    "HTTT": "Hệ thống thông tin",
    "TTNT": "Trí tuệ nhân tạo",
    "MANM": "Mạng và an ninh mạng",
}
# (program, year) -> specializations with a semester 6-8 plan in that PDF.
WITH_SPECIALIZATIONS = {
    ("CNTT", 2023): ("CNPM", "HTTT", "TTNT", "MANM"),
    ("CNTT", 2026): ("CNPM", "HTTT", "TTNT"),
    ("CNTT-JP", 2026): ("CNPM", "HTTT", "TTNT"),
}
SPECIALIZATION_START_SEMESTER = 5  # year 3

TRACK_RE = [
    ("CNPM", re.compile(r"công\s*nghệ\s*phần\s*mềm|\bCNPM\b", re.I)),
    ("HTTT", re.compile(r"hệ\s*thống\s*thông\s*tin|\bHTTT\b", re.I)),
    ("TTNT", re.compile(r"trí\s*tuệ\s*nhân\s*tạo|\bTTNT\b", re.I)),
    ("MANM", re.compile(r"mạng\s*và\s*an\s*ninh\s*mạng", re.I)),
]
CODE_RE = re.compile(r"^([A-Z]{3,5})(\d{5,6})$")
CODE_ANY = re.compile(r"\b([A-Z]{3,5})\s?(\d{5,6})\b")
# One line of a relation cell: whole codes or a part of one.
PART_RE = re.compile(r"^(?:[A-Z]{1,5}\d{0,6}|\d{1,6})(?:[ ,]+[A-Z]{1,5}\d{0,6})*,?$")
CREDIT_RE = re.compile(r"^(\d{1,2})\s*(?:\(\s*(\d+)\s*\+\s*(\d+)\s*\)?)?$")
HOURS_RE = re.compile(r"^\d+\s*tiết$")
NUM_RE = re.compile(r"^\d{1,2}$")
SEMESTER_RE = re.compile(r"^Học\s*kỳ\s*([1-8])\b", re.I)
CHOOSE_RE = re.compile(r"chọn\s*(?:học\s*)?0?(\d+)", re.I)


def clean(value) -> str:
    return re.sub(r"\s+", " ", str(value or "")).strip()


def track_of(text: str) -> str | None:
    for code, pattern in TRACK_RE:
        if pattern.search(text):
            return code
    return None


def norm_code(text: str) -> str | None:
    m = CODE_RE.match(re.sub(r"\s+", "", clean(text)))
    return f"{m.group(1)}{m.group(2)}" if m else None


# ---------------------------------------------------------------------------
# PDF -> ordered stream of text blocks and table rows.
# ---------------------------------------------------------------------------
def stream(path: Path):
    doc = pymupdf.open(path)
    for pno, page in enumerate(doc):
        tables = page.find_tables().tables
        boxes = [t.bbox for t in tables]
        items = []
        for block in page.get_text("blocks"):
            x0, y0, x1, y1, txt = block[:5]
            if any(y0 >= b[1] - 2 and y1 <= b[3] + 2 for b in boxes):
                continue
            for line in txt.splitlines():
                if clean(line):
                    items.append((y0, "text", clean(line)))
        for t in tables:
            rows = [[clean(c) for c in r] for r in t.extract()]
            items.append((t.bbox[1], "table", rows))
        for _, kind, value in sorted(items, key=lambda x: x[0]):
            if kind == "text":
                yield pno + 1, "text", value
            else:
                for row in value:
                    yield pno + 1, "row", row


def parse_course_row(row: list[str]):
    """Course row -> dict or None. Columns vary, so find cells by shape."""
    cells = [c for c in row if c]
    for i in range(len(cells) - 1):
        if re.fullmatch(r"[A-Z]{3,5}", cells[i]) and \
                re.fullmatch(r"\d{6}", cells[i + 1]):
            cells[i:i + 2] = [cells[i] + cells[i + 1], ""]
            cells = [c for c in cells if c]
            break
    idx = next((i for i, c in enumerate(cells) if norm_code(c)), None)
    if idx is None:
        return None
    code = norm_code(cells[idx])
    rest = [c for c in cells[idx + 1:] if norm_code(c) != code]
    name = None
    while rest:
        c = rest.pop(0)
        if not CREDIT_RE.match(c) and not HOURS_RE.match(c):
            name = c
            break
    if not name:
        return None
    credits = theory = practice = None
    hours = None
    numbers = []
    tail = []
    for c in rest:
        m = CREDIT_RE.match(c)
        if credits is None and HOURS_RE.match(c):
            hours = c
            credits = 0
            continue
        if credits is None and m:
            credits = int(m.group(1))
            if m.group(2):
                theory, practice = int(m.group(2)), int(m.group(3))
            continue
        if credits is not None and NUM_RE.match(c) and not tail:
            numbers.append(int(c))
            continue
        tail.append(c)
    note = " ".join(tail)
    return {
        "code": code,
        "name": re.sub(r"\*+$", "", name).strip(),
        "credits": credits,
        "theory": theory,
        "practice": practice,
        "numbers": numbers,
        "hours": hours,
        "note": note,
    }


def joined_rows(items):
    """Merge the lines of a relation cell that PyMuPDF splits into extra rows.

    A continuation row has no ordinal, code or name, only the codes that did
    not fit in the first line ("Học trước:" / "LLCT130105").
    """
    held = None
    for item in items:
        page, kind, value = item
        if kind == "row":
            last = next((c for c in reversed(value) if c), "")
            if held and not any(value[:3]) and PART_RE.match(last):
                before = held[2][-1] if held[3] else ""
                # A code may be cut in the middle: "LLCT1" / "20314".
                cut = re.search(r"[A-Z][A-Z\d]*$", before)
                glue = "" if cut and not CODE_RE.match(cut[0]) else " "
                if held[3]:
                    held[2][-1] = before + glue + last
                else:
                    held[2].append(last)
                    held[3] = True
                continue
            if held:
                yield tuple(held[:3])
                held = None
            if parse_course_row(value):
                held = [page, kind, list(value), False]
                continue
        elif held:
            yield tuple(held[:3])
            held = None
        yield item
    if held:
        yield tuple(held[:3])


def without_ordinal(cells: list[str]) -> list[str]:
    """Row cells without the leading "7" / "7." line number."""
    if len(cells) > 2 and re.fullmatch(r"\d{1,2}\.?", cells[0]):
        return cells[1:]
    return cells


def relations(note: str):
    """'Học trước: A B Song hành: C' -> (prerequisites, corequisites)."""
    pre, co = [], []
    parts = re.split(r"(Song\s*hành\s*:?)", note, flags=re.I)
    target = pre
    for part in parts:
        if re.match(r"Song\s*hành", part, re.I):
            target = co
            continue
        for a, b in CODE_ANY.findall(part):
            target.append(a + b)
    return pre, co


# ---------------------------------------------------------------------------
# Programme structure.
# ---------------------------------------------------------------------------
class Version:
    def __init__(self, program, year, admission, total, file, sha):
        self.data = {
            "program": program,
            "effectiveYear": year,
            "versionCode": str(year),
            "admissionYears": admission,
            "totalCreditsRequired": total,
            "sourceFile": file,
            "sourceSha256": sha,
            "specializationStartSemester": (
                SPECIALIZATION_START_SEMESTER
                if (program, year) in WITH_SPECIALIZATIONS else None),
            "specializations": [
                {"code": k, "name": SPECIALIZATIONS[k]}
                for k in WITH_SPECIALIZATIONS.get((program, year), ())
            ],
            "groups": [],
            "courses": [],
            "plan": [],
        }
        self.groups = {}
        self.courses = {}
        self.warnings = []
        self.hints = {}
        # Printed total credits per semester, checked against the plan.
        self.totals = {}
        # Prerequisites printed only in the teaching plan tables.
        self.plan_relations = {}

    # groups -----------------------------------------------------------------
    def group(self, code, name, parent=None, credits=None, kind=None,
              specialization=None):
        if code in self.groups:
            g = self.groups[code]
            if credits and not g["credits"]:
                g["credits"] = credits
            return g
        text = name.lower()
        if kind is None and re.search(r"một trong hai hình thức", text):
            kind = "REQUIRED"
        if kind is None:
            if re.search(r"thể\s*chất|quốc\s*phòng|chuyên\s*đề\s*bổ\s*trợ", text):
                kind = "NON_DEGREE"
            elif re.search(r"tự\s*chọn|\bchọn\b", text):
                kind = "ELECTIVE"
            else:
                kind = "REQUIRED"
        if parent and kind == "REQUIRED" and \
                self.groups[parent]["groupType"] in ("ELECTIVE", "NON_DEGREE"):
            kind = self.groups[parent]["groupType"]
        m = CHOOSE_RE.search(name)
        g = {
            "code": code,
            "name": name,
            "parent": parent,
            "order": len(self.groups) + 1,
            "groupType": kind,
            "credits": credits,
            "minCourses": int(m.group(1)) if m and kind == "ELECTIVE" else None,
            "specialization": specialization,
            "selectionNote": None,
        }
        self.groups[code] = g
        self.data["groups"].append(g)
        return g

    # courses ----------------------------------------------------------------
    def add_course(self, row, group_code, specialization):
        code = row["code"]
        group = self.groups[group_code]
        counts = group["groupType"] != "NON_DEGREE" and \
            not re.search(r"không\s*tính", row["note"], re.I) and \
            row["hours"] is None
        if row["credits"] is None and group["groupType"] == "NON_DEGREE":
            row["credits"] = 1  # PE option printed without credits
            self.warnings.append(f"{code}: no credits printed, using 1")
        if row["credits"] is None:
            self.warnings.append(f"{code}: no credits, skipped")
            return
        theory, practice = row["theory"], row["practice"]
        if theory is None and row["numbers"]:
            theory = row["numbers"][0]
            practice = row["numbers"][1] if len(row["numbers"]) > 1 else 0
        pre, co = relations(row["note"])
        pre = [p for p in pre if p != code]
        course = self.courses.get(code)
        if course is None:
            course = {
                "code": code,
                "name": row["name"],
                "credits": row["credits"],
                "theoryCredits": theory,
                "practiceCredits": practice,
                "countsTowardDegree": counts,
                "groups": [],
                "prerequisites": pre,
                "corequisites": co,
                "semester": None,
                "teachingPhase": None,
                "note": "165 tiết" if row["hours"] else None,
            }
            self.courses[code] = course
            self.data["courses"].append(course)
        else:
            for p in pre:
                if p not in course["prerequisites"]:
                    course["prerequisites"].append(p)
        membership = {"group": group_code, "specialization": specialization}
        if membership not in course["groups"]:
            course["groups"].append(membership)

    # plan -------------------------------------------------------------------
    def plan_course(self, semester, row, phase, specialization):
        self.data["plan"].append({
            "semester": semester,
            "teachingPhase": phase,
            "courseCode": row["code"],
            "label": row["name"],
            "credits": row["credits"],
            "specialization": specialization,
            "group": None,
        })

    def plan_slot(self, semester, label, credits, phase, specialization,
                  group):
        self.data["plan"].append({
            "semester": semester,
            "teachingPhase": phase,
            "courseCode": None,
            "label": label,
            "credits": credits,
            "specialization": specialization,
            "group": group,
        })


def phase_of(row: list[str], credit_cell: str | None) -> int | None:
    cells = without_ordinal([c for c in row if c])
    if credit_cell in cells:
        after = cells[cells.index(credit_cell) + 1:]
        for c in after[:2]:
            if c in ("1", "2"):
                return int(c)
    return None


# ---------------------------------------------------------------------------
# K26 format: "9. Chương trình đào tạo chi tiết" + "10. Kế hoạch giảng dạy".
# ---------------------------------------------------------------------------
BLOCK_CODE_RE = re.compile(r"^(I|II|III|IV|V)(?:\.(\d+))?(?:\.(\d+))?\.?$")


def parse_k26(v: Version, items):
    mode = None
    current = None
    track = None
    for page, kind, value in items:
        if kind == "text":
            if re.match(r"^9\.\s*Chương trình đào tạo chi tiết", value):
                mode = "detail"
            elif re.match(r"^10\.\s*Kế hoạch giảng dạy", value):
                parse_plan(v, items)
                return
            continue
        if mode != "detail":
            continue
        row = value
        cells = [c for c in row if c]
        if not cells:
            continue
        m = BLOCK_CODE_RE.match(cells[0])
        if m and len(cells) > 1 and not norm_code(cells[1]):
            parts = [p for p in m.groups() if p]
            code = ".".join(parts)
            parent = ".".join(parts[:-1]) or None
            credits = next((int(c) for c in cells[2:3] if NUM_RE.match(c)),
                           None)
            name = cells[1]
            v.group(code, name, parent if parent in v.groups else None,
                    credits)
            current = code
            track = None
            continue
        joined = " ".join(cells)
        if re.match(r"^Kiến thức", cells[0]) and len(cells) <= 2 and \
                current and not norm_code(cells[0]):
            top = current.split("/")[0].split(".")[0]
            n = sum(1 for g in v.data["groups"] if g["parent"] == top)
            code = f"{top}.{n + 1}"
            while code in v.groups:
                n += 1
                code = f"{top}.{n + 1}"
            credits = int(cells[1]) if len(cells) == 2 and \
                NUM_RE.match(cells[1]) else None
            v.group(code, cells[0], top, credits)
            current, track = code, None
            continue
        if re.match(r"^Nhóm\s*\d", joined):
            n = re.match(r"^Nhóm\s*(\d+)", joined).group(1)
            name = re.sub(r"\s+\d+(\s+\d+)*$", "", joined)
            parent = current.split("/")[0]
            code = f"{parent}/N{n}"
            v.group(code, name, parent, 6, kind="ELECTIVE")
            current = code
            continue
        if re.match(r"^Sinh viên chọn", joined):
            g = v.groups[current.split("/")[0]]
            m2 = CHOOSE_RE.search(joined)
            if m2:
                g["minCourses"] = int(m2.group(1))
            if g["groupType"] == "REQUIRED":
                g["groupType"] = "ELECTIVE"
            g["selectionNote"] = joined
            continue
        course = parse_course_row(row)
        if course is None:
            t = track_of(joined)
            if t and len(cells) <= 2:
                track = t
            continue
        base = current.split("/")[0]
        group_code = current
        if track:
            group_code = f"{base}/{track}"
            v.group(group_code,
                    f"{v.groups[base]['name']} – {SPECIALIZATIONS.get(track, track)}",
                    base, specialization=track)
        v.add_course(course, group_code, track)


# ---------------------------------------------------------------------------
# K23 format: "7. Nội dung chương trình" + "8. Kế hoạch giảng dạy".
# ---------------------------------------------------------------------------
K23_HEAD = re.compile(
    r"^(7[AB]?\.\d(?:\.\d)?(?:\.?[a-z])?)\.?\s*(.+)$")


def parse_k23(v: Version, items):
    mode = None
    current = None
    track = None
    part = None
    open_head = None  # heading whose "(" is closed on the next line
    for page, kind, value in items:
        if kind == "text":
            text = value
            if open_head:
                v.groups[open_head]["name"] += f" {text}"
                open_head = None
                continue
            if re.match(r"^7\.\s*Nội dung chương trình", text):
                mode = "detail"
                continue
            if mode is None:
                continue
            if re.match(r"^8\.\s*Kế hoạch giảng dạy", text):
                parse_plan(v, items)
                return
            if re.match(r"^A\s*[–-]\s*Phần bắt buộc", text):
                part = "A"
                v.group("A", "Phần bắt buộc", kind="REQUIRED")
                continue
            if re.match(r"^B\s*[–-]\s*Phần tự chọn", text):
                part = "B"
                v.group("B", "Phần tự chọn", kind="ELECTIVE")
                continue
            if re.match(r"^C\s*[–-]\s*Kiến thức tự chọn liên ngành", text):
                v.group("C", "Kiến thức tự chọn liên ngành", kind="ELECTIVE")
                current, track = "C", None
                v.groups["C"]["minCourses"] = 0
                continue
            if re.match(r"^D\s*[–-]", text):
                current = None
                continue
            m = K23_HEAD.match(text)
            if m and mode == "detail":
                raw, name = m.group(1), m.group(2).strip()
                if raw.startswith("7.2.2") and "a" in raw:
                    raw = "7.2.2"
                # Keep the PDF numbering (7.1, 7.2.1, 7A.1, 7B.2 ...): the
                # teaching plan refers to it ("chọn 1 trong 7.3").
                parent = raw.rsplit(".", 1)[0] if raw.count(".") >= 2 else \
                    (part or "A")
                if parent not in v.groups:
                    parent = part or "A"
                kind = "ELECTIVE" if part == "B" else None
                v.group(raw, name, parent, kind=kind)
                current, track = raw, None
                if name.count("(") > name.count(")"):
                    open_head = raw
            continue
        if mode != "detail" or current is None:
            continue
        row = value
        cells = [c for c in row if c]
        if not cells:
            continue
        joined = " ".join(cells)
        course = parse_course_row(row)
        if course is None:
            t = track_of(joined)
            if t and joined.lower().startswith("chuyên ngành"):
                track = t
            continue
        group_code = current
        if course["code"].startswith(("PHED", "GDQP")) or (
                re.search(r"không\s*tính", course["note"], re.I)
                and current.endswith(".1")):
            nd = "A.ND"
            v.group(nd, "Không tính tín chỉ tốt nghiệp (GDTC, GDQP, ngoại ngữ)",
                    current, kind="NON_DEGREE")
            group_code = nd
        if track:
            group_code = f"{current}/{track}"
            v.group(group_code,
                    f"{v.groups[current]['name']} – {track_name(track)}",
                    current, specialization=track)
        v.add_course(course, group_code, track)


def track_name(code):
    return SPECIALIZATIONS.get(code, "Mạng và an ninh mạng")


# ---------------------------------------------------------------------------
# Teaching plan (both formats).
# ---------------------------------------------------------------------------
def parse_plan(v: Version, items):
    semester = None
    track = None
    started = False
    unscheduled = False
    repeat = 1
    for page, kind, value in items:
        if kind == "text":
            text = value
            m = SEMESTER_RE.match(text)
            if m:
                semester = int(m.group(1))
                track = None
                started = True
                unscheduled = False
                continue
            if re.search(r"không xếp vào kế hoạch|có thể hoàn thành", text,
                         re.I):
                unscheduled = True
                continue
            if started and re.match(r"^(9|11|A\s*[–-])", text) and semester == 8:
                return
            continue
        cells = [c for c in value if c]
        if not cells:
            continue
        joined = " ".join(cells)
        m = SEMESTER_RE.match(joined)
        if m and len(cells) <= 2:
            if started and semester == 8:
                return
            semester = int(m.group(1))
            track = None
            started = True
            continue
        if unscheduled:
            course = parse_course_row(value)
            if course:
                v.plan_relations.setdefault(course["code"], []).append(
                    (course["name"], relations(course["note"])[0]))
                m = re.search(r"HK\s*0?([1-8])\b", course["note"])
                if m:
                    v.hints[course["code"]] = int(m.group(1))
            continue
        if semester is None:
            continue
        if cells[0] == "Tổng" and len(cells) == 2:
            v.totals.setdefault(semester, int(cells[1]))
        course = parse_course_row(value)
        if course is None:
            t = track_of(joined)
            cells = without_ordinal(cells)
            credit = next((c for c in cells if CREDIT_RE.match(c)), None)
            if t and joined.lower().startswith("chuyên ngành") and \
                    not credit:
                track = t
                continue
            # "Môn CN tự chọn 1 và 2 | 6" announces two courses for each
            # track row below it; with 3 credits it is itself two courses.
            both = re.search(r"\b1\s*và\s*2\b", joined)
            if both and credit and int(CREDIT_RE.match(credit).group(1)) == 6:
                repeat, track = 2, None
            elif re.search(r"tự\s*chọn", joined, re.I) and credit and \
                    not joined.startswith(("Tổng", "Tùy")):
                label = next(c for c in cells
                             if re.search(r"tự\s*chọn|chuyên ngành", c, re.I))
                credits = int(CREDIT_RE.match(credit).group(1))
                for _ in range(2 if both else 1):
                    v.plan_slot(semester, label, credits,
                                phase_of(value, credit), t,
                                slot_group(v, label, t))
            elif t and credit:
                credits = int(CREDIT_RE.match(credit).group(1))
                for n in range(repeat):
                    v.plan_slot(
                        semester,
                        f"Tự chọn chuyên ngành {t}"
                        + (f" {n + 1}" if repeat > 1 else ""),
                        credits, phase_of(value, credit), t,
                        slot_group(v, "chuyên ngành tự chọn", t))
            elif re.match(r"^(Môn|Kiến thức)", joined):
                track = None
            continue
        phase = phase_of(value, next(
            (c for c in without_ordinal(cells)
             if CREDIT_RE.match(c) or HOURS_RE.match(c)),
            None))
        v.plan_relations.setdefault(course["code"], []).append(
            (course["name"], relations(course["note"])[0]))
        v.plan_course(semester, course, phase, track)


def slot_group(v: Version, label: str, track: str | None):
    """Which elective group a plan slot draws from."""
    if track:
        for g in v.data["groups"]:
            if g["specialization"] == track and g["groupType"] == "ELECTIVE":
                return g["code"]
    ref = re.search(r"\b(I{1,3}V?\.\d(?:\.\d)?|7[AB]?\.\d(?:\.\d)?)\b", label)
    if ref and ref.group(1) in v.groups:
        code = ref.group(1)
    else:
        text = label.lower()
        elective = [g for g in v.data["groups"]
                    if g["groupType"] == "ELECTIVE" and "/" not in g["code"]
                    and g["code"] not in ("B", "C")]
        def full(g):
            parent = v.groups.get(g["parent"]) if g["parent"] else None
            return (g["name"] + " " + (parent["name"] if parent else "")).lower()

        def pick(pred):
            return next((g["code"] for g in elective if pred(g)), None)
        if "xã hội" in text or "đại cương" in text or "kỹ năng" in text:
            code = pick(lambda g: re.search(r"đại cương|xã hội|kỹ năng",
                                            g["name"], re.I))
        elif "chuyên ngành" in text or track or re.search(r"\bcn\b", text):
            code = pick(lambda g: "chuyên ngành" in full(g))
        else:
            code = pick(lambda g: re.search(r"cơ sở|ngành|chuyên nghiệp",
                                            g["name"], re.I)
                        and "chuyên ngành" not in g["name"].lower())
        if code is None:
            return None
    if track and f"{code}/{track}" in v.groups:
        return f"{code}/{track}"
    return code


# ---------------------------------------------------------------------------
# Post-processing.
# ---------------------------------------------------------------------------
def finish(v: Version):
    data = v.data
    program = data["program"]
    # A track without a semester plan is not a specialization of the version
    # (the CNTT-JP PDF still lists the K23 network electives).
    tracks = WITH_SPECIALIZATIONS.get((program, data["effectiveYear"]), ())
    dropped = [g["code"] for g in data["groups"]
               if tracks and g["specialization"] not in (None, *tracks)]
    if dropped:
        v.warnings.append(f"dropped groups without a plan {dropped}")
    data["groups"] = [g for g in data["groups"] if g["code"] not in dropped]
    for c in data["courses"]:
        c["groups"] = [m for m in c["groups"] if m["group"] not in dropped]
    data["courses"] = [c for c in data["courses"] if c["groups"]]
    if tracks:
        data["plan"] = [p for p in data["plan"]
                        if p["specialization"] in (None, *tracks)]
    if not tracks:
        for g in data["groups"]:
            g["specialization"] = None
        for c in data["courses"]:
            for m in c["groups"]:
                m["specialization"] = None
        for p in data["plan"]:
            p["specialization"] = None
    codes = {c["code"]: c for c in data["courses"]}
    resolve = resolver(data["courses"])
    # Plan rows sometimes print another edition of the code (INPR140285 for
    # INPR130285) or a typo (LCT120205): link them to this version's course.
    for p in data["plan"]:
        if p["courseCode"] and p["courseCode"] not in codes:
            target = resolve(p["courseCode"], p["label"])
            v.warnings.append(f"plan {p['courseCode']} -> {target}")
            p["courseCode"] = target
            if target is None:
                p["label"] = p["label"]
    data["plan"] = [p for p in data["plan"]
                    if p["courseCode"] or p["group"] or p["label"]]
    for p in data["plan"]:
        c = codes.get(p["courseCode"]) if p["courseCode"] else None
        if c and c["semester"] is None:
            c["semester"] = p["semester"]
            c["teachingPhase"] = p["teachingPhase"]
    # Electives take the first slot semester of their group.
    slot_semester = {}
    for p in data["plan"]:
        if p["group"] and p["group"] not in slot_semester:
            slot_semester[p["group"]] = p["semester"]
            parent = p["group"].split("/")[0]
            slot_semester.setdefault(parent, p["semester"])
    for c in data["courses"]:
        if c["semester"] is None:
            for m in c["groups"]:
                g = m["group"]
                sem = slot_semester.get(g) or slot_semester.get(g.split("/")[0])
                if sem:
                    c["semester"] = sem
                    break
    for c in data["courses"]:
        c["isScheduled"] = c["semester"] is not None
    # The programme tables are the source of prerequisites. Courses that print
    # none there take them from the first plan table that does.
    for printed, rows in v.plan_relations.items():
        for name, pre in rows:
            code = printed if printed in codes else resolve(printed, name)
            course = codes.get(code)
            if course is None or course["prerequisites"] or not pre:
                continue
            course["prerequisites"] = [p for p in pre if p != code]
            v.warnings.append(f"{code}: prerequisites {pre} from the plan")
            break
    # Prerequisite codes in the PDFs are often from another edition of the
    # same subject (INPR130285 vs INPR140285).
    for c in data["courses"]:
        for key in ("prerequisites", "corequisites"):
            fixed = []
            for p in c[key]:
                if p in codes:
                    target = p
                else:
                    target = resolve(p, None)
                    if target:
                        v.warnings.append(f"{c['code']}: {key} {p} -> {target}")
                    else:
                        v.warnings.append(f"{c['code']}: {key} {p} not in programme, dropped")
                if target and target != c["code"] and target not in fixed:
                    fixed.append(target)
            c[key] = fixed
    # Courses outside the semester plan: the PDF hint ("Bố trí HK1",
    # "HK 02"), else one semester after their prerequisites, else a default
    # by kind. isScheduled stays false for these.
    for _ in range(3):
        for c in data["courses"]:
            if c["semester"] is not None:
                continue
            if c["code"] in v.hints:
                c["semester"] = v.hints[c["code"]]
            elif c["prerequisites"] and all(
                    codes[p]["semester"] for p in c["prerequisites"]):
                c["semester"] = min(8, 1 + max(
                    codes[p]["semester"] for p in c["prerequisites"]))
    for c in data["courses"]:
        if c["semester"] is None:
            name = c["name"].lower()
            if c["code"].startswith("GDQP"):
                c["semester"] = 2
            elif c["code"].startswith(("PHED", "FOOT", "VOLL", "BASK", "BADM",
                                       "TENN", "KARA", "CHES", "PICK", "CHIN")):
                c["semester"] = 3
            elif c["code"].startswith(("ENCS1", "ENCO1")):
                c["semester"] = 1
            elif c["code"].startswith(("ENCS2", "ENCO2")):
                c["semester"] = 3
            else:
                c["semester"] = 4
            v.warnings.append(f"{c['code']}: estimated semester {c['semester']}")
    for c in data["courses"]:
        if c.get("note") is None:
            c.pop("note", None)
    intern = [g for g in data["groups"] if re.search(r"thực\s*tập", g["name"], re.I)
              and g["groupType"] == "REQUIRED"]
    for g in intern:
        if any(m["group"] == g["code"] for c in data["courses"] for m in c["groups"]):
            continue
        for c in data["courses"]:
            if re.search(r"thực tập tốt nghiệp|chuyên đề doanh nghiệp", c["name"], re.I):
                for m in c["groups"]:
                    if m["group"].split(".")[0] == g["code"].split(".")[0]:
                        m["group"] = g["code"]
    fill_group_credits(data)


def fill_group_credits(data):
    """K23 PDFs print no credits per block: derive them from the courses."""
    children = {}
    for g in data["groups"]:
        children.setdefault(g["parent"], []).append(g)
    members = {}
    for c in data["courses"]:
        for m in c["groups"]:
            members.setdefault(m["group"], []).append(c)

    def credits(g):
        if g["credits"]:
            return g["credits"]
        own = members.get(g["code"], [])
        kids = children.get(g["code"], [])
        value = None
        if g["groupType"] == "ELECTIVE" and g["minCourses"] and own:
            common = max(set(c["credits"] for c in own),
                         key=[c["credits"] for c in own].count)
            value = g["minCourses"] * common
        elif own and g["groupType"] != "ELECTIVE":
            value = sum(c["credits"] for c in own if c["countsTowardDegree"])
        if kids:
            kid_values = [credits(k) or 0 for k in kids
                          if k["groupType"] != "NON_DEGREE"]
            # Specializations and "Nhóm" alternatives: one child is taken.
            if all("/" in k["code"] for k in kids):
                kid_total = max(kid_values or [0])  # one track per student
            else:
                kid_total = sum(kid_values)
            value = (value or 0) + kid_total if kid_total else value
        g["credits"] = value or None
        return g["credits"]

    for g in data["groups"]:
        credits(g)


def resolver(courses):
    """Map a code printed elsewhere in the PDF to this version's course."""
    codes = {c["code"] for c in courses}
    by_digits, by_serial, by_name = {}, {}, {}
    # "SOEN33067" / "VJEC33234": the last digit is missing in the PDF.
    def truncated(code):
        if re.fullmatch(r"[A-Z]{3,5}\d{5}", code):
            cand = [c for c in codes if c[:-1] == code]
            return cand[0] if len(cand) == 1 else None
        return None
    for c in courses:
        by_digits.setdefault(c["code"][-6:], []).append(c["code"])
        by_serial.setdefault((c["code"][:4], c["code"][-4:]), []).append(c["code"])
        by_name.setdefault(name_key(c["name"]), []).append(c["code"])

    def resolve(code, name):
        if code in codes:
            return code
        for table, key in ((by_name, name_key(name) if name else None),
                           (by_serial, (code[:4], code[-4:])),
                           (by_digits, code[-6:])):
            cand = table.get(key, []) if key else []
            if len(cand) == 1:
                return cand[0]
        return truncated(code)
    return resolve


def check_totals(v: Version):
    """The plan of every semester must add up to the total the PDF prints."""
    data = v.data
    counts = {c["code"]: c["countsTowardDegree"] for c in data["courses"]}
    tracks = [s["code"] for s in data["specializations"]] or [None]
    for track in tracks:
        sums = {}
        for p in data["plan"]:
            if p["specialization"] in (None, track) and \
                    counts.get(p["courseCode"], True):
                sums[p["semester"]] = sums.get(p["semester"], 0) + p["credits"]
        where = f"{data['program']}/{data['versionCode']} {track or ''}"
        if sums != v.totals:
            raise ValueError(f"{where}: plan {sums} but the PDF says {v.totals}")
        if sum(sums.values()) != data["totalCreditsRequired"]:
            raise ValueError(f"{where}: plan has {sum(sums.values())} credits")


def name_key(name):
    return re.sub(r"[^a-z0-9à-ỹđ]", "", (name or "").lower())


def build(src: Path):
    versions = []
    for file, program, year, admission, total in SOURCES:
        path = src / file
        sha = hashlib.sha256(path.read_bytes()).hexdigest()
        v = Version(program, year, admission, total, file, sha)
        items = list(joined_rows(stream(path)))
        it = iter(items)
        (parse_k26 if year == 2026 else parse_k23)(v, it)
        finish(v)
        check_totals(v)
        versions.append(v)
    return versions


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    versions = build(Path(sys.argv[1]))
    out = {
        "schemaVersion": 2,
        "faculty": FACULTY,
        "programs": [{"code": k, **p} for k, p in PROGRAMS.items()],
        "versions": [v.data for v in versions],
    }
    OUTPUT.write_text(json.dumps(out, ensure_ascii=False, indent=1),
                      encoding="utf-8")
    sys.stdout.reconfigure(encoding="utf-8")
    for v in versions:
        d = v.data
        credits = sum(c["credits"] for c in d["courses"]
                      if c["countsTowardDegree"])
        print(f"{d['program']:8} {d['effectiveYear']}: groups={len(d['groups'])} "
              f"courses={len(d['courses'])} plan={len(d['plan'])} "
              f"creditsListed={credits} warnings={len(v.warnings)}")
        if "--report" in sys.argv:
            for w in v.warnings:
                print("   !", w)
    print(f"Wrote {OUTPUT}")


if __name__ == "__main__":
    main()

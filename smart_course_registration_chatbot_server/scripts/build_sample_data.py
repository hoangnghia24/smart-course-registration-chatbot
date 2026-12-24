"""Build data/sample_data.json: the sample students, lecturers and classes.

Run after build_curricula_catalog.py whenever data/curricula.json changes:
    python scripts/build_sample_data.py [--report]

Reads data/curricula.json and data/rooms.json and simulates what every student
studied, term by term, along the curriculum of their cohort (2023-2025: the K23
programmes, 2026: the K26 programmes). The result is loaded into an EMPTY
database by lib/src/services/seed/sample_data_seed.dart.

The output is deterministic, and check() refuses to write data that breaks a
rule of the application: prerequisites, 28 credits per term, one class per
course and term, no overlapping timetable of a student, lecturer or room, room
size, lecturer department and class size.
"""
import json
import math
import random
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAX_CREDITS = 28
PASS = 5.0
CURRENT = (2026, 1)
TERMS = [(y, h) for y in (2023, 2024, 2025) for h in (1, 2)] + [CURRENT]
NEXT = (2026, 2)
# Whole weeks of teaching phase 1 and 2 (70 days; the rest of the term).
WEEKS = {1: 10, 2: {1: 12, 2: 9}}

# --------------------------------------------------------------------------
# Departments and lecturers

DEPARTMENTS = {
    "CNPM": "Công nghệ phần mềm",
    "HTTT": "Hệ thống thông tin",
    "TTNT": "Trí tuệ nhân tạo",
    "ATTT": "An toàn thông tin",
    "KTDL": "Kỹ thuật dữ liệu",
}
# The network track of CNTT 2023 is taught by the security department.
TRACK_DEPARTMENT = {"MANM": "ATTT"}

# number -> name, department (None: general courses), subject, status
LECTURERS = {
    1: ("Trần Quốc Bảo", "CNPM", "IT", "active"),
    2: ("Nguyễn Thị Minh Thư", "HTTT", "IT", "active"),
    3: ("Lê Văn Khánh", "TTNT", "IT", "active"),
    4: ("Phạm Đức Thịnh", "ATTT", "IT", "active"),
    5: ("Võ Thị Ngọc Hân", "KTDL", "IT", "active"),
    6: ("Huỳnh Tấn Phát", "CNPM", "IT", "active"),
    7: ("Đặng Thanh Tùng", "HTTT", "IT", "active"),
    8: ("Bùi Thị Kim Oanh", "CNPM", "IT", "active"),
    9: ("Hồ Ngọc Duy", "TTNT", "IT", "active"),
    10: ("Phan Minh Tâm", "ATTT", "IT", "onLeave"),
    11: ("Đỗ Quang Vinh", "ATTT", "IT", "active"),
    12: ("Ngô Thị Lan Anh", "ATTT", "IT", "active"),
    13: ("Dương Hữu Lộc", "KTDL", "IT", "active"),
    14: ("Trương Thị Bích Ngọc", "KTDL", "IT", "active"),
    15: ("Vũ Đình Khải", "CNPM", "IT", "active"),
    16: ("Lâm Thị Hồng Nhung", "HTTT", "IT", "active"),
    17: ("Tạ Minh Triết", "TTNT", "IT", "active"),
    18: ("Đinh Công Danh", "ATTT", "IT", "active"),
    20: ("Lý Hoàng Nam", None, "TOAN", "active"),
    21: ("Nguyễn Hữu Tâm", None, "TOAN", "active"),
    22: ("Trần Thị Kim Chi", None, "TOAN", "active"),
    23: ("Lê Quang Hưng", None, "LY", "active"),
    24: ("Phạm Thị Thùy Dương", None, "LY", "active"),
    25: ("Hoàng Văn Thắng", None, "LLCT", "active"),
    26: ("Nguyễn Thị Hải Yến", None, "LLCT", "active"),
    27: ("Đoàn Minh Nhật", None, "LLCT", "active"),
    28: ("Trịnh Ngọc Ánh", None, "NN", "active"),
    29: ("Mai Thị Thanh Tuyền", None, "NN", "active"),
    30: ("Yamada Haruka", None, "NHAT", "active"),
    31: ("Cao Bá Đạt", None, "TC", "active"),
    32: ("Phùng Thế Anh", None, "TC", "active"),
}


def subject_of(code):
    """Subject group of a course, to pick a lecturer who can teach it."""
    prefix = "".join(c for c in code if c.isalpha())
    if prefix == "MATH":
        return "TOAN"
    if prefix in ("PHYS", "EEEN", "PRBE"):
        return "LY"
    if prefix in ("PHED", "GDQP", "FOOT", "VOLL", "BASK", "BADM", "TENN",
                  "KARA", "CHES", "PICK", "CHIN"):
        return "TC"
    if prefix == "VJEC":
        return "NHAT"
    if code in ("ENCO140126", "ENCO240226", "ENCS140026", "ENCS240026"):
        return "NN"
    if code in GENERAL_ELECTIVES or prefix in ("LLCT", "GELA"):
        return "LLCT"
    return "IT"


# --------------------------------------------------------------------------
# Students

# (year, program) -> number of students. MSSV: <yy><major><sequence>.
COHORTS = {
    (2023, "CNTT"): 56, (2023, "ATTT"): 24, (2023, "KTDL"): 20,
    (2024, "CNTT"): 56, (2024, "ATTT"): 24, (2024, "KTDL"): 20,
    (2025, "CNTT"): 56, (2025, "ATTT"): 24, (2025, "KTDL"): 20,
    (2026, "ATTT"): 20, (2026, "KTDL"): 16,
}
MAJOR = {"CNTT": "110", "CNTT-JP": "110", "ATTT": "111", "KTDL": "112"}

# Fixed accounts, one per situation the UI has to show. Keys:
#   scores    result of the first attempt of a course
#   no_retake failed courses that stay failed
#   current   "none" | "partial" registrations of the current term
PERSONAS = {
    "24110003": {"key": "FULL", "name": "Nguyễn Hoàng Long"},
    "23111003": {
        "key": "RETAKE", "name": "Trần Thị Mỹ Duyên",
        "scores": {"MATH132401": 4.0, "CRYP331980": 3.0, "MALE431984": 2.5},
        "no_retake": {"CRYP331980"},
    },
    "24112003": {"key": "MAX", "name": "Lê Minh Khôi"},
    "26110005": {"key": "NEW", "name": "Phạm Ngọc Bảo Trân",
                 "current": "none"},
    "25110003": {
        "key": "PREREQ", "name": "Võ Đình Phúc",
        "scores": {"INPR140285": 3.5}, "no_retake": {"INPR140285"},
    },
    "25110004": {
        "key": "GPA", "name": "Huỳnh Thị Thanh Trúc",
        # One course on every step of the 4-point scale, two failed.
        "scores": {
            "INIT130185": 9.0, "INPR140285": 8.5, "LLCT120205": 8.0,
            "LLCT130105": 7.0, "MATH132401": 6.5, "MATH143001": 5.5,
            "PHYS130902": 5.0, "EEEN234162": 4.0, "MATH132501": 3.9,
        },
    },
    "25112003": {"key": "GRADE", "name": "Đặng Quốc Việt"},
    "24111003": {"key": "SUSP", "name": "Bùi Gia Huy", "current": "none",
                 "academicStatus": "SUSPENDED"},
    "24110004": {"key": "LOCKED", "name": "Ngô Thị Kiều Oanh",
                 "current": "none", "locked": True},
    "26111003": {"key": "CONFLICT", "name": "Lý Tuấn Kiệt",
                 "current": "partial"},
    # Year 3 but no specialization chosen yet.
    "24110005": {"key": "NOSPEC", "name": "Nguyễn Trọng Nhân",
                 "no_specialization": True},
}

FAMILY = ("Nguyễn Trần Lê Phạm Hoàng Huỳnh Phan Vũ Võ Đặng Bùi Đỗ Hồ Ngô "
          "Dương Lý Trương Đinh").split()
MALE_MIDDLE = ("Văn Minh Quốc Hoàng Gia Đức Thanh Hữu Tuấn Anh Nhật "
               "Trọng").split()
FEMALE_MIDDLE = ("Thị Ngọc Thanh Thu Mỹ Bảo Phương Khánh Kim Hoài Diệu "
                 "Như").split()
MALE_GIVEN = ("An Bình Dũng Đạt Hải Hiếu Huy Khang Khoa Long Nam Phúc Quân "
              "Sơn Tài Thắng Tuấn Vinh Kiên Lâm Nhân Thịnh Trí Vũ").split()
FEMALE_GIVEN = ("Anh Châu Giang Hà Hân Hương Linh Mai My Ngân Nhi Quỳnh Tâm "
                "Thảo Trang Trâm Uyên Vy Yến Hạnh Loan Ly Thư Tiên").split()


def person_name(seed):
    """Vietnamese full name fixed by the MSSV; the parts match one gender."""
    h = (seed * 2654435761) % 4294967296
    female = h % 5 < 2
    h //= 5
    family = FAMILY[h % len(FAMILY)]
    h //= len(FAMILY)
    middles = FEMALE_MIDDLE if female else MALE_MIDDLE
    middle = middles[h % len(middles)]
    h //= len(middles)
    givens = FEMALE_GIVEN if female else MALE_GIVEN
    return f"{family} {middle} {givens[h % len(givens)]}"


class Student:
    def __init__(self, code, program, year, rng):
        self.code, self.program, self.year = code, program, year
        self.persona = PERSONAS.get(code, {})
        self.name = self.persona.get("name") or person_name(int(code))
        self.version = VERSIONS[(program, 2026 if year == 2026 else 2023)]
        self.spec = None
        self.ability = min(9.0, max(5.8, rng.gauss(7.2, 0.85)))
        self.passed, self.failed = {}, {}
        self.waiting = []  # planned courses not taken in their semester
        self.electives = {}
        self.taken = set()  # courses with at least one attempt

    def semester(self, term):
        return (term[0] - self.year) * 2 + term[1]


def build_students(rng):
    codes = [(f"{y % 100}{MAJOR[p]}{n:03}", p, y)
             for (y, p), count in COHORTS.items() for n in range(1, count + 1)]
    # Cohort 2026 CNTT: 001, 002, 005 and 101-180; CNTT-JP: 003, 004, 181-190.
    codes += [(f"26110{n:03}", "CNTT", 2026)
              for n in [1, 2, 5, *range(101, 181)]]
    codes += [(f"26110{n:03}", "CNTT-JP", 2026)
              for n in [3, 4, *range(181, 191)]]
    students = [Student(*item, rng) for item in sorted(codes)]
    counter = Counter()
    for s in students:
        tracks = s.version["tracks"]
        start = s.version["specStart"]
        if not tracks or s.semester(CURRENT) < start or \
                s.persona.get("no_specialization"):
            continue
        s.spec = tracks[counter[s.year] % len(tracks)]
        counter[s.year] += 1
    return students


# --------------------------------------------------------------------------
# Curriculum

VERSIONS = {}
COURSES = {}  # code -> name, credits, periods, practice, departments
GENERAL_ELECTIVES = set()
# Courses the PDFs do not schedule but every K23 student has to take:
# semester in the simulation.
UNSCHEDULED = {
    "GDQP008031": 2, "PHED110613": 2, "PHED130715": 3,
    "ENCS140026": 4, "ENCS240026": 5,
}
# K23 courses kept open in the current term for students who retake them.
RETAKE_CLASSES = ("INPR140285", "DIGR240485")
LABS = {"PHYS111202", "PRBE214262"}
ONSITE_ONLY = {"PHED", "GDQP", "FOOT", "VOLL", "BASK", "BADM", "TENN", "KARA",
               "CHES", "PICK", "CHIN"}


def load_catalog():
    data = json.loads((ROOT / "data/curricula.json").read_text("utf-8"))
    programs = defaultdict(set)
    tracks_of = defaultdict(set)
    newest = sorted(data["versions"], key=lambda v: -v["effectiveYear"])
    for v in newest:
        members = defaultdict(list)
        track_of_group = {g["code"]: g["specialization"] for g in v["groups"]}
        for c in v["courses"]:
            code = c["code"]
            info = COURSES.setdefault(code, {
                "name": c["name"], "credits": c["credits"],
                "periods": 0, "practice": False})
            info["periods"] = max(info["periods"], (c.get("theoryPeriods") or 0)
                                  + (c.get("practicePeriods") or 0))
            info["practice"] |= (c.get("practiceCredits") or 0) > 0
            programs[code].add(v["program"].replace("-JP", ""))
            for m in c["groups"]:
                members[m["group"]].append(code)
                track = m.get("specialization") or track_of_group[m["group"]]
                if track:
                    tracks_of[code].add(TRACK_DEPARTMENT.get(track, track))
                if m["group"] in ("7.3", "7B.1"):
                    GENERAL_ELECTIVES.add(code)
        VERSIONS[(v["program"], v["effectiveYear"])] = {
            "courses": {c["code"]: c for c in v["courses"]},
            "plan": v["plan"], "members": members,
            "tracks": [s["code"] for s in v["specializations"]],
            "specStart": v["specializationStartSemester"],
        }
    for code, info in COURSES.items():
        departments = set(tracks_of[code])
        if not departments and "CNTT" not in programs[code]:
            departments = programs[code] & set(DEPARTMENTS)
        info["departments"] = sorted(departments)
        info["periods"] = info["periods"] or info["credits"] * 15


def missing_prerequisites(student, code, together):
    """Prerequisites that block [code]; mirrors prerequisite_rules.dart."""
    courses = student.version["courses"]
    course = courses.get(code)
    if course is None:
        return []
    return [
        p for p in course["prerequisites"]
        if p in courses and p not in student.passed and not (
            p in together and courses[p]["semester"] == course["semester"])
    ]


def planned_courses(student, semester, rng):
    """(code, phase or None) of the study plan, electives included."""
    version = student.version
    result = []
    own = {p["courseCode"] for p in version["plan"]
           if p["courseCode"] and p["specialization"] in (None, student.spec)}
    for index, slot in enumerate(version["plan"]):
        if slot["semester"] != semester or \
                slot["specialization"] not in (None, student.spec):
            continue
        if slot["courseCode"]:
            result.append((slot["courseCode"], slot["teachingPhase"]))
            continue
        used = set(student.electives.values())
        options = [
            c for c in version["members"].get(slot["group"], [])
            if c not in own and c not in used and c not in student.taken
        ]
        # A class needs enough students: a cohort shares a short list.
        width = {"7.3": 4, "7B.1": 4, "7B.2": 3, "7.4": 6}.get(slot["group"], 2)
        options = sorted(options, key=lambda c: (
            bool(missing_prerequisites(student, c, set())),
            stable(f"{student.year}/{slot['group']}/{c}")))[:width]
        options = [c for c in options
                   if not missing_prerequisites(student, c, own)]
        if options:
            code = options[rng.randrange(len(options))]
            student.electives[index] = code
            result.append((code, slot["teachingPhase"]))
    if student.year < 2026:
        result += [(c, None) for c, s in UNSCHEDULED.items()
                   if s == semester]
    return result


def stable(text):
    value = 7
    for ch in text:
        value = (value * 131 + ord(ch)) % 1000003
    return value


# --------------------------------------------------------------------------
# One term: who takes what, classes, timetable

class Section:
    def __init__(self, term, code, number, phase, members, capacity):
        self.term, self.code, self.number = term, code, number
        self.phase, self.members, self.capacity = phase, members, capacity
        self.lecturer = None
        self.slots, self.room = [], ""
        self.online = False
        self.status = "COMPLETED"
        self.minimum, self.reserved = 10, 0
        self.window, self.grades = None, "NONE"
        self.scores, self.cancelled = {}, []
        self.reason = None

    @property
    def section_code(self):
        return f"{self.code}-{self.number:02}"


def course_load(term, code, phase):
    """(periods per session, sessions per week), as term_planning_rules."""
    info = COURSES[code]
    periods = 5 if info["practice"] or code in LABS else 3
    weeks = WEEKS[1] if phase == 1 else WEEKS[2][term[1]]
    return periods, max(1, math.ceil(info["periods"] / (weeks * periods)))


def choose_courses(students, term, rng):
    """student -> list of (code, phase hint, kind) for the term."""
    regular, waiting = {}, {}
    for s in students:
        semester = s.semester(term)
        if semester < 1:
            continue
        mode = s.persona.get("current") if term == CURRENT else None
        planned = planned_courses(s, semester, rng)
        regular[s] = [] if mode == "none" else planned
        waiting[s] = [] if mode == "none" else list(s.waiting)
        for code in s.failed:
            if code not in s.persona.get("no_retake", ()):
                waiting[s].append((code, None))
        if mode == "none":
            s.waiting += planned
    merge_small_electives(regular)
    offered = Counter(c for rows in regular.values() for c, _ in rows)
    late = Counter(c for rows in waiting.values() for c, _ in rows)
    result = {}
    for s, rows in regular.items():
        together = {c for c, _ in rows}
        chosen, credits = [], 0

        def fits(code):
            return credits + COURSES[code]["credits"] <= MAX_CREDITS

        changed = True
        while changed:  # a blocked course may block a parallel one
            blocked = {c for c in together
                       if missing_prerequisites(s, c, together)}
            changed = bool(blocked)
            together -= blocked
        for code, phase in rows:
            if code in together and code not in s.passed and fits(code):
                chosen.append((code, phase, "REGULAR"))
                credits += COURSES[code]["credits"]
            elif code not in s.passed:
                s.waiting.append((code, phase))
        for code, phase in waiting[s]:
            if code in s.passed or any(c == code for c, *_ in chosen):
                continue
            if offered[code] < 10 and late[code] < 6 and not (
                    term == CURRENT and code in RETAKE_CLASSES):
                continue
            if missing_prerequisites(s, code, set()) or not fits(code):
                continue
            kind = "RETAKE" if code in s.failed else "REGULAR"
            chosen.append((code, phase, kind))
            credits += COURSES[code]["credits"]
        if term == CURRENT and s.persona.get("key") == "MAX":
            extra = [c for c in sorted(offered) if offered[c] >= 10
                     and c in s.version["courses"] and c not in s.taken
                     and c not in s.passed and all(c != x[0] for x in chosen)
                     and COURSES[c]["credits"] == MAX_CREDITS - credits
                     and not missing_prerequisites(s, c, set())]
            if extra:
                chosen.append((extra[0], None, "REGULAR"))
        result[s] = chosen
        s.waiting = [(c, p) for c, p in s.waiting
                     if all(c != x[0] for x in chosen)]
    cancel_small_classes(term, result)
    return result


def cancel_small_classes(term, result, smallest=8):
    """Courses with too few takers are not opened; the students wait."""
    while True:
        count = Counter(c for rows in result.values() for c, *_ in rows)
        changed = False
        for s, rows in result.items():
            together = {c for c, *_ in rows}
            for row in list(rows):
                code = row[0]
                small = count[code] < smallest and not (
                    term == CURRENT and code in RETAKE_CLASSES)
                if small or missing_prerequisites(s, code, together):
                    rows.remove(row)
                    changed = True
                    if code not in s.failed:
                        s.waiting.append(row[:2])
        if not changed:
            return


def merge_small_electives(regular, smallest=10):
    """Move electives chosen by few students to the popular choice."""
    count = Counter(c for rows in regular.values() for c, _ in rows)
    for s, rows in regular.items():
        for index, code in list(s.electives.items()):
            at = next((i for i, (c, _) in enumerate(rows) if c == code), None)
            if at is None or count[code] >= smallest:
                continue
            group = s.version["plan"][index]["group"]
            own = {c for c, _ in rows} | set(s.electives.values()) | s.taken
            options = [c for c in s.version["members"][group]
                       if count[c] >= smallest and c not in own
                       and not missing_prerequisites(
                           s, c, {x for x, _ in rows})]
            if options:
                best = max(options, key=lambda c: (count[c], c))
                count[code] -= 1
                count[best] += 1
                s.electives[index] = best
                rows[at] = (best, rows[at][1])


def choose_phases(term, choices):
    """course -> teaching phase; the PDF's phase wins, else balance."""
    hints, takers = defaultdict(Counter), defaultdict(list)
    for s, rows in choices.items():
        for code, phase, _ in rows:
            takers[code].append(s)
            if phase:
                hints[code][phase] += 1
    load = defaultdict(lambda: {1: 0, 2: 0})
    phases = {}

    def place(code, phase):
        phases[code] = phase
        for s in takers[code]:
            load[s][phase] += max(2, COURSES[code]["credits"])

    for code in sorted(takers):
        if code in RETAKE_CLASSES and code not in phases and not hints[code] \
                and term == CURRENT:
            place(code, 2)
        elif hints[code]:
            place(code, 2 if hints[code][2] > hints[code][1] else 1)
    rest = sorted((c for c in takers if c not in phases),
                  key=lambda c: (-len(takers[c]), c))
    for code in rest:
        cost = {p: sum(load[s][p] ** 2 for s in takers[code]) for p in (1, 2)}
        place(code, 1 if cost[1] <= cost[2] else 2)
    # A course taken together with its prerequisite comes after it.
    for code in rest:
        for s in takers[code][:1]:
            course = s.version["courses"].get(code)
            for p in (course or {}).get("prerequisites", ()):
                if p in rest and phases[code] == 1 and phases[p] == 2:
                    phases[code], phases[p] = 2, 1
    return phases


def section_sizes(term, code, count):
    if term == CURRENT and code == "MATH132101":
        # GV11020: grade entry of a class of 80 and one of 50 students.
        return [80, 50] + ([count - 130] if count > 130 else [])
    if term == CURRENT and code == "MATH143001":
        n = 3
    else:
        target = 45 if subject_of(code) in ("NN", "NHAT") else \
            80 if subject_of(code) in ("LLCT", "TC") else 60
        n = max(1, math.ceil(count / target))
    return [count // n + (1 if i < count % n else 0) for i in range(n)]


def capacity_for(size):
    for value in (20, 30, 40, 45, 50, 60, 70, 80, 90, 120):
        if value >= size + 3:
            return value
    raise ValueError(size)


class Timetable:
    def __init__(self, rooms):
        self.rooms = sorted(rooms, key=lambda r: (r["capacity"], r["code"]))
        self.busy = set()  # (kind, id, phase, day, period)
        self.load = Counter()  # lecturer -> periods per week
        self.count = Counter()

    def _keys(self, kind, ident, phase, slot):
        day, start, end = slot
        return [(kind, ident, phase, day, p) for p in range(start, end + 1)]

    def free(self, kind, ident, phase, slot):
        return not any(k in self.busy
                       for k in self._keys(kind, ident, phase, slot))

    def _rooms_for(self, section):
        subject = subject_of(section.code)
        if section.code.startswith("GDQP"):
            names = ("THAOTRUONG",)
        elif subject == "TC":
            names = ("NHATHIDAU", "SAN-BONG")
        else:
            # The smallest rooms first, spread over the buildings.
            return sorted(
                (r for r in self.rooms if r["capacity"] >= section.capacity
                 and r["code"][0] in "ABCDE" and r["code"][1].isdigit()),
                key=lambda r: (r["capacity"],
                               stable(r["code"] + section.section_code)))
        return [r for r in self.rooms if r["code"].startswith(names)
                and r["capacity"] >= section.capacity]

    def _lecturers_for(self, section):
        subject, info = subject_of(section.code), COURSES[section.code]
        result = []
        for number, (_, department, own, status) in LECTURERS.items():
            if status != "active":
                continue
            if info["departments"]:
                ok = department in info["departments"]
            else:
                ok = own == subject
            if ok:
                result.append(number)
        return sorted(result, key=lambda n: (self.load[n], n))

    def place(self, section, lecturers=None, groups=()):
        """Give the class a weekly timetable, room and lecturer.

        Classes that share a group never overlap, so students who are not
        assigned yet can follow one group through all their courses.
        """
        periods, sessions = course_load(section.term, section.code,
                                        section.phase)
        starts = (1, 7) if periods == 5 else (1, 4, 7, 10)
        grid = [(day, start, start + periods - 1)
                for start in starts for day in range(1, 7)
                if all(self.free("G", n, section.phase, (
                    day, start, start + periods - 1)) for n in groups)]
        shift = stable(section.section_code) % 6
        grid.sort(key=lambda g: (g[1] == 10, (g[0] + shift) % 6, g[1]))
        members = [m.code for m in section.members]
        # Fewest students to move first; normally nobody has to.
        clashes = {g: [m for m in members
                       if not self.free("S", m, section.phase, g)]
                   for g in grid}
        rooms = [None] if section.online else self._rooms_for(section)
        for limit in (0, 1, 3, 8, len(members)):
            open_slots = [g for g in grid if len(clashes[g]) <= limit]
            for lecturer in lecturers or self._lecturers_for(section):
                mine = [g for g in open_slots
                        if self.free("L", lecturer, section.phase, g)]
                for room in rooms:
                    slots, days = [], set()
                    for g in mine:
                        if g[0] in days or (room and not self.free(
                                "R", room["code"], section.phase, g)):
                            continue
                        slots.append(g)
                        days.add(g[0])
                        if len(slots) == sessions:
                            break
                    if len(slots) < sessions:
                        continue
                    out = {m for g in slots for m in clashes[g]}
                    section.members = [m for m in section.members
                                       if m.code not in out]
                    section.slots = sorted(slots)
                    section.room = room["code"] if room else ""
                    section.lecturer = lecturer
                    self.load[lecturer] += periods * sessions
                    self.count[lecturer] += 1
                    for g in slots:
                        self.busy.update(self._keys(
                            "L", lecturer, section.phase, g))
                        if room:
                            self.busy.update(self._keys(
                                "R", room["code"], section.phase, g))
                        for m in section.members:
                            self.busy.update(self._keys(
                                "S", m.code, section.phase, g))
                        for n in groups:
                            self.busy.update(self._keys(
                                "G", n, section.phase, g))
                    return out
        raise ValueError(f"no timetable for {section.section_code}")

    def join(self, section, student):
        """Add a student to a scheduled class; False when it overlaps."""
        if len(section.members) >= section.capacity or not all(
                self.free("S", student.code, section.phase, g)
                for g in section.slots):
            return False
        section.members.append(student)
        for g in section.slots:
            self.busy.update(self._keys("S", student.code, section.phase, g))
        return True


def run_term(term, students, rooms, rng):
    choices = choose_courses(students, term, rng)
    phases = choose_phases(term, choices)
    takers = defaultdict(list)
    kinds = {}
    for s, rows in choices.items():
        for code, _, kind in rows:
            takers[code].append(s)
            kinds[(s.code, code)] = kind
    sections = []
    for code in sorted(takers):
        people = sorted(takers[code], key=lambda s: (
            s.year, s.program, s.spec or "", s.code))
        if term == CURRENT and code == "MATH132101":
            # The class of 80 is the block 26110101-26110180.
            people.sort(key=lambda s: not 101 <= int(s.code[5:]) <= 180
                        or s.program != "CNTT")
        at = 0
        for number, size in enumerate(section_sizes(term, code, len(people)),
                                      1):
            sections.append(Section(term, code, number, phases[code],
                                    people[at:at + size], capacity_for(
                                        size + (6 if term == CURRENT else 0))))
            at += size
    table = Timetable(rooms)
    if term == CURRENT:
        prepare_current(sections, takers, phases)
    order = sorted(sections, key=lambda x: (
        x.lecturer is None,
        [-v for v in course_load(term, x.code, x.phase)],
        -len(x.members), x.section_code))
    moved = 0
    by_code = {s.code: s for s in students}
    pending = []
    for section in order:
        fixed = [section.lecturer] if section.lecturer else None
        pending += [(m, section.code)
                    for m in sorted(table.place(section, fixed))]
    for member, code in pending:
        student = by_code[member]
        if not any(table.join(x, student) for x in sections
                   if x.code == code):
            student.waiting.append((code, None))
            moved += 1
    return sections, kinds, table, moved


# --------------------------------------------------------------------------
# Results

HARD = {"TOAN": -0.6, "LY": -0.4, "LLCT": 0.2, "TC": 0.9, "NN": 0.1}


def score_of(student, code, first, rng):
    forced = student.persona.get("scores", {}).get(code)
    if first and forced is not None:
        return forced
    value = student.ability + HARD.get(subject_of(code), 0) + rng.gauss(0, 0.95)
    if not first:
        value = max(value, 5.4)
    if student.persona.get("key") in ("MAX", "FULL", "GRADE"):
        value = max(value, 6.0)
    if student.persona.get("scores"):
        value = max(value, 5.6)
    return round(min(9.8, max(2.0, value)), 1)


def record(student, code, score):
    student.taken.add(code)
    if score >= PASS:
        student.passed[code] = score
        student.failed.pop(code, None)
    else:
        student.failed[code] = score


def finish_history(section, rng):
    for s in section.members:
        score = score_of(s, section.code, section.code not in s.taken, rng)
        section.scores[s.code] = score
        record(s, section.code, score)


# --------------------------------------------------------------------------
# Current term HK1 2026-2027

GRADE_WINDOWS = [  # classes of GV11008, one per state of the grade window;
    # "reopened" is a class of GV11001, "upcoming" and "none" are in phase 2
    "open", "expired", "expiredWithDraft", "extension", "awaitingAdmin",
]


def prepare_current(sections, takers, phases):
    """Lecturers and delivery mode that the scenarios need."""
    for s in sections:
        if s.code == "MATH132101" and s.number <= 2:
            s.lecturer = 20
        s.online = s.code in ("LLCT220514", "LLCT120314") and s.number == 1
    # GV11008 and GV11001 teach shared IT courses with one session a week.
    shared = [s for s in sections
              if subject_of(s.code) == "IT"
              and not COURSES[s.code]["departments"] and len(s.members) >= 20]
    first = sorted((s for s in shared if s.phase == 1),
                   key=lambda s: (course_load(s.term, s.code, 1)[1],
                                  s.section_code))
    second = [s for s in shared if s.phase == 2]
    for s in first[:5] + second[:2]:
        s.lecturer = 8
    for s in first[5:8] + second[2:3]:
        s.lecturer = 1


def finish_current(sections, kinds, table, students, rng):
    by_code = {s.code: s for s in students}
    grade = by_code["25112003"]
    # Phase 2 can still be registered (round 2 is open until 24/01/2027).
    for s in sections:
        s.status = "CLOSED" if s.phase == 1 else "OPEN"
        s.reserved = 3 if s.phase == 2 and s.capacity - len(s.members) > 6 \
            else 0
        s.window = "phase1" if s.phase == 1 else "none"
    # Leave something to register: some students skipped one phase-2 course.
    for s in sections:
        if s.phase != 2:
            continue
        for m in list(s.members):
            skip = m.persona.get("current") == "partial" or \
                (not m.persona and rng.random() < 0.035)
            if skip:
                drop(s, m, table)
    # Grade state of phase 1: published, being entered, not entered.
    first = [s for s in sections if s.phase == 1]
    for s in first:
        # Published classes no longer count toward the 28 credits: not those
        # of the student who shows the limit.
        if s.lecturer not in (1, 8, 20) and by_code["24112003"] not in \
                s.members and stable(s.section_code) % 5 < 2:
            s.grades = "PUBLISHED"
    mine = [s for s in first if grade in s.members and s.lecturer not in
            (1, 8, 20)]
    for s, state in zip(mine, ("NONE", "DRAFT", "FINALIZED", "PUBLISHED")):
        s.grades = state
    own = sorted((s for s in sections if s.lecturer == 8),
                 key=lambda s: (s.phase, s.section_code))
    for s, window in zip((x for x in own if x.phase == 1), GRADE_WINDOWS):
        s.window = window
        if window in ("expiredWithDraft", "extension"):
            s.grades = "DRAFT"
    next(s for s in own if s.phase == 2).window = "upcoming"
    for s, window in zip((x for x in first if x.lecturer == 1),
                         ("open", "expired", "reopened")):
        s.window = window
        if window == "reopened":
            s.grades = "PUBLISHED"
    for s in sections:
        if s.lecturer == 20 and s.phase == 1:
            s.window = "open"
        for m in s.members if s.grades != "NONE" else ():
            s.scores[m.code] = score_of(m, s.code, s.code not in m.taken, rng)
    # Two full classes, one class below its minimum.
    second = [s for s in sections if s.phase == 2]
    crowded = [x for x in second if x.section_code == "INPR130285-01"] + \
        [x for x in second if len(x.members) >= 30
         and x.code != "INPR130285"][:1]
    for s in crowded:
        s.capacity, s.reserved = len(s.members), 0
    small = min(second, key=lambda s: (len(s.members), s.section_code))
    small.minimum = 15 if len(small.members) < 15 else small.minimum
    for s in sections:
        if s is not small:
            s.minimum = min(15, max(1, len(s.members) // 2))
    add_special_classes(sections, table, by_code)


def drop(section, student, table):
    section.members.remove(student)
    for g in section.slots:
        table.busy.difference_update(
            table._keys("S", student.code, section.phase, g))


def add_special_classes(sections, table, by_code):
    """One cancelled class with students, one draft class, extra open seats."""
    numbers = Counter()
    for s in sections:
        numbers[s.code] = max(numbers[s.code], s.number)

    def add(code, phase, status, capacity=40):
        numbers[code] += 1
        section = Section(CURRENT, code, numbers[code], phase, [], capacity)
        section.status = status
        section.window = "none"
        table.place(section)
        sections.append(section)
        return section

    full = by_code["24110003"]
    ones = [s for s in sections if full in s.members and s.phase == 2]
    cancelled = add(ones[0].code, 2, "CANCELLED")
    cancelled.reason = "Không đủ số lượng sinh viên đăng ký."
    cancelled.cancelled = [m.code for m in ones[0].members[:4]
                           if m is not full] + [full.code]
    add("OOPR230279", 2, "DRAFT")
    # A second class of popular phase-2 courses, to switch or join later.
    # (code only when it is taught in phase 2 this term)
    for code in RETAKE_CLASSES:
        if not numbers[code]:
            add(code, 2, "OPEN")
    count = Counter(s.code for s in sections if s.phase == 2
                    and s.status == "OPEN")
    seats = Counter()
    for s in sections:
        if s.phase == 2 and s.status == "OPEN":
            seats[s.code] += s.capacity - s.reserved - len(s.members)
    for code in sorted(count):
        if count[code] == 1 and seats[code] < 6:
            add(code, 2, "OPEN")


# --------------------------------------------------------------------------
# Next term HK2 2026-2027: draft classes for the first-year cohort

def class_groups(sections):
    """Groups followed by each class: class i of every course is group i; a
    course with fewer classes serves the remaining groups in turn."""
    counts = Counter(s.code for s in sections)
    total = max(counts.values())
    return {s.section_code: [n for n in range(1, total + 1)
                             if (n - s.number) % counts[s.code] == 0]
            for s in sections}


def next_term(rooms, students):
    first_years = [s for s in students if s.year == 2026]
    demand, hints = Counter(), {}
    for s in first_years:
        for slot in s.version["plan"]:
            if slot["semester"] == 2 and slot["courseCode"]:
                demand[slot["courseCode"]] += 1
                hints.setdefault(slot["courseCode"], slot["teachingPhase"])
    table, sections = Timetable(rooms), []
    for index, code in enumerate(sorted(demand)):
        for number in range(1, math.ceil(demand[code] / 60) + 1):
            section = Section(NEXT, code, number, hints[code] or index % 2 + 1,
                              [], 60)
            section.status, section.minimum = "DRAFT", 15
            section.window = "none"
            sections.append(section)
    groups = class_groups(sections)
    for s in sorted(sections, key=lambda x: (
            [-v for v in course_load(NEXT, x.code, x.phase)],
            x.section_code)):
        table.place(s, groups=groups[s.section_code])
    return sections


# --------------------------------------------------------------------------
# Checks

def check(students, sections, kinds):
    rooms = {r["code"]: r["capacity"] for r in ROOMS}
    by_code = {s.code: s for s in students}
    errors, passed = [], defaultdict(set)
    assert len(by_code) == len(students)
    terms = sorted({s.term for s in sections})
    for term in terms:
        busy, credits, courses = set(), Counter(), defaultdict(set)
        rows = [s for s in sections if s.term == term]
        groups = class_groups(rows) if term == NEXT else {}
        codes = [s.section_code for s in rows]
        if len(codes) != len(set(codes)):
            errors.append(f"{term}: duplicate class code")
        for s in rows:
            where = f"{term} {s.section_code}"
            if s.status == "CANCELLED":
                if s.members:
                    errors.append(f"{where}: cancelled with students")
                continue
            if s.status == "DRAFT" and s.members:
                errors.append(f"{where}: draft with students")
            if len(s.members) > s.capacity:
                errors.append(f"{where}: over capacity")
            if s.online == bool(s.room):
                errors.append(f"{where}: room and delivery mode disagree")
            if s.room and rooms[s.room] < s.capacity:
                errors.append(f"{where}: room too small")
            if s.online and (COURSES[s.code]["practice"] or s.code in LABS
                             or s.code[:4] in ONSITE_ONLY):
                errors.append(f"{where}: cannot be online")
            name, department, _, status = LECTURERS[s.lecturer]
            wanted = COURSES[s.code]["departments"]
            if wanted and department not in wanted or status != "active":
                errors.append(f"{where}: lecturer {s.lecturer}")
            periods, sessions = course_load(term, s.code, s.phase)
            if len(s.slots) != sessions or any(
                    e - b + 1 != periods or not 1 <= d <= 6 or e > 12
                    for d, b, e in s.slots):
                errors.append(f"{where}: timetable {s.slots}")
            owners = [("L", s.lecturer)] + ([("R", s.room)] if s.room else [])
            owners += [("S", m.code) for m in s.members]
            owners += [("G", n) for n in groups.get(s.section_code, ())]
            for owner in owners:
                for d, b, e in s.slots:
                    for p in range(b, e + 1):
                        key = (owner, s.phase, d, p)
                        if key in busy:
                            errors.append(f"{where}: overlap {key}")
                        busy.add(key)
            for m in s.members:
                credits[m.code] += COURSES[s.code]["credits"]
                if s.code in courses[m.code]:
                    errors.append(f"{where}: {m.code} twice")
                if s.code in passed[m.code]:
                    errors.append(f"{where}: {m.code} already passed")
                courses[m.code].add(s.code)
        errors += [f"{term} {c}: {n} credits" for c, n in credits.items()
                   if n > MAX_CREDITS]
        for code, taken in courses.items():
            plan = by_code[code].version["courses"]
            for c in taken:
                for p in plan.get(c, {}).get("prerequisites", ()):
                    if p in plan and p not in passed[code] and not (
                            p in taken and
                            plan[p]["semester"] == plan[c]["semester"]):
                        errors.append(f"{term} {code}: {c} needs {p}")
        for s in rows:
            for m, score in s.scores.items():
                if s.grades == "PUBLISHED" and score >= PASS:
                    passed[m].add(s.code)
    if errors:
        raise SystemExit(f"{len(errors)} errors:\n" + "\n".join(errors[:40]))


def report(students, sections):
    for s in sections:
        if 0 < len(s.members) < 10:
            print("  small:", s.term, s.section_code, len(s.members))
    print(f"{len(students)} students, {len(LECTURERS)} lecturers, "
          f"{len(sections)} classes")
    for term in sorted({s.term for s in sections}):
        rows = [s for s in sections if s.term == term]
        sizes = sorted(len(s.members) for s in rows if s.members)
        scores = [v for s in rows if s.grades == "PUBLISHED"
                  for v in s.scores.values()]
        teaching = Counter(s.lecturer for s in rows)
        print(term, "classes", len(rows), dict(Counter(s.status for s in rows)),
              "registrations", sum(sizes),
              "size min/median/max", (sizes[0], sizes[len(sizes) // 2],
                                      sizes[-1]) if sizes else "-",
              "failed %", round(100 * sum(v < PASS for v in scores)
                                / len(scores), 1) if scores else "-",
              "classes per lecturer max", max(teaching.values()))
    for s in students:
        if s.persona:
            now = [x for x in sections if x.term == CURRENT
                   and s in x.members]
            print(f"  {s.persona['key']:9}{s.code} {s.name}: passed "
                  f"{len(s.passed)}, failed {s.failed}, waiting "
                  f"{[c for c, _ in s.waiting]}, now "
                  f"{[x.section_code + '/' + x.grades for x in now]} "
                  f"{sum(COURSES[x.code]['credits'] for x in now)} credits")
    own = [s for s in sections if s.term == CURRENT and s.lecturer in (1, 8, 20)]
    for s in sorted(own, key=lambda s: (s.lecturer, s.window)):
        print(f"  GV{11000 + s.lecturer} {s.section_code} phase {s.phase} "
              f"{len(s.members)}/{s.capacity} {s.window} {s.grades}")


# --------------------------------------------------------------------------

def dump(students, sections, kinds, path):
    def row(s):
        members = {}
        for m in s.members:
            kind = kinds.get((s.term, m.code, s.code), "REGULAR")
            members[m.code] = [kind[:3], s.scores.get(m.code)]
        return {
            "term": f"{s.term[0]}-{s.term[0] + 1}/HK{s.term[1]}",
            "course": s.code, "code": s.section_code, "phase": s.phase,
            "lecturer": f"GV{11000 + s.lecturer}", "capacity": s.capacity,
            "minimum": s.minimum, "reserved": s.reserved,
            "mode": "ONLINE" if s.online else "ONSITE", "status": s.status,
            "reason": s.reason, "window": s.window, "grades": s.grades,
            "room": s.room, "slots": s.slots, "members": members,
            "cancelled": s.cancelled,
        }

    data = {
        "schemaVersion": 1,
        "generatedBy": "scripts/build_sample_data.py",
        "departments": [
            {"code": k, "name": v, "courses": sorted(
                c for c, i in COURSES.items() if k in i["departments"])}
            for k, v in DEPARTMENTS.items()],
        "lecturers": [
            {"code": f"GV{11000 + n}", "name": name, "department": dep,
             "status": status}
            for n, (name, dep, _, status) in LECTURERS.items()],
        "students": [
            {"code": s.code, "name": s.name, "program": s.program,
             "admissionYear": s.year, "specialization": s.spec,
             "academicStatus": s.persona.get("academicStatus", "STUDYING"),
             "locked": s.persona.get("locked", False)}
            for s in students],
        "sections": [row(s) for s in sections],
    }
    # One line per student / class keeps the file small and diffs readable.
    lines = ["{"]
    items = list(data.items())
    for i, (key, value) in enumerate(items):
        end = "," if i < len(items) - 1 else ""
        if isinstance(value, list):
            body = ",\n".join("  " + json.dumps(v, ensure_ascii=False)
                              for v in value)
            lines.append(f' "{key}": [\n{body}\n ]{end}')
        else:
            lines.append(f' "{key}": {json.dumps(value)}{end}')
    lines.append("}\n")
    path.write_text("\n".join(lines), encoding="utf-8", newline="\n")


def main():
    global ROOMS
    load_catalog()
    ROOMS = json.loads((ROOT / "data/rooms.json").read_text("utf-8"))["rooms"]
    rng = random.Random(20262027)
    students = build_students(rng)
    sections, kinds = [], {}
    for term in TERMS:
        rows, own, table, moved = run_term(term, students, ROOMS, rng)
        kinds.update({(term, *k): v for k, v in own.items()})
        if term == CURRENT:
            finish_current(rows, own, table, students, rng)
        else:
            for s in rows:
                finish_history(s, rng)
                s.grades, s.window = "PUBLISHED", "history"
        sections += [s for s in rows if s.members or s.status in
                     ("OPEN", "DRAFT", "CANCELLED")]
        if moved and "--report" in sys.argv:
            print(term, "registrations without a free class:", moved)
    sections += next_term(ROOMS, students)
    check(students, sections, kinds)
    if "--report" in sys.argv:
        report(students, sections)
    out = ROOT / "data/sample_data.json"
    dump(students, sections, kinds, out)
    print(f"Wrote {out} ({out.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()

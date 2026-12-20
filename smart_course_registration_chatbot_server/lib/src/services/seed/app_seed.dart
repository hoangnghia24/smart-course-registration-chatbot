import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../../generated/protocol.dart';
import '../academic_progress_service.dart';
import '../audit_service.dart';
import '../auth/school_account_provisioner.dart';
import '../curriculum/curriculum_rules.dart';
import '../grade_service.dart';
import '../teaching_schedule_rules.dart';
import '../term_course_service.dart';
import '../term_planning_rules.dart';

/// The only data seed of the server (one data set for development, testing
/// and production demos). Documented in docs/pdf_curriculum_database.md.
///
/// The data looks like a real school system: Vietnamese full names, MSSV /
/// GV11xxx / QTxxx codes, terms `HK1`/`HK2`, section codes in the format the
/// admin UI generates (`<course code>-NN`, e.g. `DBMS330284-01`) and rooms
/// such as `A3-305`.
///
/// - Idempotent: accounts are looked up by their `@hcmute.edu.vn` email
///   (MSSV / GV11xxx / QTxxx), other rows by their code; rows are only
///   inserted when missing and nothing is deleted. Data of earlier seeds
///   (`@example.test` emails, `DEV-*` codes, `DEV-HK1`/`DEV-HK2` terms,
///   "DEV"/"UI" names, `DEV-*`/`UI-*` rooms) is renamed in place by
///   [_LegacyRename].
/// - Runs after migrations on every server start when enabled:
///   * development: on unless `SEED_DATA=false`;
///   * any other run mode (staging, production): off unless `SEED_DATA=true`.
/// - Needs `SEED_ADMIN_PASSWORD`, `SEED_LECTURER_PASSWORD` and
///   `SEED_STUDENT_PASSWORD` (16+ characters each) and the bundled file
///   `data/curricula.json` (the 7 official PDF curricula, built by
///   `scripts/build_curricula_catalog.py`; see docs/pdf_curriculum_database.md).
class AppSeed {
  AppSeed._();

  /// Whether the seed runs in [runMode] given the `SEED_DATA` variable.
  static bool isEnabled(String runMode, String? flag) {
    final value = flag?.trim().toLowerCase() ?? '';
    if (value.isEmpty) return runMode == 'development';
    return value == 'true';
  }

  /// Lop dong sinh vien de test nhap diem (Part 3, _GradeLoadSeed): mac dinh
  /// bat cung seed o development; `SEED_GRADE_LOAD=false` de tat.
  static bool isGradeLoadEnabled(String runMode, String? flag) =>
      isEnabled(runMode, flag);

  /// Chi nap lop test nhap diem, khong chay seed chinh. Dung khi
  /// `SEED_DATA=false` nhung `SEED_GRADE_LOAD=true` (DB da co du lieu
  /// CTDT va hoc ky HK1 tu lan seed truoc).
  static Future<void> runGradeLoadOnly(Session session) async {
    await _LegacyRename.run(session);
    await _GradeLoadSeed.run(session);
    await TermCourseService.backfillFromSections(session);
  }

  static Future<void> run(Session session, String runMode) async {
    if (!isEnabled(runMode, Platform.environment['SEED_DATA'])) {
      stdout.writeln(
        '[SEED] Skipped (run mode $runMode, SEED_DATA unset/false).',
      );
      return;
    }
    if (runMode != 'development') {
      stdout.writeln('[SEED] SEED_DATA=true in $runMode: seeding sample data.');
    }
    await _LegacyRename.run(session);
    await _CatalogSeed.run(session);
    await _ScenarioSeed.run(session);
    await _DepartmentSeed.run(session);
    // Sau khi doi giang vien theo bo mon, de GV11001 van co lop de test.
    await _CatalogSeed.ensureGradeEntryFixtures(session);
    if (isGradeLoadEnabled(runMode, Platform.environment['SEED_GRADE_LOAD'])) {
      await _GradeLoadSeed.run(session);
    }
    // F10: seed tao lop truc tiep, nen dang ky mon du kien mo tuong ung.
    await TermCourseService.backfillFromSections(session);
  }
}

// ===========================================================================
// Bo mon: 5 bo mon cua khoa CNTT, gan mon hoc theo du lieu CTDT va phan bo mon
// cho giang vien seed. Chi them khi con thieu: mon da co bo mon va giang vien
// da co bo mon (ke ca do Admin sua) duoc giu nguyen.
// ===========================================================================
class _DepartmentSeed {
  _DepartmentSeed._();

  /// Ma bo mon -> ten. CNPM/HTTT/TTNT trung ma chuyen nganh CNTT; ATTT, KTDL
  /// phu trach cac mon rieng cua hai nganh do.
  static const _departments = {
    'CNPM': 'Công nghệ phần mềm',
    'HTTT': 'Hệ thống thông tin',
    'TTNT': 'Trí tuệ nhân tạo',
    'ATTT': 'An toàn thông tin',
    'KTDL': 'Kỹ thuật dữ liệu',
  };

  /// Bo mon cua giang vien seed (GV11020 day mon dai cuong: khong bo mon).
  static const _lecturerDepartments = {
    'GV11001': 'CNPM',
    'GV11002': 'HTTT',
    'GV11003': 'TTNT',
    'GV11004': 'ATTT',
    'GV11005': 'KTDL',
    'GV11006': 'CNPM',
    'GV11007': 'HTTT',
    'GV11008': 'CNPM',
    'GV11009': 'TTNT',
    'GV11010': 'ATTT',
    'GV11011': 'ATTT',
    'GV11012': 'ATTT',
    'GV11013': 'KTDL',
    'GV11014': 'KTDL',
  };

  /// Giang vien them cho bo mon nhieu mon (ATTT 23 mon, KTDL 11 mon) de du
  /// nguoi day ma khong trung lich.
  static const _extraLecturers = {
    'GV11011': 'Đỗ Quang Vinh',
    'GV11012': 'Ngô Thị Lan Anh',
    'GV11013': 'Dương Hữu Lộc',
    'GV11014': 'Trương Thị Bích Ngọc',
  };

  static Future<void> run(Session session) async {
    final faculty = await Faculty.db.findFirstRow(
      session,
      where: (t) => t.code.equals('FIT'),
    );
    final byCode = <String, Department>{};
    for (final entry in _departments.entries) {
      var department = await Department.db.findFirstRow(
        session,
        where: (t) => t.code.equals(entry.key),
      );
      department ??= await Department.db.insertRow(
        session,
        Department(code: entry.key, name: entry.value, facultyId: faculty?.id),
      );
      byCode[entry.key] = department;
    }

    final mapping = await _courseDepartmentCodes();
    final courses = await Course.db.find(
      session,
      where: (t) => t.code.inSet(mapping.keys.toSet()),
    );
    final mapped = {
      for (final link in await CourseDepartment.db.find(session)) link.courseId,
    };
    final links = [
      for (final course in courses)
        if (!mapped.contains(course.id))
          for (final code in mapping[course.code]!)
            CourseDepartment(
              courseId: course.id!,
              departmentId: byCode[code]!.id!,
            ),
    ];
    if (links.isNotEmpty) await CourseDepartment.db.insert(session, links);

    final password = Platform.environment['SEED_LECTURER_PASSWORD'] ?? '';
    for (final entry in _extraLecturers.entries) {
      final email = _schoolEmail(entry.key);
      final account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(email),
      );
      if (account != null) {
        await _renameLegacyAccount(session, account, entry.value);
        continue;
      }
      await SchoolAccountProvisioner.create(
        session,
        email: email,
        password: password,
        name: entry.value,
        role: AccountRole.lecturer,
        lecturerCode: entry.key,
      );
    }

    var assigned = 0;
    for (final entry in _lecturerDepartments.entries) {
      final lecturer = await Lecturer.db.findFirstRow(
        session,
        where: (t) => t.lecturerCode.equals(entry.key),
      );
      if (lecturer == null || lecturer.departmentId != null) continue;
      await Lecturer.db.updateRow(
        session,
        lecturer.copyWith(departmentId: byCode[entry.value]!.id),
      );
      assigned++;
    }
    final fixed = await _fixSeedSectionLecturers(session);
    stdout.writeln(
      '[SEED] Departments: ${byCode.length}, ${links.length} new course links, '
      '$assigned lecturers assigned, ${fixed.moved} seed sections moved to a '
      'lecturer of the course department'
      '${fixed.skipped.isEmpty ? '' : ' (no free lecturer: ${fixed.skipped.join(', ')})'}.',
    );
  }

  /// Lop seed (lop do seed tao/xac nhan trong lan chay nay, [_seedSectionIds])
  /// do giang vien sai bo mon day: chuyen sang giang vien dang hoat dong dung
  /// bo mon, khong trung lich, it lop nhat trong hoc ky. Diem da nhap cua lop
  /// ghi nhan theo giang vien moi. Lop do Admin tao khong bi dong toi.
  static Future<({int moved, List<String> skipped})> _fixSeedSectionLecturers(
    Session session,
  ) async {
    final links = await CourseDepartment.db.find(session);
    final departmentsByCourse = <int, Set<int>>{};
    for (final link in links) {
      departmentsByCourse
          .putIfAbsent(link.courseId, () => {})
          .add(link.departmentId);
    }
    final lecturers = {
      for (final l in await Lecturer.db.find(session)) l.id!: l,
    };
    final activeAccounts = {
      for (final a in await UserAccount.db.find(
        session,
        where: (t) =>
            t.role.equals(AccountRole.lecturer) &
            t.status.equals(AccountStatus.active),
      ))
        a.id!,
    };
    final seedSections = _seedSectionIds.isEmpty
        ? <CourseSection>[]
        : await CourseSection.db.find(
            session,
            where: (t) => t.id.inSet(_seedSectionIds),
            orderBy: (t) => t.id,
          );
    var moved = 0;
    final skipped = <String>[];
    for (final section in seedSections) {
      final departments = departmentsByCourse[section.courseId];
      if (departments == null) continue; // mon dung chung
      final current = lecturers[section.lecturerId];
      if (current != null && departments.contains(current.departmentId)) {
        continue;
      }
      final term = await AcademicTerm.db.findById(session, section.termId);
      if (term == null) continue;
      final slots = (await TimetableSlot.db.find(
        session,
        where: (t) => t.courseSectionId.equals(section.id!),
      )).map(timetableSlot).toList();
      final range = requireTeachingPhaseRange(term, section.teachingPhase);

      final candidates = [
        for (final l in lecturers.values)
          if (departments.contains(l.departmentId) &&
              l.teachingStatus == LecturerStatus.active &&
              activeAccounts.contains(l.userAccountId))
            l,
      ];
      final load = <int, int>{};
      for (final l in candidates) {
        load[l.id!] = await CourseSection.db.count(
          session,
          where: (t) =>
              t.lecturerId.equals(l.id!) &
              t.termId.equals(section.termId) &
              t.status.notEquals('CANCELLED'),
        );
      }
      candidates.sort((a, b) {
        final byLoad = load[a.id!]!.compareTo(load[b.id!]!);
        return byLoad != 0 ? byLoad : a.lecturerCode.compareTo(b.lecturerCode);
      });
      Lecturer? chosen;
      for (final candidate in candidates) {
        final others = await CourseSection.db.find(
          session,
          where: (t) =>
              t.lecturerId.equals(candidate.id!) & t.id.notEquals(section.id!),
        );
        final conflict = await findScheduleConflict(
          session,
          range: range,
          slots: slots,
          others: others,
        );
        if (conflict == null) {
          chosen = candidate;
          break;
        }
      }
      if (chosen == null) {
        skipped.add(section.sectionCode);
        continue;
      }
      final newLecturerId = chosen.id!;
      await session.db.transaction((tx) async {
        await CourseSection.db.updateRow(
          session,
          section.copyWith(
            lecturerId: newLecturerId,
            updatedAt: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        final graded = await Enrollment.db.find(
          session,
          where: (t) =>
              t.sectionId.equals(section.id!) &
              t.enteredByLecturerId.equals(section.lecturerId),
          transaction: tx,
        );
        for (final enrollment in graded) {
          await Enrollment.db.updateRow(
            session,
            enrollment.copyWith(enteredByLecturerId: newLecturerId),
            transaction: tx,
          );
        }
      });
      moved++;
    }
    return (moved: moved, skipped: skipped);
  }

  /// Ma mon -> ma bo mon, lay tu data/curricula.json:
  /// - mon thuoc khoi chuyen nganh CNTT (CNPM/HTTT/TTNT) -> bo mon do;
  /// - mon chi co trong CTDT ATTT va/hoac KTDL (khong co trong CNTT) -> ATTT
  ///   va/hoac KTDL.
  /// Mon con lai (dai cuong, co so nganh dung chung) khong gan bo mon.
  static Future<Map<String, Set<String>>> _courseDepartmentCodes() async {
    final catalog =
        jsonDecode(
              await _CatalogSeed._bundledFile(
                'data/curricula.json',
              ).readAsString(),
            )
            as Map<String, dynamic>;
    final result = <String, Set<String>>{};
    final programsByCourse = <String, Set<String>>{};
    for (final version in catalog['versions'] as List<dynamic>) {
      final program = (version as Map<String, dynamic>)['program'] as String;
      for (final course in version['courses'] as List<dynamic>) {
        final code = (course as Map<String, dynamic>)['code'] as String;
        programsByCourse
            .putIfAbsent(code, () => {})
            .add(program == 'CNTT-JP' ? 'CNTT' : program);
        for (final group in course['groups'] as List<dynamic>) {
          final specialization =
              (group as Map<String, dynamic>)['specialization'] as String?;
          if (specialization != null &&
              _departments.containsKey(specialization)) {
            result.putIfAbsent(code, () => {}).add(specialization);
          }
        }
      }
    }
    for (final entry in programsByCourse.entries) {
      if (entry.value.contains('CNTT') || result.containsKey(entry.key)) {
        continue;
      }
      for (final program in entry.value) {
        if (_departments.containsKey(program)) {
          result.putIfAbsent(entry.key, () => {}).add(program);
        }
      }
    }
    return result;
  }
}

// ===========================================================================
// Part 1 - curriculum catalog and base data: admin, lecturer and student
// accounts, current term HK1 2026-2027 with sections and enrollments, 6
// completed history terms, next term HK2 2026-2027.
// Never overwrites a pre-existing curriculum version.
// ===========================================================================
class _CatalogSeed {
  _CatalogSeed._();

  static const _accountDomain = 'example.test';
  // `HK1`/`HK2` match resolveCohortPlannedSemester.
  static const _seedTermName = 'HK1';
  static const _seedAcademicYear = '2026-2027';
  static const _nextTermName = 'HK2';

  /// Ban quan tri (Phong Dao tao) QT001..QT003.
  static const _adminNames = [
    'Nguyễn Thị Thu Hà',
    'Trần Minh Quang',
    'Lê Hoàng Phương',
  ];

  /// Giang vien GV11001..GV11006.
  static const _lecturerNames = [
    'Trần Quốc Bảo',
    'Nguyễn Thị Minh Thư',
    'Lê Văn Khánh',
    'Phạm Đức Thịnh',
    'Võ Thị Ngọc Hân',
    'Huỳnh Tấn Phát',
  ];

  static Future<void> run(Session session) async {
    final passwords = <AccountRole, String>{
      AccountRole.admin: Platform.environment['SEED_ADMIN_PASSWORD'] ?? '',
      AccountRole.lecturer:
          Platform.environment['SEED_LECTURER_PASSWORD'] ?? '',
      AccountRole.student: Platform.environment['SEED_STUDENT_PASSWORD'] ?? '',
    };
    for (final entry in passwords.entries) {
      if (entry.value.length < 16) {
        throw StateError(
          'Seed requires a 16+ character SEED_${entry.key.name.toUpperCase()}_PASSWORD.',
        );
      }
    }

    final catalog =
        jsonDecode(await _bundledFile('data/curricula.json').readAsString())
            as Map<String, dynamic>;
    _validateCatalog(catalog);
    final fixtureVersions = await _importCatalog(session, catalog);
    await _markOnsiteOnlyCourses(session);
    await _ensureRooms(session);
    stdout.writeln(
      '[SEED] Curriculum catalog ready: ${fixtureVersions.length} published '
      'versions from data/curricula.json.',
    );
    final admins = await _ensureAdmins(session, passwords[AccountRole.admin]!);
    final lecturers = await _ensureLecturers(
      session,
      passwords[AccountRole.lecturer]!,
    );
    final students = await _ensureStudents(
      session,
      fixtureVersions,
      passwords[AccountRole.student]!,
    );
    final term = await _ensureTerm(session);
    final sections = await _ensureSections(
      session,
      term,
      lecturers,
      students,
    );
    await _ensureEnrollments(
      session,
      term,
      students,
      sections,
    );
    await _ensureChats(session, students);
    await _ensureAudit(session, admins.first, students.first);
    final history = await _ensureAcademicHistory(session, lecturers, students);
    final nextTermSections = await _ensureNextTerm(session, lecturers);
    stdout.writeln(
      '[SEED] ${admins.length} admins, ${lecturers.length} lecturers, '
      '${students.length} students, '
      '${sections.values.fold<int>(0, (count, pair) => count + pair.length)} sections ready.',
    );
    stdout.writeln(
      '[SEED] History: ${history.terms} completed terms, '
      '${history.sections} sections, ${history.enrollments} graded enrollments '
      '(${history.failed} FAILED). Next term $_nextTermName $_seedAcademicYear: '
      '$nextTermSections DRAFT sections for auto assignment.',
    );
  }

  static File _bundledFile(String relativePath) {
    final fromCwd = File(relativePath);
    if (fromCwd.existsSync()) return fromCwd;
    final fromScript = File.fromUri(
      Platform.script.resolve('../$relativePath'),
    );
    if (fromScript.existsSync()) return fromScript;
    throw StateError('Missing bundled seed file: $relativePath');
  }

  static const _programs = {'CNTT', 'ATTT', 'KTDL', 'CNTT-JP'};

  /// Checks `data/curricula.json` (built from the 7 PDFs by
  /// scripts/build_curricula_catalog.py) before anything is written.
  static void _validateCatalog(Map<String, dynamic> catalog) {
    if (catalog['schemaVersion'] != 2) {
      throw StateError('curricula.json: unsupported schemaVersion.');
    }
    final programs = (catalog['programs'] as List)
        .map((p) => (p as Map<String, dynamic>)['code'] as String)
        .toSet();
    if (!programs.containsAll(_programs) || programs.length != 4) {
      throw StateError('curricula.json: expected programs $_programs.');
    }
    final keys = <String>{};
    for (final raw in catalog['versions'] as List) {
      final version = raw as Map<String, dynamic>;
      final program = version['program'] as String;
      final year = version['effectiveYear'] as int;
      final key = '$program/$year';
      if (!keys.add(key) ||
          !_programs.contains(program) ||
          !const {2023, 2026}.contains(year) ||
          (program == 'CNTT-JP' && year != 2026)) {
        throw StateError('curricula.json: invalid version $key.');
      }
      final groups = {
        for (final g in version['groups'] as List)
          (g as Map<String, dynamic>)['code'] as String: g,
      };
      final specializations = {
        for (final s in version['specializations'] as List)
          (s as Map<String, dynamic>)['code'] as String,
      };
      for (final g in groups.values) {
        final parent = g['parent'] as String?;
        final spec = g['specialization'] as String?;
        if ((parent != null && !groups.containsKey(parent)) ||
            (spec != null && !specializations.contains(spec)) ||
            !const {
              'REQUIRED',
              'ELECTIVE',
              'NON_DEGREE',
            }.contains(g['groupType'])) {
          throw StateError('curricula.json: bad group $key/${g['code']}.');
        }
      }
      final codes = <String>{};
      for (final c in version['courses'] as List) {
        final course = c as Map<String, dynamic>;
        final code = course['code'] as String;
        final credits = course['credits'] as int;
        final semester = course['semester'] as int;
        final memberships = course['groups'] as List;
        if (!codes.add(code) ||
            credits < 0 ||
            credits > 15 ||
            semester < 1 ||
            semester > 10 ||
            memberships.isEmpty ||
            memberships.any(
              (m) => !groups.containsKey((m as Map<String, dynamic>)['group']),
            )) {
          throw StateError('curricula.json: bad course $key/$code.');
        }
      }
    }
    if (keys.length != 7) {
      throw StateError('curricula.json must contain seven versions.');
    }
  }

  /// Faculty, the 4 programs, every course and the 7 PUBLISHED versions
  /// (groups, specializations, items, memberships, teaching plan and
  /// per-version prerequisites). A version that already exists is only
  /// checked, never rewritten, so edits made in the admin UI survive.
  static Future<Map<String, CurriculumVersion>> _importCatalog(
    Session session,
    Map<String, dynamic> catalog,
  ) async {
    final facultySpec = catalog['faculty'] as Map<String, dynamic>;
    final facultyCode = facultySpec['code'] as String;
    final faculty =
        await Faculty.db.findFirstRow(
          session,
          where: (t) => t.code.equals(facultyCode),
        ) ??
        await Faculty.db.insertRow(
          session,
          Faculty(code: facultyCode, name: facultySpec['name'] as String),
        );

    final curricula = <String, Curriculum>{};
    for (final raw in catalog['programs'] as List) {
      final spec = raw as Map<String, dynamic>;
      final code = spec['code'] as String;
      final existing = await Curriculum.db.findFirstRow(
        session,
        where: (t) => t.code.equals(code),
      );
      if (existing == null) {
        curricula[code] = await Curriculum.db.insertRow(
          session,
          Curriculum(
            code: code,
            name: spec['name'] as String,
            majorCode: spec['majorCode'] as String,
            majorName: spec['majorName'] as String?,
            status: 'ACTIVE',
            facultyId: faculty.id,
            trainingType: spec['trainingType'] as String,
          ),
        );
      } else if (existing.majorCode != spec['majorCode']) {
        throw StateError('Conflicting curriculum $code.');
      } else if (existing.facultyId != faculty.id ||
          existing.trainingType != spec['trainingType'] ||
          (existing.majorName == null && spec['majorName'] != null)) {
        curricula[code] = await Curriculum.db.updateRow(
          session,
          existing.copyWith(
            facultyId: faculty.id,
            trainingType: spec['trainingType'] as String,
            majorName: existing.majorName ?? spec['majorName'] as String?,
          ),
        );
      } else {
        curricula[code] = existing;
      }
    }

    final versions = (catalog['versions'] as List)
        .cast<Map<String, dynamic>>()
        .toList();
    final courseIds = await _upsertCourses(session, versions);

    final result = <String, CurriculumVersion>{};
    for (final spec in versions) {
      final program = spec['program'] as String;
      final curriculum = curricula[program]!;
      final versionCode = spec['versionCode'] as String;
      final courses = (spec['courses'] as List).cast<Map<String, dynamic>>();
      final existing = await CurriculumVersion.db.findFirstRow(
        session,
        where: (t) =>
            t.curriculumId.equals(curriculum.id!) &
            t.versionCode.equals(versionCode),
      );
      if (existing != null) {
        final itemCount = await CurriculumItem.db.count(
          session,
          where: (t) => t.curriculumVersionId.equals(existing.id!),
        );
        if (existing.status != CurriculumVersionStatus.published ||
            existing.effectiveYear != spec['effectiveYear'] ||
            itemCount != courses.length) {
          throw StateError(
            'Version $program/$versionCode differs from curricula.json; '
            'wipe the curriculum data before reseeding.',
          );
        }
        result['$program/${spec['effectiveYear']}'] = existing;
        continue;
      }
      result['$program/${spec['effectiveYear']}'] = await session.db
          .transaction(
            (tx) => _insertVersion(session, tx, curriculum, spec, courseIds),
          );
    }
    return result;
  }

  /// The chat, quoc phong va mon thi nghiem chi duoc hoc truc tiep.
  static Future<void> _markOnsiteOnlyCourses(Session session) =>
      Course.db.updateWhere(
        session,
        columnValues: (t) => [t.onlineAllowed(false)],
        where: (t) =>
            t.code.inSet(kOnsiteOnlyCourseCodes) & t.onlineAllowed.equals(true),
      );

  /// Phong hoc, san bai va nha thi dau tu data/rooms.json; phong da co giu
  /// nguyen.
  static Future<void> _ensureRooms(Session session) async {
    final data =
        jsonDecode(await _bundledFile('data/rooms.json').readAsString())
            as Map<String, dynamic>;
    final existing = {for (final r in await Room.db.find(session)) r.code};
    final missing = [
      for (final room in (data['rooms'] as List).cast<Map<String, dynamic>>())
        if (!existing.contains(normalizeRoom(room['code'] as String)))
          Room(
            code: normalizeRoom(room['code'] as String),
            building: room['building'] as String?,
            capacity: room['capacity'] as int,
          ),
    ];
    if (missing.isNotEmpty) await Room.db.insert(session, missing);
    stdout.writeln(
      '[SEED] Rooms ready: ${existing.length + missing.length} '
      '(${missing.length} added from data/rooms.json).',
    );
  }

  /// One Course row per code; name and credits come from the newest PDF.
  static Future<Map<String, int>> _upsertCourses(
    Session session,
    List<Map<String, dynamic>> versions,
  ) async {
    final newestFirst = [...versions]
      ..sort(
        (a, b) =>
            (b['effectiveYear'] as int).compareTo(a['effectiveYear'] as int),
      );
    final wanted = <String, Map<String, dynamic>>{};
    for (final version in newestFirst) {
      for (final course in version['courses'] as List) {
        final c = course as Map<String, dynamic>;
        wanted.putIfAbsent(c['code'] as String, () => c);
      }
    }
    final existing = {
      for (final course in await Course.db.find(
        session,
        where: (t) => t.code.inSet(wanted.keys.toSet()),
      ))
        course.code: course,
    };
    final ids = <String, int>{};
    for (final entry in wanted.entries) {
      final name = entry.value['name'] as String;
      final credits = entry.value['credits'] as int;
      var course = existing[entry.key];
      if (course == null) {
        course = await Course.db.insertRow(
          session,
          Course(code: entry.key, name: name, credits: credits, isActive: true),
        );
      } else if (course.name != name || course.credits != credits) {
        course = await Course.db.updateRow(
          session,
          course.copyWith(name: name, credits: credits),
        );
      }
      ids[entry.key] = course.id!;
    }
    return ids;
  }

  static Future<CurriculumVersion> _insertVersion(
    Session session,
    Transaction tx,
    Curriculum curriculum,
    Map<String, dynamic> spec,
    Map<String, int> courseIds,
  ) async {
    final admissionYears = (spec['admissionYears'] as List).cast<int>();
    final version = await CurriculumVersion.db.insertRow(
      session,
      CurriculumVersion(
        curriculumId: curriculum.id!,
        versionCode: spec['versionCode'] as String,
        effectiveYear: spec['effectiveYear'] as int,
        status: CurriculumVersionStatus.published,
        totalCreditsRequired: spec['totalCreditsRequired'] as int?,
        revision: 1,
        publishedAt: DateTime.now().toUtc(),
        admissionYearFrom: admissionYears.first,
        admissionYearTo: admissionYears.last,
        sourceFile: spec['sourceFile'] as String?,
        specializationStartSemester:
            spec['specializationStartSemester'] as int?,
      ),
      transaction: tx,
    );
    final versionId = version.id!;

    final specializationIds = <String, int>{};
    for (final raw in spec['specializations'] as List) {
      final s = raw as Map<String, dynamic>;
      final row = await Specialization.db.insertRow(
        session,
        Specialization(
          curriculumVersionId: versionId,
          code: s['code'] as String,
          name: s['name'] as String,
          startSemester: spec['specializationStartSemester'] as int,
        ),
        transaction: tx,
      );
      specializationIds[row.code] = row.id!;
    }

    final groupIds = <String, int>{};
    final groupTypes = <String, String>{};
    for (final raw in spec['groups'] as List) {
      final g = raw as Map<String, dynamic>;
      final code = g['code'] as String;
      final parent = g['parent'] as String?;
      if (parent != null && !groupIds.containsKey(parent)) {
        throw StateError('Group $code listed before its parent $parent.');
      }
      final row = await CurriculumGroup.db.insertRow(
        session,
        CurriculumGroup(
          curriculumVersionId: versionId,
          groupCode: code,
          groupName: g['name'] as String,
          groupOrder: g['order'] as int,
          parentGroupId: parent == null ? null : groupIds[parent],
          groupType: g['groupType'] as String,
          requiredCredits: g['credits'] as int?,
          minCourses: g['minCourses'] as int?,
          selectionNote: g['selectionNote'] as String?,
          specializationId: specializationIds[g['specialization']],
        ),
        transaction: tx,
      );
      groupIds[code] = row.id!;
      groupTypes[code] = row.groupType;
    }

    final courses = (spec['courses'] as List).cast<Map<String, dynamic>>();
    final items = await CurriculumItem.db.insert(
      session,
      [
        for (var i = 0; i < courses.length; i++)
          () {
            final c = courses[i];
            final primary =
                ((c['groups'] as List).first as Map<String, dynamic>)['group']
                    as String;
            return CurriculumItem(
              curriculumVersionId: versionId,
              courseId: courseIds[c['code']]!,
              semester: c['semester'] as int,
              isRequired: groupTypes[primary] == 'REQUIRED',
              groupId: groupIds[primary],
              itemOrder: i + 1,
              credits: c['credits'] as int,
              theoryCredits: c['theoryCredits'] as int?,
              practiceCredits: c['practiceCredits'] as int?,
              theoryPeriods: c['theoryPeriods'] as int?,
              practicePeriods: c['practicePeriods'] as int?,
              countsTowardDegree: c['countsTowardDegree'] as bool,
              teachingPhase: c['teachingPhase'] as int?,
              isScheduled: c['isScheduled'] as bool,
              courseName: c['name'] as String,
            );
          }(),
      ],
      transaction: tx,
    );
    final itemByCode = <String, CurriculumItem>{
      for (var i = 0; i < courses.length; i++)
        courses[i]['code'] as String: items[i],
    };

    await CurriculumItemMembership.db.insert(
      session,
      [
        for (final c in courses)
          for (final m in (c['groups'] as List).cast<Map<String, dynamic>>())
            CurriculumItemMembership(
              curriculumItemId: itemByCode[c['code']]!.id!,
              groupId: groupIds[m['group']]!,
            ),
      ],
      transaction: tx,
    );

    final plan = (spec['plan'] as List).cast<Map<String, dynamic>>();
    await CurriculumPlanSlot.db.insert(
      session,
      [
        for (var i = 0; i < plan.length; i++)
          CurriculumPlanSlot(
            curriculumVersionId: versionId,
            semester: plan[i]['semester'] as int,
            teachingPhase: plan[i]['teachingPhase'] as int?,
            label: plan[i]['label'] as String,
            credits: plan[i]['credits'] as int,
            groupId: groupIds[plan[i]['group']],
            specializationId: specializationIds[plan[i]['specialization']],
            slotOrder: i + 1,
            slotType: plan[i]['courseCode'] == null ? 'ELECTIVE' : 'COURSE',
            courseId: courseIds[plan[i]['courseCode']],
          ),
      ],
      transaction: tx,
    );

    final relations = <Prerequisite>[];
    final seen = <String>{};
    for (final c in courses) {
      final courseId = courseIds[c['code']]!;
      for (final (field, type) in const [
        ('prerequisites', 'PREREQUISITE'),
        ('corequisites', 'COREQUISITE'),
      ]) {
        for (final code in (c[field] as List).cast<String>()) {
          final otherId = courseIds[code];
          if (otherId == null || otherId == courseId) {
            stdout.writeln(
              '[SEED] Skipped $type ${c['code']} -> $code '
              '(${spec['program']}/${spec['versionCode']}): unknown course.',
            );
            continue;
          }
          if (!seen.add('$courseId/$otherId')) continue;
          relations.add(
            Prerequisite(
              courseId: courseId,
              prerequisiteCourseId: otherId,
              curriculumVersionId: versionId,
              relationType: type,
            ),
          );
        }
      }
    }
    if (relations.isNotEmpty) {
      await Prerequisite.db.insert(session, relations, transaction: tx);
    }
    final semesterNumbers = plan.map((p) => p['semester'] as int).toSet();
    if (semesterNumbers.isNotEmpty) {
      await CurriculumSemester.db.insert(session, [
        for (final number in semesterNumbers)
          CurriculumSemester(
            curriculumVersionId: versionId,
            semesterNumber: number,
          ),
      ], transaction: tx);
    }
    final roadmapRelations = (spec['roadmapRelations'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    if (roadmapRelations.isNotEmpty) {
      await CurriculumCourseRelation.db.insert(session, [
        for (final r in roadmapRelations)
          CurriculumCourseRelation(
            curriculumVersionId: versionId,
            courseId: courseIds[r['courseCode']]!,
            relatedCourseId: courseIds[r['relatedCourseCode']]!,
            relationType: r['relationType'] as String,
            displayOrder: r['displayOrder'] as int?,
            sourcePage: r['sourcePage'] as int?,
          ),
      ], transaction: tx);
    }
    return version;
  }

  static Future<List<UserAccount>> _ensureAdmins(
    Session session,
    String password,
  ) async {
    final admins = <UserAccount>[];
    for (var number = 1; number <= 3; number++) {
      final code = _adminCode(number);
      final email = _schoolEmail(code);
      await _moveSeedEmail(
        session,
        'dev-pdf-admin-$number@$_accountDomain',
        email,
      );
      var account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(email),
      );
      final name = _adminNames[number - 1];
      if (account == null) {
        final id = await SchoolAccountProvisioner.create(
          session,
          email: email,
          password: password,
          name: name,
          role: AccountRole.admin,
        );
        account = await UserAccount.db.findById(session, id);
      } else {
        account = await _renameLegacyAccount(session, account, name);
      }
      if (account == null ||
          account.role != AccountRole.admin ||
          account.status != AccountStatus.active ||
          (account.adminCode != null &&
              account.adminCode != code &&
              !account.adminCode!.startsWith('DEV-'))) {
        throw StateError('Conflicting seed admin account $email.');
      }
      if (account.adminCode != code) {
        account = await UserAccount.db.updateRow(
          session,
          account.copyWith(adminCode: code, updatedAt: DateTime.now().toUtc()),
        );
      }
      admins.add(account);
    }
    return admins;
  }

  static Future<List<Lecturer>> _ensureLecturers(
    Session session,
    String password,
  ) async {
    final lecturers = <Lecturer>[];
    for (var number = 1; number <= 6; number++) {
      final code = _lecturerCode(number);
      final email = _schoolEmail(code);
      await _moveSeedEmail(
        session,
        'dev-pdf-lecturer-$number@$_accountDomain',
        email,
      );
      var account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(email),
      );
      final name = _lecturerNames[number - 1];
      if (account == null) {
        await SchoolAccountProvisioner.create(
          session,
          email: email,
          password: password,
          name: name,
          role: AccountRole.lecturer,
          lecturerCode: code,
        );
        account = await UserAccount.db.findFirstRow(
          session,
          where: (t) => t.schoolEmail.equals(email),
        );
      } else {
        account = await _renameLegacyAccount(session, account, name);
      }
      final lecturer = account == null
          ? null
          : await _renameLecturer(session, account.id!, code);
      if (account == null ||
          account.role != AccountRole.lecturer ||
          account.status != AccountStatus.active ||
          lecturer == null ||
          lecturer.userAccountId != account.id ||
          lecturer.teachingStatus != LecturerStatus.active) {
        throw StateError('Conflicting seed lecturer $code.');
      }
      lecturers.add(lecturer);
    }
    return lecturers;
  }

  static Future<List<Student>> _ensureStudents(
    Session session,
    Map<String, CurriculumVersion> fixtureVersions,
    String password,
  ) async {
    final specs = <({String program, int year})>[
      for (final year in [2023, 2024, 2025, 2026])
        for (final program in ['CNTT', 'ATTT', 'KTDL'])
          (program: program, year: year),
      (program: 'CNTT-JP', year: 2026),
    ];
    final students = <Student>[];
    for (final spec in specs) {
      final sourceYear = spec.year <= 2025 ? 2023 : 2026;
      final version = fixtureVersions['${spec.program}/$sourceYear'];
      if (version == null) {
        throw StateError('No fixture ${spec.program}/$sourceYear.');
      }
      for (var number = 1; number <= 2; number++) {
        final suffix = number.toString().padLeft(2, '0');
        // Login key of earlier seeds (`@example.test`), moved to the MSSV
        // email below.
        final legacyKey = 'DEV-PDF-${spec.year}-${spec.program}-$suffix';
        final code = _studentCode(
          spec.year,
          spec.program,
          number + (spec.program == 'CNTT-JP' ? 2 : 0),
        );
        final email = _schoolEmail(code);
        await _moveSeedEmail(
          session,
          '${legacyKey.toLowerCase()}@$_accountDomain',
          email,
        );
        var account = await UserAccount.db.findFirstRow(
          session,
          where: (t) => t.schoolEmail.equals(email),
        );
        final name = _personName(int.parse(code));
        if (account != null) {
          account = await _renameLegacyAccount(session, account, name);
        }
        if (account == null) {
          await SchoolAccountProvisioner.create(
            session,
            email: email,
            password: password,
            name: name,
            role: AccountRole.student,
            studentCode: code,
            curriculumVersionId: version.id!,
            curriculumCode: spec.program,
            admissionYear: spec.year,
          );
          account = await UserAccount.db.findFirstRow(
            session,
            where: (t) => t.schoolEmail.equals(email),
          );
        }
        final student = account == null
            ? null
            : await _renameStudent(session, account.id!, code);
        if (account == null ||
            account.role != AccountRole.student ||
            account.status != AccountStatus.active ||
            student == null ||
            student.userAccountId != account.id ||
            student.curriculumVersionId != version.id ||
            student.admissionYear != spec.year ||
            student.academicStatus != 'STUDYING') {
          throw StateError('Conflicting seed student $code.');
        }
        students.add(
          await _assignSeedSpecialization(
            session,
            student,
            spec.program,
            number,
          ),
        );
      }
    }
    return students;
  }

  static Future<AcademicTerm> _ensureTerm(Session session) async {
    final existing = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(_seedAcademicYear) &
          t.termName.equals(_seedTermName),
    );
    final start = DateTime.utc(2026, 9, 1);
    final end = DateTime.utc(2027, 1, 31, 23, 59, 59);
    // Dot 1 truoc khi hoc ky bat dau; dot 2 de mo den gan cuoi ky de demo
    // dang ky. Nam 1, 2 mo sau nam 3+ mot ngay, cung ket thuc.
    final round1Senior = start.subtract(const Duration(days: 21));
    final round1End = start.subtract(const Duration(days: 8));
    final round2Senior = start.add(const Duration(days: 56));
    final round2End = end.subtract(const Duration(days: 7));
    const oneDay = Duration(days: 1);
    if (existing != null) {
      if (existing.startAt != start ||
          existing.endAt != end ||
          existing.maxCreditsPerTerm != 28 ||
          existing.phase1StartAt != start ||
          existing.phase1EndAt != start.add(const Duration(days: 69)) ||
          existing.phase2StartAt != start.add(const Duration(days: 70)) ||
          existing.phase2EndAt != end) {
        throw StateError(
          'Conflicting academic term $_seedTermName $_seedAcademicYear.',
        );
      }
      if (existing.round1SeniorStartAt != round1Senior ||
          existing.round1JuniorStartAt != round1Senior.add(oneDay) ||
          existing.round1EndAt != round1End ||
          existing.round2SeniorStartAt != round2Senior ||
          existing.round2JuniorStartAt != round2Senior.add(oneDay) ||
          existing.round2EndAt != round2End) {
        return AcademicTerm.db.updateRow(
          session,
          existing.copyWith(
            round1SeniorStartAt: round1Senior,
            round1JuniorStartAt: round1Senior.add(oneDay),
            round1EndAt: round1End,
            round2SeniorStartAt: round2Senior,
            round2JuniorStartAt: round2Senior.add(oneDay),
            round2EndAt: round2End,
          ),
        );
      }
      return existing;
    }
    final now = DateTime.now().toUtc();
    final active = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) => t.status.equals('ACTIVE'),
    );
    final status = now.isAfter(end)
        ? 'COMPLETED'
        : now.isBefore(start) || active != null
        ? 'PLANNED'
        : 'ACTIVE';
    return AcademicTerm.db.insertRow(
      session,
      AcademicTerm(
        academicYear: _seedAcademicYear,
        termName: _seedTermName,
        status: status,
        maxCreditsPerTerm: 28,
        startAt: start,
        endAt: end,
        phase1StartAt: start,
        phase1EndAt: start.add(const Duration(days: 69)),
        phase2StartAt: start.add(const Duration(days: 70)),
        phase2EndAt: end,
        round1SeniorStartAt: round1Senior,
        round1JuniorStartAt: round1Senior.add(oneDay),
        round1EndAt: round1End,
        round2SeniorStartAt: round2Senior,
        round2JuniorStartAt: round2Senior.add(oneDay),
        round2EndAt: round2End,
      ),
    );
  }

  static Future<Map<int, List<CourseSection>>> _ensureSections(
    Session session,
    AcademicTerm term,
    List<Lecturer> lecturers,
    List<Student> students,
  ) async {
    final courseIds = <int>{};
    for (final student in students) {
      final semester = (2026 - student.admissionYear!) * 2 + 1;
      final items = await _seedStudyPlan(session, student);
      courseIds.addAll(
        items
            .where((item) => item.semester == semester)
            .map((item) => item.courseId),
      );
    }
    final courses = await Course.db.find(
      session,
      where: (t) => t.id.inSet(courseIds),
      orderBy: (t) => t.code,
    );
    if (courses.length != courseIds.length || courses.isEmpty) {
      throw StateError('Seed sections reference missing courses.');
    }
    final sections = <int, List<CourseSection>>{};
    final allForTerm = await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(term.id!),
    );
    final allIds = allForTerm.map((section) => section.id!).toSet();
    final slots = allIds.isEmpty
        ? <TimetableSlot>[]
        : await TimetableSlot.db.find(
            session,
            where: (t) => t.courseSectionId.inSet(allIds),
          );
    final bySectionId = {
      for (final section in allForTerm) section.id!: section,
    };
    final occupied = <({int lecturerId, int phase, WeeklySlot slot})>[
      for (final slot in slots)
        if (bySectionId[slot.courseSectionId] case final section?)
          (
            lecturerId: section.lecturerId,
            phase: section.teachingPhase,
            slot: timetableSlot(slot),
          ),
    ];
    final sectionsByCode = {for (final s in allForTerm) s.sectionCode: s};
    final slotsBySection = <int, List<TimetableSlot>>{};
    for (final slot in slots) {
      slotsBySection.putIfAbsent(slot.courseSectionId, () => []).add(slot);
    }
    for (var index = 0; index < courses.length; index++) {
      final course = courses[index];
      final pair = <CourseSection>[];
      for (var copy = 0; copy < 2; copy++) {
        final phase = copy + 1;
        final lecturer = lecturers[(index * 2 + copy) % lecturers.length];
        final sectionCode = _sectionCode(course.code, copy + 1);
        var section = sectionsByCode[sectionCode];
        if (section == null) {
          section = await CourseSection.db.insertRow(
            session,
            CourseSection(
              courseId: course.id!,
              termId: term.id!,
              teachingPhase: phase,
              lecturerId: lecturer.id!,
              sectionCode: sectionCode,
              capacity: 40,
              minimumEnrollment: 1,
              reservedSeats: 4,
              status: term.status == 'ACTIVE' ? 'OPEN' : 'DRAFT',
              createdAt: term.startAt.subtract(const Duration(days: 30)),
            ),
          );
        } else if (section.courseId != course.id ||
            section.termId != term.id ||
            section.teachingPhase != phase) {
          // Giang vien co the da doi theo bo mon (_DepartmentSeed) hoac do
          // Admin phan cong lai: khong coi la xung dot.
          throw StateError('Conflicting seed section $sectionCode.');
        }
        final priorSlots = slotsBySection[section.id!] ?? [];
        if (priorSlots.isEmpty) {
          WeeklySlot? free;
          for (var day = 1; day <= 7 && free == null; day++) {
            for (var start = 1; start <= 11; start += 2) {
              final candidate = (day: day, start: start, end: start + 1);
              if (occupied.any(
                (used) =>
                    used.lecturerId == lecturer.id &&
                    used.phase == phase &&
                    weeklySlotsOverlap(used.slot, candidate),
              )) {
                continue;
              }
              free = candidate;
              break;
            }
          }
          if (free == null) {
            throw StateError('No free timetable slot for $sectionCode.');
          }
          await TimetableSlot.db.insertRow(
            session,
            TimetableSlot(
              courseSectionId: section.id!,
              dayOfWeek: free.day,
              startPeriod: free.start,
              endPeriod: free.end,
              room: _room(index * 2 + copy),
            ),
          );
          occupied.add((lecturerId: lecturer.id!, phase: phase, slot: free));
        } else if (priorSlots.length != 1) {
          throw StateError(
            'Seed section $sectionCode has unexpected timetable.',
          );
        }
        _seedSectionIds.add(section.id!);
        pair.add(section);
      }
      sections[course.id!] = pair;
    }
    return sections;
  }

  static Future<void> _ensureEnrollments(
    Session session,
    AcademicTerm term,
    List<Student> students,
    Map<int, List<CourseSection>> sections,
  ) async {
    final sectionIds = sections.values
        .expand((pair) => pair)
        .map((section) => section.id!)
        .toSet();
    final slots = await TimetableSlot.db.find(
      session,
      where: (t) => t.courseSectionId.inSet(sectionIds),
    );
    final slotBySection = <int, TimetableSlot>{
      for (final slot in slots) slot.courseSectionId: slot,
    };
    if (slotBySection.length != sectionIds.length) {
      throw StateError(
        'Each seed section needs exactly one timetable slot.',
      );
    }
    final seedRegisteredAt = term.startAt.subtract(const Duration(days: 14));
    for (final student in students) {
      final existingEnrollments = await Enrollment.db.find(
        session,
        where: (t) => t.studentId.equals(student.id!),
      );
      final chosenSections = <CourseSection>[];
      final semester = (2026 - student.admissionYear!) * 2 + 1;
      final items = (await _seedStudyPlan(
        session,
        student,
      )).where((item) => item.semester == semester).toList();
      var created = 0;
      for (final item in items) {
        final pair = sections[item.courseId];
        if (pair == null || pair.length != 2) continue;
        final preferred = _isSecondFixture(student) ? [pair[1], pair[0]] : pair;
        CourseSection? section;
        for (final candidate in preferred) {
          final candidateSlot = slotBySection[candidate.id!]!;
          if (chosenSections.any((chosen) {
            if (chosen.teachingPhase != candidate.teachingPhase) {
              return false;
            }
            return weeklySlotsOverlap(
              timetableSlot(slotBySection[chosen.id!]!),
              timetableSlot(candidateSlot),
            );
          })) {
            continue;
          }
          section = candidate;
          break;
        }
        if (section == null) continue;
        // Moi luot hoc cua mon nay (ca luot da huy khi sinh vien doi/huy lop
        // trong app). Chi luot con hieu luc moi duoc tinh la trung.
        final history = existingEnrollments
            .where(
              (enrollment) => pair.any((s) => s.id == enrollment.sectionId),
            )
            .toList();
        final active = history
            .where((e) => !_cancelledStatuses.contains(e.status))
            .toList();
        if (active.length > 1) {
          throw StateError(
            'Duplicate seed enrollment for ${student.studentCode}.',
          );
        }
        final existing = active.firstOrNull;
        // Sinh vien da doi/huy lop qua app: giu nguyen lua chon do.
        final changedInApp =
            history.length > 1 ||
            history.any((e) => e.registeredAt != seedRegisteredAt);
        if (existing == null && history.isNotEmpty) {
          // Da huy mon nay qua app: khong dang ky lai.
          created++;
          if (created >= 2) break;
          continue;
        }
        if (existing == null) {
          await Enrollment.db.insertRow(
            session,
            Enrollment(
              studentId: student.id!,
              sectionId: section.id!,
              enrollmentType: 'REGULAR',
              status: 'ENROLLED',
              registrationOrigin: RegistrationOrigin.initial,
              source: EnrollmentSource.selfRegistered,
              registeredAt: seedRegisteredAt,
              gradeStatus: 'NOT_ENTERED',
              resultStatus: 'PENDING',
            ),
          );
        } else if (existing.enrollmentType != 'REGULAR') {
          throw StateError(
            'Conflicting seed enrollment for ${student.studentCode}.',
          );
        } else if (existing.status != 'ENROLLED' ||
            existing.gradeStatus != 'NOT_ENTERED' ||
            changedInApp) {
          // Da co diem hoac sinh vien da doi lop qua app: giu nguyen lop.
          section = pair.firstWhere((s) => s.id == existing.sectionId);
        } else if (existing.sectionId != section.id) {
          await Enrollment.db.updateRow(
            session,
            existing.copyWith(sectionId: section.id!),
          );
        }
        chosenSections.add(section);
        created++;
        if (created >= 2) break;
      }
      if (created != 2) {
        throw StateError(
          'Need two nonconflicting courses for ${student.studentCode}.',
        );
      }
    }
  }

  /// Luot hoc khong con hieu luc (huy/doi lop, lop bi huy).
  static const _cancelledStatuses = {'CANCELLED', 'SECTION_CANCELLED'};

  static Future<void> _ensureChats(
    Session session,
    List<Student> students,
  ) async {
    for (final student in students) {
      const title = _chatTitle;
      var conversation = await ChatbotConversation.db.findFirstRow(
        session,
        where: (t) => t.studentId.equals(student.id!) & t.title.equals(title),
      );
      if (conversation == null) {
        final now = DateTime.now().toUtc();
        conversation = await ChatbotConversation.db.insertRow(
          session,
          ChatbotConversation(
            studentId: student.id!,
            title: title,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      final requestId = 'web-${student.studentCode}-20261115-01';
      final request = await ChatbotRequest.db.findFirstRow(
        session,
        where: (t) =>
            t.studentId.equals(student.id!) &
            t.conversationId.equals(conversation!.id!),
      );
      if (request == null) {
        await ChatbotRequest.db.insertRow(
          session,
          ChatbotRequest(
            studentId: student.id!,
            conversationId: conversation.id!,
            clientRequestId: requestId,
            question: _chatQuestion,
            answer: _chatAnswer,
            createdAt: conversation.createdAt,
          ),
        );
      } else if (request.conversationId != conversation.id) {
        throw StateError(
          'Conflicting seed chat request for ${student.studentCode}.',
        );
      }
      final messages = await ChatbotMessage.db.find(
        session,
        where: (t) => t.conversationId.equals(conversation!.id!),
      );
      if (messages.isEmpty) {
        await ChatbotMessage.db.insert(
          session,
          [
            ChatbotMessage(
              conversationId: conversation.id!,
              role: ChatbotMessageRole.user,
              content: _chatQuestion,
              createdAt: conversation.createdAt,
            ),
            ChatbotMessage(
              conversationId: conversation.id!,
              role: ChatbotMessageRole.assistant,
              content: _chatAnswer,
              createdAt: conversation.createdAt.add(const Duration(seconds: 1)),
            ),
          ],
        );
      }
    }
  }

  static const _chatTitle = 'Tư vấn đăng ký học phần HK1 2026-2027';
  static const _chatQuestion = 'Em nên đăng ký những môn nào trong học kỳ này?';
  static const _chatAnswer =
      'Theo kế hoạch đào tạo của chương trình bạn đang theo học, học kỳ này '
      'bạn nên ưu tiên các môn bắt buộc của học kỳ hiện tại. Bạn có thể xem '
      'danh sách lớp học phần đang mở ở mục Đăng ký học phần.';

  /// Nhat ky quan tri mau: Phong Dao tao tao hoc ky hien tai (cung dinh dang
  /// voi AuditService). Tim theo hanh dong + noi dung de khong ghi trung.
  static Future<void> _ensureAudit(
    Session session,
    UserAccount admin,
    Student student,
  ) async {
    const action = AuditService.termCreated;
    const details = 'Tạo học kỳ $_seedTermName năm học $_seedAcademicYear';
    final existing = await AuditLog.db.findFirstRow(
      session,
      where: (t) => t.action.equals(action) & t.details.equals(details),
    );
    if (existing != null) return;
    await AuditLog.db.insertRow(
      session,
      AuditLog(
        actorUserAccountId: admin.id!,
        action: action,
        createdAt: DateTime.utc(2026, 7, 15, 2, 30),
        details: details,
      ),
    );
  }

  /// Completed terms 2023-2024 .. 2025-2026 with PUBLISHED grades so that
  /// academic progress, prerequisites, RETAKE plans and recommendations have
  /// real history. Students ending in `-02` fail the last required course of
  /// semester 1 (score 3.5) to exercise the FAILED/RETAKE path.
  static Future<({int terms, int sections, int enrollments, int failed})>
  _ensureAcademicHistory(
    Session session,
    List<Lecturer> lecturers,
    List<Student> students,
  ) async {
    var termCount = 0;
    var sectionCount = 0;
    var enrollmentCount = 0;
    var failedCount = 0;
    final itemsByStudent = <int, List<CurriculumItem>>{
      for (final student in students)
        student.id!: await _seedStudyPlan(session, student),
    };
    for (var year = 2023; year <= 2025; year++) {
      for (var half = 1; half <= 2; half++) {
        final cohorts = students
            .where((s) => (s.admissionYear ?? 9999) <= year)
            .toList();
        if (cohorts.isEmpty) continue;
        final term = await _ensureHistoryTerm(session, year, half);
        termCount++;
        // Required courses each student took in this term.
        final plan = <Student, List<CurriculumItem>>{};
        final courseIds = <int>{};
        for (final student in cohorts) {
          final semester = (year - student.admissionYear!) * 2 + half;
          final items = itemsByStudent[student.id!]!
              .where((item) => item.semester == semester)
              .toList();
          plan[student] = items;
          courseIds.addAll(items.map((item) => item.courseId));
        }
        if (courseIds.isEmpty) continue;
        final courses = await Course.db.find(
          session,
          where: (t) => t.id.inSet(courseIds),
          orderBy: (t) => t.code,
        );
        if (courses.length > 72) {
          throw StateError('Too many history courses in ${term.termName}.');
        }
        final existingSections = {
          for (final s in await CourseSection.db.find(
            session,
            where: (t) => t.termId.equals(term.id!),
          ))
            s.sectionCode: s,
        };
        final sectionByCourse = <int, CourseSection>{};
        for (var index = 0; index < courses.length; index++) {
          final course = courses[index];
          final code = _sectionCode(course.code, 1);
          final lecturer = lecturers[index % lecturers.length];
          // One distinct weekly slot per section inside the term: no student
          // or lecturer overlap (36 slots per teaching phase).
          final phase = index < 36 ? 1 : 2;
          final local = index % 36;
          var section = existingSections[code];
          if (section == null) {
            section = await CourseSection.db.insertRow(
              session,
              CourseSection(
                courseId: course.id!,
                termId: term.id!,
                teachingPhase: phase,
                lecturerId: lecturer.id!,
                sectionCode: code,
                capacity: 60,
                minimumEnrollment: 1,
                reservedSeats: 0,
                status: 'COMPLETED',
                createdAt: term.startAt.subtract(const Duration(days: 30)),
                gradeEntryStartAt: term.endAt.subtract(
                  const Duration(days: 14),
                ),
                gradeEntryEndAt: term.endAt.add(const Duration(days: 7)),
              ),
            );
            await TimetableSlot.db.insertRow(
              session,
              TimetableSlot(
                courseSectionId: section.id!,
                dayOfWeek: local % 6 + 1,
                startPeriod: (local ~/ 6) * 2 + 1,
                endPeriod: (local ~/ 6) * 2 + 2,
                room: _room(index),
              ),
            );
            sectionCount++;
          } else if (section.courseId != course.id) {
            throw StateError('Conflicting history section $code.');
          }
          _seedSectionIds.add(section.id!);
          sectionByCourse[course.id!] = section;
        }
        final publishedAt = term.endAt.add(const Duration(days: 14));
        for (final entry in plan.entries) {
          final student = entry.key;
          final semester1Items = itemsByStudent[student.id!]!
              .where((item) => item.semester == 1)
              .toList();
          final failCourseId =
              _isSecondFixture(student) && semester1Items.isNotEmpty
              ? semester1Items.last.courseId
              : null;
          for (final item in entry.value) {
            final section = sectionByCourse[item.courseId]!;
            final existing = await Enrollment.db.findFirstRow(
              session,
              where: (t) =>
                  t.studentId.equals(student.id!) &
                  t.sectionId.equals(section.id!),
            );
            if (existing != null) continue;
            final failed = item.courseId == failCourseId;
            final score = failed
                ? 3.5
                : 5.0 + ((student.id! * 7 + item.courseId * 3) % 46) / 10;
            await Enrollment.db.insertRow(
              session,
              Enrollment(
                studentId: student.id!,
                sectionId: section.id!,
                enrollmentType: 'REGULAR',
                status: 'COMPLETED',
                registrationOrigin: RegistrationOrigin.initial,
                source: EnrollmentSource.selfRegistered,
                registeredAt: term.startAt.subtract(const Duration(days: 14)),
                submittedAt: term.endAt.add(const Duration(days: 3)),
                score: score,
                gradeStatus: 'PUBLISHED',
                resultStatus: failed ? 'FAILED' : 'PASSED',
                publishedAt: publishedAt,
                enteredByLecturerId: section.lecturerId,
              ),
            );
            enrollmentCount++;
            if (failed) failedCount++;
          }
        }
      }
    }
    return (
      terms: termCount,
      sections: sectionCount,
      enrollments: enrollmentCount,
      failed: failedCount,
    );
  }

  static Future<AcademicTerm> _ensureHistoryTerm(
    Session session,
    int year,
    int half,
  ) async {
    final academicYear = '$year-${year + 1}';
    final termName = 'HK$half';
    final existing = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(academicYear) & t.termName.equals(termName),
    );
    if (existing != null) {
      if (existing.status != 'COMPLETED') {
        throw StateError('History term $academicYear/$termName not COMPLETED.');
      }
      return existing;
    }
    final start = half == 1
        ? DateTime.utc(year, 9, 1)
        : DateTime.utc(year + 1, 2, 15);
    final end = half == 1
        ? DateTime.utc(year + 1, 1, 31, 23, 59, 59)
        : DateTime.utc(year + 1, 6, 30, 23, 59, 59);
    final phase1End = start.add(const Duration(days: 69));
    return AcademicTerm.db.insertRow(
      session,
      AcademicTerm(
        academicYear: academicYear,
        termName: termName,
        status: 'COMPLETED',
        maxCreditsPerTerm: 28,
        startAt: start,
        endAt: end,
        phase1StartAt: start,
        phase1EndAt: phase1End,
        phase2StartAt: phase1End.add(const Duration(days: 1)),
        phase2EndAt: end,
        round1SeniorStartAt: start.subtract(const Duration(days: 21)),
        round1JuniorStartAt: start.subtract(const Duration(days: 20)),
        round1EndAt: start.subtract(const Duration(days: 14)),
        round2SeniorStartAt: start.subtract(const Duration(days: 7)),
        round2JuniorStartAt: start.subtract(const Duration(days: 6)),
        round2EndAt: start.add(const Duration(days: 7)),
      ),
    );
  }

  /// Grade entry windows for lecturer GV11001 in HK1 2026-2027: one section with
  /// students open now, one already expired (so a grade extension can be
  /// requested). Runs after the department step, which may move sections to
  /// another lecturer. Only sets unset windows, plus the open window when the
  /// lecturer has none (and that section has no grade or extension yet).
  static Future<void> ensureGradeEntryFixtures(Session session) async {
    final term = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(_seedAcademicYear) &
          t.termName.equals(_seedTermName),
    );
    final lecturer = await Lecturer.db.findFirstRow(
      session,
      where: (t) => t.lecturerCode.equals(_lecturerCode(1)),
    );
    if (term == null || lecturer == null) return;
    final sections = await CourseSection.db.find(
      session,
      where: (t) =>
          t.termId.equals(term.id!) &
          t.lecturerId.equals(lecturer.id!) &
          t.status.notEquals('CANCELLED'),
      orderBy: (t) => t.sectionCode,
    );
    final withStudents = <CourseSection>[];
    for (final section in sections) {
      final count = await Enrollment.db.count(
        session,
        where: (t) =>
            t.sectionId.equals(section.id!) & t.status.equals('ENROLLED'),
      );
      if (count > 0) withStudents.add(section);
    }
    final open = (
      start: term.startAt,
      end: term.endAt.add(const Duration(days: 30)),
    );
    final expired = (
      start: term.startAt,
      end: term.startAt.add(const Duration(days: 30)),
    );
    bool isOpen(CourseSection s) => s.gradeEntryEndAt == open.end;
    bool isExpired(CourseSection s) => s.gradeEntryEndAt == expired.end;

    Future<void> setWindow(
      CourseSection section,
      ({DateTime start, DateTime end}) window,
    ) async {
      final updated = await CourseSection.db.updateRow(
        session,
        section.copyWith(
          gradeEntryStartAt: window.start,
          gradeEntryEndAt: window.end,
          updatedAt: DateTime.now().toUtc(),
        ),
      );
      withStudents[withStudents.indexOf(section)] = updated;
    }

    if (!withStudents.any(isOpen)) {
      final target = withStudents.where((s) {
        return s.gradeExtensionActivatedAt == null &&
            s.gradeReopenStartAt == null;
      }).firstOrNull;
      if (target != null &&
          !await GradeService.hasGrades(session, target.id!)) {
        await setWindow(target, open);
      }
    }
    if (!withStudents.any(isExpired)) {
      final target = withStudents
          .where((s) => s.gradeEntryStartAt == null)
          .firstOrNull;
      if (target != null) await setWindow(target, expired);
    }
  }

  /// PLANNED `HK2` 2026-2027 whose windows do not overlap HK1, plus
  /// two DRAFT sections of the first required semester-2 course of CNTT 2026
  /// so preview/confirm auto assignment has a valid cohort and sections.
  static Future<int> _ensureNextTerm(
    Session session,
    List<Lecturer> lecturers,
  ) async {
    var term = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(_seedAcademicYear) &
          t.termName.equals(_nextTermName),
    );
    final start = DateTime.utc(2027, 2, 15);
    final end = DateTime.utc(2027, 6, 30, 23, 59, 59);
    term ??= await AcademicTerm.db.insertRow(
      session,
      AcademicTerm(
        academicYear: _seedAcademicYear,
        termName: _nextTermName,
        status: 'PLANNED',
        maxCreditsPerTerm: 28,
        startAt: start,
        endAt: end,
        phase1StartAt: start,
        phase1EndAt: start.add(const Duration(days: 69)),
        phase2StartAt: start.add(const Duration(days: 70)),
        phase2EndAt: end,
        round1SeniorStartAt: DateTime.utc(2027, 2, 1),
        round1JuniorStartAt: DateTime.utc(2027, 2, 2),
        round1EndAt: DateTime.utc(2027, 2, 7, 23, 59, 59),
        round2SeniorStartAt: DateTime.utc(2027, 2, 8),
        round2JuniorStartAt: DateTime.utc(2027, 2, 9),
        round2EndAt: DateTime.utc(2027, 2, 14, 23, 59, 59),
      ),
    );
    final curriculum = await Curriculum.db.findFirstRow(
      session,
      where: (t) => t.code.equals('CNTT'),
    );
    final version = curriculum == null
        ? null
        : await CurriculumVersion.db.findFirstRow(
            session,
            where: (t) =>
                t.curriculumId.equals(curriculum.id!) &
                t.versionCode.equals('2026'),
          );
    if (version == null) {
      throw StateError('Missing CNTT 2026 version for $_nextTermName.');
    }
    final item = await CurriculumItem.db.findFirstRow(
      session,
      where: (t) =>
          t.curriculumVersionId.equals(version.id!) &
          t.semester.equals(2) &
          t.isRequired.equals(true),
      orderBy: (t) => t.itemOrder,
    );
    final course = item == null
        ? null
        : await Course.db.findById(session, item.courseId);
    if (course == null) {
      throw StateError('No semester-2 course for $_nextTermName.');
    }
    var created = 0;
    for (var copy = 0; copy < 2; copy++) {
      final code = _sectionCode(course.code, copy + 1);
      final existing = await CourseSection.db.findFirstRow(
        session,
        where: (t) => t.termId.equals(term!.id!) & t.sectionCode.equals(code),
      );
      if (existing != null) {
        if (existing.courseId != course.id) {
          throw StateError('Conflicting next-term section $code.');
        }
        _seedSectionIds.add(existing.id!);
        continue;
      }
      final section = await CourseSection.db.insertRow(
        session,
        CourseSection(
          courseId: course.id!,
          termId: term.id!,
          teachingPhase: 1,
          lecturerId: lecturers[copy % lecturers.length].id!,
          sectionCode: code,
          capacity: 40,
          minimumEnrollment: 1,
          reservedSeats: 2,
          status: 'DRAFT',
          createdAt: DateTime.utc(2026, 12, 1),
        ),
      );
      await TimetableSlot.db.insertRow(
        session,
        TimetableSlot(
          courseSectionId: section.id!,
          dayOfWeek: 2 + copy,
          startPeriod: 1,
          endPeriod: 3,
          room: _room(copy),
        ),
      );
      _seedSectionIds.add(section.id!);
      created++;
    }
    return created;
  }
}

// ===========================================================================
// Part 2 - scenario accounts ("personas") on top of part 1, one per
// situation the UI must show: full timetable, retake, credit limit,
// prerequisite, grade states, suspended/locked account, full/conflicting
// section. Rows are only inserted when missing, so changes made through the
// app are kept (except the LOCKED/SUSP states, which are re-applied).
// ===========================================================================
class _ScenarioSeed {
  _ScenarioSeed._();

  static const _domain = 'example.test';
  static const _currentYear = '2026-2027';

  static Future<void> run(Session session) async {
    final env = Platform.environment;
    final lecturerPassword = env['SEED_LECTURER_PASSWORD'] ?? '';
    final studentPassword = env['SEED_STUDENT_PASSWORD'] ?? '';
    if (lecturerPassword.length < 16 || studentPassword.length < 16) {
      throw StateError('Seed requires 16+ character seed passwords.');
    }
    final seed = _Seeder(session);
    await seed.load();
    await seed.ensureLecturers(lecturerPassword);
    await seed.ensureStudents(studentPassword);
    await seed.ensureHistory();
    await seed.ensureSections();
    await seed.ensureEnrollments();
    await seed.ensureAccountStates();
    await seed.ensureChats();
    seed.validateTimetables();
    stdout.writeln(
      '[SEED] ${_personas.length} students, ${_lecturers.length} '
      'lecturers, ${_sections.length} sections; created '
      '${seed.createdSections} sections, ${seed.createdEnrollments} '
      'enrollments, ${seed.createdHistory} history results; updated '
      '${seed.updatedSlots} timetable slots (day/period/room).',
    );
  }
}

// ---------------------------------------------------------------------------
// Declarative scenario data.

class _LecturerSpec {
  const _LecturerSpec(this.number, this.name, this.status);
  final int number;
  final String name;
  final LecturerStatus status;

  /// GV11007.. GV11010: numbered after the six catalog lecturers.
  String get code => _lecturerCode(6 + number);
  String get email => _schoolEmail(code);
  String get legacyEmail => 'dev-ui-lecturer-$number@${_ScenarioSeed._domain}';
}

const _lecturers = [
  _LecturerSpec(1, 'Đặng Thanh Tùng', LecturerStatus.active),
  // grade-entry scenarios
  _LecturerSpec(2, 'Bùi Thị Kim Oanh', LecturerStatus.active),
  _LecturerSpec(3, 'Hồ Ngọc Duy', LecturerStatus.active),
  // LECTURER_NOT_AVAILABLE
  _LecturerSpec(4, 'Phan Minh Tâm', LecturerStatus.onLeave),
];

/// One official/unofficial result in a completed term.
class _Result {
  const _Result(
    this.courseCode,
    this.score, {
    this.year,
    this.half,
    this.gradeStatus = 'PUBLISHED',
  });
  final String courseCode;
  final double score;

  /// Term override (default: term of the course's curriculum semester).
  final int? year;
  final int? half;
  final String gradeStatus;
  bool get published => gradeStatus == 'PUBLISHED';
}

class _Persona {
  const _Persona({
    required this.key,
    required this.name,
    required this.program,
    required this.admissionYear,
    required this.completedSemesters,
    required this.sequence,
    this.history = const [],
    this.skip = const {},
    this.academicStatus = 'STUDYING',
    this.locked = false,
  });

  /// Scenario key (FULL, RETAKE, ...); also the legacy login email suffix
  /// `dev-ui-<year>-<program>-<key>@example.test`.
  final String key;

  /// Full name shown in the app; the scenario is described by [key].
  final String name;
  final String program;
  final int admissionYear;

  /// Required items of semesters 1..N are PASSED unless overridden.
  final int completedSemesters;

  /// Overrides / extra attempts (a failed then passed course = 2 entries).
  final List<_Result> history;

  /// Required courses that were never taken.
  final Set<String> skip;
  final String academicStatus;
  final bool locked;

  /// Sequence inside the cohort/major (after the catalog students).
  final int sequence;

  /// MSSV: `<yy><major><seq>`, e.g. 24110003.
  String get code => _studentCode(admissionYear, program, sequence);

  String get email => _schoolEmail(code);

  /// Login email of earlier seeds, moved to [email] on the next run.
  String get legacyEmail =>
      '${'dev-ui-$admissionYear-$program-$key'.toLowerCase()}'
      '@${_ScenarioSeed._domain}';
  int get versionYear => admissionYear <= 2025 ? 2023 : 2026;
}

const _personas = [
  _Persona(
    key: 'FULL',
    sequence: 3,
    name: 'Nguyễn Hoàng Long', // thời khóa biểu đầy đủ
    program: 'CNTT',
    admissionYear: 2024,
    completedSemesters: 4,
  ),
  _Persona(
    key: 'RETAKE',
    sequence: 3,
    name: 'Trần Thị Mỹ Duyên', // học lại / chờ điểm
    program: 'ATTT',
    admissionYear: 2023,
    completedSemesters: 6,
    history: [
      // Failed then passed: two official results -> POLICY_PENDING.
      _Result('INPR140285', 4.0),
      _Result('INPR140285', 7.0, year: 2024, half: 1),
      _Result('CRYP331980', 3.0), // still FAILED -> RETAKE
      _Result('ADNT330580', 2.5), // FAILED, retaking now
      _Result('NSEC430880', 8.0, gradeStatus: 'FINALIZED'), // PENDING_GRADE
    ],
  ),
  _Persona(
    key: 'MAX',
    sequence: 3,
    name: 'Lê Minh Khôi', // sát giới hạn 28 tín chỉ
    program: 'KTDL',
    admissionYear: 2024,
    completedSemesters: 4,
  ),
  _Persona(
    key: 'NEW',
    sequence: 5,
    name: 'Phạm Ngọc Bảo Trân', // năm nhất chưa đăng ký
    program: 'CNTT',
    admissionYear: 2026,
    completedSemesters: 0,
  ),
  _Persona(
    key: 'PREREQ',
    sequence: 3,
    name: 'Võ Đình Phúc', // thiếu môn tiên quyết
    program: 'CNTT',
    admissionYear: 2025,
    completedSemesters: 2,
    // CTĐT 2023: DIGR240485 cần INPR140285 (rớt), OOPR230279 cần
    // PRTE230385 (chưa học) -> PREREQUISITE_NOT_MET cho cả hai lớp đợt 2.
    history: [_Result('INPR140285', 3.5)],
    skip: {'PRTE230385', 'DIGR240485'},
  ),
  _Persona(
    key: 'GPA',
    sequence: 4,
    name: 'Huỳnh Thị Thanh Trúc', // mốc quy đổi điểm hệ 4
    program: 'CNTT',
    admissionYear: 2025,
    completedSemesters: 1,
    // Mỗi môn rơi đúng một mốc HCMUTE (thang 10 -> thang 4), có 2 môn rớt.
    history: [
      _Result('INIT130185', 9.0), // A+ 4.0
      _Result('INPR140285', 8.5), // A  3.7
      _Result('LLCT120205', 8.0), // B+ 3.5
      _Result('LLCT130105', 7.0), // B  3.0
      _Result('MATH132401', 6.5), // C+ 2.5
      _Result('MATH143001', 5.5), // C  2.0
      _Result('PHYS130902', 5.0), // D+ 1.5 (đạt, ngưỡng 5.0)
      _Result('EEEN234162', 4.0, year: 2025, half: 2), // D 1.0, chưa đạt
      _Result('MATH132501', 3.9, year: 2025, half: 2), // F 0, chưa đạt
    ],
  ),
  _Persona(
    key: 'GRADE',
    sequence: 3,
    name: 'Đặng Quốc Việt', // các trạng thái điểm
    program: 'KTDL',
    admissionYear: 2025,
    completedSemesters: 2,
  ),
  _Persona(
    key: 'SUSP',
    sequence: 3,
    name: 'Bùi Gia Huy', // đang bị đình chỉ
    program: 'ATTT',
    admissionYear: 2024,
    completedSemesters: 4,
    academicStatus: 'SUSPENDED',
  ),
  _Persona(
    key: 'LOCKED',
    sequence: 4,
    name: 'Ngô Thị Kiều Oanh', // tài khoản bị khóa
    program: 'CNTT',
    admissionYear: 2024,
    completedSemesters: 0,
    locked: true,
  ),
  _Persona(
    key: 'CONFLICT',
    sequence: 3,
    name: 'Lý Tuấn Kiệt', // trùng lịch / lớp đầy
    program: 'ATTT',
    admissionYear: 2026,
    completedSemesters: 0,
  ),
];

typedef _Slot = ({int day, int start, int end});

/// Trạng thái thời hạn nhập điểm (GradeService.windowStatus) tại HK1 2026.
enum _GradeWindow {
  none, // unconfigured
  upcoming, // chưa đến hạn
  open, // đang mở
  expired, // hết hạn, GV còn lượt tự gia hạn (canExtend)
  expiredPendingExtension, // hết hạn, GV đã gửi yêu cầu, có điểm -> chỉ Admin
  extension, // đang trong lượt gia hạn
  awaitingAdmin, // đã hết gia hạn, chờ Admin mở lại
  reopened, // Admin đã mở lại
}

class _SectionSpec {
  const _SectionSpec(
    this.code,
    this.courseCode,
    this.phase,
    this.slots, {
    this.term = 'HK1',
    this.status = 'OPEN',
    this.capacity = 40,
    this.reserved = 4,
    this.lecturer,
    this.gradeWindow = _GradeWindow.none,
    this.minimum = 1,
  });
  final String code;
  final String courseCode;
  final int phase;
  final List<_Slot> slots;
  final String term;
  final String status;
  final int capacity;
  final int reserved;

  /// Fixed lecturer number; null = first free of lecturers 1, 3, 2 (GV11007, GV11009, GV11008).
  final int? lecturer;
  final _GradeWindow gradeWindow;
  final int minimum;
}

// Days follow the app: 1 = Monday ... 6 = Saturday, 7 = Sunday. Periods 1-12.
const _sections = [
  // FULL + MAX share DBMS/ENCS/WEPR/DAMI.
  _SectionSpec('DBMS330284-03', 'DBMS330284', 1, [
    (day: 1, start: 1, end: 3),
    (day: 4, start: 1, end: 2),
  ]),
  _SectionSpec('ENCS330537-03', 'ENCS330537', 1, [
    (day: 2, start: 4, end: 6),
  ], status: 'CLOSED'),
  _SectionSpec('WEPR330479-03', 'WEPR330479', 2, [
    (day: 1, start: 1, end: 3),
  ]),
  _SectionSpec('ISAD330384-03', 'ISAD330384', 1, [
    (day: 3, start: 7, end: 9),
  ]),
  _SectionSpec('OOPR230279-03', 'OOPR230279', 2, [
    (day: 5, start: 1, end: 3),
  ]),
  _SectionSpec('MOPR331279-03', 'MOPR331279', 1, [
    (day: 4, start: 7, end: 9),
  ]),
  _SectionSpec('SOTE431079-03', 'SOTE431079', 1, [
    (day: 5, start: 4, end: 6),
  ], status: 'CANCELLED'),
  _SectionSpec('ITEN420885-03', 'ITEN420885', 2, [
    (day: 3, start: 10, end: 11),
  ]),
  _SectionSpec('DAMI330484-03', 'DAMI330484', 2, [
    (day: 6, start: 1, end: 3),
  ]),
  // MAX only.
  _SectionSpec('SOEN330679-03', 'SOEN330679', 1, [
    (day: 1, start: 4, end: 6),
  ]),
  _SectionSpec('BDES333877-03', 'BDES333877', 1, [
    (day: 3, start: 1, end: 3),
  ]),
  _SectionSpec('BDML434077-03', 'BDML434077', 1, [
    (day: 5, start: 7, end: 9),
  ]),
  _SectionSpec('CLCO432779-03', 'CLCO432779', 2, [
    (day: 2, start: 7, end: 9),
  ]),
  _SectionSpec('BDAN333977-03', 'BDAN333977', 2, [
    (day: 4, start: 4, end: 6),
  ]),
  _SectionSpec('DAWH430784-03', 'DAWH430784', 2, [
    (day: 5, start: 4, end: 6),
  ]),
  // RETAKE.
  _SectionSpec('ADNT330580-03', 'ADNT330580', 1, [
    (day: 1, start: 7, end: 9),
  ]),
  _SectionSpec('CRYP331980-03', 'CRYP331980', 2, [
    (day: 2, start: 1, end: 3),
  ]),
  // PREREQ + GRADE share CAAL/DASA (lecturer 2 = GV11008, grade entry open).
  _SectionSpec(
    'CAAL230180-03',
    'CAAL230180',
    1,
    [(day: 3, start: 4, end: 6)],
    lecturer: 2,
    gradeWindow: _GradeWindow.open,
  ),
  _SectionSpec(
    'DASA230179-03',
    'DASA230179',
    2,
    [(day: 3, start: 4, end: 6)],
    lecturer: 2,
    gradeWindow: _GradeWindow.open,
  ),
  _SectionSpec(
    'IPPA233277-03',
    'IPPA233277',
    1,
    [(day: 5, start: 1, end: 3)],
    lecturer: 2,
    gradeWindow: _GradeWindow.expiredPendingExtension,
  ),
  _SectionSpec('INPR140285-03', 'INPR140285', 1, [
    (day: 4, start: 4, end: 6),
  ]),
  _SectionSpec('PRTE230385-03', 'PRTE230385', 2, [
    (day: 4, start: 1, end: 3),
  ]),
  // PREREQ: DIGR240485 cần INPR140285 đã đạt.
  _SectionSpec('DIGR240485-03', 'DIGR240485', 2, [
    (day: 1, start: 7, end: 9),
  ]),
  // GV11008: mỗi trạng thái thời hạn nhập điểm một lớp.
  _SectionSpec(
    'NEES330380-03',
    'NEES330380',
    1,
    [(day: 2, start: 7, end: 9)],
    lecturer: 2,
    gradeWindow: _GradeWindow.extension,
  ),
  _SectionSpec(
    'LLCT220514-03',
    'LLCT220514',
    1,
    [(day: 4, start: 7, end: 8)],
    lecturer: 2,
    gradeWindow: _GradeWindow.awaitingAdmin,
  ),
  _SectionSpec(
    'GELA220405-03',
    'GELA220405',
    1,
    [(day: 6, start: 7, end: 8)],
    lecturer: 2,
    gradeWindow: _GradeWindow.expired,
  ),
  _SectionSpec(
    'PRBE214262-03',
    'PRBE214262',
    2,
    [(day: 2, start: 1, end: 2)],
    lecturer: 2,
    gradeWindow: _GradeWindow.reopened,
  ),
  _SectionSpec(
    'OOPR230279-04',
    'OOPR230279',
    2,
    [(day: 5, start: 7, end: 9)],
    lecturer: 2,
    gradeWindow: _GradeWindow.upcoming,
  ),
  // Admin: lớp chưa đủ sĩ số tối thiểu (1/15).
  _SectionSpec(
    'ARIN330585-03',
    'ARIN330585',
    2,
    [(day: 6, start: 10, end: 12)],
    minimum: 15,
  ),
  // CONFLICT + NEW: full section and an overlapping section.
  _SectionSpec(
    'LLCT130105-03',
    'LLCT130105',
    1,
    [
      (day: 2, start: 1, end: 3),
    ],
    capacity: 1,
    reserved: 0,
  ),
  _SectionSpec('MATH132101-03', 'MATH132101', 1, [
    (day: 2, start: 2, end: 4),
  ]),
  // Admin views: a DRAFT section, and next term (HK2) auto assignment.
  _SectionSpec('NPRO430980-03', 'NPRO430980', 2, [
    (day: 6, start: 4, end: 6),
  ], status: 'DRAFT'),
  _SectionSpec(
    'DBSE431284-03',
    'DBSE431284',
    1,
    [
      (day: 1, start: 1, end: 3),
    ],
    term: 'HK2',
    status: 'DRAFT',
  ),
];

class _EnrollmentSpec {
  const _EnrollmentSpec(
    this.persona,
    this.section, {
    this.status = 'ENROLLED',
    this.type = 'REGULAR',
    this.origin = RegistrationOrigin.initial,
    this.source = EnrollmentSource.selfRegistered,
    this.gradeStatus = 'NOT_ENTERED',
    this.score,
  });
  final String persona;
  final String section;
  final String status;
  final String type;
  final RegistrationOrigin origin;
  final EnrollmentSource source;
  final String gradeStatus;
  final double? score;
}

const _enrollments = [
  // FULL: 7 active classes over both phases and 6 days, every variant.
  _EnrollmentSpec('FULL', 'DBMS330284-03'),
  _EnrollmentSpec(
    'FULL',
    'ENCS330537-03',
    source: EnrollmentSource.autoAssigned,
  ),
  _EnrollmentSpec(
    'FULL',
    'WEPR330479-03',
    origin: RegistrationOrigin.adjust_1,
  ),
  _EnrollmentSpec(
    'FULL',
    'ISAD330384-03',
    origin: RegistrationOrigin.adjust_2,
  ),
  _EnrollmentSpec('FULL', 'OOPR230279-03', type: 'IMPROVEMENT'),
  _EnrollmentSpec('FULL', 'ITEN420885-03'),
  _EnrollmentSpec('FULL', 'DAMI330484-03'),
  _EnrollmentSpec('FULL', 'MOPR331279-03', status: 'CANCELLED'),
  _EnrollmentSpec('FULL', 'SOTE431079-03', status: 'SECTION_CANCELLED'),
  _EnrollmentSpec(
    'FULL',
    'DBSE431284-03',
    source: EnrollmentSource.autoAssigned,
  ),
  // MAX: 9 x 3 = 27 credits; DAWH430784 (+3) is left OPEN to hit the limit.
  _EnrollmentSpec('MAX', 'DBMS330284-03'),
  _EnrollmentSpec(
    'MAX',
    'ENCS330537-03',
    source: EnrollmentSource.autoAssigned,
  ),
  _EnrollmentSpec('MAX', 'WEPR330479-03'),
  _EnrollmentSpec('MAX', 'DAMI330484-03'),
  _EnrollmentSpec('MAX', 'SOEN330679-03'),
  _EnrollmentSpec('MAX', 'BDES333877-03'),
  _EnrollmentSpec('MAX', 'BDML434077-03'),
  _EnrollmentSpec('MAX', 'CLCO432779-03'),
  _EnrollmentSpec('MAX', 'BDAN333977-03'),
  // RETAKE: retaking a failed course.
  _EnrollmentSpec('RETAKE', 'ADNT330580-03'),
  // PREREQ: two semester-3 classes; INPR retake / PRTE stay OPEN.
  _EnrollmentSpec('PREREQ', 'CAAL230180-03'),
  _EnrollmentSpec('PREREQ', 'DASA230179-03'),
  // GRADE: NOT_ENTERED / DRAFT / FINALIZED in GV11008 classes.
  _EnrollmentSpec('GRADE', 'CAAL230180-03'),
  _EnrollmentSpec(
    'GRADE',
    'DASA230179-03',
    gradeStatus: 'DRAFT',
    score: 8.0,
  ),
  _EnrollmentSpec(
    'GRADE',
    'IPPA233277-03',
    gradeStatus: 'FINALIZED',
    score: 7.5,
  ),
  // CONFLICT: takes the only seat; MATH132101-03 overlaps it on Tuesday.
  _EnrollmentSpec('CONFLICT', 'LLCT130105-03'),
  // Lớp GV11008 theo trạng thái thời hạn nhập điểm.
  _EnrollmentSpec('PREREQ', 'NEES330380-03'),
  _EnrollmentSpec('GRADE', 'NEES330380-03'),
  _EnrollmentSpec('GPA', 'NEES330380-03'),
  _EnrollmentSpec('PREREQ', 'LLCT220514-03'),
  _EnrollmentSpec('GRADE', 'LLCT220514-03'),
  _EnrollmentSpec('GPA', 'GELA220405-03'),
  // Đã công bố một phần (bảng điểm PARTIAL), Admin mở lại để sửa.
  _EnrollmentSpec(
    'GRADE',
    'PRBE214262-03',
    gradeStatus: 'PUBLISHED',
    score: 6.0,
  ),
  _EnrollmentSpec('GPA', 'PRBE214262-03'),
  _EnrollmentSpec('GRADE', 'OOPR230279-04'),
  _EnrollmentSpec('GPA', 'OOPR230279-04'),
  _EnrollmentSpec('RETAKE', 'ARIN330585-03'),
];

const _chats = <String, List<(String title, List<(String q, String a)>)>>{
  'FULL': [
    (
      'Tư vấn đăng ký HK1 2026-2027',
      [
        (
          'Học kỳ này em nên đăng ký những môn nào?',
          'Theo kế hoạch học kỳ 5 của CTĐT CNTT, bạn nên học Hệ quản trị CSDL, '
              'Tiếng Anh chuyên ngành và Lập trình Web.',
        ),
        (
          'Em còn đăng ký thêm được bao nhiêu tín chỉ?',
          'Bạn đang có 20 tín chỉ, giới hạn mỗi học kỳ là 28 tín chỉ.',
        ),
      ],
    ),
    (
      'Hỏi về môn tiên quyết',
      [
        (
          'Môn Hệ quản trị CSDL cần học trước môn gì?',
          'Hệ quản trị CSDL (DBMS330284) yêu cầu đã đạt Cơ sở dữ liệu '
              '(DBSY240184).',
        ),
      ],
    ),
  ],
  'RETAKE': [
    (
      'Học lại môn rớt',
      [
        (
          'Em bị rớt môn Mật mã học, học kỳ này có lớp không?',
          'Có lớp CRYP331980-03 học đợt 2, bạn có thể đăng ký học lại.',
        ),
      ],
    ),
  ],
};

// ---------------------------------------------------------------------------

class _Seeder {
  _Seeder(this.session);
  final Session session;

  int createdSections = 0;
  int createdEnrollments = 0;
  int createdHistory = 0;
  int updatedSlots = 0;

  /// Room of a scenario section (all its weekly slots): after the rooms the
  /// catalog part uses, so the two parts rarely share a room.
  static String _scenarioRoom(_SectionSpec spec) =>
      _room(400 + _sections.indexOf(spec));

  late final Map<String, AcademicTerm> terms; // '<year>/<name>'
  final versions = <String, CurriculumVersion>{}; // '<program>/<year>'
  final coursesByCode = <String, Course>{};
  final lecturers = <int, Lecturer>{};
  final students = <String, Student>{}; // persona key
  final sections = <String, CourseSection>{};
  final slotsBySection = <int, List<_Slot>>{};

  AcademicTerm term(String academicYear, String name) =>
      terms['$academicYear/$name'] ??
      (throw StateError('Seed: missing term $academicYear $name.'));

  Future<Course> course(String code) async {
    final cached = coursesByCode[code];
    if (cached != null) return cached;
    final found = await Course.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code),
    );
    if (found == null) throw StateError('Seed: missing course $code.');
    return coursesByCode[code] = found;
  }

  Future<void> load() async {
    terms = {
      for (final t in await AcademicTerm.db.find(session))
        '${t.academicYear}/${t.termName}': t,
    };
    term(_ScenarioSeed._currentYear, 'HK1');
    term(_ScenarioSeed._currentYear, 'HK2');
    for (final program in ['CNTT', 'ATTT', 'KTDL']) {
      final curriculum = await Curriculum.db.findFirstRow(
        session,
        where: (t) => t.code.equals(program),
      );
      for (final year in [2023, 2026]) {
        final version = curriculum == null
            ? null
            : await CurriculumVersion.db.findFirstRow(
                session,
                where: (t) =>
                    t.curriculumId.equals(curriculum.id!) &
                    t.versionCode.equals('$year'),
              );
        if (version == null) {
          throw StateError('Seed: missing $program version $year.');
        }
        versions['$program/$year'] = version;
      }
    }
  }

  Future<void> ensureLecturers(String password) async {
    for (final spec in _lecturers) {
      await _moveSeedEmail(session, spec.legacyEmail, spec.email);
      final account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(spec.email),
      );
      if (account != null) {
        await _renameLegacyAccount(session, account, spec.name);
      }
      var lecturer = account == null
          ? null
          : await _renameLecturer(session, account.id!, spec.code);
      if (lecturer == null) {
        await SchoolAccountProvisioner.create(
          session,
          email: spec.email,
          password: password,
          name: spec.name,
          role: AccountRole.lecturer,
          lecturerCode: spec.code,
        );
        lecturer = await Lecturer.db.findFirstRow(
          session,
          where: (t) => t.lecturerCode.equals(spec.code),
        );
        if (lecturer != null && lecturer.teachingStatus != spec.status) {
          lecturer = await Lecturer.db.updateRow(
            session,
            lecturer.copyWith(teachingStatus: spec.status),
          );
        }
      }
      if (lecturer == null) {
        throw StateError('Seed: cannot create ${spec.code}.');
      }
      lecturers[spec.number] = lecturer;
    }
  }

  Future<void> ensureStudents(String password) async {
    for (final persona in _personas) {
      await _moveSeedEmail(session, persona.legacyEmail, persona.email);
      final account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(persona.email),
      );
      if (account != null) {
        await _renameLegacyAccount(session, account, persona.name);
      }
      var student = account == null
          ? null
          : await _renameStudent(session, account.id!, persona.code);
      if (student == null) {
        final version = versions['${persona.program}/${persona.versionYear}']!;
        await SchoolAccountProvisioner.create(
          session,
          email: persona.email,
          password: password,
          name: persona.name,
          role: AccountRole.student,
          studentCode: persona.code,
          curriculumVersionId: version.id!,
          curriculumCode: persona.program,
          admissionYear: persona.admissionYear,
        );
        student = await Student.db.findFirstRow(
          session,
          where: (t) => t.studentCode.equals(persona.code),
        );
        if (student != null &&
            student.academicStatus != persona.academicStatus) {
          student = await Student.db.updateRow(
            session,
            student.copyWith(academicStatus: persona.academicStatus),
          );
        }
      }
      if (student == null) {
        throw StateError('Seed: cannot create ${persona.code}.');
      }
      students[persona.key] = await _assignSeedSpecialization(
        session,
        student,
        persona.program,
        0,
      );
    }
  }

  /// PUBLISHED results for completed semesters (reusing the history sections of
  /// the catalog part when they exist), plus each persona's overrides.
  Future<void> ensureHistory() async {
    for (final persona in _personas) {
      if (persona.completedSemesters == 0 && persona.history.isEmpty) continue;
      final student = students[persona.key]!;
      final existing = await Enrollment.db.find(
        session,
        where: (t) => t.studentId.equals(student.id!),
      );
      final existingSections = existing.map((e) => e.sectionId).toSet();
      final items = (await _seedStudyPlan(
        session,
        student,
      )).where((item) => item.semester <= persona.completedSemesters).toList();
      final overridden = persona.history.map((r) => r.courseCode).toSet();
      final semesterByCourse = <String, int>{};
      final plan = <_Result>[];
      for (final item in items) {
        final itemCourse = (await Course.db.findById(session, item.courseId))!;
        final code = itemCourse.code;
        coursesByCode[code] = itemCourse;
        semesterByCourse[code] = item.semester;
        if (persona.skip.contains(code) || overridden.contains(code)) continue;
        plan.add(
          _Result(code, 6.0 + (item.courseId * 7 + student.id!) % 39 / 10),
        );
      }
      plan.addAll(persona.history);
      for (final result in plan) {
        final semester = semesterByCourse[result.courseCode];
        final year =
            result.year ??
            (semester == null
                ? null
                : persona.admissionYear + (semester - 1) ~/ 2);
        final half =
            result.half ?? (semester == null ? 1 : (semester - 1) % 2 + 1);
        if (year == null) {
          throw StateError('Seed: no term for ${result.courseCode}.');
        }
        final t = term('$year-${year + 1}', 'HK$half');
        final section = await _historySection(t, result.courseCode);
        if (existingSections.contains(section.id)) continue;
        final passed = result.score >= 5.0;
        await Enrollment.db.insertRow(
          session,
          Enrollment(
            studentId: student.id!,
            sectionId: section.id!,
            enrollmentType: 'REGULAR',
            status: 'COMPLETED',
            registrationOrigin: RegistrationOrigin.initial,
            source: EnrollmentSource.selfRegistered,
            registeredAt: t.startAt.subtract(const Duration(days: 14)),
            submittedAt: t.endAt.add(const Duration(days: 3)),
            score: result.score,
            gradeStatus: result.gradeStatus,
            resultStatus: result.published
                ? (passed ? 'PASSED' : 'FAILED')
                : 'PENDING',
            publishedAt: result.published
                ? t.endAt.add(const Duration(days: 14))
                : null,
            enteredByLecturerId: section.lecturerId,
          ),
        );
        existingSections.add(section.id!);
        createdHistory++;
      }
    }
  }

  Future<CourseSection> _historySection(AcademicTerm t, String code) async {
    final sectionCode = _sectionCode(code, 1);
    final found = await CourseSection.db.findFirstRow(
      session,
      where: (s) => s.termId.equals(t.id!) & s.sectionCode.equals(sectionCode),
    );
    if (found != null) {
      _seedSectionIds.add(found.id!);
      return found;
    }
    final c = await course(code);
    final section = await CourseSection.db.insertRow(
      session,
      CourseSection(
        courseId: c.id!,
        termId: t.id!,
        teachingPhase: 1,
        lecturerId: lecturers[3]!.id!,
        sectionCode: sectionCode,
        capacity: 60,
        minimumEnrollment: 1,
        reservedSeats: 0,
        status: 'COMPLETED',
        createdAt: t.startAt.subtract(const Duration(days: 30)),
      ),
    );
    await TimetableSlot.db.insertRow(
      session,
      TimetableSlot(
        courseSectionId: section.id!,
        dayOfWeek: 7,
        startPeriod: 7,
        endPeriod: 9,
        room: _room(500 + c.id! % 40),
      ),
    );
    _seedSectionIds.add(section.id!);
    return section;
  }

  Future<void> ensureSections() async {
    // Lecturer occupancy: (lecturer, term, phase) -> slots.
    final busy = <String, List<_Slot>>{};
    String key(int lecturer, int termId, int phase) =>
        '$lecturer/$termId/$phase';
    final existing = <String, CourseSection>{};
    for (final spec in _sections) {
      final t = term(_ScenarioSeed._currentYear, spec.term);
      final found = await CourseSection.db.findFirstRow(
        session,
        where: (s) => s.termId.equals(t.id!) & s.sectionCode.equals(spec.code),
      );
      if (found != null) {
        existing[spec.code] = found;
        final slots = await TimetableSlot.db.find(
          session,
          where: (s) => s.courseSectionId.equals(found.id!),
          orderBy: (s) => s.id,
        );
        // Earlier seeds used 2 = Monday; move those rows to the spec days.
        if (slots.length == spec.slots.length) {
          for (var i = 0; i < slots.length; i++) {
            final want = spec.slots[i];
            final room = _scenarioRoom(spec);
            if (slots[i].dayOfWeek != want.day ||
                slots[i].startPeriod != want.start ||
                slots[i].endPeriod != want.end ||
                slots[i].room != room) {
              slots[i] = await TimetableSlot.db.updateRow(
                session,
                slots[i].copyWith(
                  dayOfWeek: want.day,
                  startPeriod: want.start,
                  endPeriod: want.end,
                  room: room,
                ),
              );
              updatedSlots++;
            }
          }
        }
        final weekly = slots.map(timetableSlot).toList();
        slotsBySection[found.id!] = weekly;
        if (found.status != 'CANCELLED') {
          busy
              .putIfAbsent(
                key(found.lecturerId, found.termId, found.teachingPhase),
                () => [],
              )
              .addAll(weekly);
        }
      }
    }
    for (final spec in _sections) {
      final t = term(_ScenarioSeed._currentYear, spec.term);
      var section = existing[spec.code];
      if (section == null) {
        final c = await course(spec.courseCode);
        final candidates = spec.lecturer != null ? [spec.lecturer!] : [1, 3, 2];
        Lecturer? chosen;
        for (final number in candidates) {
          final lecturer = lecturers[number]!;
          final used = busy[key(lecturer.id!, t.id!, spec.phase)] ?? const [];
          if (spec.slots.every(
            (slot) => used.every((u) => !weeklySlotsOverlap(u, slot)),
          )) {
            chosen = lecturer;
            break;
          }
        }
        if (chosen == null) {
          throw StateError('Seed: no free lecturer for ${spec.code}.');
        }
        final now = DateTime.now().toUtc();
        final window = _gradeWindowDates(spec.gradeWindow, t);
        section = await CourseSection.db.insertRow(
          session,
          CourseSection(
            courseId: c.id!,
            termId: t.id!,
            teachingPhase: spec.phase,
            lecturerId: chosen.id!,
            sectionCode: spec.code,
            capacity: spec.capacity,
            minimumEnrollment: spec.minimum,
            reservedSeats: spec.reserved,
            status: spec.status,
            createdAt: t.startAt.subtract(const Duration(days: 30)),
            updatedAt: now,
            gradeEntryStartAt: window.start,
            gradeEntryEndAt: window.end,
            gradeExtensionRequestedAt: window.requested,
            gradeExtensionActivatedAt: window.activated,
            gradeExtensionEndAt: window.extensionEnd,
            gradeReopenStartAt: window.reopenStart,
            gradeReopenEndAt: window.reopenEnd,
          ),
        );
        for (var i = 0; i < spec.slots.length; i++) {
          final slot = spec.slots[i];
          await TimetableSlot.db.insertRow(
            session,
            TimetableSlot(
              courseSectionId: section.id!,
              dayOfWeek: slot.day,
              startPeriod: slot.start,
              endPeriod: slot.end,
              room: _scenarioRoom(spec),
            ),
          );
        }
        slotsBySection[section.id!] = spec.slots;
        if (spec.status != 'CANCELLED') {
          busy
              .putIfAbsent(key(chosen.id!, t.id!, spec.phase), () => [])
              .addAll(spec.slots);
        }
        createdSections++;
      }
      _seedSectionIds.add(section.id!);
      sections[spec.code] = section;
    }
  }

  /// Mốc nhập điểm theo học kỳ [t]; "đang mở" kéo dài tới 30 ngày sau HK.
  static ({
    DateTime? start,
    DateTime? end,
    DateTime? requested,
    DateTime? activated,
    DateTime? extensionEnd,
    DateTime? reopenStart,
    DateTime? reopenEnd,
  })
  _gradeWindowDates(_GradeWindow window, AcademicTerm t) {
    Duration days(int n) => Duration(days: n);
    final start = t.startAt;
    final lateEnd = t.endAt.add(days(30));
    final shortEnd = start.add(days(30));
    final used = start.add(days(35)); // lượt gia hạn đã kích hoạt
    return switch (window) {
      _GradeWindow.none => (
        start: null,
        end: null,
        requested: null,
        activated: null,
        extensionEnd: null,
        reopenStart: null,
        reopenEnd: null,
      ),
      _GradeWindow.upcoming => (
        start: t.endAt,
        end: lateEnd,
        requested: null,
        activated: null,
        extensionEnd: null,
        reopenStart: null,
        reopenEnd: null,
      ),
      _GradeWindow.open => (
        start: start,
        end: lateEnd,
        requested: null,
        activated: null,
        extensionEnd: null,
        reopenStart: null,
        reopenEnd: null,
      ),
      _GradeWindow.expired => (
        start: start,
        end: shortEnd,
        requested: null,
        activated: null,
        extensionEnd: null,
        reopenStart: null,
        reopenEnd: null,
      ),
      _GradeWindow.expiredPendingExtension => (
        start: start,
        end: shortEnd,
        requested: used,
        activated: null,
        extensionEnd: null,
        reopenStart: null,
        reopenEnd: null,
      ),
      _GradeWindow.extension => (
        start: start,
        end: shortEnd,
        requested: null,
        activated: used,
        extensionEnd: lateEnd,
        reopenStart: null,
        reopenEnd: null,
      ),
      _GradeWindow.awaitingAdmin => (
        start: start,
        end: shortEnd,
        requested: start.add(days(40)),
        activated: used,
        extensionEnd: used.add(days(3)),
        reopenStart: null,
        reopenEnd: null,
      ),
      _GradeWindow.reopened => (
        start: start,
        end: shortEnd,
        requested: null,
        activated: used,
        extensionEnd: used.add(days(3)),
        reopenStart: start.add(days(60)),
        reopenEnd: lateEnd,
      ),
    };
  }

  Future<void> ensureEnrollments() async {
    for (final spec in _enrollments) {
      final student = students[spec.persona]!;
      final section = sections[spec.section]!;
      final existing = await Enrollment.db.findFirstRow(
        session,
        where: (t) =>
            t.studentId.equals(student.id!) & t.sectionId.equals(section.id!),
      );
      if (existing != null) continue;
      final t = terms.values.firstWhere((x) => x.id == section.termId);
      final registeredAt = switch (spec.origin) {
        RegistrationOrigin.initial ||
        RegistrationOrigin.round_1 => t.round1SeniorStartAt ?? t.startAt,
        _ => t.round2SeniorStartAt ?? t.startAt,
      };
      final cancelled =
          spec.status == 'CANCELLED' || spec.status == 'SECTION_CANCELLED';
      final published = spec.gradeStatus == 'PUBLISHED' && spec.score != null;
      final gradedAt = DateTime.now().toUtc();
      await Enrollment.db.insertRow(
        session,
        Enrollment(
          studentId: student.id!,
          sectionId: section.id!,
          enrollmentType: spec.type,
          status: published ? 'COMPLETED' : spec.status,
          registrationOrigin: spec.origin,
          source: spec.source,
          registeredAt: registeredAt.add(const Duration(days: 1)),
          cancelledAt: cancelled
              ? registeredAt.add(const Duration(days: 5))
              : null,
          score: spec.score,
          processScore: published ? spec.score : null,
          finalExamScore: published ? spec.score : null,
          gradeStatus: spec.gradeStatus,
          submittedAt: spec.gradeStatus == 'FINALIZED' || published
              ? gradedAt
              : null,
          publishedAt: published ? gradedAt : null,
          resultStatus: published
              ? GradeService.resultFor(spec.score!)
              : 'PENDING',
          enteredByLecturerId: spec.score == null ? null : section.lecturerId,
        ),
      );
      createdEnrollments++;
    }
  }

  /// Locked persona: inactive profile, blocked auth user, no sessions.
  Future<void> ensureAccountStates() async {
    for (final persona in _personas.where((p) => p.locked)) {
      final student = students[persona.key]!;
      final account = await UserAccount.db.findById(
        session,
        student.userAccountId,
      );
      if (account == null || account.status == AccountStatus.inactive) {
        continue;
      }
      final now = DateTime.now().toUtc();
      await UserAccount.db.updateRow(
        session,
        account.copyWith(
          status: AccountStatus.inactive,
          updatedAt: now,
          statusChangedAt: now,
        ),
      );
      final authUserId = UuidValue.fromString(account.authUserId);
      await AuthServices.instance.authUsers.update(
        session,
        authUserId: authUserId,
        blocked: true,
      );
      await AuthServices.instance.tokenManager.revokeAllTokens(
        session,
        authUserId: authUserId,
      );
    }
  }

  Future<void> ensureChats() async {
    for (final entry in _chats.entries) {
      final student = students[entry.key]!;
      var day = 0;
      for (final (title, turns) in entry.value) {
        day++;
        var conversation = await ChatbotConversation.db.findFirstRow(
          session,
          where: (t) => t.studentId.equals(student.id!) & t.title.equals(title),
        );
        if (conversation != null) continue;
        final start = DateTime.utc(2026, 11, day * 3, 8);
        conversation = await ChatbotConversation.db.insertRow(
          session,
          ChatbotConversation(
            studentId: student.id!,
            title: title,
            createdAt: start,
            updatedAt: start.add(Duration(minutes: turns.length * 2)),
          ),
        );
        for (var i = 0; i < turns.length; i++) {
          final (question, answer) = turns[i];
          final at = start.add(Duration(minutes: i * 2));
          await ChatbotRequest.db.insertRow(
            session,
            ChatbotRequest(
              studentId: student.id!,
              conversationId: conversation.id!,
              clientRequestId:
                  'web-${student.studentCode}-202611${(day * 3).toString().padLeft(2, '0')}-${(i + 1).toString().padLeft(2, '0')}',
              question: question,
              answer: answer,
              createdAt: at,
            ),
          );
          await ChatbotMessage.db.insert(session, [
            ChatbotMessage(
              conversationId: conversation.id!,
              role: ChatbotMessageRole.user,
              content: question,
              createdAt: at,
            ),
            ChatbotMessage(
              conversationId: conversation.id!,
              role: ChatbotMessageRole.assistant,
              content: answer,
              createdAt: at.add(const Duration(seconds: 5)),
            ),
          ]);
        }
      }
    }
  }

  /// Fails fast if a persona's active classes overlap (seed data bug).
  void validateTimetables() {
    final bySpec = {for (final s in _sections) s.code: s};
    for (final persona in _personas) {
      final active = _enrollments
          .where(
            (e) => e.persona == persona.key && e.status == 'ENROLLED',
          )
          .map((e) => bySpec[e.section]!)
          .toList();
      for (var i = 0; i < active.length; i++) {
        for (var j = i + 1; j < active.length; j++) {
          final a = active[i], b = active[j];
          if (a.term != b.term || a.phase != b.phase) continue;
          for (final x in a.slots) {
            for (final y in b.slots) {
              if (weeklySlotsOverlap(x, y)) {
                throw StateError(
                  'Seed: ${persona.code} ${a.code}/${b.code} overlap.',
                );
              }
            }
          }
        }
      }
    }
  }
}

// ===========================================================================
// Part 3 - lop dong sinh vien de test nhap diem bang file Excel (F19/F21).
//
// - 1 giang vien rieng GV11020 (khong trung lich voi cac lop seed khac).
// - 80 sinh vien CNTT khoa 2026: MSSV 26110101 .. 26110180.
// - 2 lop OPEN trong HK1 2026-2027, dot 1, cua 2 mon bat buoc hoc ky 1 CTDT
//   CNTT 2026:
//     <mon 1>-05: 80 sinh vien (suc chua 90)
//     <mon 2>-05: 50 sinh vien dau tien (suc chua 60)
// - Thoi han nhap diem dang mo: tu dau hoc ky den 60 ngay sau khi ket thuc.
//
// Chay cung seed chinh (mac dinh o development, tat bang SEED_GRADE_LOAD=false).
// Khi SEED_DATA=false, dat SEED_GRADE_LOAD=true de chi nap phan nay
// (AppSeed.runGradeLoadOnly). Idempotent: chi them dong con thieu, khong ghi de
// diem/thoi han da duoc sua qua ung dung.
// ===========================================================================
class _GradeLoadSeed {
  _GradeLoadSeed._();

  static const lecturerNumber = 20; // GV11020
  static const studentCount = 80;
  static const firstSequence = 101; // 26110101
  static const admissionYear = 2026;
  static const program = 'CNTT';

  /// So thu tu lop: sau cac lop -01/-02 (phan 1) va -03/-04 (phan 2).
  static const sectionNumber = 5;

  /// (so sinh vien, suc chua, thu, tiet bat dau, tiet ket thuc, phong)
  static const _sectionSpecs = [
    (students: 80, capacity: 90, day: 2, start: 1, end: 3, room: 'A5-101'),
    (students: 50, capacity: 60, day: 4, start: 7, end: 9, room: 'A5-102'),
  ];

  static Future<void> run(Session session) async {
    final lecturerPassword =
        Platform.environment['SEED_LECTURER_PASSWORD'] ?? '';
    final studentPassword = Platform.environment['SEED_STUDENT_PASSWORD'] ?? '';
    final term = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(_CatalogSeed._seedAcademicYear) &
          t.termName.equals(_CatalogSeed._seedTermName),
    );
    if (term == null) {
      throw StateError('Grade load seed needs term HK1 2026-2027.');
    }

    final lecturer = await _ensureLecturer(session, lecturerPassword);
    final students = await _ensureStudents(session, studentPassword);
    final courses = await _pickCourses(session, students.first);

    final summary = <String>[];
    for (var i = 0; i < _sectionSpecs.length; i++) {
      final spec = _sectionSpecs[i];
      final section = await _ensureSection(
        session,
        term: term,
        lecturer: lecturer,
        course: courses[i],
        spec: spec,
      );
      final added = await _ensureEnrollments(
        session,
        term,
        section,
        students.take(spec.students).toList(),
      );
      summary.add('${section.sectionCode} (${spec.students} SV, +$added)');
    }
    stdout.writeln(
      '[SEED] Grade load: lecturer ${lecturer.lecturerCode}, '
      '${students.length} students, sections ${summary.join(', ')}.',
    );
  }

  static Future<Lecturer> _ensureLecturer(
    Session session,
    String password,
  ) async {
    final code = _lecturerCode(lecturerNumber);
    final email = _schoolEmail(code);
    var account = await UserAccount.db.findFirstRow(
      session,
      where: (t) => t.schoolEmail.equals(email),
    );
    if (account != null) {
      account = await _renameLegacyAccount(session, account, _lecturerName);
    }
    if (account == null) {
      await SchoolAccountProvisioner.create(
        session,
        email: email,
        password: password,
        name: _lecturerName,
        role: AccountRole.lecturer,
        lecturerCode: code,
      );
      account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(email),
      );
    }
    final lecturer = account == null
        ? null
        : await Lecturer.db.findFirstRow(
            session,
            where: (t) => t.userAccountId.equals(account!.id!),
          );
    if (account == null ||
        account.role != AccountRole.lecturer ||
        lecturer == null ||
        lecturer.lecturerCode != code ||
        lecturer.teachingStatus != LecturerStatus.active) {
      throw StateError('Conflicting grade load lecturer $code.');
    }
    return lecturer;
  }

  static Future<List<Student>> _ensureStudents(
    Session session,
    String password,
  ) async {
    final students = <Student>[];
    for (var i = 0; i < studentCount; i++) {
      final code = _studentCode(admissionYear, program, firstSequence + i);
      final email = _schoolEmail(code);
      var account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(email),
      );
      final name = _personName(int.parse(code));
      if (account != null && account.name == _legacyStudentName(i)) {
        // Ten cua seed truoc (co the sai gioi tinh ten dem): doi sang ten moi.
        account = await UserAccount.db.updateRow(
          session,
          account.copyWith(name: name, updatedAt: DateTime.now().toUtc()),
        );
      }
      if (account == null) {
        await SchoolAccountProvisioner.create(
          session,
          email: email,
          password: password,
          name: name,
          role: AccountRole.student,
          studentCode: code,
          curriculumCode: program,
          admissionYear: admissionYear,
        );
        account = await UserAccount.db.findFirstRow(
          session,
          where: (t) => t.schoolEmail.equals(email),
        );
      }
      final student = account == null
          ? null
          : await Student.db.findFirstRow(
              session,
              where: (t) => t.userAccountId.equals(account!.id!),
            );
      if (account == null ||
          account.role != AccountRole.student ||
          student == null ||
          student.studentCode != code ||
          student.admissionYear != admissionYear) {
        throw StateError('Conflicting grade load student $code.');
      }
      students.add(student);
    }
    return students;
  }

  /// Hai mon bat buoc dau tien cua hoc ky 1 trong CTDT cua sinh vien.
  static Future<List<Course>> _pickCourses(
    Session session,
    Student student,
  ) async {
    final items = (await _seedStudyPlan(
      session,
      student,
    )).where((item) => item.semester == 1).toList();
    final ids = <int>[];
    for (final item in items) {
      if (!ids.contains(item.courseId)) ids.add(item.courseId);
      if (ids.length == _sectionSpecs.length) break;
    }
    if (ids.length < _sectionSpecs.length) {
      throw StateError('Grade load seed: not enough semester-1 courses.');
    }
    final courses = await Course.db.find(
      session,
      where: (t) => t.id.inSet(ids.toSet()),
    );
    final byId = {for (final c in courses) c.id!: c};
    return [for (final id in ids) byId[id]!];
  }

  static Future<CourseSection> _ensureSection(
    Session session, {
    required AcademicTerm term,
    required Lecturer lecturer,
    required Course course,
    required ({
      int students,
      int capacity,
      int day,
      int start,
      int end,
      String room,
    })
    spec,
  }) async {
    final code = _sectionCode(course.code, sectionNumber);
    var section = await CourseSection.db.findFirstRow(
      session,
      where: (t) => t.termId.equals(term.id!) & t.sectionCode.equals(code),
    );
    if (section == null) {
      section = await CourseSection.db.insertRow(
        session,
        CourseSection(
          courseId: course.id!,
          termId: term.id!,
          teachingPhase: 1,
          lecturerId: lecturer.id!,
          sectionCode: code,
          capacity: spec.capacity,
          minimumEnrollment: 15,
          reservedSeats: 0,
          status: 'OPEN',
          createdAt: term.startAt.subtract(const Duration(days: 30)),
          gradeEntryStartAt: term.startAt,
          gradeEntryEndAt: term.endAt.add(const Duration(days: 60)),
        ),
      );
      await TimetableSlot.db.insertRow(
        session,
        TimetableSlot(
          courseSectionId: section.id!,
          dayOfWeek: spec.day,
          startPeriod: spec.start,
          endPeriod: spec.end,
          room: spec.room,
        ),
      );
    } else if (section.courseId != course.id ||
        section.lecturerId != lecturer.id) {
      throw StateError('Conflicting grade load section $code.');
    }
    return section;
  }

  /// Tra ve so luot dang ky moi duoc them.
  static Future<int> _ensureEnrollments(
    Session session,
    AcademicTerm term,
    CourseSection section,
    List<Student> students,
  ) async {
    final existing = await Enrollment.db.find(
      session,
      where: (t) => t.sectionId.equals(section.id!),
    );
    final enrolled = {for (final e in existing) e.studentId};
    final rows = [
      for (final student in students)
        if (!enrolled.contains(student.id))
          Enrollment(
            studentId: student.id!,
            sectionId: section.id!,
            enrollmentType: 'REGULAR',
            status: 'ENROLLED',
            registrationOrigin: RegistrationOrigin.initial,
            source: EnrollmentSource.autoAssigned,
            registeredAt: term.startAt.subtract(const Duration(days: 14)),
            gradeStatus: 'NOT_ENTERED',
            resultStatus: 'PENDING',
          ),
    ];
    if (rows.isNotEmpty) await Enrollment.db.insert(session, rows);
    return rows.length;
  }

  static const _lastNames = [
    'Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng', 'Huỳnh', 'Phan', 'Vũ', //
    'Võ', 'Đặng', 'Bùi', 'Đỗ', 'Hồ', 'Ngô', 'Dương', 'Lý',
  ];
  static const _middleNames = [
    'Văn', 'Thị', 'Minh', 'Ngọc', 'Gia', 'Quốc', 'Thanh', 'Hoàng', //
  ];
  static const _firstNames = [
    'An', 'Bình', 'Châu', 'Dũng', 'Giang', 'Hà', 'Hải', 'Hân', 'Hiếu', //
    'Hòa', 'Huy', 'Khang', 'Khoa', 'Linh', 'Long', 'Mai', 'Nam', 'Nhi',
    'Phúc', 'Quân', 'Tâm', 'Thảo', 'Trang', 'Tuấn', 'Vy', 'Yến', 'Sơn',
  ];

  static const _lecturerName = 'Lý Hoàng Nam';

  /// Ten do seed truoc dat (de doi sang [_personName] khi chua bi sua).
  static String _legacyStudentName(int index) =>
      '${_lastNames[index % _lastNames.length]} '
      '${_middleNames[(index * 3) % _middleNames.length]} '
      '${_firstNames[(index * 7) % _firstNames.length]}';
}

// ---------------------------------------------------------------------------
// Helpers shared by all parts.

const _seedSpecializations = ['CNPM', 'HTTT', 'TTNT'];

/// Gives a CNTT/CNTT-JP student who reached the version's specialization
/// semester (year 3) a specialization; an existing choice is kept.
Future<Student> _assignSeedSpecialization(
  Session session,
  Student student,
  String program,
  int number,
) async {
  if (student.specializationId != null) return student;
  final versionId = student.curriculumVersionId;
  if (versionId == null) return student;
  final version = await CurriculumVersion.db.findById(
    session,
    versionId,
  );
  final start = version?.specializationStartSemester;
  final semester = (2026 - (student.admissionYear ?? 2026)) * 2 + 1;
  if (start == null || semester < start) return student;
  final code = _seedSpecializations[(student.admissionYear! + number) % 3];
  final specialization = await Specialization.db.findFirstRow(
    session,
    where: (t) =>
        t.curriculumVersionId.equals(student.curriculumVersionId) &
        t.code.equals(code),
  );
  if (specialization == null) {
    throw StateError('Seed: $program has no specialization $code.');
  }
  return Student.db.updateRow(
    session,
    student.copyWith(specializationId: specialization.id),
  );
}

final _seedPlanCache = <String, List<CurriculumItem>>{};

/// Courses a student takes on the normal path: required, scheduled items
/// that count toward the degree and are common or of the student's own
/// specialization, in curriculum order.
Future<List<CurriculumItem>> _seedStudyPlan(
  Session session,
  Student student,
) async {
  final key = '${student.curriculumVersionId}/${student.specializationId}';
  final cached = _seedPlanCache[key];
  if (cached != null) return cached;
  final items = await CurriculumItem.db.find(
    session,
    where: (t) =>
        t.curriculumVersionId.equals(student.curriculumVersionId) &
        t.isRequired.equals(true) &
        t.countsTowardDegree.equals(true) &
        t.isScheduled.equals(true),
    orderBy: (t) => t.itemOrder,
  );
  final groups = await CurriculumGroup.db.find(
    session,
    where: (t) => t.curriculumVersionId.equals(student.curriculumVersionId),
  );
  final memberships = items.isEmpty
      ? <CurriculumItemMembership>[]
      : await CurriculumItemMembership.db.find(
          session,
          where: (t) => t.curriculumItemId.inSet(
            items.map((item) => item.id!).toSet(),
          ),
        );
  final groupsById = {for (final g in groups) g.id!: g};
  return _seedPlanCache[key] = [
    for (final item in items)
      if (belongsToSpecialization(
        item,
        memberships,
        groupsById,
        student.specializationId,
      ))
        item,
  ];
}

/// Major digits of the MSSV: CNTT (both tracks) 110, ATTT 111, KTDL 112.
const _majorDigits = {
  'CNTT': '110',
  'CNTT-JP': '110',
  'ATTT': '111',
  'KTDL': '112',
};

/// MSSV `<last 2 digits of admission year><major><3-digit sequence>`,
/// e.g. 23110001 = first CNTT student of 2023.
String _studentCode(int admissionYear, String program, int sequence) {
  final major = _majorDigits[program];
  if (major == null || sequence < 1 || sequence > 999) {
    throw StateError('Seed: no MSSV for $program/$sequence.');
  }
  return '${admissionYear % 100}$major${sequence.toString().padLeft(3, '0')}';
}

/// Second student of each catalog pair (even sequence: 002, 004).
bool _isSecondFixture(Student student) =>
    int.parse(student.studentCode.substring(5)).isEven;

/// Student of [userAccountId], renamed to [code] when an older seed gave it
/// a `DEV-*` code.
Future<Student?> _renameStudent(
  Session session,
  int userAccountId,
  String code,
) async {
  final student = await Student.db.findFirstRow(
    session,
    where: (t) => t.userAccountId.equals(userAccountId),
  );
  if (student == null || student.studentCode == code) return student;
  if (!student.studentCode.startsWith('DEV-')) {
    throw StateError(
      'Seed: student ${student.studentCode} would be renamed to $code.',
    );
  }
  return Student.db.updateRow(session, student.copyWith(studentCode: code));
}

const _schoolDomain = 'hcmute.edu.vn';

/// Login email of a seed account: `<code>@hcmute.edu.vn` (MSSV for students).
/// The seed never sends mail; do not enable mail delivery for these accounts.
String _schoolEmail(String code) => '${code.toLowerCase()}@$_schoolDomain';

/// Lecturer code `GV` + faculty `11` (FIT) + 3-digit sequence: GV11001.
String _lecturerCode(int sequence) =>
    'GV11${sequence.toString().padLeft(3, '0')}';

/// Admin code `QT` (quản trị) + 3-digit sequence: QT001.
String _adminCode(int sequence) => 'QT${sequence.toString().padLeft(3, '0')}';

/// Moves a seed account created by an earlier seed from its
/// `@example.test` address to [email] (application and login identity).
Future<void> _moveSeedEmail(
  Session session,
  String legacyEmail,
  String email,
) async {
  final account = await UserAccount.db.findFirstRow(
    session,
    where: (t) => t.schoolEmail.equals(legacyEmail),
  );
  if (account == null) return;
  final taken = await UserAccount.db.findFirstRow(
    session,
    where: (t) => t.schoolEmail.equals(email),
  );
  if (taken != null) {
    throw StateError('Seed: cannot move $legacyEmail, $email is taken.');
  }
  await session.db.transaction((tx) async {
    await UserAccount.db.updateRow(
      session,
      account.copyWith(schoolEmail: email, updatedAt: DateTime.now().toUtc()),
      transaction: tx,
    );
    final identity = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(legacyEmail),
      transaction: tx,
    );
    if (identity != null) {
      await EmailAccount.db.updateRow(
        session,
        identity.copyWith(email: email),
        transaction: tx,
      );
    }
  });
}

/// Lecturer of [userAccountId], renamed to [code] when an older seed gave it
/// a `DEV-*` code.
Future<Lecturer?> _renameLecturer(
  Session session,
  int userAccountId,
  String code,
) async {
  final lecturer = await Lecturer.db.findFirstRow(
    session,
    where: (t) => t.userAccountId.equals(userAccountId),
  );
  if (lecturer == null || lecturer.lecturerCode == code) return lecturer;
  if (!lecturer.lecturerCode.startsWith('DEV-')) {
    throw StateError(
      'Seed: lecturer ${lecturer.lecturerCode} would be renamed to $code.',
    );
  }
  return Lecturer.db.updateRow(session, lecturer.copyWith(lecturerCode: code));
}

/// Lop do seed tao hoac xac nhan trong lan chay hien tai. Chi nhung lop nay
/// moi duoc _DepartmentSeed doi giang vien; lop do Admin tao khong bi dong.
final _seedSectionIds = <int>{};

/// Section code in the format the admin UI generates for a course:
/// `<course code>-NN`, e.g. `DBMS330284-01`. Numbers used by the seed:
/// 01/02 catalog part, 03/04 scenario part, 05 grade-load part.
String _sectionCode(String courseCode, int number) =>
    '$courseCode-${number.toString().padLeft(2, '0')}';

const _buildings = ['A1', 'A2', 'A3', 'A4', 'A5', 'B1', 'B2', 'C1'];

/// Deterministic room `<building>-<floor><room>`, e.g. `A3-305`; different
/// [seed] values below 480 give different rooms.
String _room(int seed) {
  final building = _buildings[seed % _buildings.length];
  final floor = 1 + (seed ~/ _buildings.length) % 5;
  final number = 1 + (seed ~/ (_buildings.length * 5)) % 12;
  return '$building-$floor${number.toString().padLeft(2, '0')}';
}

const _familyNames = [
  'Nguyễn', 'Trần', 'Lê', 'Phạm', 'Hoàng', 'Huỳnh', 'Phan', 'Vũ', //
  'Võ', 'Đặng', 'Bùi', 'Đỗ', 'Hồ', 'Ngô', 'Dương', 'Lý', 'Trương', 'Đinh',
];
const _maleMiddleNames = [
  'Văn', 'Minh', 'Quốc', 'Hoàng', 'Gia', 'Đức', 'Thanh', 'Hữu', 'Tuấn', //
  'Anh', 'Nhật', 'Trọng',
];
const _femaleMiddleNames = [
  'Thị', 'Ngọc', 'Thanh', 'Thu', 'Mỹ', 'Bảo', 'Phương', 'Khánh', 'Kim', //
  'Hoài', 'Diệu', 'Như',
];
const _maleGivenNames = [
  'An', 'Bình', 'Dũng', 'Đạt', 'Hải', 'Hiếu', 'Huy', 'Khang', 'Khoa', //
  'Long', 'Nam', 'Phúc', 'Quân', 'Sơn', 'Tài', 'Thắng', 'Tuấn', 'Vinh',
  'Kiên', 'Lâm', 'Nhân', 'Thịnh', 'Trí', 'Vũ',
];
const _femaleGivenNames = [
  'Anh', 'Châu', 'Giang', 'Hà', 'Hân', 'Hương', 'Linh', 'Mai', 'My', //
  'Ngân', 'Nhi', 'Quỳnh', 'Tâm', 'Thảo', 'Trang', 'Trâm', 'Uyên', 'Vy',
  'Yến', 'Hạnh', 'Loan', 'Ly', 'Thư', 'Tiên',
];

/// Vietnamese full name fixed by [seed] (e.g. the MSSV), so reseeding gives
/// the same name; middle and given name always match one gender.
String _personName(int seed) {
  // Bam (Knuth) de cac MSSV lien tiep cho ten khac nhau.
  var h = (seed * 2654435761) % 4294967296;
  final female = h % 5 < 2; // ~40 % nu, nhu sinh vien khoi ky thuat
  h ~/= 5;
  final family = _familyNames[h % _familyNames.length];
  h ~/= _familyNames.length;
  final middles = female ? _femaleMiddleNames : _maleMiddleNames;
  final middle = middles[h % middles.length];
  h ~/= middles.length;
  final givens = female ? _femaleGivenNames : _maleGivenNames;
  return '$family $middle ${givens[h % givens.length]}';
}

/// Names given by earlier seeds ("Giảng viên DEV PDF 1", "SV UI – ...").
bool _isLegacyName(String? name) {
  final value = name?.trim() ?? '';
  return value.isEmpty ||
      value.contains('(DEV)') ||
      value.contains('DEV PDF') ||
      value.startsWith('SV UI') ||
      value.startsWith('Giảng viên UI') ||
      value.startsWith('Quản trị DEV');
}

/// Gives a seed account [name] when it still has a legacy placeholder name;
/// a name changed through the app is kept.
Future<UserAccount> _renameLegacyAccount(
  Session session,
  UserAccount account,
  String name,
) async {
  if (!_isLegacyName(account.name)) return account;
  return UserAccount.db.updateRow(
    session,
    account.copyWith(name: name, updatedAt: DateTime.now().toUtc()),
  );
}

// ===========================================================================
// Doi du lieu cua cac seed truoc (ma `DEV-*`) sang dinh dang that, giu nguyen
// id (diem, dang ky, lich su chat van gan dung). Chay truoc moi phan seed;
// lan chay sau khong con gi de doi. Ten tai khoan duoc doi trong tung phan
// (_renameLegacyAccount).
// ===========================================================================
class _LegacyRename {
  _LegacyRename._();

  static const _termNames = {
    'DEV-HK1': 'HK1',
    'DEV-PDF-HK1': 'HK1',
    'DEV-HK2': 'HK2',
  };

  /// Ma lop cua phan 2 (seed truoc) -> ma moi.
  static const _scenarioSections = {
    'DEV-UI-ADNT330580-01': 'ADNT330580-03',
    'DEV-UI-ARIN330585-MIN': 'ARIN330585-03',
    'DEV-UI-BDAN333977-01': 'BDAN333977-03',
    'DEV-UI-BDES333877-01': 'BDES333877-03',
    'DEV-UI-BDML434077-01': 'BDML434077-03',
    'DEV-UI-CAAL230180-01': 'CAAL230180-03',
    'DEV-UI-CLCO432779-01': 'CLCO432779-03',
    'DEV-UI-CRYP331980-01': 'CRYP331980-03',
    'DEV-UI-DAMI330484-01': 'DAMI330484-03',
    'DEV-UI-DASA230179-01': 'DASA230179-03',
    'DEV-UI-DAWH430784-01': 'DAWH430784-03',
    'DEV-UI-DBMS330284-01': 'DBMS330284-03',
    'DEV-UI-DIGR240485-01': 'DIGR240485-03',
    'DEV-UI-ENCS330537-01': 'ENCS330537-03',
    'DEV-UI-GELA220405-HH': 'GELA220405-03',
    'DEV-UI-HK2-DBSE431284-01': 'DBSE431284-03',
    'DEV-UI-INPR140285-01': 'INPR140285-03',
    'DEV-UI-IPPA233277-01': 'IPPA233277-03',
    'DEV-UI-ISAD330384-01': 'ISAD330384-03',
    'DEV-UI-ITEN420885-01': 'ITEN420885-03',
    'DEV-UI-LLCT130105-FULL': 'LLCT130105-03',
    'DEV-UI-LLCT220514-CHO': 'LLCT220514-03',
    'DEV-UI-MATH132101-01': 'MATH132101-03',
    'DEV-UI-MOPR331279-01': 'MOPR331279-03',
    'DEV-UI-NEES330380-GH': 'NEES330380-03',
    'DEV-UI-NPRO430980-DRAFT': 'NPRO430980-03',
    'DEV-UI-OOPR230279-CT': 'OOPR230279-03',
    'DEV-UI-OOPR230279-SAP': 'OOPR230279-04',
    'DEV-UI-PRBE214262-ML': 'PRBE214262-03',
    'DEV-UI-PRTE230385-01': 'PRTE230385-03',
    'DEV-UI-SOEN330679-01': 'SOEN330679-03',
    'DEV-UI-SOTE431079-01': 'SOTE431079-03',
    'DEV-UI-WEPR330479-01': 'WEPR330479-03',
  };

  static final _sectionPatterns = [
    (RegExp(r'^DEV-PDF-([A-Z0-9]+)-A$'), 1),
    (RegExp(r'^DEV-PDF-([A-Z0-9]+)-B$'), 2),
    (RegExp(r'^DEV-HK2-([A-Z0-9]+)-A$'), 1),
    (RegExp(r'^DEV-HK2-([A-Z0-9]+)-B$'), 2),
    (RegExp(r'^DEV-HIS-([A-Z0-9]+)$'), 1),
    (RegExp(r'^DEV-UI-HIS-([A-Z0-9]+)$'), 1),
    (RegExp(r'^DEV-GRADE-([A-Z0-9]+)-01$'), _GradeLoadSeed.sectionNumber),
  ];

  static const _legacyChatTitle = 'DEV PDF: tư vấn học kỳ';
  static const _legacyChatQuestion =
      'Tôi nên học các môn nào trong học kỳ này?';
  static const _legacyChatAnswer =
      'Hãy xem các lớp học phần DEV PDF phù hợp với chương trình của bạn.';
  static const _legacyAuditAction = 'DEV_PDF_SEED_CREATED';

  static String? newSectionCode(String code) {
    final scenario = _scenarioSections[code];
    if (scenario != null) return scenario;
    for (final (pattern, number) in _sectionPatterns) {
      final match = pattern.firstMatch(code);
      if (match != null) return _sectionCode(match[1]!, number);
    }
    return null;
  }

  static Future<void> run(Session session) async {
    final changes = <String>[];
    final skipped = <String>[];

    for (final term in await AcademicTerm.db.find(
      session,
      where: (t) => t.termName.inSet(_termNames.keys.toSet()),
    )) {
      final name = _termNames[term.termName]!;
      final taken = await AcademicTerm.db.findFirstRow(
        session,
        where: (t) =>
            t.academicYear.equals(term.academicYear) & t.termName.equals(name),
      );
      if (taken != null) {
        skipped.add('${term.termName} ${term.academicYear}');
        continue;
      }
      await AcademicTerm.db.updateRow(session, term.copyWith(termName: name));
      changes.add('term ${term.termName} -> $name ${term.academicYear}');
    }

    var sections = 0;
    for (final section in await CourseSection.db.find(
      session,
      where: (t) => t.sectionCode.like('DEV-%'),
      orderBy: (t) => t.id,
    )) {
      final code = newSectionCode(section.sectionCode);
      final taken = code == null
          ? null
          : await CourseSection.db.findFirstRow(
              session,
              where: (t) =>
                  t.termId.equals(section.termId) & t.sectionCode.equals(code),
            );
      if (code == null || taken != null) {
        skipped.add(section.sectionCode);
        continue;
      }
      await CourseSection.db.updateRow(
        session,
        section.copyWith(sectionCode: code),
      );
      sections++;
    }
    if (sections > 0) changes.add('$sections sections');

    final slots = await TimetableSlot.db.find(
      session,
      where: (t) => t.room.like('DEV-%') | t.room.like('UI-%'),
    );
    for (final slot in slots) {
      await TimetableSlot.db.updateRow(
        session,
        slot.copyWith(room: _room(slot.courseSectionId % 480)),
      );
    }
    if (slots.isNotEmpty) changes.add('${slots.length} rooms');

    final conversations = await ChatbotConversation.db.find(
      session,
      where: (t) => t.title.equals(_legacyChatTitle),
    );
    for (final conversation in conversations) {
      await ChatbotConversation.db.updateRow(
        session,
        conversation.copyWith(title: _CatalogSeed._chatTitle),
      );
    }
    for (final message in await ChatbotMessage.db.find(
      session,
      where: (t) =>
          t.content.equals(_legacyChatQuestion) |
          t.content.equals(_legacyChatAnswer) |
          t.content.like('%DEV-UI-%'),
    )) {
      await ChatbotMessage.db.updateRow(
        session,
        message.copyWith(content: _chatText(message.content)),
      );
    }
    for (final request in await ChatbotRequest.db.find(
      session,
      where: (t) =>
          t.question.equals(_legacyChatQuestion) |
          t.answer.equals(_legacyChatAnswer) |
          t.answer.like('%DEV-UI-%'),
    )) {
      await ChatbotRequest.db.updateRow(
        session,
        request.copyWith(
          question: _chatText(request.question),
          answer: _chatText(request.answer),
        ),
      );
    }
    if (conversations.isNotEmpty) {
      changes.add('${conversations.length} chat conversations');
    }

    for (final log in await AuditLog.db.find(
      session,
      where: (t) => t.action.equals(_legacyAuditAction),
    )) {
      await AuditLog.db.updateRow(
        session,
        log.copyWith(
          action: AuditService.termCreated,
          details:
              'Tạo học kỳ ${_CatalogSeed._seedTermName} năm học '
              '${_CatalogSeed._seedAcademicYear}',
          targetUserAccountId: null,
          createdAt: DateTime.utc(2026, 7, 15, 2, 30),
        ),
      );
      changes.add('audit log ${log.id}');
    }

    if (changes.isNotEmpty || skipped.isNotEmpty) {
      stdout.writeln(
        '[SEED] Renamed legacy DEV data: ${changes.join(', ')}'
        '${skipped.isEmpty ? '' : '; skipped (name taken or unknown): ${skipped.join(', ')}'}.',
      );
    }
  }

  static String _chatText(String text) {
    if (text == _legacyChatQuestion) return _CatalogSeed._chatQuestion;
    if (text == _legacyChatAnswer) return _CatalogSeed._chatAnswer;
    return text.replaceAllMapped(
      RegExp(r'DEV-UI-[A-Z0-9-]+'),
      (m) => _scenarioSections[m[0]] ?? m[0]!,
    );
  }
}

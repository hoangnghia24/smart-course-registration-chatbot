import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../../generated/protocol.dart';
import '../curriculum/curriculum_rules.dart';
import '../term_planning_rules.dart';
import 'sample_data_seed.dart';

/// The only data seed of the server, for development, testing and demos.
/// Documented in docs/seed_data.md.
///
/// Two bundled files hold the data; no data is written in Dart code:
/// - `data/curricula.json`: the 7 official curricula, read from the PDFs by
///   `scripts/build_curricula_catalog.py`;
/// - `data/sample_data.json`: students, lecturers, classes, registrations and
///   grades, simulated along those curricula by `scripts/build_sample_data.py`.
/// `data/rooms.json` lists the rooms of the school.
///
/// The seed only fills an EMPTY database: once any academic term exists it
/// changes nothing, so data entered through the app is never touched. To load
/// a new version of the files, start from a new database.
///
/// Runs after the migrations when enabled:
/// - development: on unless `SEED_DATA=false`;
/// - any other run mode (staging, production): off unless `SEED_DATA=true`.
///
/// Needs `SEED_ADMIN_PASSWORD`, `SEED_LECTURER_PASSWORD` and
/// `SEED_STUDENT_PASSWORD` (16+ characters each).
class AppSeed {
  AppSeed._();

  /// Whether the seed runs in [runMode] given the `SEED_DATA` variable.
  static bool isEnabled(String runMode, String? flag) {
    final value = flag?.trim().toLowerCase() ?? '';
    if (value.isEmpty) return runMode == 'development';
    return value == 'true';
  }

  static Future<void> run(Session session, String runMode) async {
    if (!isEnabled(runMode, Platform.environment['SEED_DATA'])) {
      stdout.writeln(
        '[SEED] Skipped (run mode $runMode, SEED_DATA unset/false).',
      );
      return;
    }
    // Hoc ky duoc ghi sau cung, trong mot transaction: chua co hoc ky nghia la
    // CSDL trong hoac lan nap truoc bi ngat giua chung va can chay tiep.
    if (await AcademicTerm.db.count(session) > 0) {
      stdout.writeln(
        '[SEED] Database already has data: nothing changed. New sample data '
        'is only loaded into an empty database (docs/seed_data.md).',
      );
      return;
    }
    final passwords = {
      for (final role in AccountRole.values)
        role:
            Platform.environment['SEED_${role.name.toUpperCase()}_PASSWORD'] ??
            '',
    };
    for (final entry in passwords.entries) {
      if (entry.value.length < 16) {
        throw StateError(
          'Seed requires a 16+ character '
          'SEED_${entry.key.name.toUpperCase()}_PASSWORD.',
        );
      }
    }
    if (runMode != 'development') {
      stdout.writeln('[SEED] SEED_DATA=true in $runMode: seeding sample data.');
    }
    final versions = await _CatalogSeed.run(session);
    await SampleDataSeed.run(
      session,
      data:
          jsonDecode(
                await _CatalogSeed._bundledFile(
                  'data/sample_data.json',
                ).readAsString(),
              )
              as Map<String, dynamic>,
      versions: versions,
      passwords: passwords,
    );
  }
}

/// Curricula, courses and rooms.
class _CatalogSeed {
  _CatalogSeed._();

  /// The published versions by `<program>/<effective year>`.
  static Future<Map<String, CurriculumVersion>> run(Session session) async {
    final catalog =
        jsonDecode(await _bundledFile('data/curricula.json').readAsString())
            as Map<String, dynamic>;
    _validateCatalog(catalog);
    final versions = await _importCatalog(session, catalog);
    await _markOnsiteOnlyCourses(session);
    await _ensureRooms(session);
    stdout.writeln(
      '[SEED] Curriculum catalog ready: ${versions.length} published '
      'versions from data/curricula.json.',
    );
    return versions;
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
}

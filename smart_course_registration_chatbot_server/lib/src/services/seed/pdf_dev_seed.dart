import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../../generated/protocol.dart';
import '../auth/school_account_provisioner.dart';
import '../teaching_schedule_rules.dart';

/// Portable, idempotent development fixtures based on the bundled PDF catalog.
/// Never run outside development and never overwrite a pre-existing version.
class PdfDevSeed {
  PdfDevSeed._();

  static const _accountDomain = 'example.test';
  static const _seedTermName = 'DEV-PDF-HK1';
  static const _seedAcademicYear = '2026-2027';

  static Future<void> run(Session session) async {
    if (Platform.environment['APP_ENV']?.trim().toLowerCase() !=
            'development' ||
        Platform.environment['ALLOW_DEV_SEED']?.trim().toLowerCase() !=
            'true' ||
        Platform.environment['SEED_PDF_DEV_DATA']?.trim().toLowerCase() ==
            'false') {
      return;
    }

    final passwords = <AccountRole, String>{
      AccountRole.admin: Platform.environment['SEED_ADMIN_PASSWORD'] ?? '',
      AccountRole.lecturer:
          Platform.environment['SEED_LECTURER_PASSWORD'] ?? '',
      AccountRole.student: Platform.environment['SEED_STUDENT_PASSWORD'] ?? '',
    };
    for (final entry in passwords.entries) {
      if (entry.value.length < 16) {
        throw StateError(
          'PDF dev seed requires a 16+ character SEED_${entry.key.name.toUpperCase()}_PASSWORD.',
        );
      }
    }

    final sql = await _bundledFile(
      'scripts/seed_pdf_curricula.sql',
    ).readAsString();
    final catalog =
        jsonDecode(
              await _bundledFile(
                'data/pdf_curricula_draft.json',
              ).readAsString(),
            )
            as Map<String, dynamic>;
    final programs = (catalog['programs'] as List).cast<Map<String, dynamic>>();
    _validateCatalog(programs);
    await session.db.transaction((tx) async {
      await session.db.unsafeExecute(sql, transaction: tx);
    });
    stdout.writeln('[PDF DEV SEED] Official PDF draft catalog ready.');

    final fixtureVersions = await _ensurePublishedFixtures(session, programs);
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
    await _ensurePrerequisites(session);
    await _ensureChats(session, students);
    await _ensureAudit(session, admins.first, students.first);
    stdout.writeln(
      '[PDF DEV SEED] ${admins.length} admins, ${lecturers.length} lecturers, '
      '${students.length} students, '
      '${sections.values.fold<int>(0, (count, pair) => count + pair.length)} sections ready.',
    );
  }

  static File _bundledFile(String relativePath) {
    final fromCwd = File(relativePath);
    if (fromCwd.existsSync()) return fromCwd;
    final fromScript = File.fromUri(
      Platform.script.resolve('../$relativePath'),
    );
    if (fromScript.existsSync()) return fromScript;
    throw StateError('Missing bundled PDF dev seed file: $relativePath');
  }

  static void _validateCatalog(List<Map<String, dynamic>> programs) {
    if (programs.length != 7) {
      throw StateError('PDF catalog must contain seven source versions.');
    }
    final keys = <String>{};
    var itemCount = 0;
    for (final program in programs) {
      final code = program['programCode'] as String;
      final year = program['effectiveYear'] as int;
      if (!keys.add('$code/$year') ||
          !const {'CNTT', 'ATTT', 'KTDL', 'CNTT-JP'}.contains(code) ||
          !const {2023, 2026}.contains(year) ||
          (code == 'CNTT-JP' && year != 2026)) {
        throw StateError('Invalid PDF program key $code/$year.');
      }
      final courseCodes = <String>{};
      for (final course in program['courses'] as List) {
        final item = course as Map<String, dynamic>;
        final courseCode = item['code'] as String;
        if (!courseCodes.add(courseCode) ||
            (item['credits'] as int) < 1 ||
            (item['credits'] as int) > 12 ||
            (item['semester'] as int) < 1 ||
            (item['semester'] as int) > 8) {
          throw StateError('Invalid PDF course $code/$year/$courseCode.');
        }
        itemCount++;
      }
    }
    if (itemCount != 370) {
      throw StateError('PDF catalog item count changed: $itemCount.');
    }
  }

  static Future<Map<String, CurriculumVersion>> _ensurePublishedFixtures(
    Session session,
    List<Map<String, dynamic>> programs,
  ) async {
    final result = <String, CurriculumVersion>{};
    for (final spec in programs) {
      final code = spec['programCode'] as String;
      final year = spec['effectiveYear'] as int;
      final curriculum = await Curriculum.db.findFirstRow(
        session,
        where: (t) => t.code.equals(code),
      );
      if (curriculum == null || curriculum.majorCode != spec['majorCode']) {
        throw StateError('Missing or incompatible PDF curriculum $code.');
      }
      final official = await CurriculumVersion.db.findFirstRow(
        session,
        where: (t) =>
            t.curriculumId.equals(curriculum.id!) &
            t.versionCode.equals('$year'),
      );
      if (official == null ||
          official.status != 'DRAFT' ||
          official.effectiveYear != year) {
        throw StateError('Missing PDF draft version $code/$year.');
      }
      final devCode = 'DEV-PDF-$year';
      var fixture = await CurriculumVersion.db.findFirstRow(
        session,
        where: (t) =>
            t.curriculumId.equals(curriculum.id!) &
            t.versionCode.equals(devCode),
      );
      if (fixture != null) {
        if (fixture.status != 'PUBLISHED' ||
            fixture.effectiveYear != year ||
            fixture.totalCreditsRequired != official.totalCreditsRequired) {
          throw StateError('Conflicting dev fixture version $code/$year.');
        }
        final originalItems = await CurriculumItem.db.find(
          session,
          where: (t) => t.curriculumVersionId.equals(official.id!),
        );
        final fixtureItems = await CurriculumItem.db.find(
          session,
          where: (t) => t.curriculumVersionId.equals(fixture!.id!),
        );
        final originalByCourse = {
          for (final item in originalItems) item.courseId: item,
        };
        if (fixtureItems.length != originalItems.length ||
            fixtureItems.any((item) {
              final original = originalByCourse[item.courseId];
              return original == null ||
                  original.semester != item.semester ||
                  original.credits != item.credits ||
                  original.isRequired != item.isRequired;
            })) {
          throw StateError('Dev fixture $code/$year differs from PDF source.');
        }
        result['$code/$year'] = fixture;
        continue;
      }
      fixture = await session.db.transaction((tx) async {
        final saved = await CurriculumVersion.db.insertRow(
          session,
          CurriculumVersion(
            curriculumId: curriculum.id!,
            versionCode: devCode,
            effectiveYear: year,
            status: 'PUBLISHED',
            totalCreditsRequired: official.totalCreditsRequired,
            revision: 1,
            publishedAt: DateTime.now().toUtc(),
          ),
          transaction: tx,
        );
        final groups = await CurriculumGroup.db.find(
          session,
          where: (t) => t.curriculumVersionId.equals(official.id!),
          transaction: tx,
        );
        final groupIds = <int, int>{};
        for (final group in groups) {
          final copy = await CurriculumGroup.db.insertRow(
            session,
            CurriculumGroup(
              curriculumVersionId: saved.id!,
              groupCode: group.groupCode,
              groupName: group.groupName,
              groupOrder: group.groupOrder,
            ),
            transaction: tx,
          );
          groupIds[group.id!] = copy.id!;
        }
        final items = await CurriculumItem.db.find(
          session,
          where: (t) => t.curriculumVersionId.equals(official.id!),
          transaction: tx,
        );
        if (items.length != (spec['courses'] as List).length) {
          throw StateError('Incomplete official PDF version $code/$year.');
        }
        await CurriculumItem.db.insert(
          session,
          [
            for (final item in items)
              CurriculumItem(
                curriculumVersionId: saved.id!,
                courseId: item.courseId,
                semester: item.semester,
                isRequired: item.isRequired,
                groupId: item.groupId == null ? null : groupIds[item.groupId],
                itemOrder: item.itemOrder,
                credits: item.credits,
              ),
          ],
          transaction: tx,
        );
        return saved;
      });
      result['$code/$year'] = fixture!;
    }
    // Preserve membership in multiple tracks for shared specialization courses.
    await session.db.unsafeExecute('''
INSERT INTO app_curriculum_item_group ("itemId", "groupId")
SELECT fixtureItem.id, fixtureGroup.id
FROM app_curriculum_version official
JOIN app_curriculum_version fixture
  ON fixture."curriculumId" = official."curriculumId"
  AND fixture."effectiveYear" = official."effectiveYear"
  AND fixture."versionCode" = 'DEV-PDF-' || official."effectiveYear"::text
JOIN app_curriculum_item originalItem
  ON originalItem."curriculumVersionId" = official.id
JOIN app_curriculum_item_group originalLink
  ON originalLink."itemId" = originalItem.id
JOIN app_curriculum_group originalGroup
  ON originalGroup.id = originalLink."groupId"
JOIN app_curriculum_item fixtureItem
  ON fixtureItem."curriculumVersionId" = fixture.id
  AND fixtureItem."courseId" = originalItem."courseId"
JOIN app_curriculum_group fixtureGroup
  ON fixtureGroup."curriculumVersionId" = fixture.id
  AND fixtureGroup."groupCode" = originalGroup."groupCode"
WHERE official."versionCode" IN ('2023', '2026')
ON CONFLICT ("itemId", "groupId") DO NOTHING
''');
    return result;
  }

  static Future<List<UserAccount>> _ensureAdmins(
    Session session,
    String password,
  ) async {
    final admins = <UserAccount>[];
    for (var number = 1; number <= 3; number++) {
      final code = 'DEV-PDF-ADMIN-${number.toString().padLeft(2, '0')}';
      final email = 'dev-pdf-admin-$number@$_accountDomain';
      var account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(email),
      );
      if (account == null) {
        final id = await SchoolAccountProvisioner.create(
          session,
          email: email,
          password: password,
          name: 'Quản trị DEV PDF $number',
          role: AccountRole.admin,
        );
        account = await UserAccount.db.findById(session, id);
      }
      if (account == null ||
          account.role != AccountRole.admin ||
          account.status != AccountStatus.active ||
          (account.adminCode != null && account.adminCode != code)) {
        throw StateError('Conflicting PDF admin account $email.');
      }
      if (account.adminCode == null) {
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
      final code = 'DEV-PDF-GV${number.toString().padLeft(2, '0')}';
      final email = 'dev-pdf-lecturer-$number@$_accountDomain';
      var account = await UserAccount.db.findFirstRow(
        session,
        where: (t) => t.schoolEmail.equals(email),
      );
      if (account == null) {
        await SchoolAccountProvisioner.create(
          session,
          email: email,
          password: password,
          name: 'Giảng viên DEV PDF $number',
          role: AccountRole.lecturer,
          lecturerCode: code,
        );
        account = await UserAccount.db.findFirstRow(
          session,
          where: (t) => t.schoolEmail.equals(email),
        );
      }
      final lecturer = await Lecturer.db.findFirstRow(
        session,
        where: (t) => t.lecturerCode.equals(code),
      );
      if (account == null ||
          account.role != AccountRole.lecturer ||
          account.status != AccountStatus.active ||
          lecturer == null ||
          lecturer.userAccountId != account.id ||
          lecturer.teachingStatus != LecturerStatus.active) {
        throw StateError('Conflicting PDF lecturer $code.');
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
        final code = 'DEV-PDF-${spec.year}-${spec.program}-$suffix';
        final email = '${code.toLowerCase()}@$_accountDomain';
        var account = await UserAccount.db.findFirstRow(
          session,
          where: (t) => t.schoolEmail.equals(email),
        );
        if (account == null) {
          await SchoolAccountProvisioner.create(
            session,
            email: email,
            password: password,
            name:
                'Sinh viên ${spec.program} khóa ${spec.year} số $suffix (DEV)',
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
        final student = await Student.db.findFirstRow(
          session,
          where: (t) => t.studentCode.equals(code),
        );
        if (account == null ||
            account.role != AccountRole.student ||
            account.status != AccountStatus.active ||
            student == null ||
            student.userAccountId != account.id ||
            student.curriculumVersionId != version.id ||
            student.admissionYear != spec.year ||
            student.academicStatus != 'STUDYING') {
          throw StateError('Conflicting PDF student $code.');
        }
        students.add(student);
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
    final registrationStart = start.subtract(const Duration(days: 21));
    final registrationEnd = end.subtract(const Duration(days: 7));
    final adjustmentStart = end.subtract(const Duration(days: 6));
    if (existing != null) {
      if (existing.startAt != start ||
          existing.endAt != end ||
          existing.maxCreditsPerTerm != 28 ||
          existing.phase1StartAt != start ||
          existing.phase1EndAt != start.add(const Duration(days: 69)) ||
          existing.phase2StartAt != start.add(const Duration(days: 70)) ||
          existing.phase2EndAt != end) {
        throw StateError('Conflicting PDF dev academic term.');
      }
      if (existing.registrationEndAt != registrationEnd ||
          existing.adjustmentStartAt != adjustmentStart ||
          existing.adjustmentEndAt != end) {
        return AcademicTerm.db.updateRow(
          session,
          existing.copyWith(
            registrationStartAt: registrationStart,
            registrationEndAt: registrationEnd,
            adjustmentStartAt: adjustmentStart,
            adjustmentEndAt: end,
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
        registrationStartAt: registrationStart,
        registrationEndAt: registrationEnd,
        adjustmentStartAt: adjustmentStart,
        adjustmentEndAt: end,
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
      final items = await CurriculumItem.db.find(
        session,
        where: (t) =>
            t.curriculumVersionId.equals(student.curriculumVersionId) &
            t.semester.equals(semester),
      );
      courseIds.addAll(items.map((item) => item.courseId));
    }
    final courses = await Course.db.find(
      session,
      where: (t) => t.id.inSet(courseIds),
      orderBy: (t) => t.code,
    );
    if (courses.length != courseIds.length || courses.isEmpty) {
      throw StateError('PDF dev sections reference missing courses.');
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
        final sectionCode = 'DEV-PDF-${course.code}-${copy == 0 ? 'A' : 'B'}';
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
            section.teachingPhase != phase ||
            section.lecturerId != lecturer.id) {
          throw StateError('Conflicting PDF section $sectionCode.');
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
              room: 'DEV-PDF-${index + 1}-${copy + 1}',
            ),
          );
          occupied.add((lecturerId: lecturer.id!, phase: phase, slot: free));
        } else if (priorSlots.length != 1) {
          throw StateError(
            'PDF section $sectionCode has unexpected timetable.',
          );
        }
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
        'Each PDF dev section needs exactly one timetable slot.',
      );
    }
    for (final student in students) {
      final existingEnrollments = await Enrollment.db.find(
        session,
        where: (t) => t.studentId.equals(student.id!),
      );
      final chosenSections = <CourseSection>[];
      final semester = (2026 - student.admissionYear!) * 2 + 1;
      final items = await CurriculumItem.db.find(
        session,
        where: (t) =>
            t.curriculumVersionId.equals(student.curriculumVersionId) &
            t.semester.equals(semester) &
            t.isRequired.equals(true),
        orderBy: (t) => t.itemOrder,
      );
      var created = 0;
      for (final item in items) {
        final pair = sections[item.courseId];
        if (pair == null || pair.length != 2) continue;
        final preferred = student.studentCode.endsWith('-02')
            ? [pair[1], pair[0]]
            : pair;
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
        final matching = existingEnrollments
            .where(
              (enrollment) => pair.any((s) => s.id == enrollment.sectionId),
            )
            .toList();
        if (matching.length > 1) {
          throw StateError(
            'Duplicate PDF enrollment for ${student.studentCode}.',
          );
        }
        final existing = matching.firstOrNull;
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
              registeredAt: term.startAt.subtract(const Duration(days: 14)),
              gradeStatus: 'NOT_ENTERED',
              resultStatus: 'PENDING',
            ),
          );
        } else if (existing.status != 'ENROLLED' ||
            existing.enrollmentType != 'REGULAR' ||
            existing.gradeStatus != 'NOT_ENTERED') {
          throw StateError(
            'Conflicting PDF enrollment for ${student.studentCode}.',
          );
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

  static Future<void> _ensurePrerequisites(Session session) async {
    const pairs = [
      ('PRTE230385', 'INPR140285'),
      ('OOPR230279', 'PRTE230385'),
      ('DBMS330284', 'DBSY240184'),
    ];
    for (final (courseCode, prerequisiteCode) in pairs) {
      final course = await Course.db.findFirstRow(
        session,
        where: (t) => t.code.equals(courseCode),
      );
      final prerequisite = await Course.db.findFirstRow(
        session,
        where: (t) => t.code.equals(prerequisiteCode),
      );
      if (course == null ||
          prerequisite == null ||
          course.id == prerequisite.id) {
        throw StateError('Missing prerequisite $courseCode/$prerequisiteCode.');
      }
      final existing = await Prerequisite.db.findFirstRow(
        session,
        where: (t) =>
            t.courseId.equals(course.id!) &
            t.prerequisiteCourseId.equals(prerequisite.id!),
      );
      if (existing == null) {
        await Prerequisite.db.insertRow(
          session,
          Prerequisite(
            courseId: course.id!,
            prerequisiteCourseId: prerequisite.id!,
          ),
        );
      }
    }
  }

  static Future<void> _ensureChats(
    Session session,
    List<Student> students,
  ) async {
    for (final student in students) {
      const title = 'DEV PDF: tư vấn học kỳ';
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
      final requestId = 'dev-pdf-${student.studentCode.toLowerCase()}';
      final request = await ChatbotRequest.db.findFirstRow(
        session,
        where: (t) =>
            t.studentId.equals(student.id!) &
            t.clientRequestId.equals(requestId),
      );
      if (request == null) {
        await ChatbotRequest.db.insertRow(
          session,
          ChatbotRequest(
            studentId: student.id!,
            conversationId: conversation.id!,
            clientRequestId: requestId,
            question: 'Tôi nên học các môn nào trong học kỳ này?',
            answer:
                'Hãy xem các lớp học phần DEV PDF phù hợp với chương trình của bạn.',
            createdAt: conversation.createdAt,
          ),
        );
      } else if (request.conversationId != conversation.id) {
        throw StateError(
          'Conflicting PDF chat request for ${student.studentCode}.',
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
              content: 'Tôi nên học các môn nào trong học kỳ này?',
              createdAt: conversation.createdAt,
            ),
            ChatbotMessage(
              conversationId: conversation.id!,
              role: ChatbotMessageRole.assistant,
              content:
                  'Hãy xem các lớp học phần DEV PDF phù hợp với chương trình của bạn.',
              createdAt: conversation.createdAt.add(const Duration(seconds: 1)),
            ),
          ],
        );
      }
    }
  }

  static Future<void> _ensureAudit(
    Session session,
    UserAccount admin,
    Student student,
  ) async {
    const marker = 'DEV_PDF_SEED_CREATED';
    final existing = await AuditLog.db.findFirstRow(
      session,
      where: (t) => t.action.equals(marker),
    );
    if (existing != null) return;
    await AuditLog.db.insertRow(
      session,
      AuditLog(
        actorUserAccountId: admin.id!,
        targetUserAccountId: student.userAccountId,
        action: marker,
        createdAt: DateTime.now().toUtc(),
        details: 'Synthetic development fixture; not an administrative action.',
      ),
    );
  }
}

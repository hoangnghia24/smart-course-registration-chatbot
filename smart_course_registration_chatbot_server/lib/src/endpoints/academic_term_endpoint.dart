import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/audit_service.dart';
import '../services/db_utils.dart';
import '../services/enrollment_rules.dart';

class AcademicTermEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _statuses = {'PLANNED', 'ACTIVE', 'CLOSED', 'COMPLETED'};

  Future<AcademicTerm> createTerm(
    Session session,
    AcademicTermInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    if (input.id != null) {
      throw AppException(
        code: 'INVALID_ID',
        message: 'Không cung cấp ID khi tạo học kỳ.',
      );
    }
    _validate(input);
    final term = await session.db.transaction((tx) async {
      await _ensureTermUnique(session, input, transaction: tx);
      final inserted = await AcademicTerm.db.insertRow(
        session,
        _fromInput(input),
        transaction: tx,
      );
      if (input.courseIds != null) {
        await _syncTermCourses(
          session,
          inserted.id!,
          input.courseIds!,
          transaction: tx,
        );
      }
      return inserted;
    });
    await AuditService.log(
      session,
      action: AuditService.termCreated,
      details: _describeTerm(term, courseCount: input.courseIds?.toSet().length),
    );
    return term;
  }

  Future<AcademicTerm> updateTerm(
    Session session,
    AcademicTermInput input,
  ) async {
    await AccountGuard.requireAdminId(session);
    if (input.id == null) {
      throw AppException(
        code: 'ID_REQUIRED',
        message: 'ID học kỳ là bắt buộc.',
      );
    }
    _validate(input);
    final term = await session.db.transaction((tx) async {
      final locked = await lockTermRow(session, tx, input.id!);
      if (!locked) {
        throw AppException(
          code: 'TERM_NOT_FOUND',
          message: 'Không tìm thấy học kỳ.',
        );
      }
      await _findTerm(session, input.id!, transaction: tx);
      await _ensureTermUnique(session, input, transaction: tx);
      final updated = await AcademicTerm.db.updateRow(
        session,
        _fromInput(input),
        transaction: tx,
      );
      if (input.courseIds != null) {
        await _syncTermCourses(
          session,
          updated.id!,
          input.courseIds!,
          transaction: tx,
        );
      }
      return updated;
    });
    await AuditService.log(
      session,
      action: AuditService.termUpdated,
      details: _describeTerm(term, courseCount: input.courseIds?.toSet().length),
    );
    return term;
  }

  /// Lấy danh sách môn học dự kiến mở trong một học kỳ.
  Future<List<AcademicTermCourseDto>> getTermCourses(
    Session session,
    int termId,
  ) async {
    await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.lecturer,
        AccountRole.student,
      },
    );
    if (termId <= 0) {
      throw AppException(
        code: 'INVALID_ID',
        message: 'ID học kỳ không hợp lệ.',
      );
    }
    await _findTerm(session, termId);
    return _loadTermCourses(session, termId);
  }

  /// Lưu danh sách môn học dự kiến mở của học kỳ một cách nguyên tử.
  Future<List<AcademicTermCourseDto>> saveTermCourses(
    Session session,
    int termId,
    List<int> courseIds,
  ) async {
    await AccountGuard.requireAdminId(session);
    if (termId <= 0) {
      throw AppException(
        code: 'INVALID_ID',
        message: 'ID học kỳ không hợp lệ.',
      );
    }
    final term = await session.db.transaction((tx) async {
      final locked = await lockTermRow(session, tx, termId);
      if (!locked) {
        throw AppException(
          code: 'TERM_NOT_FOUND',
          message: 'Không tìm thấy học kỳ.',
        );
      }
      final found = await _findTerm(session, termId, transaction: tx);
      await _syncTermCourses(session, termId, courseIds, transaction: tx);
      return found;
    });
    await AuditService.log(
      session,
      action: AuditService.termCoursesUpdated,
      details:
          '${term.termName} ${term.academicYear}: '
          '${courseIds.toSet().length} môn dự kiến mở',
    );
    return _loadTermCourses(session, termId);
  }

  /// Tìm kiếm môn học đang hoạt động để Admin chọn mở cho học kỳ (có phân trang).
  Future<List<CourseDto>> searchTermCourseCatalog(
    Session session,
    String query,
    int page,
    int pageSize,
  ) async {
    await AccountGuard.requireAdminId(session);
    if (page < 1 || page > 1000 || pageSize < 1 || pageSize > 50) {
      throw AppException(
        code: 'INVALID_PAGINATION',
        message: 'Tham số phân trang không hợp lệ.',
      );
    }
    final keyword = query.trim();
    if (keyword.runes.length > 64) {
      throw AppException(
        code: 'INVALID_SEARCH_QUERY',
        message: 'Từ khóa tìm kiếm quá dài.',
      );
    }
    final offset = (page - 1) * pageSize;
    final courses = await Course.db.find(
      session,
      where: (t) {
        final active = t.isActive.equals(true);
        if (keyword.isEmpty) return active;
        final escaped = escapeLikePattern(keyword);
        final pattern = '%$escaped%';
        return active & (t.code.ilike(pattern) | t.name.ilike(pattern));
      },
      orderByList: (t) => [
        Order(column: t.code, orderDescending: false),
        Order(column: t.id, orderDescending: false),
      ],
      limit: pageSize,
      offset: offset,
    );
    return courses
        .map(
          (course) => CourseDto(
            id: course.id,
            code: course.code,
            name: course.name,
            credits: course.credits,
            description: course.description,
            isActive: course.isActive,
          ),
        )
        .toList();
  }

  /// Mô tả ngắn học kỳ và cửa sổ đăng ký để ghi nhật ký.
  static String _describeTerm(AcademicTerm term, {int? courseCount}) {
    String day(DateTime? d) =>
        d == null ? '?' : d.toIso8601String().substring(0, 10);
    final coursesSuffix =
        courseCount == null ? '' : '; $courseCount môn dự kiến mở';
    return '${term.termName} ${term.academicYear} (${term.status}); '
        'đăng ký ${day(term.registrationStartAt)} → '
        '${day(term.registrationEndAt)}; '
        'điều chỉnh ${day(term.adjustmentStartAt)} → '
        '${day(term.adjustmentEndAt)}$coursesSuffix';
  }

  Future<List<AcademicTerm>> getTerms(Session session) async {
    await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.lecturer,
        AccountRole.student,
      },
    );
    final terms = await AcademicTerm.db.find(
      session,
      orderByList: (t) => [
        Order(column: t.startAt, orderDescending: true),
        Order(column: t.id, orderDescending: true),
      ],
    );
    return terms.map(_withFixedCreditLimit).toList();
  }

  Future<AcademicTerm> getTermDetails(Session session, int termId) async {
    await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.lecturer,
        AccountRole.student,
      },
    );
    return _withFixedCreditLimit(await _findTerm(session, termId));
  }

  static Future<AcademicTerm> _findTerm(
    Session session,
    int termId, {
    Transaction? transaction,
  }) async {
    final term = await AcademicTerm.db.findById(
      session,
      termId,
      transaction: transaction,
    );
    if (term == null) {
      throw AppException(
        code: 'TERM_NOT_FOUND',
        message: 'Không tìm thấy học kỳ.',
      );
    }
    return term;
  }

  /// Nam hoc + ten hoc ky la duy nhat (bo qua chinh hoc ky dang cap nhat).
  static Future<void> _ensureTermUnique(
    Session session,
    AcademicTermInput input, {
    Transaction? transaction,
  }) async {
    final duplicate = await AcademicTerm.db.findFirstRow(
      session,
      where: (t) =>
          t.academicYear.equals(input.academicYear.trim()) &
          t.termName.equals(input.termName.trim()) &
          (input.id == null ? t.id.notEquals(-1) : t.id.notEquals(input.id!)),
      transaction: transaction,
    );
    if (duplicate != null) {
      throw AppException(code: 'TERM_EXISTS', message: 'Học kỳ đã tồn tại.');
    }
  }

  static Future<List<AcademicTermCourseDto>> _loadTermCourses(
    Session session,
    int termId, {
    Transaction? transaction,
  }) async {
    final links = await AcademicTermCourse.db.find(
      session,
      where: (t) => t.termId.equals(termId),
      transaction: transaction,
    );
    if (links.isEmpty) return [];

    final courseIds = links.map((e) => e.courseId).toSet();
    final courses = await Course.db.find(
      session,
      where: (t) => t.id.inSet(courseIds),
      transaction: transaction,
    );
    final sections = await CourseSection.db.find(
      session,
      where: (t) => t.termId.equals(termId) & t.courseId.inSet(courseIds),
      transaction: transaction,
    );
    final sectionCourseIds = sections.map((e) => e.courseId).toSet();

    final dtos = courses
        .map(
          (course) => AcademicTermCourseDto(
            courseId: course.id!,
            code: course.code,
            name: course.name,
            credits: course.credits,
            isActive: course.isActive,
            hasSections: sectionCourseIds.contains(course.id!),
          ),
        )
        .toList();
    dtos.sort((a, b) {
      final byCode = a.code.compareTo(b.code);
      return byCode != 0 ? byCode : a.courseId.compareTo(b.courseId);
    });
    return dtos;
  }

  static Future<void> _syncTermCourses(
    Session session,
    int termId,
    List<int> rawCourseIds, {
    required Transaction transaction,
  }) async {
    final targetIds = <int>{};
    for (final courseId in rawCourseIds) {
      if (courseId <= 0) {
        throw AppException(
          code: 'INVALID_COURSE_ID',
          message: 'ID môn học không hợp lệ.',
        );
      }
      targetIds.add(courseId);
    }

    final existingLinks = await AcademicTermCourse.db.find(
      session,
      where: (t) => t.termId.equals(termId),
      transaction: transaction,
    );
    final existingIds = existingLinks.map((e) => e.courseId).toSet();

    final toAdd = targetIds.difference(existingIds);
    final toRemove = existingIds.difference(targetIds);

    if (toAdd.isNotEmpty) {
      final addedCourses = await Course.db.find(
        session,
        where: (t) => t.id.inSet(toAdd),
        transaction: transaction,
      );
      final byId = {for (final c in addedCourses) c.id!: c};
      for (final courseId in toAdd) {
        final course = byId[courseId];
        if (course == null) {
          throw AppException(
            code: 'COURSE_NOT_FOUND',
            message: 'Một hoặc nhiều môn học không tồn tại.',
          );
        }
        if (!course.isActive) {
          throw AppException(
            code: 'COURSE_INACTIVE',
            message:
                'Chỉ được chọn mới môn học đang hoạt động (${course.code}).',
          );
        }
      }
    }

    if (toRemove.isNotEmpty) {
      final blockingSection = await CourseSection.db.findFirstRow(
        session,
        where: (t) => t.termId.equals(termId) & t.courseId.inSet(toRemove),
        transaction: transaction,
      );
      if (blockingSection != null) {
        final course = await Course.db.findById(
          session,
          blockingSection.courseId,
          transaction: transaction,
        );
        final label = course == null ? '#${blockingSection.courseId}' : course.code;
        throw AppException(
          code: 'COURSE_HAS_SECTIONS',
          message:
              'Không thể bỏ chọn môn $label vì đã có lớp học phần trong học kỳ.',
        );
      }

      await AcademicTermCourse.db.deleteWhere(
        session,
        where: (t) => t.termId.equals(termId) & t.courseId.inSet(toRemove),
        transaction: transaction,
      );
    }

    if (toAdd.isNotEmpty) {
      await AcademicTermCourse.db.insert(
        session,
        [
          for (final courseId in toAdd)
            AcademicTermCourse(termId: termId, courseId: courseId),
        ],
        transaction: transaction,
      );
    }
  }

  /// Du lieu cu co the con gia tri khac 28; luon tra ve gioi han co dinh.
  static AcademicTerm _withFixedCreditLimit(AcademicTerm term) =>
      term.copyWith(maxCreditsPerTerm: kMaxCreditsPerTerm);

  /// `input.maxCreditsPerTerm` bi bo qua: gioi han tin chi khong con dieu
  /// chinh duoc, moi hoc ky luon la [kMaxCreditsPerTerm].
  static AcademicTerm _fromInput(AcademicTermInput input) => AcademicTerm(
    id: input.id,
    academicYear: input.academicYear.trim(),
    termName: input.termName.trim(),
    status: input.status.trim().toUpperCase(),
    maxCreditsPerTerm: kMaxCreditsPerTerm,
    startAt: input.startAt.toUtc(),
    endAt: input.endAt.toUtc(),
    phase1StartAt: input.phase1StartAt.toUtc(),
    phase1EndAt: input.phase1EndAt.toUtc(),
    phase2StartAt: input.phase2StartAt.toUtc(),
    phase2EndAt: input.phase2EndAt.toUtc(),
    registrationStartAt: input.registrationStartAt.toUtc(),
    registrationEndAt: input.registrationEndAt.toUtc(),
    adjustmentStartAt: input.adjustmentStartAt.toUtc(),
    adjustmentEndAt: input.adjustmentEndAt.toUtc(),
  );

  static void _validate(AcademicTermInput input) {
    final status = input.status.trim().toUpperCase();
    if (input.academicYear.trim().isEmpty || input.termName.trim().isEmpty) {
      throw AppException(
        code: 'INVALID_TERM',
        message: 'Năm học và tên học kỳ là bắt buộc.',
      );
    }
    if (!_statuses.contains(status)) {
      throw AppException(
        code: 'INVALID_TERM_STATUS',
        message: 'Trạng thái học kỳ không hợp lệ.',
      );
    }
    _ordered(input.startAt, input.endAt, 'học kỳ');
    _ordered(input.phase1StartAt, input.phase1EndAt, 'đợt 1');
    _ordered(input.phase2StartAt, input.phase2EndAt, 'đợt 2');
    _ordered(input.registrationStartAt, input.registrationEndAt, 'đăng ký');
    _ordered(input.adjustmentStartAt, input.adjustmentEndAt, 'điều chỉnh');
    if (!input.phase1EndAt.isBefore(input.phase2StartAt)) {
      throw AppException(
        code: 'TEACHING_PHASES_OVERLAP',
        message: 'Đợt 1 phải kết thúc trước khi đợt 2 bắt đầu.',
      );
    }
    for (final date in [
      input.phase1StartAt,
      input.phase1EndAt,
      input.phase2StartAt,
      input.phase2EndAt,
    ]) {
      if (date.isBefore(input.startAt) || date.isAfter(input.endAt)) {
        throw AppException(
          code: 'PHASE_OUTSIDE_TERM',
          message: 'Hai đợt giảng dạy phải nằm trong phạm vi học kỳ.',
        );
      }
    }
  }

  static void _ordered(DateTime start, DateTime end, String label) {
    if (!start.isBefore(end)) {
      throw AppException(
        code: 'INVALID_TIME_RANGE',
        message: 'Thời gian bắt đầu $label phải trước thời gian kết thúc.',
      );
    }
  }
}

import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../security/account_guard.dart';
import '../services/audit_service.dart';
import '../services/app_errors.dart';
import '../services/text_search.dart';

class CourseEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  //lấy một trang danh sách môn học với phân trang
  /// Danh mục môn học có phân trang, chỉ dành cho Admin.
  /// [isActive] = null lấy mọi trạng thái.
  Future<List<CourseDto>> getCoursesPage(
    Session session,
    int page,
    int pageSize, {
    bool? isActive,
  }) async {
    await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin},
    );

    requireValidPage(page, pageSize, maxPageSize: 50, maxPage: 1000);

    final courses = await Course.db.find(
      session,
      where: isActive == null ? null : (t) => t.isActive.equals(isActive),
      orderBy: (t) => t.code,
      limit: pageSize,
      offset: (page - 1) * pageSize,
    );

    return courses.map(_toDto).toList();
  }

  Future<CourseDto> createCourse(
    Session session,
    CourseDto courseDto,
  ) async {
    // 1. Chỉ Admin được tạo môn học.
    await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin},
    );

    // 2. Không cho client tự chỉ định ID.
    if (courseDto.id != null) {
      throw AppException(
        code: 'INVALID_ID',
        message: 'Không được cung cấp ID khi tạo môn học.',
      );
    }

    final (code: code, name: name) = _validateCourse(courseDto);
    await _ensureUniqueCode(session, code);

    final course = Course(
      code: code,
      name: name,
      credits: courseDto.credits,
      description: courseDto.description,
      isActive: courseDto.isActive,
      onlineAllowed: courseDto.onlineAllowed ?? true,
    );

    try {
      final saved = await Course.db.insertRow(session, course);
      await AuditService.log(
        session,
        action: AuditService.courseCreated,
        details: 'Tạo môn ${saved.code} - ${saved.name}',
      );
      return _toDto(saved);
    } on DatabaseQueryException catch (error) {
      if (_isCourseCodeConflict(error)) throw _courseCodeExists();
      rethrow;
    }
  }

  /// Mã môn chỉ gồm chữ không dấu và số; bàn phím Telex dễ tự thêm dấu.
  static final _courseCodePattern = RegExp(r'^[A-Z0-9]+$');

  /// [currentCode]: mã đang lưu; giữ nguyên mã cũ thì không kiểm tra định dạng.
  static ({String code, String name}) _validateCourse(
    CourseDto courseDto, {
    String? currentCode,
  }) {
    final code = courseDto.code.trim().toUpperCase();
    final name = courseDto.name.trim();
    if (code.isEmpty || code.length > 20) {
      throw AppException(
        code: 'INVALID_COURSE_CODE',
        message: 'Mã môn học phải có từ 1 đến 20 ký tự.',
      );
    }
    if (code != currentCode && !_courseCodePattern.hasMatch(code)) {
      throw AppException(
        code: 'INVALID_COURSE_CODE',
        message:
            'Mã môn học chỉ gồm chữ cái không dấu và chữ số, '
            'không có khoảng trắng hoặc ký tự đặc biệt.',
      );
    }

    if (name.isEmpty || name.runes.length > 150) {
      throw AppException(
        code: 'INVALID_COURSE_NAME',
        message: 'Tên môn học không hợp lệ.',
      );
    }

    if (courseDto.credits < 1 || courseDto.credits > 12) {
      throw AppException(
        code: 'INVALID_CREDITS',
        message: 'Số tín chỉ phải từ 1 đến 12.',
      );
    }

    return (code: code, name: name);
  }

  static Future<void> _ensureUniqueCode(
    Session session,
    String code, {
    int? exceptId,
  }) async {
    final existingCourse = await Course.db.findFirstRow(
      session,
      where: (t) => t.code.equals(code),
    );
    if (existingCourse != null && existingCourse.id != exceptId) {
      throw _courseCodeExists();
    }
  }

  static AppException _courseCodeExists() => AppException(
    code: 'COURSE_CODE_EXISTS',
    message: 'Mã môn học đã tồn tại.',
  );

  static bool _isCourseCodeConflict(DatabaseQueryException error) =>
      error.code == '23505' &&
      (error.constraintName == 'app_course_code_unique' ||
          error.constraintName == 'course_code_idx');

  /// Cập nhật thông tin môn học.
  Future<CourseDto> updateCourse(Session session, CourseDto courseDto) async {
    await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin},
    );

    if (courseDto.id == null) {
      throw AppException(
        code: 'ID_REQUIRED',
        message: 'ID môn học là bắt buộc để cập nhật.',
      );
    }

    final course = await Course.db.findById(session, courseDto.id!);
    if (course == null) {
      throw AppException(code: 'NOT_FOUND', message: 'Không tìm thấy môn học.');
    }

    final (code: code, name: name) = _validateCourse(
      courseDto,
      currentCode: course.code,
    );
    await _ensureUniqueCode(session, code, exceptId: course.id);
    course.code = code;
    course.name = name;
    course.credits = courseDto.credits;
    course.description = courseDto.description;
    course.isActive = courseDto.isActive;
    // null: client cu khong gui, giu nguyen danh dau.
    course.onlineAllowed = courseDto.onlineAllowed ?? course.onlineAllowed;

    try {
      final saved = await Course.db.updateRow(session, course);
      await AuditService.log(
        session,
        action: AuditService.courseUpdated,
        details:
            'Cập nhật môn ${saved.code} - ${saved.name}, '
            '${saved.credits} tín chỉ, '
            '${saved.isActive ? "đang mở" : "ngừng mở"}',
      );
      return _toDto(saved);
    } on DatabaseQueryException catch (error) {
      if (_isCourseCodeConflict(error)) throw _courseCodeExists();
      rethrow;
    }
  }

  Future<bool> deleteCourse(
    Session session,
    int courseId,
  ) async {
    // 1. Chỉ Admin được thực hiện.
    await AccountGuard.requireRole(
      session,
      allowedRoles: {AccountRole.admin},
    );

    // 2. Kiểm tra ID.
    if (courseId <= 0) {
      throw AppException(
        code: 'INVALID_COURSE_ID',
        message: 'ID môn học không hợp lệ.',
      );
    }

    // 3. Chỉ cập nhật trạng thái isActive.
    try {
      final course = await Course.db.updateById(
        session,
        courseId,
        columnValues: (t) => [
          t.isActive(false),
        ],
      );
      await AuditService.log(
        session,
        action: AuditService.courseDeactivated,
        details: 'Ngừng mở môn ${course?.code} - ${course?.name}',
      );

      return true;
    } on DatabaseUpdateRowException {
      // Không tìm thấy Course theo ID.
      return false;
    }
  }

  /// Tìm kiếm môn học.

  /// Tìm kiếm môn học có phân trang.
  /// Admin: Xem tất cả môn học.
  /// Student, Lecturer: Chỉ xem môn học đang hoạt động.
  /// [isActive] chỉ có tác dụng với Admin; null lấy mọi trạng thái.
  Future<List<CourseDto>> searchCourses(
    Session session,
    String query,
    int page,
    int pageSize, {
    bool? isActive,
  }) async {
    // 1. Xác thực và kiểm tra quyền.
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.student,
        AccountRole.lecturer,
      },
    );

    // 2. Chuẩn hóa từ khóa.
    final keyword = query.trim();

    // 3. Kiểm tra phân trang.
    requireValidPage(page, pageSize, maxPageSize: 50);

    // 4. Không tìm kiếm khi từ khóa rỗng.
    if (keyword.isEmpty) {
      return [];
    }

    // 5. Giới hạn độ dài từ khóa.
    if (keyword.runes.length > 64) {
      throw AppException(
        code: 'INVALID_SEARCH_QUERY',
        message: 'Từ khóa tìm kiếm quá dài.',
      );
    }

    // 6. Lọc theo vai trò ở database; danh mục môn nhỏ nên so khớp không dấu
    // và phân trang trong bộ nhớ.
    final folded = foldText(keyword);
    final activeOnly = account.role == AccountRole.admin ? isActive : true;
    final courses = await Course.db.find(
      session,
      where: activeOnly == null ? null : (t) => t.isActive.equals(activeOnly),
      orderByList: (t) => [
        Order(column: t.code, orderDescending: false),
        Order(column: t.id, orderDescending: false),
      ],
    );

    // 7. Chuyển sang DTO.
    return [
      for (final course
          in courses
              .where((c) => matchesText(folded, [c.code, c.name]))
              .skip((page - 1) * pageSize)
              .take(pageSize))
        _toDto(course),
    ];
  }

  Future<CourseDto> getCourseById(
    Session session,
    int courseId,
  ) async {
    final account = await AccountGuard.requireRole(
      session,
      allowedRoles: {
        AccountRole.admin,
        AccountRole.student,
        AccountRole.lecturer,
      },
    );

    if (courseId <= 0) {
      throw AppException(
        code: 'INVALID_COURSE_ID',
        message: 'ID môn học không hợp lệ.',
      );
    }

    final course = await Course.db.findById(
      session,
      courseId,
    );

    if (course == null ||
        (account.role != AccountRole.admin && !course.isActive)) {
      throw AppException(
        code: 'COURSE_NOT_FOUND',
        message: 'Không tìm thấy môn học.',
      );
    }

    return _toDto(course);
  }

  static CourseDto _toDto(Course course) => CourseDto(
    id: course.id,
    code: course.code,
    name: course.name,
    credits: course.credits,
    description: course.description,
    isActive: course.isActive,
    onlineAllowed: course.onlineAllowed,
  );
}

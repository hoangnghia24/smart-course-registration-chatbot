class AdminTimetableSlot {
  const AdminTimetableSlot({
    this.id,
    required this.dayOfWeek,
    required this.startPeriod,
    required this.endPeriod,
    required this.room,
  });

  final int? id;
  final int dayOfWeek;
  final int startPeriod;
  final int endPeriod;
  final String room;

  AdminTimetableSlot copyWith({
    int? id,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    String? room,
  }) => AdminTimetableSlot(
    id: id ?? this.id,
    dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    startPeriod: startPeriod ?? this.startPeriod,
    endPeriod: endPeriod ?? this.endPeriod,
    room: room ?? this.room,
  );
}

class AdminCourseSection {
  const AdminCourseSection({
    this.id,
    required this.sectionCode,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.termId,
    required this.academicYear,
    required this.termName,
    required this.teachingPhase,
    required this.lecturerId,
    required this.lecturerCode,
    this.lecturerName,
    required this.capacity,
    required this.minimumEnrollment,
    this.reservedSeats = 0,
    this.currentEnrollment = 0,
    this.availableSeats = 0,
    this.autoAssignmentCapacity = 0,
    required this.status,
    this.deliveryMode = 'ONSITE',
    this.cancelReason,
    required this.timetable,
  });

  final int? id;
  final String sectionCode;
  final int courseId;
  final String courseCode;
  final String courseName;
  final int credits;
  final int termId;
  final String academicYear;
  final String termName;
  final int teachingPhase;
  final int lecturerId;
  final String lecturerCode;
  final String? lecturerName;
  final int capacity;
  final int minimumEnrollment;
  final int reservedSeats;
  final int currentEnrollment;
  final int availableSeats;
  final int autoAssignmentCapacity;
  final String status;
  final String deliveryMode;
  final String? cancelReason;
  final List<AdminTimetableSlot> timetable;

  bool get isOnline => deliveryMode.toUpperCase() == 'ONLINE';

  String get lecturerDisplay {
    final name = lecturerName?.trim() ?? '';
    if (name.isEmpty) return lecturerCode;
    if (lecturerCode.trim().isEmpty) return name;
    return '$name ($lecturerCode)';
  }

  String get termDisplay => '$termName · $academicYear';

  bool get isFull => status == 'OPEN' && availableSeats <= 0 && capacity > 0;
}

class AdminSectionPage {
  const AdminSectionPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<AdminCourseSection> items;
  final int total;
  final int page;
  final int pageSize;

  int get totalPages => total <= 0 ? 1 : ((total + pageSize - 1) ~/ pageSize);
}

class AdminSectionTermOption {
  const AdminSectionTermOption({
    required this.id,
    required this.academicYear,
    required this.termName,
    required this.status,
  });

  final int id;
  final String academicYear;
  final String termName;
  final String status;

  String get label => '$termName · $academicYear';
}

class AdminSectionCourseOption {
  const AdminSectionCourseOption({
    required this.id,
    required this.code,
    required this.name,
    required this.credits,
    required this.isActive,
    this.hasSections = false,
    this.canOpenOnline = false,
  });

  final int id;
  final String code;
  final String name;
  final int credits;
  final bool isActive;
  final bool hasSections;
  final bool canOpenOnline;
}

class AdminRoomOption {
  const AdminRoomOption({
    this.id,
    required this.code,
    this.building,
    required this.capacity,
    this.isActive = true,
  });

  final int? id;
  final String code;
  final String? building;
  final int capacity;
  final bool isActive;

  String get normalizedCode => code.trim().toUpperCase();

  String get label {
    final b = building?.trim() ?? '';
    return b.isEmpty ? '$code · $capacity chỗ' : '$code · $b · $capacity chỗ';
  }
}

class AdminRegisteredStudent {
  const AdminRegisteredStudent({
    required this.studentId,
    required this.studentCode,
    this.studentName,
    required this.schoolEmail,
    required this.enrollmentId,
    required this.registeredAt,
    required this.status,
  });

  final int studentId;
  final String studentCode;
  final String? studentName;
  final String schoolEmail;
  final int enrollmentId;
  final DateTime registeredAt;
  final String status;

  String get displayName {
    final name = studentName?.trim() ?? '';
    return name.isEmpty ? studentCode : name;
  }

  String get statusLabel => switch (status.trim().toUpperCase()) {
    'ENROLLED' => 'Đang học',
    'COMPLETED' => 'Đã hoàn thành',
    'DROPPED' => 'Đã hủy',
    _ => status,
  };
}

class AdminSectionLecturerOption {
  const AdminSectionLecturerOption({
    required this.id,
    required this.code,
    required this.name,
    this.departmentCode,
    this.departmentName,
    this.matchesCourseDepartment = false,
    this.sectionCountInTerm = 0,
    this.weeklyPeriodsPhase1 = 0,
    this.weeklyPeriodsPhase2 = 0,
    this.isLegacyCurrent = false,
  });

  final int id;
  final String code;
  final String name;
  final String? departmentCode;
  final String? departmentName;
  final bool matchesCourseDepartment;
  final int sectionCountInTerm;
  final int weeklyPeriodsPhase1;
  final int weeklyPeriodsPhase2;
  final bool isLegacyCurrent;

  String get label => name.trim().isEmpty ? code : '$name ($code)';

  String get departmentLabel {
    final deptName = departmentName?.trim() ?? '';
    final deptCode = departmentCode?.trim() ?? '';
    if (deptName.isNotEmpty && deptCode.isNotEmpty) {
      return '$deptName ($deptCode)';
    }
    if (deptName.isNotEmpty) return deptName;
    if (deptCode.isNotEmpty) return deptCode;
    return 'Chưa gắn bộ môn';
  }

  String get workloadLabel => '$sectionCountInTerm lớp trong kỳ';

  String get detailSubtitle => isLegacyCurrent
      ? 'Giảng viên hiện tại của lớp (ngoài danh sách đủ điều kiện)'
      : 'Bộ môn: $departmentLabel · $workloadLabel';
}

class AdminSectionBatchInput {
  const AdminSectionBatchInput({
    required this.termId,
    required this.courseId,
    required this.teachingPhase,
    required this.count,
    required this.lecturerIds,
    required this.capacity,
    required this.minimumEnrollment,
    this.reservedSeats = 0,
    this.sectionCodePrefix,
    this.deliveryMode = 'ONSITE',
  });

  final int termId;
  final int courseId;
  final int teachingPhase;
  final int count;
  final List<int> lecturerIds;
  final int capacity;
  final int minimumEnrollment;
  final int reservedSeats;
  final String? sectionCodePrefix;
  final String deliveryMode;

  bool get isOnline => deliveryMode.trim().toUpperCase() == 'ONLINE';
}

class AdminManagedLecturer {
  const AdminManagedLecturer({
    required this.lecturerId,
    required this.lecturerCode,
    required this.fullName,
    required this.email,
    required this.isActive,
    this.departmentCode,
    this.departmentName,
  });

  final int lecturerId;
  final String lecturerCode;
  final String fullName;
  final String email;
  final bool isActive;
  final String? departmentCode;
  final String? departmentName;

  String get displayName =>
      fullName.trim().isEmpty ? lecturerCode : fullName.trim();

  String get departmentLabel {
    final code = departmentCode?.trim() ?? '';
    final name = departmentName?.trim() ?? '';
    if (code.isNotEmpty && name.isNotEmpty) return '$code · $name';
    if (name.isNotEmpty) return name;
    if (code.isNotEmpty) return code;
    return 'Chưa phân bộ môn';
  }
}

class AdminLecturerPage {
  const AdminLecturerPage({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.hasMore,
  });

  final List<AdminManagedLecturer> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final bool hasMore;

  int get totalPages =>
      totalItems <= 0 ? 1 : ((totalItems + pageSize - 1) ~/ pageSize);
}

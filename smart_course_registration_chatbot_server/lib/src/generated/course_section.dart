/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:serverpod/serverpod.dart' as _i1;

abstract class CourseSection
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CourseSection._({
    this.id,
    required this.courseId,
    required this.termId,
    required this.teachingPhase,
    required this.lecturerId,
    required this.sectionCode,
    required this.capacity,
    this.minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    required this.status,
    this.cancelReason,
    required this.createdAt,
    this.updatedAt,
    this.gradeEntryStartAt,
    this.gradeEntryEndAt,
    this.gradeExtensionRequestedAt,
    this.gradeExtensionActivatedAt,
    this.gradeExtensionEndAt,
    this.gradeReopenStartAt,
    this.gradeReopenEndAt,
    this.gradeFileUploadedAt,
    this.gradeLockedAt,
  }) : reservedSeats = reservedSeats ?? 0,
       deliveryMode = deliveryMode ?? 'ONSITE';

  factory CourseSection({
    int? id,
    required int courseId,
    required int termId,
    required int teachingPhase,
    required int lecturerId,
    required String sectionCode,
    required int capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    required String status,
    String? cancelReason,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    DateTime? gradeExtensionActivatedAt,
    DateTime? gradeExtensionEndAt,
    DateTime? gradeReopenStartAt,
    DateTime? gradeReopenEndAt,
    DateTime? gradeFileUploadedAt,
    DateTime? gradeLockedAt,
  }) = _CourseSectionImpl;

  factory CourseSection.fromJson(Map<String, dynamic> jsonSerialization) {
    return CourseSection(
      id: jsonSerialization['id'] as int?,
      courseId: jsonSerialization['courseId'] as int,
      termId: jsonSerialization['termId'] as int,
      teachingPhase: jsonSerialization['teachingPhase'] as int,
      lecturerId: jsonSerialization['lecturerId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      capacity: jsonSerialization['capacity'] as int,
      minimumEnrollment: jsonSerialization['minimumEnrollment'] as int?,
      reservedSeats: jsonSerialization['reservedSeats'] as int?,
      deliveryMode: jsonSerialization['deliveryMode'] as String?,
      status: jsonSerialization['status'] as String,
      cancelReason: jsonSerialization['cancelReason'] as String?,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: jsonSerialization['updatedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['updatedAt']),
      gradeEntryStartAt: jsonSerialization['gradeEntryStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeEntryStartAt'],
            ),
      gradeEntryEndAt: jsonSerialization['gradeEntryEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeEntryEndAt'],
            ),
      gradeExtensionRequestedAt:
          jsonSerialization['gradeExtensionRequestedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeExtensionRequestedAt'],
            ),
      gradeExtensionActivatedAt:
          jsonSerialization['gradeExtensionActivatedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeExtensionActivatedAt'],
            ),
      gradeExtensionEndAt: jsonSerialization['gradeExtensionEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeExtensionEndAt'],
            ),
      gradeReopenStartAt: jsonSerialization['gradeReopenStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeReopenStartAt'],
            ),
      gradeReopenEndAt: jsonSerialization['gradeReopenEndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeReopenEndAt'],
            ),
      gradeFileUploadedAt: jsonSerialization['gradeFileUploadedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeFileUploadedAt'],
            ),
      gradeLockedAt: jsonSerialization['gradeLockedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['gradeLockedAt'],
            ),
    );
  }

  static final t = CourseSectionTable();

  static const db = CourseSectionRepository._();

  @override
  int? id;

  /// Mon hoc duoc mo lop
  int courseId;

  /// Hoc ky mo lop
  int termId;

  /// đợt học chỉ nhận 1 hoặc 2
  int teachingPhase;

  /// Giang vien duoc phan cong
  int lecturerId;

  /// Ma lop hoc phan
  String sectionCode;

  /// Si so toi da
  int capacity;

  /// Si so toi thieu de mo lop
  int? minimumEnrollment;

  /// Cho giu lai cho dang ky bo sung. Phan lop tu dong chi dung
  /// capacity - reservedSeats.
  int reservedSeats;

  /// Hinh thuc hoc: ONSITE (truc tiep, can phong) hoac ONLINE
  String deliveryMode;

  /// Trang thai lop hoc phan
  /// DRAFT, OPEN, CLOSED, IN_PROGRESS, COMPLETED, CANCELLED
  String status;

  /// Ly do Admin huy lop (chi co khi status = CANCELLED), hien thi cho sinh vien
  String? cancelReason;

  /// Thoi gian tao lop
  DateTime createdAt;

  /// Thoi gian cap nhat gan nhat
  DateTime? updatedAt;

  /// Khoang thoi gian giang vien duoc tai len bang diem (UTC)
  DateTime? gradeEntryStartAt;

  DateTime? gradeEntryEndAt;

  /// Khac null khi giang vien dang cho admin duyet gia han
  DateTime? gradeExtensionRequestedAt;

  /// Gia han tu dong mot lan (3 ngay), tinh tu luc giang vien kich hoat (UTC)
  DateTime? gradeExtensionActivatedAt;

  DateTime? gradeExtensionEndAt;

  /// Khoang mo lai do Admin quyet dinh (UTC)
  DateTime? gradeReopenStartAt;

  DateTime? gradeReopenEndAt;

  /// Lan tai file diem duy nhat cua lop (UTC); khac null thi khong tai duoc nua
  DateTime? gradeFileUploadedAt;

  /// Giang vien da luu chinh thuc va khoa diem (UTC). Gia han hoac Admin mo lai
  /// thi xoa trong de sua tiep.
  DateTime? gradeLockedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CourseSection]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CourseSection copyWith({
    int? id,
    int? courseId,
    int? termId,
    int? teachingPhase,
    int? lecturerId,
    String? sectionCode,
    int? capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    String? status,
    String? cancelReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    DateTime? gradeExtensionActivatedAt,
    DateTime? gradeExtensionEndAt,
    DateTime? gradeReopenStartAt,
    DateTime? gradeReopenEndAt,
    DateTime? gradeFileUploadedAt,
    DateTime? gradeLockedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CourseSection',
      if (id != null) 'id': id,
      'courseId': courseId,
      'termId': termId,
      'teachingPhase': teachingPhase,
      'lecturerId': lecturerId,
      'sectionCode': sectionCode,
      'capacity': capacity,
      if (minimumEnrollment != null) 'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      'deliveryMode': deliveryMode,
      'status': status,
      if (cancelReason != null) 'cancelReason': cancelReason,
      'createdAt': createdAt.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (gradeEntryStartAt != null)
        'gradeEntryStartAt': gradeEntryStartAt?.toJson(),
      if (gradeEntryEndAt != null) 'gradeEntryEndAt': gradeEntryEndAt?.toJson(),
      if (gradeExtensionRequestedAt != null)
        'gradeExtensionRequestedAt': gradeExtensionRequestedAt?.toJson(),
      if (gradeExtensionActivatedAt != null)
        'gradeExtensionActivatedAt': gradeExtensionActivatedAt?.toJson(),
      if (gradeExtensionEndAt != null)
        'gradeExtensionEndAt': gradeExtensionEndAt?.toJson(),
      if (gradeReopenStartAt != null)
        'gradeReopenStartAt': gradeReopenStartAt?.toJson(),
      if (gradeReopenEndAt != null)
        'gradeReopenEndAt': gradeReopenEndAt?.toJson(),
      if (gradeFileUploadedAt != null)
        'gradeFileUploadedAt': gradeFileUploadedAt?.toJson(),
      if (gradeLockedAt != null) 'gradeLockedAt': gradeLockedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CourseSection',
      if (id != null) 'id': id,
      'courseId': courseId,
      'termId': termId,
      'teachingPhase': teachingPhase,
      'lecturerId': lecturerId,
      'sectionCode': sectionCode,
      'capacity': capacity,
      if (minimumEnrollment != null) 'minimumEnrollment': minimumEnrollment,
      'reservedSeats': reservedSeats,
      'deliveryMode': deliveryMode,
      'status': status,
      if (cancelReason != null) 'cancelReason': cancelReason,
      'createdAt': createdAt.toJson(),
      if (updatedAt != null) 'updatedAt': updatedAt?.toJson(),
      if (gradeEntryStartAt != null)
        'gradeEntryStartAt': gradeEntryStartAt?.toJson(),
      if (gradeEntryEndAt != null) 'gradeEntryEndAt': gradeEntryEndAt?.toJson(),
      if (gradeExtensionRequestedAt != null)
        'gradeExtensionRequestedAt': gradeExtensionRequestedAt?.toJson(),
      if (gradeExtensionActivatedAt != null)
        'gradeExtensionActivatedAt': gradeExtensionActivatedAt?.toJson(),
      if (gradeExtensionEndAt != null)
        'gradeExtensionEndAt': gradeExtensionEndAt?.toJson(),
      if (gradeReopenStartAt != null)
        'gradeReopenStartAt': gradeReopenStartAt?.toJson(),
      if (gradeReopenEndAt != null)
        'gradeReopenEndAt': gradeReopenEndAt?.toJson(),
      if (gradeFileUploadedAt != null)
        'gradeFileUploadedAt': gradeFileUploadedAt?.toJson(),
      if (gradeLockedAt != null) 'gradeLockedAt': gradeLockedAt?.toJson(),
    };
  }

  static CourseSectionInclude include() {
    return CourseSectionInclude._();
  }

  static CourseSectionIncludeList includeList({
    _i1.WhereExpressionBuilder<CourseSectionTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CourseSectionTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CourseSectionTable>? orderByList,
    CourseSectionInclude? include,
  }) {
    return CourseSectionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CourseSection.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CourseSection.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CourseSectionImpl extends CourseSection {
  _CourseSectionImpl({
    int? id,
    required int courseId,
    required int termId,
    required int teachingPhase,
    required int lecturerId,
    required String sectionCode,
    required int capacity,
    int? minimumEnrollment,
    int? reservedSeats,
    String? deliveryMode,
    required String status,
    String? cancelReason,
    required DateTime createdAt,
    DateTime? updatedAt,
    DateTime? gradeEntryStartAt,
    DateTime? gradeEntryEndAt,
    DateTime? gradeExtensionRequestedAt,
    DateTime? gradeExtensionActivatedAt,
    DateTime? gradeExtensionEndAt,
    DateTime? gradeReopenStartAt,
    DateTime? gradeReopenEndAt,
    DateTime? gradeFileUploadedAt,
    DateTime? gradeLockedAt,
  }) : super._(
         id: id,
         courseId: courseId,
         termId: termId,
         teachingPhase: teachingPhase,
         lecturerId: lecturerId,
         sectionCode: sectionCode,
         capacity: capacity,
         minimumEnrollment: minimumEnrollment,
         reservedSeats: reservedSeats,
         deliveryMode: deliveryMode,
         status: status,
         cancelReason: cancelReason,
         createdAt: createdAt,
         updatedAt: updatedAt,
         gradeEntryStartAt: gradeEntryStartAt,
         gradeEntryEndAt: gradeEntryEndAt,
         gradeExtensionRequestedAt: gradeExtensionRequestedAt,
         gradeExtensionActivatedAt: gradeExtensionActivatedAt,
         gradeExtensionEndAt: gradeExtensionEndAt,
         gradeReopenStartAt: gradeReopenStartAt,
         gradeReopenEndAt: gradeReopenEndAt,
         gradeFileUploadedAt: gradeFileUploadedAt,
         gradeLockedAt: gradeLockedAt,
       );

  /// Returns a shallow copy of this [CourseSection]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CourseSection copyWith({
    Object? id = _Undefined,
    int? courseId,
    int? termId,
    int? teachingPhase,
    int? lecturerId,
    String? sectionCode,
    int? capacity,
    Object? minimumEnrollment = _Undefined,
    int? reservedSeats,
    String? deliveryMode,
    String? status,
    Object? cancelReason = _Undefined,
    DateTime? createdAt,
    Object? updatedAt = _Undefined,
    Object? gradeEntryStartAt = _Undefined,
    Object? gradeEntryEndAt = _Undefined,
    Object? gradeExtensionRequestedAt = _Undefined,
    Object? gradeExtensionActivatedAt = _Undefined,
    Object? gradeExtensionEndAt = _Undefined,
    Object? gradeReopenStartAt = _Undefined,
    Object? gradeReopenEndAt = _Undefined,
    Object? gradeFileUploadedAt = _Undefined,
    Object? gradeLockedAt = _Undefined,
  }) {
    return CourseSection(
      id: id is int? ? id : this.id,
      courseId: courseId ?? this.courseId,
      termId: termId ?? this.termId,
      teachingPhase: teachingPhase ?? this.teachingPhase,
      lecturerId: lecturerId ?? this.lecturerId,
      sectionCode: sectionCode ?? this.sectionCode,
      capacity: capacity ?? this.capacity,
      minimumEnrollment: minimumEnrollment is int?
          ? minimumEnrollment
          : this.minimumEnrollment,
      reservedSeats: reservedSeats ?? this.reservedSeats,
      deliveryMode: deliveryMode ?? this.deliveryMode,
      status: status ?? this.status,
      cancelReason: cancelReason is String? ? cancelReason : this.cancelReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt is DateTime? ? updatedAt : this.updatedAt,
      gradeEntryStartAt: gradeEntryStartAt is DateTime?
          ? gradeEntryStartAt
          : this.gradeEntryStartAt,
      gradeEntryEndAt: gradeEntryEndAt is DateTime?
          ? gradeEntryEndAt
          : this.gradeEntryEndAt,
      gradeExtensionRequestedAt: gradeExtensionRequestedAt is DateTime?
          ? gradeExtensionRequestedAt
          : this.gradeExtensionRequestedAt,
      gradeExtensionActivatedAt: gradeExtensionActivatedAt is DateTime?
          ? gradeExtensionActivatedAt
          : this.gradeExtensionActivatedAt,
      gradeExtensionEndAt: gradeExtensionEndAt is DateTime?
          ? gradeExtensionEndAt
          : this.gradeExtensionEndAt,
      gradeReopenStartAt: gradeReopenStartAt is DateTime?
          ? gradeReopenStartAt
          : this.gradeReopenStartAt,
      gradeReopenEndAt: gradeReopenEndAt is DateTime?
          ? gradeReopenEndAt
          : this.gradeReopenEndAt,
      gradeFileUploadedAt: gradeFileUploadedAt is DateTime?
          ? gradeFileUploadedAt
          : this.gradeFileUploadedAt,
      gradeLockedAt: gradeLockedAt is DateTime?
          ? gradeLockedAt
          : this.gradeLockedAt,
    );
  }
}

class CourseSectionUpdateTable extends _i1.UpdateTable<CourseSectionTable> {
  CourseSectionUpdateTable(super.table);

  _i1.ColumnValue<int, int> courseId(int value) => _i1.ColumnValue(
    table.courseId,
    value,
  );

  _i1.ColumnValue<int, int> termId(int value) => _i1.ColumnValue(
    table.termId,
    value,
  );

  _i1.ColumnValue<int, int> teachingPhase(int value) => _i1.ColumnValue(
    table.teachingPhase,
    value,
  );

  _i1.ColumnValue<int, int> lecturerId(int value) => _i1.ColumnValue(
    table.lecturerId,
    value,
  );

  _i1.ColumnValue<String, String> sectionCode(String value) => _i1.ColumnValue(
    table.sectionCode,
    value,
  );

  _i1.ColumnValue<int, int> capacity(int value) => _i1.ColumnValue(
    table.capacity,
    value,
  );

  _i1.ColumnValue<int, int> minimumEnrollment(int? value) => _i1.ColumnValue(
    table.minimumEnrollment,
    value,
  );

  _i1.ColumnValue<int, int> reservedSeats(int value) => _i1.ColumnValue(
    table.reservedSeats,
    value,
  );

  _i1.ColumnValue<String, String> deliveryMode(String value) => _i1.ColumnValue(
    table.deliveryMode,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<String, String> cancelReason(String? value) =>
      _i1.ColumnValue(
        table.cancelReason,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> updatedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.updatedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> gradeEntryStartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.gradeEntryStartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> gradeEntryEndAt(DateTime? value) =>
      _i1.ColumnValue(
        table.gradeEntryEndAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> gradeExtensionRequestedAt(
    DateTime? value,
  ) => _i1.ColumnValue(
    table.gradeExtensionRequestedAt,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> gradeExtensionActivatedAt(
    DateTime? value,
  ) => _i1.ColumnValue(
    table.gradeExtensionActivatedAt,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> gradeExtensionEndAt(DateTime? value) =>
      _i1.ColumnValue(
        table.gradeExtensionEndAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> gradeReopenStartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.gradeReopenStartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> gradeReopenEndAt(DateTime? value) =>
      _i1.ColumnValue(
        table.gradeReopenEndAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> gradeFileUploadedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.gradeFileUploadedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> gradeLockedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.gradeLockedAt,
        value,
      );
}

class CourseSectionTable extends _i1.Table<int?> {
  CourseSectionTable({super.tableRelation})
    : super(tableName: 'app_course_section') {
    updateTable = CourseSectionUpdateTable(this);
    courseId = _i1.ColumnInt(
      'courseId',
      this,
    );
    termId = _i1.ColumnInt(
      'termId',
      this,
    );
    teachingPhase = _i1.ColumnInt(
      'teachingPhase',
      this,
    );
    lecturerId = _i1.ColumnInt(
      'lecturerId',
      this,
    );
    sectionCode = _i1.ColumnString(
      'sectionCode',
      this,
    );
    capacity = _i1.ColumnInt(
      'capacity',
      this,
    );
    minimumEnrollment = _i1.ColumnInt(
      'minimumEnrollment',
      this,
    );
    reservedSeats = _i1.ColumnInt(
      'reservedSeats',
      this,
      hasDefault: true,
    );
    deliveryMode = _i1.ColumnString(
      'deliveryMode',
      this,
      hasDefault: true,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    cancelReason = _i1.ColumnString(
      'cancelReason',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
    updatedAt = _i1.ColumnDateTime(
      'updatedAt',
      this,
    );
    gradeEntryStartAt = _i1.ColumnDateTime(
      'gradeEntryStartAt',
      this,
    );
    gradeEntryEndAt = _i1.ColumnDateTime(
      'gradeEntryEndAt',
      this,
    );
    gradeExtensionRequestedAt = _i1.ColumnDateTime(
      'gradeExtensionRequestedAt',
      this,
    );
    gradeExtensionActivatedAt = _i1.ColumnDateTime(
      'gradeExtensionActivatedAt',
      this,
    );
    gradeExtensionEndAt = _i1.ColumnDateTime(
      'gradeExtensionEndAt',
      this,
    );
    gradeReopenStartAt = _i1.ColumnDateTime(
      'gradeReopenStartAt',
      this,
    );
    gradeReopenEndAt = _i1.ColumnDateTime(
      'gradeReopenEndAt',
      this,
    );
    gradeFileUploadedAt = _i1.ColumnDateTime(
      'gradeFileUploadedAt',
      this,
    );
    gradeLockedAt = _i1.ColumnDateTime(
      'gradeLockedAt',
      this,
    );
  }

  late final CourseSectionUpdateTable updateTable;

  /// Mon hoc duoc mo lop
  late final _i1.ColumnInt courseId;

  /// Hoc ky mo lop
  late final _i1.ColumnInt termId;

  /// đợt học chỉ nhận 1 hoặc 2
  late final _i1.ColumnInt teachingPhase;

  /// Giang vien duoc phan cong
  late final _i1.ColumnInt lecturerId;

  /// Ma lop hoc phan
  late final _i1.ColumnString sectionCode;

  /// Si so toi da
  late final _i1.ColumnInt capacity;

  /// Si so toi thieu de mo lop
  late final _i1.ColumnInt minimumEnrollment;

  /// Cho giu lai cho dang ky bo sung. Phan lop tu dong chi dung
  /// capacity - reservedSeats.
  late final _i1.ColumnInt reservedSeats;

  /// Hinh thuc hoc: ONSITE (truc tiep, can phong) hoac ONLINE
  late final _i1.ColumnString deliveryMode;

  /// Trang thai lop hoc phan
  /// DRAFT, OPEN, CLOSED, IN_PROGRESS, COMPLETED, CANCELLED
  late final _i1.ColumnString status;

  /// Ly do Admin huy lop (chi co khi status = CANCELLED), hien thi cho sinh vien
  late final _i1.ColumnString cancelReason;

  /// Thoi gian tao lop
  late final _i1.ColumnDateTime createdAt;

  /// Thoi gian cap nhat gan nhat
  late final _i1.ColumnDateTime updatedAt;

  /// Khoang thoi gian giang vien duoc tai len bang diem (UTC)
  late final _i1.ColumnDateTime gradeEntryStartAt;

  late final _i1.ColumnDateTime gradeEntryEndAt;

  /// Khac null khi giang vien dang cho admin duyet gia han
  late final _i1.ColumnDateTime gradeExtensionRequestedAt;

  /// Gia han tu dong mot lan (3 ngay), tinh tu luc giang vien kich hoat (UTC)
  late final _i1.ColumnDateTime gradeExtensionActivatedAt;

  late final _i1.ColumnDateTime gradeExtensionEndAt;

  /// Khoang mo lai do Admin quyet dinh (UTC)
  late final _i1.ColumnDateTime gradeReopenStartAt;

  late final _i1.ColumnDateTime gradeReopenEndAt;

  /// Lan tai file diem duy nhat cua lop (UTC); khac null thi khong tai duoc nua
  late final _i1.ColumnDateTime gradeFileUploadedAt;

  /// Giang vien da luu chinh thuc va khoa diem (UTC). Gia han hoac Admin mo lai
  /// thi xoa trong de sua tiep.
  late final _i1.ColumnDateTime gradeLockedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    courseId,
    termId,
    teachingPhase,
    lecturerId,
    sectionCode,
    capacity,
    minimumEnrollment,
    reservedSeats,
    deliveryMode,
    status,
    cancelReason,
    createdAt,
    updatedAt,
    gradeEntryStartAt,
    gradeEntryEndAt,
    gradeExtensionRequestedAt,
    gradeExtensionActivatedAt,
    gradeExtensionEndAt,
    gradeReopenStartAt,
    gradeReopenEndAt,
    gradeFileUploadedAt,
    gradeLockedAt,
  ];
}

class CourseSectionInclude extends _i1.IncludeObject {
  CourseSectionInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CourseSection.t;
}

class CourseSectionIncludeList extends _i1.IncludeList {
  CourseSectionIncludeList._({
    _i1.WhereExpressionBuilder<CourseSectionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CourseSection.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CourseSection.t;
}

class CourseSectionRepository {
  const CourseSectionRepository._();

  /// Returns a list of [CourseSection]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<CourseSection>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CourseSectionTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CourseSectionTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CourseSectionTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CourseSection>(
      where: where?.call(CourseSection.t),
      orderBy: orderBy?.call(CourseSection.t),
      orderByList: orderByList?.call(CourseSection.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CourseSection] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<CourseSection?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CourseSectionTable>? where,
    int? offset,
    _i1.OrderByBuilder<CourseSectionTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CourseSectionTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CourseSection>(
      where: where?.call(CourseSection.t),
      orderBy: orderBy?.call(CourseSection.t),
      orderByList: orderByList?.call(CourseSection.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CourseSection] by its [id] or null if no such row exists.
  Future<CourseSection?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CourseSection>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CourseSection]s in the list and returns the inserted rows.
  ///
  /// The returned [CourseSection]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<CourseSection>> insert(
    _i1.DatabaseSession session,
    List<CourseSection> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<CourseSection>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [CourseSection] and returns the inserted row.
  ///
  /// The returned [CourseSection] will have its `id` field set.
  Future<CourseSection> insertRow(
    _i1.DatabaseSession session,
    CourseSection row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CourseSection>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CourseSection]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CourseSection>> update(
    _i1.DatabaseSession session,
    List<CourseSection> rows, {
    _i1.ColumnSelections<CourseSectionTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CourseSection>(
      rows,
      columns: columns?.call(CourseSection.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CourseSection]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CourseSection> updateRow(
    _i1.DatabaseSession session,
    CourseSection row, {
    _i1.ColumnSelections<CourseSectionTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CourseSection>(
      row,
      columns: columns?.call(CourseSection.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CourseSection] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CourseSection?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<CourseSectionUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CourseSection>(
      id,
      columnValues: columnValues(CourseSection.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CourseSection]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CourseSection>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<CourseSectionUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<CourseSectionTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CourseSectionTable>? orderBy,
    _i1.OrderByListBuilder<CourseSectionTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CourseSection>(
      columnValues: columnValues(CourseSection.t.updateTable),
      where: where(CourseSection.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CourseSection.t),
      orderByList: orderByList?.call(CourseSection.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CourseSection]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CourseSection>> delete(
    _i1.DatabaseSession session,
    List<CourseSection> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CourseSection>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CourseSection].
  Future<CourseSection> deleteRow(
    _i1.DatabaseSession session,
    CourseSection row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CourseSection>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CourseSection>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CourseSectionTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CourseSection>(
      where: where(CourseSection.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CourseSectionTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CourseSection>(
      where: where?.call(CourseSection.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CourseSection] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CourseSectionTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CourseSection>(
      where: where(CourseSection.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

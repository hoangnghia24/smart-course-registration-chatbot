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

/// Ô môn tự chọn trong kế hoạch giảng dạy (ví dụ "Môn ngành tự chọn 1 – chọn
/// 1 môn trong II.2.2", học kỳ 5, đợt 2). Môn bắt buộc nằm ở CurriculumItem.
abstract class CurriculumPlanSlot
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CurriculumPlanSlot._({
    this.id,
    required this.curriculumVersionId,
    required this.semester,
    this.teachingPhase,
    required this.label,
    required this.credits,
    this.groupId,
    this.specializationId,
    required this.slotOrder,
    this.slotType,
    this.courseId,
  });

  factory CurriculumPlanSlot({
    int? id,
    required int curriculumVersionId,
    required int semester,
    int? teachingPhase,
    required String label,
    required int credits,
    int? groupId,
    int? specializationId,
    required int slotOrder,
    String? slotType,
    int? courseId,
  }) = _CurriculumPlanSlotImpl;

  factory CurriculumPlanSlot.fromJson(Map<String, dynamic> jsonSerialization) {
    return CurriculumPlanSlot(
      id: jsonSerialization['id'] as int?,
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      semester: jsonSerialization['semester'] as int,
      teachingPhase: jsonSerialization['teachingPhase'] as int?,
      label: jsonSerialization['label'] as String,
      credits: jsonSerialization['credits'] as int,
      groupId: jsonSerialization['groupId'] as int?,
      specializationId: jsonSerialization['specializationId'] as int?,
      slotOrder: jsonSerialization['slotOrder'] as int,
      slotType: jsonSerialization['slotType'] as String?,
      courseId: jsonSerialization['courseId'] as int?,
    );
  }

  static final t = CurriculumPlanSlotTable();

  static const db = CurriculumPlanSlotRepository._();

  @override
  int? id;

  int curriculumVersionId;

  int semester;

  /// Đợt 1/2 trong học kỳ; null nếu PDF không ghi
  int? teachingPhase;

  String label;

  int credits;

  /// Nhóm tự chọn mà sinh viên chọn môn cho ô này
  int? groupId;

  int? specializationId;

  int slotOrder;

  /// COURSE hoặc ELECTIVE; null khi dữ liệu cũ chưa xác định được loại.
  String? slotType;

  /// Liên kết chính xác của dòng COURSE, không đoán từ label.
  int? courseId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CurriculumPlanSlot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CurriculumPlanSlot copyWith({
    int? id,
    int? curriculumVersionId,
    int? semester,
    int? teachingPhase,
    String? label,
    int? credits,
    int? groupId,
    int? specializationId,
    int? slotOrder,
    String? slotType,
    int? courseId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CurriculumPlanSlot',
      if (id != null) 'id': id,
      'curriculumVersionId': curriculumVersionId,
      'semester': semester,
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'label': label,
      'credits': credits,
      if (groupId != null) 'groupId': groupId,
      if (specializationId != null) 'specializationId': specializationId,
      'slotOrder': slotOrder,
      if (slotType != null) 'slotType': slotType,
      if (courseId != null) 'courseId': courseId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static CurriculumPlanSlotInclude include() {
    return CurriculumPlanSlotInclude._();
  }

  static CurriculumPlanSlotIncludeList includeList({
    _i1.WhereExpressionBuilder<CurriculumPlanSlotTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumPlanSlotTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumPlanSlotTable>? orderByList,
    CurriculumPlanSlotInclude? include,
  }) {
    return CurriculumPlanSlotIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumPlanSlot.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CurriculumPlanSlot.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CurriculumPlanSlotImpl extends CurriculumPlanSlot {
  _CurriculumPlanSlotImpl({
    int? id,
    required int curriculumVersionId,
    required int semester,
    int? teachingPhase,
    required String label,
    required int credits,
    int? groupId,
    int? specializationId,
    required int slotOrder,
    String? slotType,
    int? courseId,
  }) : super._(
         id: id,
         curriculumVersionId: curriculumVersionId,
         semester: semester,
         teachingPhase: teachingPhase,
         label: label,
         credits: credits,
         groupId: groupId,
         specializationId: specializationId,
         slotOrder: slotOrder,
         slotType: slotType,
         courseId: courseId,
       );

  /// Returns a shallow copy of this [CurriculumPlanSlot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CurriculumPlanSlot copyWith({
    Object? id = _Undefined,
    int? curriculumVersionId,
    int? semester,
    Object? teachingPhase = _Undefined,
    String? label,
    int? credits,
    Object? groupId = _Undefined,
    Object? specializationId = _Undefined,
    int? slotOrder,
    Object? slotType = _Undefined,
    Object? courseId = _Undefined,
  }) {
    return CurriculumPlanSlot(
      id: id is int? ? id : this.id,
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      semester: semester ?? this.semester,
      teachingPhase: teachingPhase is int? ? teachingPhase : this.teachingPhase,
      label: label ?? this.label,
      credits: credits ?? this.credits,
      groupId: groupId is int? ? groupId : this.groupId,
      specializationId: specializationId is int?
          ? specializationId
          : this.specializationId,
      slotOrder: slotOrder ?? this.slotOrder,
      slotType: slotType is String? ? slotType : this.slotType,
      courseId: courseId is int? ? courseId : this.courseId,
    );
  }
}

class CurriculumPlanSlotUpdateTable
    extends _i1.UpdateTable<CurriculumPlanSlotTable> {
  CurriculumPlanSlotUpdateTable(super.table);

  _i1.ColumnValue<int, int> curriculumVersionId(int value) => _i1.ColumnValue(
    table.curriculumVersionId,
    value,
  );

  _i1.ColumnValue<int, int> semester(int value) => _i1.ColumnValue(
    table.semester,
    value,
  );

  _i1.ColumnValue<int, int> teachingPhase(int? value) => _i1.ColumnValue(
    table.teachingPhase,
    value,
  );

  _i1.ColumnValue<String, String> label(String value) => _i1.ColumnValue(
    table.label,
    value,
  );

  _i1.ColumnValue<int, int> credits(int value) => _i1.ColumnValue(
    table.credits,
    value,
  );

  _i1.ColumnValue<int, int> groupId(int? value) => _i1.ColumnValue(
    table.groupId,
    value,
  );

  _i1.ColumnValue<int, int> specializationId(int? value) => _i1.ColumnValue(
    table.specializationId,
    value,
  );

  _i1.ColumnValue<int, int> slotOrder(int value) => _i1.ColumnValue(
    table.slotOrder,
    value,
  );

  _i1.ColumnValue<String, String> slotType(String? value) => _i1.ColumnValue(
    table.slotType,
    value,
  );

  _i1.ColumnValue<int, int> courseId(int? value) => _i1.ColumnValue(
    table.courseId,
    value,
  );
}

class CurriculumPlanSlotTable extends _i1.Table<int?> {
  CurriculumPlanSlotTable({super.tableRelation})
    : super(tableName: 'app_curriculum_plan_slot') {
    updateTable = CurriculumPlanSlotUpdateTable(this);
    curriculumVersionId = _i1.ColumnInt(
      'curriculumVersionId',
      this,
    );
    semester = _i1.ColumnInt(
      'semester',
      this,
    );
    teachingPhase = _i1.ColumnInt(
      'teachingPhase',
      this,
    );
    label = _i1.ColumnString(
      'label',
      this,
    );
    credits = _i1.ColumnInt(
      'credits',
      this,
    );
    groupId = _i1.ColumnInt(
      'groupId',
      this,
    );
    specializationId = _i1.ColumnInt(
      'specializationId',
      this,
    );
    slotOrder = _i1.ColumnInt(
      'slotOrder',
      this,
    );
    slotType = _i1.ColumnString(
      'slotType',
      this,
    );
    courseId = _i1.ColumnInt(
      'courseId',
      this,
    );
  }

  late final CurriculumPlanSlotUpdateTable updateTable;

  late final _i1.ColumnInt curriculumVersionId;

  late final _i1.ColumnInt semester;

  /// Đợt 1/2 trong học kỳ; null nếu PDF không ghi
  late final _i1.ColumnInt teachingPhase;

  late final _i1.ColumnString label;

  late final _i1.ColumnInt credits;

  /// Nhóm tự chọn mà sinh viên chọn môn cho ô này
  late final _i1.ColumnInt groupId;

  late final _i1.ColumnInt specializationId;

  late final _i1.ColumnInt slotOrder;

  /// COURSE hoặc ELECTIVE; null khi dữ liệu cũ chưa xác định được loại.
  late final _i1.ColumnString slotType;

  /// Liên kết chính xác của dòng COURSE, không đoán từ label.
  late final _i1.ColumnInt courseId;

  @override
  List<_i1.Column> get columns => [
    id,
    curriculumVersionId,
    semester,
    teachingPhase,
    label,
    credits,
    groupId,
    specializationId,
    slotOrder,
    slotType,
    courseId,
  ];
}

class CurriculumPlanSlotInclude extends _i1.IncludeObject {
  CurriculumPlanSlotInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CurriculumPlanSlot.t;
}

class CurriculumPlanSlotIncludeList extends _i1.IncludeList {
  CurriculumPlanSlotIncludeList._({
    _i1.WhereExpressionBuilder<CurriculumPlanSlotTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CurriculumPlanSlot.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CurriculumPlanSlot.t;
}

class CurriculumPlanSlotRepository {
  const CurriculumPlanSlotRepository._();

  /// Returns a list of [CurriculumPlanSlot]s matching the given query parameters.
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
  Future<List<CurriculumPlanSlot>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumPlanSlotTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumPlanSlotTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumPlanSlotTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CurriculumPlanSlot>(
      where: where?.call(CurriculumPlanSlot.t),
      orderBy: orderBy?.call(CurriculumPlanSlot.t),
      orderByList: orderByList?.call(CurriculumPlanSlot.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CurriculumPlanSlot] matching the given query parameters.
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
  Future<CurriculumPlanSlot?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumPlanSlotTable>? where,
    int? offset,
    _i1.OrderByBuilder<CurriculumPlanSlotTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumPlanSlotTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CurriculumPlanSlot>(
      where: where?.call(CurriculumPlanSlot.t),
      orderBy: orderBy?.call(CurriculumPlanSlot.t),
      orderByList: orderByList?.call(CurriculumPlanSlot.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CurriculumPlanSlot] by its [id] or null if no such row exists.
  Future<CurriculumPlanSlot?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CurriculumPlanSlot>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CurriculumPlanSlot]s in the list and returns the inserted rows.
  ///
  /// The returned [CurriculumPlanSlot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<CurriculumPlanSlot>> insert(
    _i1.DatabaseSession session,
    List<CurriculumPlanSlot> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<CurriculumPlanSlot>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [CurriculumPlanSlot] and returns the inserted row.
  ///
  /// The returned [CurriculumPlanSlot] will have its `id` field set.
  Future<CurriculumPlanSlot> insertRow(
    _i1.DatabaseSession session,
    CurriculumPlanSlot row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CurriculumPlanSlot>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumPlanSlot]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CurriculumPlanSlot>> update(
    _i1.DatabaseSession session,
    List<CurriculumPlanSlot> rows, {
    _i1.ColumnSelections<CurriculumPlanSlotTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CurriculumPlanSlot>(
      rows,
      columns: columns?.call(CurriculumPlanSlot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumPlanSlot]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CurriculumPlanSlot> updateRow(
    _i1.DatabaseSession session,
    CurriculumPlanSlot row, {
    _i1.ColumnSelections<CurriculumPlanSlotTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CurriculumPlanSlot>(
      row,
      columns: columns?.call(CurriculumPlanSlot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumPlanSlot] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CurriculumPlanSlot?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<CurriculumPlanSlotUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CurriculumPlanSlot>(
      id,
      columnValues: columnValues(CurriculumPlanSlot.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumPlanSlot]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CurriculumPlanSlot>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<CurriculumPlanSlotUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<CurriculumPlanSlotTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumPlanSlotTable>? orderBy,
    _i1.OrderByListBuilder<CurriculumPlanSlotTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CurriculumPlanSlot>(
      columnValues: columnValues(CurriculumPlanSlot.t.updateTable),
      where: where(CurriculumPlanSlot.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumPlanSlot.t),
      orderByList: orderByList?.call(CurriculumPlanSlot.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CurriculumPlanSlot]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CurriculumPlanSlot>> delete(
    _i1.DatabaseSession session,
    List<CurriculumPlanSlot> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CurriculumPlanSlot>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CurriculumPlanSlot].
  Future<CurriculumPlanSlot> deleteRow(
    _i1.DatabaseSession session,
    CurriculumPlanSlot row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CurriculumPlanSlot>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CurriculumPlanSlot>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumPlanSlotTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CurriculumPlanSlot>(
      where: where(CurriculumPlanSlot.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumPlanSlotTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CurriculumPlanSlot>(
      where: where?.call(CurriculumPlanSlot.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CurriculumPlanSlot] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumPlanSlotTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CurriculumPlanSlot>(
      where: where(CurriculumPlanSlot.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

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

abstract class CurriculumItem
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CurriculumItem._({
    this.id,
    required this.curriculumVersionId,
    required this.courseId,
    required this.semester,
    required this.isRequired,
    this.groupId,
    this.itemOrder,
    this.credits,
    this.theoryCredits,
    this.practiceCredits,
    this.theoryPeriods,
    this.practicePeriods,
    bool? countsTowardDegree,
    this.teachingPhase,
    bool? isScheduled,
    this.courseName,
  }) : countsTowardDegree = countsTowardDegree ?? true,
       isScheduled = isScheduled ?? true;

  factory CurriculumItem({
    int? id,
    required int curriculumVersionId,
    required int courseId,
    required int semester,
    required bool isRequired,
    int? groupId,
    int? itemOrder,
    int? credits,
    int? theoryCredits,
    int? practiceCredits,
    int? theoryPeriods,
    int? practicePeriods,
    bool? countsTowardDegree,
    int? teachingPhase,
    bool? isScheduled,
    String? courseName,
  }) = _CurriculumItemImpl;

  factory CurriculumItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return CurriculumItem(
      id: jsonSerialization['id'] as int?,
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      courseId: jsonSerialization['courseId'] as int,
      semester: jsonSerialization['semester'] as int,
      isRequired: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isRequired'],
      ),
      groupId: jsonSerialization['groupId'] as int?,
      itemOrder: jsonSerialization['itemOrder'] as int?,
      credits: jsonSerialization['credits'] as int?,
      theoryCredits: jsonSerialization['theoryCredits'] as int?,
      practiceCredits: jsonSerialization['practiceCredits'] as int?,
      theoryPeriods: jsonSerialization['theoryPeriods'] as int?,
      practicePeriods: jsonSerialization['practicePeriods'] as int?,
      countsTowardDegree: jsonSerialization['countsTowardDegree'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(
              jsonSerialization['countsTowardDegree'],
            ),
      teachingPhase: jsonSerialization['teachingPhase'] as int?,
      isScheduled: jsonSerialization['isScheduled'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['isScheduled']),
      courseName: jsonSerialization['courseName'] as String?,
    );
  }

  static final t = CurriculumItemTable();

  static const db = CurriculumItemRepository._();

  @override
  int? id;

  int curriculumVersionId;

  int courseId;

  int semester;

  bool isRequired;

  int? groupId;

  int? itemOrder;

  /// F07 - So tin chi chup lai tu Course khi luu ban nhap.
  /// Phien ban da cong bo khong doi khi Course bi sua tin chi.
  /// Nullable chi de tuong thich du lieu cu (backfill trong migration).
  int? credits;

  /// Tín chỉ lý thuyết / thực hành, ví dụ 3(2+1)
  int? theoryCredits;

  int? practiceCredits;

  /// Số tiết theo nguồn chính thức; không suy ra từ số tín chỉ LT/TH.
  int? theoryPeriods;

  int? practicePeriods;

  /// false: không tính vào tín chỉ tốt nghiệp (GDTC, GDQP, chuyên đề bổ trợ)
  bool countsTowardDegree;

  /// Đợt 1/2 trong học kỳ theo kế hoạch giảng dạy
  int? teachingPhase;

  /// false: môn không xếp trong kế hoạch giảng dạy; semester là học kỳ gợi ý
  bool isScheduled;

  /// Tên học phần in trong PDF của phiên bản (khác tên chuẩn ở app_course)
  String? courseName;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CurriculumItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CurriculumItem copyWith({
    int? id,
    int? curriculumVersionId,
    int? courseId,
    int? semester,
    bool? isRequired,
    int? groupId,
    int? itemOrder,
    int? credits,
    int? theoryCredits,
    int? practiceCredits,
    int? theoryPeriods,
    int? practicePeriods,
    bool? countsTowardDegree,
    int? teachingPhase,
    bool? isScheduled,
    String? courseName,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CurriculumItem',
      if (id != null) 'id': id,
      'curriculumVersionId': curriculumVersionId,
      'courseId': courseId,
      'semester': semester,
      'isRequired': isRequired,
      if (groupId != null) 'groupId': groupId,
      if (itemOrder != null) 'itemOrder': itemOrder,
      if (credits != null) 'credits': credits,
      if (theoryCredits != null) 'theoryCredits': theoryCredits,
      if (practiceCredits != null) 'practiceCredits': practiceCredits,
      if (theoryPeriods != null) 'theoryPeriods': theoryPeriods,
      if (practicePeriods != null) 'practicePeriods': practicePeriods,
      'countsTowardDegree': countsTowardDegree,
      if (teachingPhase != null) 'teachingPhase': teachingPhase,
      'isScheduled': isScheduled,
      if (courseName != null) 'courseName': courseName,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static CurriculumItemInclude include() {
    return CurriculumItemInclude._();
  }

  static CurriculumItemIncludeList includeList({
    _i1.WhereExpressionBuilder<CurriculumItemTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumItemTable>? orderByList,
    CurriculumItemInclude? include,
  }) {
    return CurriculumItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumItem.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CurriculumItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CurriculumItemImpl extends CurriculumItem {
  _CurriculumItemImpl({
    int? id,
    required int curriculumVersionId,
    required int courseId,
    required int semester,
    required bool isRequired,
    int? groupId,
    int? itemOrder,
    int? credits,
    int? theoryCredits,
    int? practiceCredits,
    int? theoryPeriods,
    int? practicePeriods,
    bool? countsTowardDegree,
    int? teachingPhase,
    bool? isScheduled,
    String? courseName,
  }) : super._(
         id: id,
         curriculumVersionId: curriculumVersionId,
         courseId: courseId,
         semester: semester,
         isRequired: isRequired,
         groupId: groupId,
         itemOrder: itemOrder,
         credits: credits,
         theoryCredits: theoryCredits,
         practiceCredits: practiceCredits,
         theoryPeriods: theoryPeriods,
         practicePeriods: practicePeriods,
         countsTowardDegree: countsTowardDegree,
         teachingPhase: teachingPhase,
         isScheduled: isScheduled,
         courseName: courseName,
       );

  /// Returns a shallow copy of this [CurriculumItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CurriculumItem copyWith({
    Object? id = _Undefined,
    int? curriculumVersionId,
    int? courseId,
    int? semester,
    bool? isRequired,
    Object? groupId = _Undefined,
    Object? itemOrder = _Undefined,
    Object? credits = _Undefined,
    Object? theoryCredits = _Undefined,
    Object? practiceCredits = _Undefined,
    Object? theoryPeriods = _Undefined,
    Object? practicePeriods = _Undefined,
    bool? countsTowardDegree,
    Object? teachingPhase = _Undefined,
    bool? isScheduled,
    Object? courseName = _Undefined,
  }) {
    return CurriculumItem(
      id: id is int? ? id : this.id,
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      courseId: courseId ?? this.courseId,
      semester: semester ?? this.semester,
      isRequired: isRequired ?? this.isRequired,
      groupId: groupId is int? ? groupId : this.groupId,
      itemOrder: itemOrder is int? ? itemOrder : this.itemOrder,
      credits: credits is int? ? credits : this.credits,
      theoryCredits: theoryCredits is int? ? theoryCredits : this.theoryCredits,
      practiceCredits: practiceCredits is int?
          ? practiceCredits
          : this.practiceCredits,
      theoryPeriods: theoryPeriods is int? ? theoryPeriods : this.theoryPeriods,
      practicePeriods: practicePeriods is int?
          ? practicePeriods
          : this.practicePeriods,
      countsTowardDegree: countsTowardDegree ?? this.countsTowardDegree,
      teachingPhase: teachingPhase is int? ? teachingPhase : this.teachingPhase,
      isScheduled: isScheduled ?? this.isScheduled,
      courseName: courseName is String? ? courseName : this.courseName,
    );
  }
}

class CurriculumItemUpdateTable extends _i1.UpdateTable<CurriculumItemTable> {
  CurriculumItemUpdateTable(super.table);

  _i1.ColumnValue<int, int> curriculumVersionId(int value) => _i1.ColumnValue(
    table.curriculumVersionId,
    value,
  );

  _i1.ColumnValue<int, int> courseId(int value) => _i1.ColumnValue(
    table.courseId,
    value,
  );

  _i1.ColumnValue<int, int> semester(int value) => _i1.ColumnValue(
    table.semester,
    value,
  );

  _i1.ColumnValue<bool, bool> isRequired(bool value) => _i1.ColumnValue(
    table.isRequired,
    value,
  );

  _i1.ColumnValue<int, int> groupId(int? value) => _i1.ColumnValue(
    table.groupId,
    value,
  );

  _i1.ColumnValue<int, int> itemOrder(int? value) => _i1.ColumnValue(
    table.itemOrder,
    value,
  );

  _i1.ColumnValue<int, int> credits(int? value) => _i1.ColumnValue(
    table.credits,
    value,
  );

  _i1.ColumnValue<int, int> theoryCredits(int? value) => _i1.ColumnValue(
    table.theoryCredits,
    value,
  );

  _i1.ColumnValue<int, int> practiceCredits(int? value) => _i1.ColumnValue(
    table.practiceCredits,
    value,
  );

  _i1.ColumnValue<int, int> theoryPeriods(int? value) => _i1.ColumnValue(
    table.theoryPeriods,
    value,
  );

  _i1.ColumnValue<int, int> practicePeriods(int? value) => _i1.ColumnValue(
    table.practicePeriods,
    value,
  );

  _i1.ColumnValue<bool, bool> countsTowardDegree(bool value) => _i1.ColumnValue(
    table.countsTowardDegree,
    value,
  );

  _i1.ColumnValue<int, int> teachingPhase(int? value) => _i1.ColumnValue(
    table.teachingPhase,
    value,
  );

  _i1.ColumnValue<bool, bool> isScheduled(bool value) => _i1.ColumnValue(
    table.isScheduled,
    value,
  );

  _i1.ColumnValue<String, String> courseName(String? value) => _i1.ColumnValue(
    table.courseName,
    value,
  );
}

class CurriculumItemTable extends _i1.Table<int?> {
  CurriculumItemTable({super.tableRelation})
    : super(tableName: 'app_curriculum_item') {
    updateTable = CurriculumItemUpdateTable(this);
    curriculumVersionId = _i1.ColumnInt(
      'curriculumVersionId',
      this,
    );
    courseId = _i1.ColumnInt(
      'courseId',
      this,
    );
    semester = _i1.ColumnInt(
      'semester',
      this,
    );
    isRequired = _i1.ColumnBool(
      'isRequired',
      this,
    );
    groupId = _i1.ColumnInt(
      'groupId',
      this,
    );
    itemOrder = _i1.ColumnInt(
      'itemOrder',
      this,
    );
    credits = _i1.ColumnInt(
      'credits',
      this,
    );
    theoryCredits = _i1.ColumnInt(
      'theoryCredits',
      this,
    );
    practiceCredits = _i1.ColumnInt(
      'practiceCredits',
      this,
    );
    theoryPeriods = _i1.ColumnInt(
      'theoryPeriods',
      this,
    );
    practicePeriods = _i1.ColumnInt(
      'practicePeriods',
      this,
    );
    countsTowardDegree = _i1.ColumnBool(
      'countsTowardDegree',
      this,
      hasDefault: true,
    );
    teachingPhase = _i1.ColumnInt(
      'teachingPhase',
      this,
    );
    isScheduled = _i1.ColumnBool(
      'isScheduled',
      this,
      hasDefault: true,
    );
    courseName = _i1.ColumnString(
      'courseName',
      this,
    );
  }

  late final CurriculumItemUpdateTable updateTable;

  late final _i1.ColumnInt curriculumVersionId;

  late final _i1.ColumnInt courseId;

  late final _i1.ColumnInt semester;

  late final _i1.ColumnBool isRequired;

  late final _i1.ColumnInt groupId;

  late final _i1.ColumnInt itemOrder;

  /// F07 - So tin chi chup lai tu Course khi luu ban nhap.
  /// Phien ban da cong bo khong doi khi Course bi sua tin chi.
  /// Nullable chi de tuong thich du lieu cu (backfill trong migration).
  late final _i1.ColumnInt credits;

  /// Tín chỉ lý thuyết / thực hành, ví dụ 3(2+1)
  late final _i1.ColumnInt theoryCredits;

  late final _i1.ColumnInt practiceCredits;

  /// Số tiết theo nguồn chính thức; không suy ra từ số tín chỉ LT/TH.
  late final _i1.ColumnInt theoryPeriods;

  late final _i1.ColumnInt practicePeriods;

  /// false: không tính vào tín chỉ tốt nghiệp (GDTC, GDQP, chuyên đề bổ trợ)
  late final _i1.ColumnBool countsTowardDegree;

  /// Đợt 1/2 trong học kỳ theo kế hoạch giảng dạy
  late final _i1.ColumnInt teachingPhase;

  /// false: môn không xếp trong kế hoạch giảng dạy; semester là học kỳ gợi ý
  late final _i1.ColumnBool isScheduled;

  /// Tên học phần in trong PDF của phiên bản (khác tên chuẩn ở app_course)
  late final _i1.ColumnString courseName;

  @override
  List<_i1.Column> get columns => [
    id,
    curriculumVersionId,
    courseId,
    semester,
    isRequired,
    groupId,
    itemOrder,
    credits,
    theoryCredits,
    practiceCredits,
    theoryPeriods,
    practicePeriods,
    countsTowardDegree,
    teachingPhase,
    isScheduled,
    courseName,
  ];
}

class CurriculumItemInclude extends _i1.IncludeObject {
  CurriculumItemInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CurriculumItem.t;
}

class CurriculumItemIncludeList extends _i1.IncludeList {
  CurriculumItemIncludeList._({
    _i1.WhereExpressionBuilder<CurriculumItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CurriculumItem.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CurriculumItem.t;
}

class CurriculumItemRepository {
  const CurriculumItemRepository._();

  /// Returns a list of [CurriculumItem]s matching the given query parameters.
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
  Future<List<CurriculumItem>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumItemTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumItemTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CurriculumItem>(
      where: where?.call(CurriculumItem.t),
      orderBy: orderBy?.call(CurriculumItem.t),
      orderByList: orderByList?.call(CurriculumItem.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CurriculumItem] matching the given query parameters.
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
  Future<CurriculumItem?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumItemTable>? where,
    int? offset,
    _i1.OrderByBuilder<CurriculumItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumItemTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CurriculumItem>(
      where: where?.call(CurriculumItem.t),
      orderBy: orderBy?.call(CurriculumItem.t),
      orderByList: orderByList?.call(CurriculumItem.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CurriculumItem] by its [id] or null if no such row exists.
  Future<CurriculumItem?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CurriculumItem>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CurriculumItem]s in the list and returns the inserted rows.
  ///
  /// The returned [CurriculumItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<CurriculumItem>> insert(
    _i1.DatabaseSession session,
    List<CurriculumItem> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<CurriculumItem>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [CurriculumItem] and returns the inserted row.
  ///
  /// The returned [CurriculumItem] will have its `id` field set.
  Future<CurriculumItem> insertRow(
    _i1.DatabaseSession session,
    CurriculumItem row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CurriculumItem>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CurriculumItem>> update(
    _i1.DatabaseSession session,
    List<CurriculumItem> rows, {
    _i1.ColumnSelections<CurriculumItemTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CurriculumItem>(
      rows,
      columns: columns?.call(CurriculumItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CurriculumItem> updateRow(
    _i1.DatabaseSession session,
    CurriculumItem row, {
    _i1.ColumnSelections<CurriculumItemTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CurriculumItem>(
      row,
      columns: columns?.call(CurriculumItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CurriculumItem?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<CurriculumItemUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CurriculumItem>(
      id,
      columnValues: columnValues(CurriculumItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CurriculumItem>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<CurriculumItemUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<CurriculumItemTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumItemTable>? orderBy,
    _i1.OrderByListBuilder<CurriculumItemTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CurriculumItem>(
      columnValues: columnValues(CurriculumItem.t.updateTable),
      where: where(CurriculumItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumItem.t),
      orderByList: orderByList?.call(CurriculumItem.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CurriculumItem]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CurriculumItem>> delete(
    _i1.DatabaseSession session,
    List<CurriculumItem> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CurriculumItem>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CurriculumItem].
  Future<CurriculumItem> deleteRow(
    _i1.DatabaseSession session,
    CurriculumItem row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CurriculumItem>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CurriculumItem>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumItemTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CurriculumItem>(
      where: where(CurriculumItem.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumItemTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CurriculumItem>(
      where: where?.call(CurriculumItem.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CurriculumItem] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumItemTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CurriculumItem>(
      where: where(CurriculumItem.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

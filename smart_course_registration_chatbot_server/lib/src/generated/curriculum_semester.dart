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

/// Học kỳ trong CTĐT, kể cả học kỳ chưa có học phần.
abstract class CurriculumSemester
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CurriculumSemester._({
    this.id,
    required this.curriculumVersionId,
    required this.semesterNumber,
    this.semesterCode,
    this.semesterTitle,
  });

  factory CurriculumSemester({
    int? id,
    required int curriculumVersionId,
    required int semesterNumber,
    String? semesterCode,
    String? semesterTitle,
  }) = _CurriculumSemesterImpl;

  factory CurriculumSemester.fromJson(Map<String, dynamic> jsonSerialization) {
    return CurriculumSemester(
      id: jsonSerialization['id'] as int?,
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      semesterNumber: jsonSerialization['semesterNumber'] as int,
      semesterCode: jsonSerialization['semesterCode'] as String?,
      semesterTitle: jsonSerialization['semesterTitle'] as String?,
    );
  }

  static final t = CurriculumSemesterTable();

  static const db = CurriculumSemesterRepository._();

  @override
  int? id;

  int curriculumVersionId;

  int semesterNumber;

  String? semesterCode;

  String? semesterTitle;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CurriculumSemester]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CurriculumSemester copyWith({
    int? id,
    int? curriculumVersionId,
    int? semesterNumber,
    String? semesterCode,
    String? semesterTitle,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CurriculumSemester',
      if (id != null) 'id': id,
      'curriculumVersionId': curriculumVersionId,
      'semesterNumber': semesterNumber,
      if (semesterCode != null) 'semesterCode': semesterCode,
      if (semesterTitle != null) 'semesterTitle': semesterTitle,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static CurriculumSemesterInclude include() {
    return CurriculumSemesterInclude._();
  }

  static CurriculumSemesterIncludeList includeList({
    _i1.WhereExpressionBuilder<CurriculumSemesterTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumSemesterTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumSemesterTable>? orderByList,
    CurriculumSemesterInclude? include,
  }) {
    return CurriculumSemesterIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumSemester.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CurriculumSemester.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CurriculumSemesterImpl extends CurriculumSemester {
  _CurriculumSemesterImpl({
    int? id,
    required int curriculumVersionId,
    required int semesterNumber,
    String? semesterCode,
    String? semesterTitle,
  }) : super._(
         id: id,
         curriculumVersionId: curriculumVersionId,
         semesterNumber: semesterNumber,
         semesterCode: semesterCode,
         semesterTitle: semesterTitle,
       );

  /// Returns a shallow copy of this [CurriculumSemester]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CurriculumSemester copyWith({
    Object? id = _Undefined,
    int? curriculumVersionId,
    int? semesterNumber,
    Object? semesterCode = _Undefined,
    Object? semesterTitle = _Undefined,
  }) {
    return CurriculumSemester(
      id: id is int? ? id : this.id,
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      semesterNumber: semesterNumber ?? this.semesterNumber,
      semesterCode: semesterCode is String? ? semesterCode : this.semesterCode,
      semesterTitle: semesterTitle is String?
          ? semesterTitle
          : this.semesterTitle,
    );
  }
}

class CurriculumSemesterUpdateTable
    extends _i1.UpdateTable<CurriculumSemesterTable> {
  CurriculumSemesterUpdateTable(super.table);

  _i1.ColumnValue<int, int> curriculumVersionId(int value) => _i1.ColumnValue(
    table.curriculumVersionId,
    value,
  );

  _i1.ColumnValue<int, int> semesterNumber(int value) => _i1.ColumnValue(
    table.semesterNumber,
    value,
  );

  _i1.ColumnValue<String, String> semesterCode(String? value) =>
      _i1.ColumnValue(
        table.semesterCode,
        value,
      );

  _i1.ColumnValue<String, String> semesterTitle(String? value) =>
      _i1.ColumnValue(
        table.semesterTitle,
        value,
      );
}

class CurriculumSemesterTable extends _i1.Table<int?> {
  CurriculumSemesterTable({super.tableRelation})
    : super(tableName: 'app_curriculum_semester') {
    updateTable = CurriculumSemesterUpdateTable(this);
    curriculumVersionId = _i1.ColumnInt(
      'curriculumVersionId',
      this,
    );
    semesterNumber = _i1.ColumnInt(
      'semesterNumber',
      this,
    );
    semesterCode = _i1.ColumnString(
      'semesterCode',
      this,
    );
    semesterTitle = _i1.ColumnString(
      'semesterTitle',
      this,
    );
  }

  late final CurriculumSemesterUpdateTable updateTable;

  late final _i1.ColumnInt curriculumVersionId;

  late final _i1.ColumnInt semesterNumber;

  late final _i1.ColumnString semesterCode;

  late final _i1.ColumnString semesterTitle;

  @override
  List<_i1.Column> get columns => [
    id,
    curriculumVersionId,
    semesterNumber,
    semesterCode,
    semesterTitle,
  ];
}

class CurriculumSemesterInclude extends _i1.IncludeObject {
  CurriculumSemesterInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CurriculumSemester.t;
}

class CurriculumSemesterIncludeList extends _i1.IncludeList {
  CurriculumSemesterIncludeList._({
    _i1.WhereExpressionBuilder<CurriculumSemesterTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CurriculumSemester.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CurriculumSemester.t;
}

class CurriculumSemesterRepository {
  const CurriculumSemesterRepository._();

  /// Returns a list of [CurriculumSemester]s matching the given query parameters.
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
  Future<List<CurriculumSemester>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumSemesterTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumSemesterTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumSemesterTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CurriculumSemester>(
      where: where?.call(CurriculumSemester.t),
      orderBy: orderBy?.call(CurriculumSemester.t),
      orderByList: orderByList?.call(CurriculumSemester.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CurriculumSemester] matching the given query parameters.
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
  Future<CurriculumSemester?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumSemesterTable>? where,
    int? offset,
    _i1.OrderByBuilder<CurriculumSemesterTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumSemesterTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CurriculumSemester>(
      where: where?.call(CurriculumSemester.t),
      orderBy: orderBy?.call(CurriculumSemester.t),
      orderByList: orderByList?.call(CurriculumSemester.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CurriculumSemester] by its [id] or null if no such row exists.
  Future<CurriculumSemester?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CurriculumSemester>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CurriculumSemester]s in the list and returns the inserted rows.
  ///
  /// The returned [CurriculumSemester]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<CurriculumSemester>> insert(
    _i1.DatabaseSession session,
    List<CurriculumSemester> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<CurriculumSemester>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [CurriculumSemester] and returns the inserted row.
  ///
  /// The returned [CurriculumSemester] will have its `id` field set.
  Future<CurriculumSemester> insertRow(
    _i1.DatabaseSession session,
    CurriculumSemester row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CurriculumSemester>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumSemester]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CurriculumSemester>> update(
    _i1.DatabaseSession session,
    List<CurriculumSemester> rows, {
    _i1.ColumnSelections<CurriculumSemesterTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CurriculumSemester>(
      rows,
      columns: columns?.call(CurriculumSemester.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumSemester]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CurriculumSemester> updateRow(
    _i1.DatabaseSession session,
    CurriculumSemester row, {
    _i1.ColumnSelections<CurriculumSemesterTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CurriculumSemester>(
      row,
      columns: columns?.call(CurriculumSemester.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumSemester] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CurriculumSemester?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<CurriculumSemesterUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CurriculumSemester>(
      id,
      columnValues: columnValues(CurriculumSemester.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumSemester]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CurriculumSemester>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<CurriculumSemesterUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<CurriculumSemesterTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumSemesterTable>? orderBy,
    _i1.OrderByListBuilder<CurriculumSemesterTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CurriculumSemester>(
      columnValues: columnValues(CurriculumSemester.t.updateTable),
      where: where(CurriculumSemester.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumSemester.t),
      orderByList: orderByList?.call(CurriculumSemester.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CurriculumSemester]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CurriculumSemester>> delete(
    _i1.DatabaseSession session,
    List<CurriculumSemester> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CurriculumSemester>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CurriculumSemester].
  Future<CurriculumSemester> deleteRow(
    _i1.DatabaseSession session,
    CurriculumSemester row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CurriculumSemester>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CurriculumSemester>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumSemesterTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CurriculumSemester>(
      where: where(CurriculumSemester.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumSemesterTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CurriculumSemester>(
      where: where?.call(CurriculumSemester.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CurriculumSemester] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumSemesterTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CurriculumSemester>(
      where: where(CurriculumSemester.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

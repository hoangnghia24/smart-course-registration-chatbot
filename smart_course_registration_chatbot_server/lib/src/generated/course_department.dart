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

/// Bo mon phu trach mon hoc. Mot mon co the thuoc nhieu bo mon (vd Lap trinh
/// di dong thuoc ca CNPM va TTNT). Mon khong thuoc bo mon nao (dai cuong, co
/// so nganh dung chung) thi giang vien nao cung duoc phan cong.
abstract class CourseDepartment
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CourseDepartment._({
    this.id,
    required this.courseId,
    required this.departmentId,
  });

  factory CourseDepartment({
    int? id,
    required int courseId,
    required int departmentId,
  }) = _CourseDepartmentImpl;

  factory CourseDepartment.fromJson(Map<String, dynamic> jsonSerialization) {
    return CourseDepartment(
      id: jsonSerialization['id'] as int?,
      courseId: jsonSerialization['courseId'] as int,
      departmentId: jsonSerialization['departmentId'] as int,
    );
  }

  static final t = CourseDepartmentTable();

  static const db = CourseDepartmentRepository._();

  @override
  int? id;

  int courseId;

  int departmentId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CourseDepartment]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CourseDepartment copyWith({
    int? id,
    int? courseId,
    int? departmentId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CourseDepartment',
      if (id != null) 'id': id,
      'courseId': courseId,
      'departmentId': departmentId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static CourseDepartmentInclude include() {
    return CourseDepartmentInclude._();
  }

  static CourseDepartmentIncludeList includeList({
    _i1.WhereExpressionBuilder<CourseDepartmentTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CourseDepartmentTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CourseDepartmentTable>? orderByList,
    CourseDepartmentInclude? include,
  }) {
    return CourseDepartmentIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CourseDepartment.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CourseDepartment.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CourseDepartmentImpl extends CourseDepartment {
  _CourseDepartmentImpl({
    int? id,
    required int courseId,
    required int departmentId,
  }) : super._(
         id: id,
         courseId: courseId,
         departmentId: departmentId,
       );

  /// Returns a shallow copy of this [CourseDepartment]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CourseDepartment copyWith({
    Object? id = _Undefined,
    int? courseId,
    int? departmentId,
  }) {
    return CourseDepartment(
      id: id is int? ? id : this.id,
      courseId: courseId ?? this.courseId,
      departmentId: departmentId ?? this.departmentId,
    );
  }
}

class CourseDepartmentUpdateTable
    extends _i1.UpdateTable<CourseDepartmentTable> {
  CourseDepartmentUpdateTable(super.table);

  _i1.ColumnValue<int, int> courseId(int value) => _i1.ColumnValue(
    table.courseId,
    value,
  );

  _i1.ColumnValue<int, int> departmentId(int value) => _i1.ColumnValue(
    table.departmentId,
    value,
  );
}

class CourseDepartmentTable extends _i1.Table<int?> {
  CourseDepartmentTable({super.tableRelation})
    : super(tableName: 'app_course_department') {
    updateTable = CourseDepartmentUpdateTable(this);
    courseId = _i1.ColumnInt(
      'courseId',
      this,
    );
    departmentId = _i1.ColumnInt(
      'departmentId',
      this,
    );
  }

  late final CourseDepartmentUpdateTable updateTable;

  late final _i1.ColumnInt courseId;

  late final _i1.ColumnInt departmentId;

  @override
  List<_i1.Column> get columns => [
    id,
    courseId,
    departmentId,
  ];
}

class CourseDepartmentInclude extends _i1.IncludeObject {
  CourseDepartmentInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CourseDepartment.t;
}

class CourseDepartmentIncludeList extends _i1.IncludeList {
  CourseDepartmentIncludeList._({
    _i1.WhereExpressionBuilder<CourseDepartmentTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CourseDepartment.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CourseDepartment.t;
}

class CourseDepartmentRepository {
  const CourseDepartmentRepository._();

  /// Returns a list of [CourseDepartment]s matching the given query parameters.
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
  Future<List<CourseDepartment>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CourseDepartmentTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CourseDepartmentTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CourseDepartmentTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CourseDepartment>(
      where: where?.call(CourseDepartment.t),
      orderBy: orderBy?.call(CourseDepartment.t),
      orderByList: orderByList?.call(CourseDepartment.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CourseDepartment] matching the given query parameters.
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
  Future<CourseDepartment?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CourseDepartmentTable>? where,
    int? offset,
    _i1.OrderByBuilder<CourseDepartmentTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CourseDepartmentTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CourseDepartment>(
      where: where?.call(CourseDepartment.t),
      orderBy: orderBy?.call(CourseDepartment.t),
      orderByList: orderByList?.call(CourseDepartment.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CourseDepartment] by its [id] or null if no such row exists.
  Future<CourseDepartment?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CourseDepartment>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CourseDepartment]s in the list and returns the inserted rows.
  ///
  /// The returned [CourseDepartment]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<CourseDepartment>> insert(
    _i1.DatabaseSession session,
    List<CourseDepartment> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<CourseDepartment>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [CourseDepartment] and returns the inserted row.
  ///
  /// The returned [CourseDepartment] will have its `id` field set.
  Future<CourseDepartment> insertRow(
    _i1.DatabaseSession session,
    CourseDepartment row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CourseDepartment>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CourseDepartment]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CourseDepartment>> update(
    _i1.DatabaseSession session,
    List<CourseDepartment> rows, {
    _i1.ColumnSelections<CourseDepartmentTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CourseDepartment>(
      rows,
      columns: columns?.call(CourseDepartment.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CourseDepartment]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CourseDepartment> updateRow(
    _i1.DatabaseSession session,
    CourseDepartment row, {
    _i1.ColumnSelections<CourseDepartmentTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CourseDepartment>(
      row,
      columns: columns?.call(CourseDepartment.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CourseDepartment] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CourseDepartment?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<CourseDepartmentUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CourseDepartment>(
      id,
      columnValues: columnValues(CourseDepartment.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CourseDepartment]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CourseDepartment>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<CourseDepartmentUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<CourseDepartmentTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CourseDepartmentTable>? orderBy,
    _i1.OrderByListBuilder<CourseDepartmentTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CourseDepartment>(
      columnValues: columnValues(CourseDepartment.t.updateTable),
      where: where(CourseDepartment.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CourseDepartment.t),
      orderByList: orderByList?.call(CourseDepartment.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CourseDepartment]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CourseDepartment>> delete(
    _i1.DatabaseSession session,
    List<CourseDepartment> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CourseDepartment>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CourseDepartment].
  Future<CourseDepartment> deleteRow(
    _i1.DatabaseSession session,
    CourseDepartment row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CourseDepartment>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CourseDepartment>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CourseDepartmentTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CourseDepartment>(
      where: where(CourseDepartment.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CourseDepartmentTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CourseDepartment>(
      where: where?.call(CourseDepartment.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CourseDepartment] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CourseDepartmentTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CourseDepartment>(
      where: where(CourseDepartment.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

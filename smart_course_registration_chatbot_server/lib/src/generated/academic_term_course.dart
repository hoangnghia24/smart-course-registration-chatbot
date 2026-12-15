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

/// F10: mon hoc du kien mo trong hoc ky. Khong thay the CourseSection hay
/// CurriculumItem. F11 chi duoc tao lop cho cap (termId, courseId) co o day.
abstract class AcademicTermCourse
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  AcademicTermCourse._({
    this.id,
    required this.termId,
    required this.courseId,
  });

  factory AcademicTermCourse({
    int? id,
    required int termId,
    required int courseId,
  }) = _AcademicTermCourseImpl;

  factory AcademicTermCourse.fromJson(Map<String, dynamic> jsonSerialization) {
    return AcademicTermCourse(
      id: jsonSerialization['id'] as int?,
      termId: jsonSerialization['termId'] as int,
      courseId: jsonSerialization['courseId'] as int,
    );
  }

  static final t = AcademicTermCourseTable();

  static const db = AcademicTermCourseRepository._();

  @override
  int? id;

  int termId;

  int courseId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [AcademicTermCourse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicTermCourse copyWith({
    int? id,
    int? termId,
    int? courseId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicTermCourse',
      if (id != null) 'id': id,
      'termId': termId,
      'courseId': courseId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static AcademicTermCourseInclude include() {
    return AcademicTermCourseInclude._();
  }

  static AcademicTermCourseIncludeList includeList({
    _i1.WhereExpressionBuilder<AcademicTermCourseTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AcademicTermCourseTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AcademicTermCourseTable>? orderByList,
    AcademicTermCourseInclude? include,
  }) {
    return AcademicTermCourseIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AcademicTermCourse.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(AcademicTermCourse.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicTermCourseImpl extends AcademicTermCourse {
  _AcademicTermCourseImpl({
    int? id,
    required int termId,
    required int courseId,
  }) : super._(
         id: id,
         termId: termId,
         courseId: courseId,
       );

  /// Returns a shallow copy of this [AcademicTermCourse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicTermCourse copyWith({
    Object? id = _Undefined,
    int? termId,
    int? courseId,
  }) {
    return AcademicTermCourse(
      id: id is int? ? id : this.id,
      termId: termId ?? this.termId,
      courseId: courseId ?? this.courseId,
    );
  }
}

class AcademicTermCourseUpdateTable
    extends _i1.UpdateTable<AcademicTermCourseTable> {
  AcademicTermCourseUpdateTable(super.table);

  _i1.ColumnValue<int, int> termId(int value) => _i1.ColumnValue(
    table.termId,
    value,
  );

  _i1.ColumnValue<int, int> courseId(int value) => _i1.ColumnValue(
    table.courseId,
    value,
  );
}

class AcademicTermCourseTable extends _i1.Table<int?> {
  AcademicTermCourseTable({super.tableRelation})
    : super(tableName: 'app_academic_term_course') {
    updateTable = AcademicTermCourseUpdateTable(this);
    termId = _i1.ColumnInt(
      'termId',
      this,
    );
    courseId = _i1.ColumnInt(
      'courseId',
      this,
    );
  }

  late final AcademicTermCourseUpdateTable updateTable;

  late final _i1.ColumnInt termId;

  late final _i1.ColumnInt courseId;

  @override
  List<_i1.Column> get columns => [
    id,
    termId,
    courseId,
  ];
}

class AcademicTermCourseInclude extends _i1.IncludeObject {
  AcademicTermCourseInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => AcademicTermCourse.t;
}

class AcademicTermCourseIncludeList extends _i1.IncludeList {
  AcademicTermCourseIncludeList._({
    _i1.WhereExpressionBuilder<AcademicTermCourseTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AcademicTermCourse.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => AcademicTermCourse.t;
}

class AcademicTermCourseRepository {
  const AcademicTermCourseRepository._();

  /// Returns a list of [AcademicTermCourse]s matching the given query parameters.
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
  Future<List<AcademicTermCourse>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AcademicTermCourseTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AcademicTermCourseTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AcademicTermCourseTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AcademicTermCourse>(
      where: where?.call(AcademicTermCourse.t),
      orderBy: orderBy?.call(AcademicTermCourse.t),
      orderByList: orderByList?.call(AcademicTermCourse.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AcademicTermCourse] matching the given query parameters.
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
  Future<AcademicTermCourse?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AcademicTermCourseTable>? where,
    int? offset,
    _i1.OrderByBuilder<AcademicTermCourseTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AcademicTermCourseTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AcademicTermCourse>(
      where: where?.call(AcademicTermCourse.t),
      orderBy: orderBy?.call(AcademicTermCourse.t),
      orderByList: orderByList?.call(AcademicTermCourse.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AcademicTermCourse] by its [id] or null if no such row exists.
  Future<AcademicTermCourse?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AcademicTermCourse>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AcademicTermCourse]s in the list and returns the inserted rows.
  ///
  /// The returned [AcademicTermCourse]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<AcademicTermCourse>> insert(
    _i1.DatabaseSession session,
    List<AcademicTermCourse> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<AcademicTermCourse>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [AcademicTermCourse] and returns the inserted row.
  ///
  /// The returned [AcademicTermCourse] will have its `id` field set.
  Future<AcademicTermCourse> insertRow(
    _i1.DatabaseSession session,
    AcademicTermCourse row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<AcademicTermCourse>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [AcademicTermCourse]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<AcademicTermCourse>> update(
    _i1.DatabaseSession session,
    List<AcademicTermCourse> rows, {
    _i1.ColumnSelections<AcademicTermCourseTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<AcademicTermCourse>(
      rows,
      columns: columns?.call(AcademicTermCourse.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AcademicTermCourse]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AcademicTermCourse> updateRow(
    _i1.DatabaseSession session,
    AcademicTermCourse row, {
    _i1.ColumnSelections<AcademicTermCourseTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<AcademicTermCourse>(
      row,
      columns: columns?.call(AcademicTermCourse.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AcademicTermCourse] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AcademicTermCourse?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<AcademicTermCourseUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<AcademicTermCourse>(
      id,
      columnValues: columnValues(AcademicTermCourse.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AcademicTermCourse]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<AcademicTermCourse>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<AcademicTermCourseUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<AcademicTermCourseTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AcademicTermCourseTable>? orderBy,
    _i1.OrderByListBuilder<AcademicTermCourseTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<AcademicTermCourse>(
      columnValues: columnValues(AcademicTermCourse.t.updateTable),
      where: where(AcademicTermCourse.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AcademicTermCourse.t),
      orderByList: orderByList?.call(AcademicTermCourse.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [AcademicTermCourse]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<AcademicTermCourse>> delete(
    _i1.DatabaseSession session,
    List<AcademicTermCourse> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<AcademicTermCourse>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [AcademicTermCourse].
  Future<AcademicTermCourse> deleteRow(
    _i1.DatabaseSession session,
    AcademicTermCourse row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AcademicTermCourse>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<AcademicTermCourse>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AcademicTermCourseTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<AcademicTermCourse>(
      where: where(AcademicTermCourse.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AcademicTermCourseTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<AcademicTermCourse>(
      where: where?.call(AcademicTermCourse.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AcademicTermCourse] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AcademicTermCourseTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AcademicTermCourse>(
      where: where(AcademicTermCourse.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

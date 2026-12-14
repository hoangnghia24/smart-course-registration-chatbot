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

/// Quan hệ đã xác minh cho lộ trình. Không thay thế app_prerequisite của F17.
abstract class CurriculumCourseRelation
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  CurriculumCourseRelation._({
    this.id,
    required this.curriculumVersionId,
    required this.courseId,
    required this.relatedCourseId,
    required this.relationType,
    this.displayOrder,
    this.sourcePage,
  });

  factory CurriculumCourseRelation({
    int? id,
    required int curriculumVersionId,
    required int courseId,
    required int relatedCourseId,
    required String relationType,
    int? displayOrder,
    int? sourcePage,
  }) = _CurriculumCourseRelationImpl;

  factory CurriculumCourseRelation.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return CurriculumCourseRelation(
      id: jsonSerialization['id'] as int?,
      curriculumVersionId: jsonSerialization['curriculumVersionId'] as int,
      courseId: jsonSerialization['courseId'] as int,
      relatedCourseId: jsonSerialization['relatedCourseId'] as int,
      relationType: jsonSerialization['relationType'] as String,
      displayOrder: jsonSerialization['displayOrder'] as int?,
      sourcePage: jsonSerialization['sourcePage'] as int?,
    );
  }

  static final t = CurriculumCourseRelationTable();

  static const db = CurriculumCourseRelationRepository._();

  @override
  int? id;

  int curriculumVersionId;

  int courseId;

  int relatedCourseId;

  /// PREREQUISITE, PRIOR hoặc EQUIVALENT. Không suy luận từ nhãn gộp của dữ liệu cũ.
  String relationType;

  int? displayOrder;

  /// Trang của sourceFile trên CurriculumVersion; null nếu nguồn không có số trang.
  int? sourcePage;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [CurriculumCourseRelation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CurriculumCourseRelation copyWith({
    int? id,
    int? curriculumVersionId,
    int? courseId,
    int? relatedCourseId,
    String? relationType,
    int? displayOrder,
    int? sourcePage,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CurriculumCourseRelation',
      if (id != null) 'id': id,
      'curriculumVersionId': curriculumVersionId,
      'courseId': courseId,
      'relatedCourseId': relatedCourseId,
      'relationType': relationType,
      if (displayOrder != null) 'displayOrder': displayOrder,
      if (sourcePage != null) 'sourcePage': sourcePage,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static CurriculumCourseRelationInclude include() {
    return CurriculumCourseRelationInclude._();
  }

  static CurriculumCourseRelationIncludeList includeList({
    _i1.WhereExpressionBuilder<CurriculumCourseRelationTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumCourseRelationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumCourseRelationTable>? orderByList,
    CurriculumCourseRelationInclude? include,
  }) {
    return CurriculumCourseRelationIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumCourseRelation.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(CurriculumCourseRelation.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CurriculumCourseRelationImpl extends CurriculumCourseRelation {
  _CurriculumCourseRelationImpl({
    int? id,
    required int curriculumVersionId,
    required int courseId,
    required int relatedCourseId,
    required String relationType,
    int? displayOrder,
    int? sourcePage,
  }) : super._(
         id: id,
         curriculumVersionId: curriculumVersionId,
         courseId: courseId,
         relatedCourseId: relatedCourseId,
         relationType: relationType,
         displayOrder: displayOrder,
         sourcePage: sourcePage,
       );

  /// Returns a shallow copy of this [CurriculumCourseRelation]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CurriculumCourseRelation copyWith({
    Object? id = _Undefined,
    int? curriculumVersionId,
    int? courseId,
    int? relatedCourseId,
    String? relationType,
    Object? displayOrder = _Undefined,
    Object? sourcePage = _Undefined,
  }) {
    return CurriculumCourseRelation(
      id: id is int? ? id : this.id,
      curriculumVersionId: curriculumVersionId ?? this.curriculumVersionId,
      courseId: courseId ?? this.courseId,
      relatedCourseId: relatedCourseId ?? this.relatedCourseId,
      relationType: relationType ?? this.relationType,
      displayOrder: displayOrder is int? ? displayOrder : this.displayOrder,
      sourcePage: sourcePage is int? ? sourcePage : this.sourcePage,
    );
  }
}

class CurriculumCourseRelationUpdateTable
    extends _i1.UpdateTable<CurriculumCourseRelationTable> {
  CurriculumCourseRelationUpdateTable(super.table);

  _i1.ColumnValue<int, int> curriculumVersionId(int value) => _i1.ColumnValue(
    table.curriculumVersionId,
    value,
  );

  _i1.ColumnValue<int, int> courseId(int value) => _i1.ColumnValue(
    table.courseId,
    value,
  );

  _i1.ColumnValue<int, int> relatedCourseId(int value) => _i1.ColumnValue(
    table.relatedCourseId,
    value,
  );

  _i1.ColumnValue<String, String> relationType(String value) => _i1.ColumnValue(
    table.relationType,
    value,
  );

  _i1.ColumnValue<int, int> displayOrder(int? value) => _i1.ColumnValue(
    table.displayOrder,
    value,
  );

  _i1.ColumnValue<int, int> sourcePage(int? value) => _i1.ColumnValue(
    table.sourcePage,
    value,
  );
}

class CurriculumCourseRelationTable extends _i1.Table<int?> {
  CurriculumCourseRelationTable({super.tableRelation})
    : super(tableName: 'app_curriculum_course_relation') {
    updateTable = CurriculumCourseRelationUpdateTable(this);
    curriculumVersionId = _i1.ColumnInt(
      'curriculumVersionId',
      this,
    );
    courseId = _i1.ColumnInt(
      'courseId',
      this,
    );
    relatedCourseId = _i1.ColumnInt(
      'relatedCourseId',
      this,
    );
    relationType = _i1.ColumnString(
      'relationType',
      this,
    );
    displayOrder = _i1.ColumnInt(
      'displayOrder',
      this,
    );
    sourcePage = _i1.ColumnInt(
      'sourcePage',
      this,
    );
  }

  late final CurriculumCourseRelationUpdateTable updateTable;

  late final _i1.ColumnInt curriculumVersionId;

  late final _i1.ColumnInt courseId;

  late final _i1.ColumnInt relatedCourseId;

  /// PREREQUISITE, PRIOR hoặc EQUIVALENT. Không suy luận từ nhãn gộp của dữ liệu cũ.
  late final _i1.ColumnString relationType;

  late final _i1.ColumnInt displayOrder;

  /// Trang của sourceFile trên CurriculumVersion; null nếu nguồn không có số trang.
  late final _i1.ColumnInt sourcePage;

  @override
  List<_i1.Column> get columns => [
    id,
    curriculumVersionId,
    courseId,
    relatedCourseId,
    relationType,
    displayOrder,
    sourcePage,
  ];
}

class CurriculumCourseRelationInclude extends _i1.IncludeObject {
  CurriculumCourseRelationInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => CurriculumCourseRelation.t;
}

class CurriculumCourseRelationIncludeList extends _i1.IncludeList {
  CurriculumCourseRelationIncludeList._({
    _i1.WhereExpressionBuilder<CurriculumCourseRelationTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CurriculumCourseRelation.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => CurriculumCourseRelation.t;
}

class CurriculumCourseRelationRepository {
  const CurriculumCourseRelationRepository._();

  /// Returns a list of [CurriculumCourseRelation]s matching the given query parameters.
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
  Future<List<CurriculumCourseRelation>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumCourseRelationTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumCourseRelationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumCourseRelationTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CurriculumCourseRelation>(
      where: where?.call(CurriculumCourseRelation.t),
      orderBy: orderBy?.call(CurriculumCourseRelation.t),
      orderByList: orderByList?.call(CurriculumCourseRelation.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [CurriculumCourseRelation] matching the given query parameters.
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
  Future<CurriculumCourseRelation?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumCourseRelationTable>? where,
    int? offset,
    _i1.OrderByBuilder<CurriculumCourseRelationTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<CurriculumCourseRelationTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CurriculumCourseRelation>(
      where: where?.call(CurriculumCourseRelation.t),
      orderBy: orderBy?.call(CurriculumCourseRelation.t),
      orderByList: orderByList?.call(CurriculumCourseRelation.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CurriculumCourseRelation] by its [id] or null if no such row exists.
  Future<CurriculumCourseRelation?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CurriculumCourseRelation>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CurriculumCourseRelation]s in the list and returns the inserted rows.
  ///
  /// The returned [CurriculumCourseRelation]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<CurriculumCourseRelation>> insert(
    _i1.DatabaseSession session,
    List<CurriculumCourseRelation> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<CurriculumCourseRelation>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [CurriculumCourseRelation] and returns the inserted row.
  ///
  /// The returned [CurriculumCourseRelation] will have its `id` field set.
  Future<CurriculumCourseRelation> insertRow(
    _i1.DatabaseSession session,
    CurriculumCourseRelation row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<CurriculumCourseRelation>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumCourseRelation]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<CurriculumCourseRelation>> update(
    _i1.DatabaseSession session,
    List<CurriculumCourseRelation> rows, {
    _i1.ColumnSelections<CurriculumCourseRelationTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<CurriculumCourseRelation>(
      rows,
      columns: columns?.call(CurriculumCourseRelation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumCourseRelation]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CurriculumCourseRelation> updateRow(
    _i1.DatabaseSession session,
    CurriculumCourseRelation row, {
    _i1.ColumnSelections<CurriculumCourseRelationTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<CurriculumCourseRelation>(
      row,
      columns: columns?.call(CurriculumCourseRelation.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CurriculumCourseRelation] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CurriculumCourseRelation?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<CurriculumCourseRelationUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<CurriculumCourseRelation>(
      id,
      columnValues: columnValues(CurriculumCourseRelation.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CurriculumCourseRelation]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<CurriculumCourseRelation>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<CurriculumCourseRelationUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<CurriculumCourseRelationTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<CurriculumCourseRelationTable>? orderBy,
    _i1.OrderByListBuilder<CurriculumCourseRelationTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<CurriculumCourseRelation>(
      columnValues: columnValues(CurriculumCourseRelation.t.updateTable),
      where: where(CurriculumCourseRelation.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CurriculumCourseRelation.t),
      orderByList: orderByList?.call(CurriculumCourseRelation.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [CurriculumCourseRelation]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<CurriculumCourseRelation>> delete(
    _i1.DatabaseSession session,
    List<CurriculumCourseRelation> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<CurriculumCourseRelation>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [CurriculumCourseRelation].
  Future<CurriculumCourseRelation> deleteRow(
    _i1.DatabaseSession session,
    CurriculumCourseRelation row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CurriculumCourseRelation>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<CurriculumCourseRelation>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumCourseRelationTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<CurriculumCourseRelation>(
      where: where(CurriculumCourseRelation.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<CurriculumCourseRelationTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<CurriculumCourseRelation>(
      where: where?.call(CurriculumCourseRelation.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CurriculumCourseRelation] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<CurriculumCourseRelationTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CurriculumCourseRelation>(
      where: where(CurriculumCourseRelation.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

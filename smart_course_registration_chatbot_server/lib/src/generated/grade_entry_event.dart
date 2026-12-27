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

/// Lich su nhap diem cua lop hoc phan (dat han, gia han, tai diem, mo lai)
abstract class GradeEntryEvent
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  GradeEntryEvent._({
    this.id,
    required this.sectionId,
    required this.actorUserAccountId,
    required this.action,
    required this.createdAt,
    this.details,
  });

  factory GradeEntryEvent({
    int? id,
    required int sectionId,
    required int actorUserAccountId,
    required String action,
    required DateTime createdAt,
    String? details,
  }) = _GradeEntryEventImpl;

  factory GradeEntryEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return GradeEntryEvent(
      id: jsonSerialization['id'] as int?,
      sectionId: jsonSerialization['sectionId'] as int,
      actorUserAccountId: jsonSerialization['actorUserAccountId'] as int,
      action: jsonSerialization['action'] as String,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      details: jsonSerialization['details'] as String?,
    );
  }

  static final t = GradeEntryEventTable();

  static const db = GradeEntryEventRepository._();

  @override
  int? id;

  int sectionId;

  int actorUserAccountId;

  /// WINDOW_SET, EXTENSION_ACTIVATED, GRADES_UPLOADED, GRADES_SAVED, GRADES_LOCKED,
  /// REOPEN_APPROVED, REOPEN_DENIED
  String action;

  DateTime createdAt;

  String? details;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [GradeEntryEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GradeEntryEvent copyWith({
    int? id,
    int? sectionId,
    int? actorUserAccountId,
    String? action,
    DateTime? createdAt,
    String? details,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GradeEntryEvent',
      if (id != null) 'id': id,
      'sectionId': sectionId,
      'actorUserAccountId': actorUserAccountId,
      'action': action,
      'createdAt': createdAt.toJson(),
      if (details != null) 'details': details,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static GradeEntryEventInclude include() {
    return GradeEntryEventInclude._();
  }

  static GradeEntryEventIncludeList includeList({
    _i1.WhereExpressionBuilder<GradeEntryEventTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GradeEntryEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GradeEntryEventTable>? orderByList,
    GradeEntryEventInclude? include,
  }) {
    return GradeEntryEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GradeEntryEvent.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(GradeEntryEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GradeEntryEventImpl extends GradeEntryEvent {
  _GradeEntryEventImpl({
    int? id,
    required int sectionId,
    required int actorUserAccountId,
    required String action,
    required DateTime createdAt,
    String? details,
  }) : super._(
         id: id,
         sectionId: sectionId,
         actorUserAccountId: actorUserAccountId,
         action: action,
         createdAt: createdAt,
         details: details,
       );

  /// Returns a shallow copy of this [GradeEntryEvent]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GradeEntryEvent copyWith({
    Object? id = _Undefined,
    int? sectionId,
    int? actorUserAccountId,
    String? action,
    DateTime? createdAt,
    Object? details = _Undefined,
  }) {
    return GradeEntryEvent(
      id: id is int? ? id : this.id,
      sectionId: sectionId ?? this.sectionId,
      actorUserAccountId: actorUserAccountId ?? this.actorUserAccountId,
      action: action ?? this.action,
      createdAt: createdAt ?? this.createdAt,
      details: details is String? ? details : this.details,
    );
  }
}

class GradeEntryEventUpdateTable extends _i1.UpdateTable<GradeEntryEventTable> {
  GradeEntryEventUpdateTable(super.table);

  _i1.ColumnValue<int, int> sectionId(int value) => _i1.ColumnValue(
    table.sectionId,
    value,
  );

  _i1.ColumnValue<int, int> actorUserAccountId(int value) => _i1.ColumnValue(
    table.actorUserAccountId,
    value,
  );

  _i1.ColumnValue<String, String> action(String value) => _i1.ColumnValue(
    table.action,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<String, String> details(String? value) => _i1.ColumnValue(
    table.details,
    value,
  );
}

class GradeEntryEventTable extends _i1.Table<int?> {
  GradeEntryEventTable({super.tableRelation})
    : super(tableName: 'app_grade_entry_event') {
    updateTable = GradeEntryEventUpdateTable(this);
    sectionId = _i1.ColumnInt(
      'sectionId',
      this,
    );
    actorUserAccountId = _i1.ColumnInt(
      'actorUserAccountId',
      this,
    );
    action = _i1.ColumnString(
      'action',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
    );
    details = _i1.ColumnString(
      'details',
      this,
    );
  }

  late final GradeEntryEventUpdateTable updateTable;

  late final _i1.ColumnInt sectionId;

  late final _i1.ColumnInt actorUserAccountId;

  /// WINDOW_SET, EXTENSION_ACTIVATED, GRADES_UPLOADED, GRADES_SAVED, GRADES_LOCKED,
  /// REOPEN_APPROVED, REOPEN_DENIED
  late final _i1.ColumnString action;

  late final _i1.ColumnDateTime createdAt;

  late final _i1.ColumnString details;

  @override
  List<_i1.Column> get columns => [
    id,
    sectionId,
    actorUserAccountId,
    action,
    createdAt,
    details,
  ];
}

class GradeEntryEventInclude extends _i1.IncludeObject {
  GradeEntryEventInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => GradeEntryEvent.t;
}

class GradeEntryEventIncludeList extends _i1.IncludeList {
  GradeEntryEventIncludeList._({
    _i1.WhereExpressionBuilder<GradeEntryEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GradeEntryEvent.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => GradeEntryEvent.t;
}

class GradeEntryEventRepository {
  const GradeEntryEventRepository._();

  /// Returns a list of [GradeEntryEvent]s matching the given query parameters.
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
  Future<List<GradeEntryEvent>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GradeEntryEventTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GradeEntryEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GradeEntryEventTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GradeEntryEvent>(
      where: where?.call(GradeEntryEvent.t),
      orderBy: orderBy?.call(GradeEntryEvent.t),
      orderByList: orderByList?.call(GradeEntryEvent.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [GradeEntryEvent] matching the given query parameters.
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
  Future<GradeEntryEvent?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GradeEntryEventTable>? where,
    int? offset,
    _i1.OrderByBuilder<GradeEntryEventTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<GradeEntryEventTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GradeEntryEvent>(
      where: where?.call(GradeEntryEvent.t),
      orderBy: orderBy?.call(GradeEntryEvent.t),
      orderByList: orderByList?.call(GradeEntryEvent.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GradeEntryEvent] by its [id] or null if no such row exists.
  Future<GradeEntryEvent?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GradeEntryEvent>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GradeEntryEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [GradeEntryEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<GradeEntryEvent>> insert(
    _i1.DatabaseSession session,
    List<GradeEntryEvent> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<GradeEntryEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [GradeEntryEvent] and returns the inserted row.
  ///
  /// The returned [GradeEntryEvent] will have its `id` field set.
  Future<GradeEntryEvent> insertRow(
    _i1.DatabaseSession session,
    GradeEntryEvent row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<GradeEntryEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [GradeEntryEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<GradeEntryEvent>> update(
    _i1.DatabaseSession session,
    List<GradeEntryEvent> rows, {
    _i1.ColumnSelections<GradeEntryEventTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<GradeEntryEvent>(
      rows,
      columns: columns?.call(GradeEntryEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GradeEntryEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GradeEntryEvent> updateRow(
    _i1.DatabaseSession session,
    GradeEntryEvent row, {
    _i1.ColumnSelections<GradeEntryEventTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<GradeEntryEvent>(
      row,
      columns: columns?.call(GradeEntryEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GradeEntryEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GradeEntryEvent?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<GradeEntryEventUpdateTable>
    columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<GradeEntryEvent>(
      id,
      columnValues: columnValues(GradeEntryEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GradeEntryEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<GradeEntryEvent>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<GradeEntryEventUpdateTable>
    columnValues,
    required _i1.WhereExpressionBuilder<GradeEntryEventTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<GradeEntryEventTable>? orderBy,
    _i1.OrderByListBuilder<GradeEntryEventTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<GradeEntryEvent>(
      columnValues: columnValues(GradeEntryEvent.t.updateTable),
      where: where(GradeEntryEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GradeEntryEvent.t),
      orderByList: orderByList?.call(GradeEntryEvent.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [GradeEntryEvent]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<GradeEntryEvent>> delete(
    _i1.DatabaseSession session,
    List<GradeEntryEvent> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<GradeEntryEvent>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [GradeEntryEvent].
  Future<GradeEntryEvent> deleteRow(
    _i1.DatabaseSession session,
    GradeEntryEvent row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GradeEntryEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<GradeEntryEvent>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GradeEntryEventTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<GradeEntryEvent>(
      where: where(GradeEntryEvent.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<GradeEntryEventTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<GradeEntryEvent>(
      where: where?.call(GradeEntryEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GradeEntryEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<GradeEntryEventTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GradeEntryEvent>(
      where: where(GradeEntryEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

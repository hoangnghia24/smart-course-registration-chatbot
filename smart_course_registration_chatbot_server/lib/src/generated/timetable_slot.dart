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

abstract class TimetableSlot
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  TimetableSlot._({
    this.id,
    required this.courseSectionId,
    required this.dayOfWeek,
    required this.startPeriod,
    required this.endPeriod,
    required this.room,
  });

  factory TimetableSlot({
    int? id,
    required int courseSectionId,
    required int dayOfWeek,
    required int startPeriod,
    required int endPeriod,
    required String room,
  }) = _TimetableSlotImpl;

  factory TimetableSlot.fromJson(Map<String, dynamic> jsonSerialization) {
    return TimetableSlot(
      id: jsonSerialization['id'] as int?,
      courseSectionId: jsonSerialization['courseSectionId'] as int,
      dayOfWeek: jsonSerialization['dayOfWeek'] as int,
      startPeriod: jsonSerialization['startPeriod'] as int,
      endPeriod: jsonSerialization['endPeriod'] as int,
      room: jsonSerialization['room'] as String,
    );
  }

  static final t = TimetableSlotTable();

  static const db = TimetableSlotRepository._();

  @override
  int? id;

  int courseSectionId;

  int dayOfWeek;

  int startPeriod;

  int endPeriod;

  String room;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [TimetableSlot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TimetableSlot copyWith({
    int? id,
    int? courseSectionId,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    String? room,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TimetableSlot',
      if (id != null) 'id': id,
      'courseSectionId': courseSectionId,
      'dayOfWeek': dayOfWeek,
      'startPeriod': startPeriod,
      'endPeriod': endPeriod,
      'room': room,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TimetableSlot',
      if (id != null) 'id': id,
      'courseSectionId': courseSectionId,
      'dayOfWeek': dayOfWeek,
      'startPeriod': startPeriod,
      'endPeriod': endPeriod,
      'room': room,
    };
  }

  static TimetableSlotInclude include() {
    return TimetableSlotInclude._();
  }

  static TimetableSlotIncludeList includeList({
    _i1.WhereExpressionBuilder<TimetableSlotTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TimetableSlotTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TimetableSlotTable>? orderByList,
    TimetableSlotInclude? include,
  }) {
    return TimetableSlotIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TimetableSlot.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(TimetableSlot.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _TimetableSlotImpl extends TimetableSlot {
  _TimetableSlotImpl({
    int? id,
    required int courseSectionId,
    required int dayOfWeek,
    required int startPeriod,
    required int endPeriod,
    required String room,
  }) : super._(
         id: id,
         courseSectionId: courseSectionId,
         dayOfWeek: dayOfWeek,
         startPeriod: startPeriod,
         endPeriod: endPeriod,
         room: room,
       );

  /// Returns a shallow copy of this [TimetableSlot]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TimetableSlot copyWith({
    Object? id = _Undefined,
    int? courseSectionId,
    int? dayOfWeek,
    int? startPeriod,
    int? endPeriod,
    String? room,
  }) {
    return TimetableSlot(
      id: id is int? ? id : this.id,
      courseSectionId: courseSectionId ?? this.courseSectionId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startPeriod: startPeriod ?? this.startPeriod,
      endPeriod: endPeriod ?? this.endPeriod,
      room: room ?? this.room,
    );
  }
}

class TimetableSlotUpdateTable extends _i1.UpdateTable<TimetableSlotTable> {
  TimetableSlotUpdateTable(super.table);

  _i1.ColumnValue<int, int> courseSectionId(int value) => _i1.ColumnValue(
    table.courseSectionId,
    value,
  );

  _i1.ColumnValue<int, int> dayOfWeek(int value) => _i1.ColumnValue(
    table.dayOfWeek,
    value,
  );

  _i1.ColumnValue<int, int> startPeriod(int value) => _i1.ColumnValue(
    table.startPeriod,
    value,
  );

  _i1.ColumnValue<int, int> endPeriod(int value) => _i1.ColumnValue(
    table.endPeriod,
    value,
  );

  _i1.ColumnValue<String, String> room(String value) => _i1.ColumnValue(
    table.room,
    value,
  );
}

class TimetableSlotTable extends _i1.Table<int?> {
  TimetableSlotTable({super.tableRelation})
    : super(tableName: 'app_timetable_slot') {
    updateTable = TimetableSlotUpdateTable(this);
    courseSectionId = _i1.ColumnInt(
      'courseSectionId',
      this,
    );
    dayOfWeek = _i1.ColumnInt(
      'dayOfWeek',
      this,
    );
    startPeriod = _i1.ColumnInt(
      'startPeriod',
      this,
    );
    endPeriod = _i1.ColumnInt(
      'endPeriod',
      this,
    );
    room = _i1.ColumnString(
      'room',
      this,
    );
  }

  late final TimetableSlotUpdateTable updateTable;

  late final _i1.ColumnInt courseSectionId;

  late final _i1.ColumnInt dayOfWeek;

  late final _i1.ColumnInt startPeriod;

  late final _i1.ColumnInt endPeriod;

  late final _i1.ColumnString room;

  @override
  List<_i1.Column> get columns => [
    id,
    courseSectionId,
    dayOfWeek,
    startPeriod,
    endPeriod,
    room,
  ];
}

class TimetableSlotInclude extends _i1.IncludeObject {
  TimetableSlotInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => TimetableSlot.t;
}

class TimetableSlotIncludeList extends _i1.IncludeList {
  TimetableSlotIncludeList._({
    _i1.WhereExpressionBuilder<TimetableSlotTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(TimetableSlot.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => TimetableSlot.t;
}

class TimetableSlotRepository {
  const TimetableSlotRepository._();

  /// Returns a list of [TimetableSlot]s matching the given query parameters.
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
  Future<List<TimetableSlot>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TimetableSlotTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TimetableSlotTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TimetableSlotTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<TimetableSlot>(
      where: where?.call(TimetableSlot.t),
      orderBy: orderBy?.call(TimetableSlot.t),
      orderByList: orderByList?.call(TimetableSlot.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [TimetableSlot] matching the given query parameters.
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
  Future<TimetableSlot?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TimetableSlotTable>? where,
    int? offset,
    _i1.OrderByBuilder<TimetableSlotTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<TimetableSlotTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<TimetableSlot>(
      where: where?.call(TimetableSlot.t),
      orderBy: orderBy?.call(TimetableSlot.t),
      orderByList: orderByList?.call(TimetableSlot.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [TimetableSlot] by its [id] or null if no such row exists.
  Future<TimetableSlot?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<TimetableSlot>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [TimetableSlot]s in the list and returns the inserted rows.
  ///
  /// The returned [TimetableSlot]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<TimetableSlot>> insert(
    _i1.DatabaseSession session,
    List<TimetableSlot> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<TimetableSlot>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [TimetableSlot] and returns the inserted row.
  ///
  /// The returned [TimetableSlot] will have its `id` field set.
  Future<TimetableSlot> insertRow(
    _i1.DatabaseSession session,
    TimetableSlot row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<TimetableSlot>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [TimetableSlot]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<TimetableSlot>> update(
    _i1.DatabaseSession session,
    List<TimetableSlot> rows, {
    _i1.ColumnSelections<TimetableSlotTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<TimetableSlot>(
      rows,
      columns: columns?.call(TimetableSlot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TimetableSlot]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<TimetableSlot> updateRow(
    _i1.DatabaseSession session,
    TimetableSlot row, {
    _i1.ColumnSelections<TimetableSlotTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<TimetableSlot>(
      row,
      columns: columns?.call(TimetableSlot.t),
      transaction: transaction,
    );
  }

  /// Updates a single [TimetableSlot] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<TimetableSlot?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<TimetableSlotUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<TimetableSlot>(
      id,
      columnValues: columnValues(TimetableSlot.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [TimetableSlot]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<TimetableSlot>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<TimetableSlotUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<TimetableSlotTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<TimetableSlotTable>? orderBy,
    _i1.OrderByListBuilder<TimetableSlotTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<TimetableSlot>(
      columnValues: columnValues(TimetableSlot.t.updateTable),
      where: where(TimetableSlot.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(TimetableSlot.t),
      orderByList: orderByList?.call(TimetableSlot.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [TimetableSlot]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<TimetableSlot>> delete(
    _i1.DatabaseSession session,
    List<TimetableSlot> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<TimetableSlot>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [TimetableSlot].
  Future<TimetableSlot> deleteRow(
    _i1.DatabaseSession session,
    TimetableSlot row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<TimetableSlot>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<TimetableSlot>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<TimetableSlotTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<TimetableSlot>(
      where: where(TimetableSlot.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<TimetableSlotTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<TimetableSlot>(
      where: where?.call(TimetableSlot.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [TimetableSlot] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<TimetableSlotTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<TimetableSlot>(
      where: where(TimetableSlot.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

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

abstract class AcademicTerm
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  AcademicTerm._({
    this.id,
    required this.academicYear,
    required this.termName,
    required this.status,
    required this.maxCreditsPerTerm,
    required this.startAt,
    required this.endAt,
    this.phase1StartAt,
    this.phase1EndAt,
    this.phase2StartAt,
    this.phase2EndAt,
    this.round1SeniorStartAt,
    this.round1JuniorStartAt,
    this.round1EndAt,
    this.round2SeniorStartAt,
    this.round2JuniorStartAt,
    this.round2EndAt,
    this.autoAssignmentConfirmedAt,
  });

  factory AcademicTerm({
    int? id,
    required String academicYear,
    required String termName,
    required String status,
    required double maxCreditsPerTerm,
    required DateTime startAt,
    required DateTime endAt,
    DateTime? phase1StartAt,
    DateTime? phase1EndAt,
    DateTime? phase2StartAt,
    DateTime? phase2EndAt,
    DateTime? round1SeniorStartAt,
    DateTime? round1JuniorStartAt,
    DateTime? round1EndAt,
    DateTime? round2SeniorStartAt,
    DateTime? round2JuniorStartAt,
    DateTime? round2EndAt,
    DateTime? autoAssignmentConfirmedAt,
  }) = _AcademicTermImpl;

  factory AcademicTerm.fromJson(Map<String, dynamic> jsonSerialization) {
    return AcademicTerm(
      id: jsonSerialization['id'] as int?,
      academicYear: jsonSerialization['academicYear'] as String,
      termName: jsonSerialization['termName'] as String,
      status: jsonSerialization['status'] as String,
      maxCreditsPerTerm: (jsonSerialization['maxCreditsPerTerm'] as num)
          .toDouble(),
      startAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['startAt']),
      endAt: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endAt']),
      phase1StartAt: jsonSerialization['phase1StartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase1StartAt'],
            ),
      phase1EndAt: jsonSerialization['phase1EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase1EndAt'],
            ),
      phase2StartAt: jsonSerialization['phase2StartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase2StartAt'],
            ),
      phase2EndAt: jsonSerialization['phase2EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['phase2EndAt'],
            ),
      round1SeniorStartAt: jsonSerialization['round1SeniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round1SeniorStartAt'],
            ),
      round1JuniorStartAt: jsonSerialization['round1JuniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round1JuniorStartAt'],
            ),
      round1EndAt: jsonSerialization['round1EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round1EndAt'],
            ),
      round2SeniorStartAt: jsonSerialization['round2SeniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round2SeniorStartAt'],
            ),
      round2JuniorStartAt: jsonSerialization['round2JuniorStartAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round2JuniorStartAt'],
            ),
      round2EndAt: jsonSerialization['round2EndAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['round2EndAt'],
            ),
      autoAssignmentConfirmedAt:
          jsonSerialization['autoAssignmentConfirmedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['autoAssignmentConfirmedAt'],
            ),
    );
  }

  static final t = AcademicTermTable();

  static const db = AcademicTermRepository._();

  @override
  int? id;

  String academicYear;

  String termName;

  String status;

  double maxCreditsPerTerm;

  /// thời gian bắt đầu và kết thúc học kỳ
  DateTime startAt;

  DateTime endAt;

  DateTime? phase1StartAt;

  DateTime? phase1EndAt;

  DateTime? phase2StartAt;

  DateTime? phase2EndAt;

  DateTime? round1SeniorStartAt;

  DateTime? round1JuniorStartAt;

  DateTime? round1EndAt;

  DateTime? round2SeniorStartAt;

  DateTime? round2JuniorStartAt;

  DateTime? round2EndAt;

  DateTime? autoAssignmentConfirmedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [AcademicTerm]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AcademicTerm copyWith({
    int? id,
    String? academicYear,
    String? termName,
    String? status,
    double? maxCreditsPerTerm,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? phase1StartAt,
    DateTime? phase1EndAt,
    DateTime? phase2StartAt,
    DateTime? phase2EndAt,
    DateTime? round1SeniorStartAt,
    DateTime? round1JuniorStartAt,
    DateTime? round1EndAt,
    DateTime? round2SeniorStartAt,
    DateTime? round2JuniorStartAt,
    DateTime? round2EndAt,
    DateTime? autoAssignmentConfirmedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AcademicTerm',
      if (id != null) 'id': id,
      'academicYear': academicYear,
      'termName': termName,
      'status': status,
      'maxCreditsPerTerm': maxCreditsPerTerm,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      if (phase1StartAt != null) 'phase1StartAt': phase1StartAt?.toJson(),
      if (phase1EndAt != null) 'phase1EndAt': phase1EndAt?.toJson(),
      if (phase2StartAt != null) 'phase2StartAt': phase2StartAt?.toJson(),
      if (phase2EndAt != null) 'phase2EndAt': phase2EndAt?.toJson(),
      if (round1SeniorStartAt != null)
        'round1SeniorStartAt': round1SeniorStartAt?.toJson(),
      if (round1JuniorStartAt != null)
        'round1JuniorStartAt': round1JuniorStartAt?.toJson(),
      if (round1EndAt != null) 'round1EndAt': round1EndAt?.toJson(),
      if (round2SeniorStartAt != null)
        'round2SeniorStartAt': round2SeniorStartAt?.toJson(),
      if (round2JuniorStartAt != null)
        'round2JuniorStartAt': round2JuniorStartAt?.toJson(),
      if (round2EndAt != null) 'round2EndAt': round2EndAt?.toJson(),
      if (autoAssignmentConfirmedAt != null)
        'autoAssignmentConfirmedAt': autoAssignmentConfirmedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AcademicTerm',
      if (id != null) 'id': id,
      'academicYear': academicYear,
      'termName': termName,
      'status': status,
      'maxCreditsPerTerm': maxCreditsPerTerm,
      'startAt': startAt.toJson(),
      'endAt': endAt.toJson(),
      if (phase1StartAt != null) 'phase1StartAt': phase1StartAt?.toJson(),
      if (phase1EndAt != null) 'phase1EndAt': phase1EndAt?.toJson(),
      if (phase2StartAt != null) 'phase2StartAt': phase2StartAt?.toJson(),
      if (phase2EndAt != null) 'phase2EndAt': phase2EndAt?.toJson(),
      if (round1SeniorStartAt != null)
        'round1SeniorStartAt': round1SeniorStartAt?.toJson(),
      if (round1JuniorStartAt != null)
        'round1JuniorStartAt': round1JuniorStartAt?.toJson(),
      if (round1EndAt != null) 'round1EndAt': round1EndAt?.toJson(),
      if (round2SeniorStartAt != null)
        'round2SeniorStartAt': round2SeniorStartAt?.toJson(),
      if (round2JuniorStartAt != null)
        'round2JuniorStartAt': round2JuniorStartAt?.toJson(),
      if (round2EndAt != null) 'round2EndAt': round2EndAt?.toJson(),
      if (autoAssignmentConfirmedAt != null)
        'autoAssignmentConfirmedAt': autoAssignmentConfirmedAt?.toJson(),
    };
  }

  static AcademicTermInclude include() {
    return AcademicTermInclude._();
  }

  static AcademicTermIncludeList includeList({
    _i1.WhereExpressionBuilder<AcademicTermTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AcademicTermTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AcademicTermTable>? orderByList,
    AcademicTermInclude? include,
  }) {
    return AcademicTermIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AcademicTerm.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(AcademicTerm.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AcademicTermImpl extends AcademicTerm {
  _AcademicTermImpl({
    int? id,
    required String academicYear,
    required String termName,
    required String status,
    required double maxCreditsPerTerm,
    required DateTime startAt,
    required DateTime endAt,
    DateTime? phase1StartAt,
    DateTime? phase1EndAt,
    DateTime? phase2StartAt,
    DateTime? phase2EndAt,
    DateTime? round1SeniorStartAt,
    DateTime? round1JuniorStartAt,
    DateTime? round1EndAt,
    DateTime? round2SeniorStartAt,
    DateTime? round2JuniorStartAt,
    DateTime? round2EndAt,
    DateTime? autoAssignmentConfirmedAt,
  }) : super._(
         id: id,
         academicYear: academicYear,
         termName: termName,
         status: status,
         maxCreditsPerTerm: maxCreditsPerTerm,
         startAt: startAt,
         endAt: endAt,
         phase1StartAt: phase1StartAt,
         phase1EndAt: phase1EndAt,
         phase2StartAt: phase2StartAt,
         phase2EndAt: phase2EndAt,
         round1SeniorStartAt: round1SeniorStartAt,
         round1JuniorStartAt: round1JuniorStartAt,
         round1EndAt: round1EndAt,
         round2SeniorStartAt: round2SeniorStartAt,
         round2JuniorStartAt: round2JuniorStartAt,
         round2EndAt: round2EndAt,
         autoAssignmentConfirmedAt: autoAssignmentConfirmedAt,
       );

  /// Returns a shallow copy of this [AcademicTerm]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AcademicTerm copyWith({
    Object? id = _Undefined,
    String? academicYear,
    String? termName,
    String? status,
    double? maxCreditsPerTerm,
    DateTime? startAt,
    DateTime? endAt,
    Object? phase1StartAt = _Undefined,
    Object? phase1EndAt = _Undefined,
    Object? phase2StartAt = _Undefined,
    Object? phase2EndAt = _Undefined,
    Object? round1SeniorStartAt = _Undefined,
    Object? round1JuniorStartAt = _Undefined,
    Object? round1EndAt = _Undefined,
    Object? round2SeniorStartAt = _Undefined,
    Object? round2JuniorStartAt = _Undefined,
    Object? round2EndAt = _Undefined,
    Object? autoAssignmentConfirmedAt = _Undefined,
  }) {
    return AcademicTerm(
      id: id is int? ? id : this.id,
      academicYear: academicYear ?? this.academicYear,
      termName: termName ?? this.termName,
      status: status ?? this.status,
      maxCreditsPerTerm: maxCreditsPerTerm ?? this.maxCreditsPerTerm,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      phase1StartAt: phase1StartAt is DateTime?
          ? phase1StartAt
          : this.phase1StartAt,
      phase1EndAt: phase1EndAt is DateTime? ? phase1EndAt : this.phase1EndAt,
      phase2StartAt: phase2StartAt is DateTime?
          ? phase2StartAt
          : this.phase2StartAt,
      phase2EndAt: phase2EndAt is DateTime? ? phase2EndAt : this.phase2EndAt,
      round1SeniorStartAt: round1SeniorStartAt is DateTime?
          ? round1SeniorStartAt
          : this.round1SeniorStartAt,
      round1JuniorStartAt: round1JuniorStartAt is DateTime?
          ? round1JuniorStartAt
          : this.round1JuniorStartAt,
      round1EndAt: round1EndAt is DateTime? ? round1EndAt : this.round1EndAt,
      round2SeniorStartAt: round2SeniorStartAt is DateTime?
          ? round2SeniorStartAt
          : this.round2SeniorStartAt,
      round2JuniorStartAt: round2JuniorStartAt is DateTime?
          ? round2JuniorStartAt
          : this.round2JuniorStartAt,
      round2EndAt: round2EndAt is DateTime? ? round2EndAt : this.round2EndAt,
      autoAssignmentConfirmedAt: autoAssignmentConfirmedAt is DateTime?
          ? autoAssignmentConfirmedAt
          : this.autoAssignmentConfirmedAt,
    );
  }
}

class AcademicTermUpdateTable extends _i1.UpdateTable<AcademicTermTable> {
  AcademicTermUpdateTable(super.table);

  _i1.ColumnValue<String, String> academicYear(String value) => _i1.ColumnValue(
    table.academicYear,
    value,
  );

  _i1.ColumnValue<String, String> termName(String value) => _i1.ColumnValue(
    table.termName,
    value,
  );

  _i1.ColumnValue<String, String> status(String value) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<double, double> maxCreditsPerTerm(double value) =>
      _i1.ColumnValue(
        table.maxCreditsPerTerm,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> startAt(DateTime value) =>
      _i1.ColumnValue(
        table.startAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> endAt(DateTime value) => _i1.ColumnValue(
    table.endAt,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> phase1StartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.phase1StartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> phase1EndAt(DateTime? value) =>
      _i1.ColumnValue(
        table.phase1EndAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> phase2StartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.phase2StartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> phase2EndAt(DateTime? value) =>
      _i1.ColumnValue(
        table.phase2EndAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> round1SeniorStartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.round1SeniorStartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> round1JuniorStartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.round1JuniorStartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> round1EndAt(DateTime? value) =>
      _i1.ColumnValue(
        table.round1EndAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> round2SeniorStartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.round2SeniorStartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> round2JuniorStartAt(DateTime? value) =>
      _i1.ColumnValue(
        table.round2JuniorStartAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> round2EndAt(DateTime? value) =>
      _i1.ColumnValue(
        table.round2EndAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> autoAssignmentConfirmedAt(
    DateTime? value,
  ) => _i1.ColumnValue(
    table.autoAssignmentConfirmedAt,
    value,
  );
}

class AcademicTermTable extends _i1.Table<int?> {
  AcademicTermTable({super.tableRelation})
    : super(tableName: 'app_academic_term') {
    updateTable = AcademicTermUpdateTable(this);
    academicYear = _i1.ColumnString(
      'academicYear',
      this,
    );
    termName = _i1.ColumnString(
      'termName',
      this,
    );
    status = _i1.ColumnString(
      'status',
      this,
    );
    maxCreditsPerTerm = _i1.ColumnDouble(
      'maxCreditsPerTerm',
      this,
    );
    startAt = _i1.ColumnDateTime(
      'startAt',
      this,
    );
    endAt = _i1.ColumnDateTime(
      'endAt',
      this,
    );
    phase1StartAt = _i1.ColumnDateTime(
      'phase1StartAt',
      this,
    );
    phase1EndAt = _i1.ColumnDateTime(
      'phase1EndAt',
      this,
    );
    phase2StartAt = _i1.ColumnDateTime(
      'phase2StartAt',
      this,
    );
    phase2EndAt = _i1.ColumnDateTime(
      'phase2EndAt',
      this,
    );
    round1SeniorStartAt = _i1.ColumnDateTime(
      'round1SeniorStartAt',
      this,
    );
    round1JuniorStartAt = _i1.ColumnDateTime(
      'round1JuniorStartAt',
      this,
    );
    round1EndAt = _i1.ColumnDateTime(
      'round1EndAt',
      this,
    );
    round2SeniorStartAt = _i1.ColumnDateTime(
      'round2SeniorStartAt',
      this,
    );
    round2JuniorStartAt = _i1.ColumnDateTime(
      'round2JuniorStartAt',
      this,
    );
    round2EndAt = _i1.ColumnDateTime(
      'round2EndAt',
      this,
    );
    autoAssignmentConfirmedAt = _i1.ColumnDateTime(
      'autoAssignmentConfirmedAt',
      this,
    );
  }

  late final AcademicTermUpdateTable updateTable;

  late final _i1.ColumnString academicYear;

  late final _i1.ColumnString termName;

  late final _i1.ColumnString status;

  late final _i1.ColumnDouble maxCreditsPerTerm;

  /// thời gian bắt đầu và kết thúc học kỳ
  late final _i1.ColumnDateTime startAt;

  late final _i1.ColumnDateTime endAt;

  late final _i1.ColumnDateTime phase1StartAt;

  late final _i1.ColumnDateTime phase1EndAt;

  late final _i1.ColumnDateTime phase2StartAt;

  late final _i1.ColumnDateTime phase2EndAt;

  late final _i1.ColumnDateTime round1SeniorStartAt;

  late final _i1.ColumnDateTime round1JuniorStartAt;

  late final _i1.ColumnDateTime round1EndAt;

  late final _i1.ColumnDateTime round2SeniorStartAt;

  late final _i1.ColumnDateTime round2JuniorStartAt;

  late final _i1.ColumnDateTime round2EndAt;

  late final _i1.ColumnDateTime autoAssignmentConfirmedAt;

  @override
  List<_i1.Column> get columns => [
    id,
    academicYear,
    termName,
    status,
    maxCreditsPerTerm,
    startAt,
    endAt,
    phase1StartAt,
    phase1EndAt,
    phase2StartAt,
    phase2EndAt,
    round1SeniorStartAt,
    round1JuniorStartAt,
    round1EndAt,
    round2SeniorStartAt,
    round2JuniorStartAt,
    round2EndAt,
    autoAssignmentConfirmedAt,
  ];
}

class AcademicTermInclude extends _i1.IncludeObject {
  AcademicTermInclude._();

  @override
  Map<String, _i1.Include?> get includes => {};

  @override
  _i1.Table<int?> get table => AcademicTerm.t;
}

class AcademicTermIncludeList extends _i1.IncludeList {
  AcademicTermIncludeList._({
    _i1.WhereExpressionBuilder<AcademicTermTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(AcademicTerm.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => AcademicTerm.t;
}

class AcademicTermRepository {
  const AcademicTermRepository._();

  /// Returns a list of [AcademicTerm]s matching the given query parameters.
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
  Future<List<AcademicTerm>> find(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AcademicTermTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AcademicTermTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AcademicTermTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<AcademicTerm>(
      where: where?.call(AcademicTerm.t),
      orderBy: orderBy?.call(AcademicTerm.t),
      orderByList: orderByList?.call(AcademicTerm.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Returns the first matching [AcademicTerm] matching the given query parameters.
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
  Future<AcademicTerm?> findFirstRow(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AcademicTermTable>? where,
    int? offset,
    _i1.OrderByBuilder<AcademicTermTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<AcademicTermTable>? orderByList,
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<AcademicTerm>(
      where: where?.call(AcademicTerm.t),
      orderBy: orderBy?.call(AcademicTerm.t),
      orderByList: orderByList?.call(AcademicTerm.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [AcademicTerm] by its [id] or null if no such row exists.
  Future<AcademicTerm?> findById(
    _i1.DatabaseSession session,
    int id, {
    _i1.Transaction? transaction,
    _i1.LockMode? lockMode,
    _i1.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<AcademicTerm>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [AcademicTerm]s in the list and returns the inserted rows.
  ///
  /// The returned [AcademicTerm]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  Future<List<AcademicTerm>> insert(
    _i1.DatabaseSession session,
    List<AcademicTerm> rows, {
    _i1.Transaction? transaction,
    bool ignoreConflicts = false,
  }) async {
    return session.db.insert<AcademicTerm>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
    );
  }

  /// Inserts a single [AcademicTerm] and returns the inserted row.
  ///
  /// The returned [AcademicTerm] will have its `id` field set.
  Future<AcademicTerm> insertRow(
    _i1.DatabaseSession session,
    AcademicTerm row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<AcademicTerm>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [AcademicTerm]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<AcademicTerm>> update(
    _i1.DatabaseSession session,
    List<AcademicTerm> rows, {
    _i1.ColumnSelections<AcademicTermTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<AcademicTerm>(
      rows,
      columns: columns?.call(AcademicTerm.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AcademicTerm]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<AcademicTerm> updateRow(
    _i1.DatabaseSession session,
    AcademicTerm row, {
    _i1.ColumnSelections<AcademicTermTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<AcademicTerm>(
      row,
      columns: columns?.call(AcademicTerm.t),
      transaction: transaction,
    );
  }

  /// Updates a single [AcademicTerm] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<AcademicTerm?> updateById(
    _i1.DatabaseSession session,
    int id, {
    required _i1.ColumnValueListBuilder<AcademicTermUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<AcademicTerm>(
      id,
      columnValues: columnValues(AcademicTerm.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [AcademicTerm]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<AcademicTerm>> updateWhere(
    _i1.DatabaseSession session, {
    required _i1.ColumnValueListBuilder<AcademicTermUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<AcademicTermTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<AcademicTermTable>? orderBy,
    _i1.OrderByListBuilder<AcademicTermTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<AcademicTerm>(
      columnValues: columnValues(AcademicTerm.t.updateTable),
      where: where(AcademicTerm.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(AcademicTerm.t),
      orderByList: orderByList?.call(AcademicTerm.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [AcademicTerm]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<AcademicTerm>> delete(
    _i1.DatabaseSession session,
    List<AcademicTerm> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<AcademicTerm>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [AcademicTerm].
  Future<AcademicTerm> deleteRow(
    _i1.DatabaseSession session,
    AcademicTerm row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<AcademicTerm>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<AcademicTerm>> deleteWhere(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AcademicTermTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<AcademicTerm>(
      where: where(AcademicTerm.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.DatabaseSession session, {
    _i1.WhereExpressionBuilder<AcademicTermTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<AcademicTerm>(
      where: where?.call(AcademicTerm.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [AcademicTerm] rows matching the [where] expression.
  Future<void> lockRows(
    _i1.DatabaseSession session, {
    required _i1.WhereExpressionBuilder<AcademicTermTable> where,
    required _i1.LockMode lockMode,
    required _i1.Transaction transaction,
    _i1.LockBehavior lockBehavior = _i1.LockBehavior.wait,
  }) async {
    return session.db.lockRows<AcademicTerm>(
      where: where(AcademicTerm.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

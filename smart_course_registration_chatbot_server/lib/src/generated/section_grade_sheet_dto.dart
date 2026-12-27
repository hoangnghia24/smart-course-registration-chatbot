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
import 'section_grade_row_dto.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

/// F21 - Bang diem cua mot lop hoc phan (Admin hoac giang vien phu trach).
/// Diem duoc cong bo khi giang vien luu chinh thuc va khoa diem (F19).
/// gradeState: NO_STUDENTS, NOT_ENTERED, DRAFT, PARTIAL, PUBLISHED
abstract class SectionGradeSheetDto
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SectionGradeSheetDto._({
    required this.sectionId,
    required this.sectionCode,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.termId,
    required this.gradeState,
    this.publishedAt,
    bool? hasDraft,
    required this.rows,
  }) : hasDraft = hasDraft ?? false;

  factory SectionGradeSheetDto({
    required int sectionId,
    required String sectionCode,
    required String courseCode,
    required String courseName,
    required int credits,
    required int termId,
    required String gradeState,
    DateTime? publishedAt,
    bool? hasDraft,
    required List<_i2.SectionGradeRowDto> rows,
  }) = _SectionGradeSheetDtoImpl;

  factory SectionGradeSheetDto.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return SectionGradeSheetDto(
      sectionId: jsonSerialization['sectionId'] as int,
      sectionCode: jsonSerialization['sectionCode'] as String,
      courseCode: jsonSerialization['courseCode'] as String,
      courseName: jsonSerialization['courseName'] as String,
      credits: jsonSerialization['credits'] as int,
      termId: jsonSerialization['termId'] as int,
      gradeState: jsonSerialization['gradeState'] as String,
      publishedAt: jsonSerialization['publishedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['publishedAt'],
            ),
      hasDraft: jsonSerialization['hasDraft'] == null
          ? null
          : _i1.BoolJsonExtension.fromJson(jsonSerialization['hasDraft']),
      rows: _i3.Protocol().deserialize<List<_i2.SectionGradeRowDto>>(
        jsonSerialization['rows'],
      ),
    );
  }

  int sectionId;

  String sectionCode;

  String courseCode;

  String courseName;

  int credits;

  int termId;

  String gradeState;

  /// Lan cong bo gan nhat
  DateTime? publishedAt;

  /// Co diem dang luu tam, chua khoa
  bool hasDraft;

  List<_i2.SectionGradeRowDto> rows;

  /// Returns a shallow copy of this [SectionGradeSheetDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SectionGradeSheetDto copyWith({
    int? sectionId,
    String? sectionCode,
    String? courseCode,
    String? courseName,
    int? credits,
    int? termId,
    String? gradeState,
    DateTime? publishedAt,
    bool? hasDraft,
    List<_i2.SectionGradeRowDto>? rows,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SectionGradeSheetDto',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'termId': termId,
      'gradeState': gradeState,
      if (publishedAt != null) 'publishedAt': publishedAt?.toJson(),
      'hasDraft': hasDraft,
      'rows': rows.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SectionGradeSheetDto',
      'sectionId': sectionId,
      'sectionCode': sectionCode,
      'courseCode': courseCode,
      'courseName': courseName,
      'credits': credits,
      'termId': termId,
      'gradeState': gradeState,
      if (publishedAt != null) 'publishedAt': publishedAt?.toJson(),
      'hasDraft': hasDraft,
      'rows': rows.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SectionGradeSheetDtoImpl extends SectionGradeSheetDto {
  _SectionGradeSheetDtoImpl({
    required int sectionId,
    required String sectionCode,
    required String courseCode,
    required String courseName,
    required int credits,
    required int termId,
    required String gradeState,
    DateTime? publishedAt,
    bool? hasDraft,
    required List<_i2.SectionGradeRowDto> rows,
  }) : super._(
         sectionId: sectionId,
         sectionCode: sectionCode,
         courseCode: courseCode,
         courseName: courseName,
         credits: credits,
         termId: termId,
         gradeState: gradeState,
         publishedAt: publishedAt,
         hasDraft: hasDraft,
         rows: rows,
       );

  /// Returns a shallow copy of this [SectionGradeSheetDto]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SectionGradeSheetDto copyWith({
    int? sectionId,
    String? sectionCode,
    String? courseCode,
    String? courseName,
    int? credits,
    int? termId,
    String? gradeState,
    Object? publishedAt = _Undefined,
    bool? hasDraft,
    List<_i2.SectionGradeRowDto>? rows,
  }) {
    return SectionGradeSheetDto(
      sectionId: sectionId ?? this.sectionId,
      sectionCode: sectionCode ?? this.sectionCode,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      credits: credits ?? this.credits,
      termId: termId ?? this.termId,
      gradeState: gradeState ?? this.gradeState,
      publishedAt: publishedAt is DateTime? ? publishedAt : this.publishedAt,
      hasDraft: hasDraft ?? this.hasDraft,
      rows: rows ?? this.rows.map((e0) => e0.copyWith()).toList(),
    );
  }
}

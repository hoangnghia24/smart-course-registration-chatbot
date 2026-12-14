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
import 'study_roadmap_program.dart' as _i2;
import 'study_roadmap_semester.dart' as _i3;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i4;

abstract class StudyRoadmapResponse
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StudyRoadmapResponse._({
    required this.program,
    required this.semesters,
  });

  factory StudyRoadmapResponse({
    required _i2.StudyRoadmapProgram program,
    required List<_i3.StudyRoadmapSemester> semesters,
  }) = _StudyRoadmapResponseImpl;

  factory StudyRoadmapResponse.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return StudyRoadmapResponse(
      program: _i4.Protocol().deserialize<_i2.StudyRoadmapProgram>(
        jsonSerialization['program'],
      ),
      semesters: _i4.Protocol().deserialize<List<_i3.StudyRoadmapSemester>>(
        jsonSerialization['semesters'],
      ),
    );
  }

  _i2.StudyRoadmapProgram program;

  List<_i3.StudyRoadmapSemester> semesters;

  /// Returns a shallow copy of this [StudyRoadmapResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StudyRoadmapResponse copyWith({
    _i2.StudyRoadmapProgram? program,
    List<_i3.StudyRoadmapSemester>? semesters,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StudyRoadmapResponse',
      'program': program.toJson(),
      'semesters': semesters.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StudyRoadmapResponse',
      'program': program.toJsonForProtocol(),
      'semesters': semesters.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _StudyRoadmapResponseImpl extends StudyRoadmapResponse {
  _StudyRoadmapResponseImpl({
    required _i2.StudyRoadmapProgram program,
    required List<_i3.StudyRoadmapSemester> semesters,
  }) : super._(
         program: program,
         semesters: semesters,
       );

  /// Returns a shallow copy of this [StudyRoadmapResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StudyRoadmapResponse copyWith({
    _i2.StudyRoadmapProgram? program,
    List<_i3.StudyRoadmapSemester>? semesters,
  }) {
    return StudyRoadmapResponse(
      program: program ?? this.program.copyWith(),
      semesters:
          semesters ?? this.semesters.map((e0) => e0.copyWith()).toList(),
    );
  }
}

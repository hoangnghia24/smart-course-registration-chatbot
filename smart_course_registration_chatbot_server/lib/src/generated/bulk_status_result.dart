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
import 'bulk_status_skipped.dart' as _i2;
import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart'
    as _i3;

/// Ket qua mo lop hang loat.
abstract class BulkStatusResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  BulkStatusResult._({
    required this.opened,
    required this.skipped,
  });

  factory BulkStatusResult({
    required List<String> opened,
    required List<_i2.BulkStatusSkipped> skipped,
  }) = _BulkStatusResultImpl;

  factory BulkStatusResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return BulkStatusResult(
      opened: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['opened'],
      ),
      skipped: _i3.Protocol().deserialize<List<_i2.BulkStatusSkipped>>(
        jsonSerialization['skipped'],
      ),
    );
  }

  List<String> opened;

  List<_i2.BulkStatusSkipped> skipped;

  /// Returns a shallow copy of this [BulkStatusResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  BulkStatusResult copyWith({
    List<String>? opened,
    List<_i2.BulkStatusSkipped>? skipped,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'BulkStatusResult',
      'opened': opened.toJson(),
      'skipped': skipped.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'BulkStatusResult',
      'opened': opened.toJson(),
      'skipped': skipped.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _BulkStatusResultImpl extends BulkStatusResult {
  _BulkStatusResultImpl({
    required List<String> opened,
    required List<_i2.BulkStatusSkipped> skipped,
  }) : super._(
         opened: opened,
         skipped: skipped,
       );

  /// Returns a shallow copy of this [BulkStatusResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  BulkStatusResult copyWith({
    List<String>? opened,
    List<_i2.BulkStatusSkipped>? skipped,
  }) {
    return BulkStatusResult(
      opened: opened ?? this.opened.map((e0) => e0).toList(),
      skipped: skipped ?? this.skipped.map((e0) => e0.copyWith()).toList(),
    );
  }
}

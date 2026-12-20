import 'package:flutter/widgets.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

abstract interface class AutoAssignmentRepository {
  Future<List<AdminCurriculumDto>> listCurriculums();

  Future<AdminCurriculumVersionSummaryDto?> previewVersionForAdmission(
    String curriculumCode,
    int admissionYear,
  );

  Future<AdminCurriculumVersionDetailDto> getVersion(int versionId);

  Future<AutoAssignmentResult> previewAutoAssignment(
    AutoAssignmentRequest request,
  );

  Future<AutoAssignmentResult> confirmAutoAssignment(
    AutoAssignmentRequest request,
  );
}

class ServerpodAutoAssignmentRepository implements AutoAssignmentRepository {
  ServerpodAutoAssignmentRepository(Client client)
    : this.fromRpc(
        listCurriculums: () => client.curriculumAdmin.listCurriculums(''),
        previewVersionForAdmission:
            client.curriculumAdmin.previewVersionForAdmission,
        getVersion: client.curriculumAdmin.getVersion,
        previewAutoAssignment: client.courseSection.previewAutoAssignment,
        confirmAutoAssignment: client.courseSection.confirmAutoAssignment,
      );

  ServerpodAutoAssignmentRepository.fromRpc({
    required Future<List<AdminCurriculumDto>> Function() listCurriculums,
    required Future<AdminCurriculumVersionSummaryDto?> Function(String, int)
    previewVersionForAdmission,
    required Future<AdminCurriculumVersionDetailDto> Function(int) getVersion,
    required Future<AutoAssignmentResult> Function(AutoAssignmentRequest)
    previewAutoAssignment,
    required Future<AutoAssignmentResult> Function(AutoAssignmentRequest)
    confirmAutoAssignment,
  }) : _listCurriculums = listCurriculums,
       _previewVersionForAdmission = previewVersionForAdmission,
       _getVersion = getVersion,
       _previewAutoAssignment = previewAutoAssignment,
       _confirmAutoAssignment = confirmAutoAssignment;

  final Future<List<AdminCurriculumDto>> Function() _listCurriculums;
  final Future<AdminCurriculumVersionSummaryDto?> Function(String, int)
  _previewVersionForAdmission;
  final Future<AdminCurriculumVersionDetailDto> Function(int) _getVersion;
  final Future<AutoAssignmentResult> Function(AutoAssignmentRequest)
  _previewAutoAssignment;
  final Future<AutoAssignmentResult> Function(AutoAssignmentRequest)
  _confirmAutoAssignment;

  @override
  Future<List<AdminCurriculumDto>> listCurriculums() => _listCurriculums();

  @override
  Future<AdminCurriculumVersionSummaryDto?> previewVersionForAdmission(
    String curriculumCode,
    int admissionYear,
  ) => _previewVersionForAdmission(curriculumCode, admissionYear);

  @override
  Future<AdminCurriculumVersionDetailDto> getVersion(int versionId) =>
      _getVersion(versionId);

  @override
  Future<AutoAssignmentResult> previewAutoAssignment(
    AutoAssignmentRequest request,
  ) => _previewAutoAssignment(request);

  @override
  Future<AutoAssignmentResult> confirmAutoAssignment(
    AutoAssignmentRequest request,
  ) => _confirmAutoAssignment(request);
}

class AutoAssignmentScope extends InheritedWidget {
  const AutoAssignmentScope({
    super.key,
    required this.repository,
    required super.child,
  });

  final AutoAssignmentRepository repository;

  static AutoAssignmentRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<AutoAssignmentScope>()
      ?.repository;

  @override
  bool updateShouldNotify(AutoAssignmentScope oldWidget) =>
      repository != oldWidget.repository;
}

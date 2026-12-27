import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

/// A selected term contains an official record that contradicts the current
/// enrollment contract. No credit total should be published for this response.
class RegistrationDataInconsistentException implements Exception {
  const RegistrationDataInconsistentException();
}

/// Display-only grouping. The backend remains the authority for isOfficial.
class RegistrationViewModel {
  RegistrationViewModel(List<StudentEnrollmentDto> records, int termId)
    : active = List.unmodifiable(
        records.where(
          (record) => record.section.termId == termId && record.isOfficial,
        ),
      ),
      history = List.unmodifiable(
        records.where(
          (record) => record.section.termId == termId && !record.isOfficial,
        ),
      ),
      sectionCancelled = List.unmodifiable(
        records.where(
          (record) =>
              record.section.termId == termId &&
              !record.isOfficial &&
              record.status.toUpperCase() == 'SECTION_CANCELLED',
        ),
      ) {
    for (final record in records) {
      if (record.section.termId != termId || !record.isOfficial) continue;
      final status = record.status.toUpperCase();
      if (status == 'CANCELLED' ||
          status == 'SECTION_CANCELLED' ||
          status == 'COMPLETED' ||
          record.section.status.toUpperCase() == 'CANCELLED') {
        throw const RegistrationDataInconsistentException();
      }
    }
  }

  final List<StudentEnrollmentDto> active;
  final List<StudentEnrollmentDto> history;
  final List<StudentEnrollmentDto> sectionCancelled;

  int get activeCredits =>
      active.fold(0, (sum, record) => sum + record.section.credits);

  bool get isEmpty => active.isEmpty && history.isEmpty;
}

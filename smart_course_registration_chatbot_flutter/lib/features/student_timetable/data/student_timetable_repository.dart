import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

abstract class StudentTimetableRepository {
  Future<List<AcademicTerm>> getTerms();
  Future<List<StudentEnrollmentDto>> getMyTimetable(int termId);
}

class ServerpodStudentTimetableRepository
    implements StudentTimetableRepository {
  const ServerpodStudentTimetableRepository(this.client);

  final Client client;

  @override
  Future<List<AcademicTerm>> getTerms() => client.academicTerm.getTerms();

  @override
  Future<List<StudentEnrollmentDto>> getMyTimetable(int termId) {
    if (termId <= 0) {
      throw ArgumentError.value(termId, 'termId', 'ID học kỳ không hợp lệ');
    }
    return client.student.getMyTimetable(termId);
  }
}

import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

abstract class LecturerTimetableRepository {
  Future<List<AcademicTerm>> getTerms();
  Future<List<CourseSectionDto>> getMyTeachingSections();
}

class ServerpodLecturerTimetableRepository
    implements LecturerTimetableRepository {
  const ServerpodLecturerTimetableRepository(this.client);
  final Client client;

  @override
  Future<List<AcademicTerm>> getTerms() => client.academicTerm.getTerms();

  @override
  Future<List<CourseSectionDto>> getMyTeachingSections() =>
      client.courseSection.getMyTeachingSections();
}

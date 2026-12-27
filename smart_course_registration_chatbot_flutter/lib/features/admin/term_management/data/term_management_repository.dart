import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../domain/admin_academic_term.dart';
import '../domain/admin_term_course.dart';

abstract interface class TermManagementRepository {
  bool get supportsTermCoursePersistence => true;
  Future<List<AdminAcademicTerm>> getTerms();
  Future<AdminAcademicTerm> getTermDetails(int termId);
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term);
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term);
  Future<List<AdminTermCourse>> getTermCourses(int termId);
  Future<List<AdminTermCourse>> saveTermCourses(
    int termId,
    List<int> courseIds,
  );
  Future<List<AdminTermCourse>> searchTermCourseCatalog({
    String query = '',
    int page = 1,
    int pageSize = 20,
  });
}

/// Contract mở rộng Giai đoạn 3 (mục 3.3): gợi ý môn mở theo nhu cầu các khóa.
abstract interface class TermOfferingSuggestionRepository {
  bool get supportsTermOfferingSuggestion;

  Future<TermOfferingSuggestionDto> suggestTermOffering(int termId);
}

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

import '../domain/admin_academic_term.dart';

abstract interface class TermManagementRepository {
  Future<List<AdminAcademicTerm>> getTerms();
  Future<AdminAcademicTerm> getTermDetails(int termId);
  Future<AdminAcademicTerm> createTerm(AdminAcademicTerm term);
  Future<AdminAcademicTerm> updateTerm(AdminAcademicTerm term);
}

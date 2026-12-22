import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'app/smart_course_app.dart';
import 'features/academic_progress/academic_progress_repository_scope.dart';
import 'features/academic_progress/data/serverpod_academic_progress_repository.dart';
import 'features/admin/audit_log/data/audit_log_repository.dart';
import 'features/admin/audit_log/data/audit_log_repository_scope.dart';
import 'features/admin/course_management/data/course_management_repository_scope.dart';
import 'features/admin/course_management/data/serverpod_course_management_repository.dart';
import 'features/admin/curriculum_management/data/curriculum_management_repository_scope.dart';
import 'features/admin/curriculum_management/data/serverpod_curriculum_management_repository.dart';
import 'features/admin/section_management/data/section_management_repository_scope.dart';
import 'features/admin/section_management/data/serverpod_section_management_repository.dart';
import 'features/admin/term_management/data/auto_assignment_repository.dart';
import 'features/admin/term_management/data/serverpod_term_management_repository.dart';
import 'features/admin/term_management/data/term_management_repository_scope.dart';
import 'features/auth/data/f01_auth_gateway.dart';
import 'features/chat/chatbot_repository_scope.dart';
import 'features/chat/data/chatbot_repository_impl.dart';
import 'features/chat/data/serverpod_chatbot_data_source.dart';
import 'features/course_lookup/course_lookup_repository_scope.dart';
import 'features/course_lookup/data/serverpod_course_lookup_repository.dart';
import 'features/curriculum_lookup/curriculum_lookup_repository_scope.dart';
import 'features/curriculum_lookup/data/serverpod_curriculum_lookup_repository.dart';
import 'features/grade_entry/data/grade_entry_repository.dart';
import 'features/grade_entry/data/grade_entry_repository_scope.dart';
import 'features/lecturer_timetable/data/lecturer_timetable_repository.dart';
import 'features/lecturer_timetable/lecturer_timetable_repository_scope.dart';
import 'features/recommendation/data/serverpod_recommendation_repository.dart';
import 'features/recommendation/recommendation_repository_scope.dart';
import 'features/student_registration/data/serverpod_student_registration_repository.dart';
import 'features/student_registration/student_registration_repository_scope.dart';
import 'features/student_timetable/data/student_timetable_repository.dart';
import 'features/student_timetable/student_timetable_repository_scope.dart';
import 'features/study_roadmap/data/serverpod_study_roadmap_repository.dart';
import 'features/study_roadmap/study_roadmap_repository_scope.dart';

// Entry point dùng một Client duy nhất cho F01, F03, F04, F17, F23, F24/F27 và F06.
late final Client client;
late String serverUrl;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  serverUrl = await getServerUrl();
  client = Client(serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();

  // Khôi phục và xác thực phiên do F01AuthController điều phối để không nuốt lỗi
  // đọc kho lưu bảo mật hoặc timeout 2s mặc định của client.auth.initialize().

  final curriculumRepository = ServerpodCurriculumLookupRepository(client);
  final academicRepository = ServerpodAcademicProgressRepository(client);

  // Tất cả repository dùng chung client và phiên xác thực.
  // Scope F23 phải ở bên trên SmartCourseApp để Dashboard con truy cập được.
  runApp(
    GradeEntryRepositoryScope(
      repository: ServerpodGradeEntryRepository(client),
      child: LecturerTimetableRepositoryScope(
        repository: ServerpodLecturerTimetableRepository(client),
        child: StudentTimetableRepositoryScope(
          repository: ServerpodStudentTimetableRepository(client),
          child: StudentRegistrationRepositoryScope(
            repository: ServerpodStudentRegistrationRepository(client),
            child: CourseLookupRepositoryScope(
              repository: ServerpodCourseLookupRepository(client),
              child: CurriculumLookupRepositoryScope(
                repository: curriculumRepository,
                child: AcademicProgressRepositoryScope(
                  repository: academicRepository,
                  child: CourseManagementRepositoryScope(
                    repository: ServerpodCourseManagementRepository(client),
                    child: CurriculumManagementRepositoryScope(
                      repository: ServerpodCurriculumManagementRepository(
                        client,
                      ),
                      child: SectionManagementRepositoryScope(
                        repository: ServerpodSectionManagementRepository(
                          client,
                        ),
                        child: TermManagementRepositoryScope(
                          repository: ServerpodTermManagementRepository(client),
                          child: StudyRoadmapRepositoryScope(
                            repository: ServerpodStudyRoadmapRepository(client),
                            child: RecommendationRepositoryScope(
                              repository:
                                  ServerpodRecommendationRepository.fromRepositories(
                                    curriculum: curriculumRepository,
                                    progress: academicRepository,
                                    registration:
                                        ServerpodRegistrationRecommendationSource(
                                          client,
                                        ),
                                  ),
                              child: ChatbotRepositoryScope(
                                repository: ChatbotRepositoryImpl(
                                  dataSource: ServerpodChatbotDataSource(
                                    client,
                                  ),
                                ),
                                child: AuditLogRepositoryScope(
                                  repository: ServerpodAuditLogRepository(
                                    client,
                                  ),
                                  child: AutoAssignmentScope(
                                    repository:
                                        ServerpodAutoAssignmentRepository(
                                          client,
                                        ),
                                    child: SmartCourseApp(
                                      f01Gateway: ServerpodF01AuthGateway(
                                        client,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

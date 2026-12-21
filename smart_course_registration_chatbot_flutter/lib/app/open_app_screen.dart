import 'package:flutter/material.dart';

import '../core/navigation/app_screen.dart';
import '../features/academic_progress/academic_progress_quick_access.dart';
import '../features/academic_progress/academic_progress_repository_scope.dart';
import '../features/admin/admin_dashboard.dart';
import '../features/admin/audit_log/audit_log_quick_access.dart';
import '../features/admin/course_management/course_management_quick_access.dart';
import '../features/admin/curriculum_management/curriculum_management_quick_access.dart';
import '../features/admin/section_management/section_management_quick_access.dart';
import '../features/admin/term_management/term_management_quick_access.dart';
import '../features/course_lookup/course_lookup_quick_access.dart';
import '../features/curriculum_lookup/curriculum_lookup_quick_access.dart';
import '../features/lecturer/lecturer_dashboard.dart';
import '../features/recommendation/recommendation_quick_access.dart';
import '../features/student/student_dashboard.dart';
import '../features/student_registration/student_registration_quick_access.dart';

void openAppScreen(BuildContext context, AppScreen screen) {
  switch (screen) {
    case AppScreen.courses:
      CourseManagementQuickAccess.open(context);
    case AppScreen.adminCurricula:
      CurriculumManagementQuickAccess.open(context);
    case AppScreen.terms:
      TermManagementQuickAccess.open(context);
    case AppScreen.gradeDeadlines:
      AdminDashboard.openGradeDeadlines(context);
    case AppScreen.auditLogs:
      AuditLogQuickAccess.open(context);
    case AppScreen.sections:
      SectionManagementQuickAccess.open(context);
    case AppScreen.teachingSchedule:
      LecturerDashboard.openTimetable(context);
    case AppScreen.teachingSections:
      LecturerDashboard.openGrades(context);
    case AppScreen.registration:
      StudentRegistrationQuickAccess.open(context);
    case AppScreen.curriculum:
      CurriculumLookupQuickAccess.open(context);
    case AppScreen.progress:
      openAcademicProgress(
        context,
        AcademicProgressRepositoryScope.maybeOf(context),
      );
    case AppScreen.recommendation:
      RecommendationQuickAccess.open(context);
    case AppScreen.courseLookup:
      CourseLookupQuickAccess.open(context);
    case AppScreen.studentSchedule:
      StudentDashboard.openTimetable(context);
    case AppScreen.chatbot:
      StudentDashboard.openChatbot(context);
    default:
      // Overview and child routes are handled by the existing navigation stack.
      break;
  }
}

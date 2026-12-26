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
import '../endpoints/academic_endpoint.dart' as _i2;
import '../endpoints/academic_term_endpoint.dart' as _i3;
import '../endpoints/account_endpoint.dart' as _i4;
import '../endpoints/admin_account_endpoint.dart' as _i5;
import '../endpoints/admin_dashboard_endpoint.dart' as _i6;
import '../endpoints/audit_log_endpoint.dart' as _i7;
import '../endpoints/chatbot_endpoint.dart' as _i8;
import '../endpoints/course_endpoint.dart' as _i9;
import '../endpoints/course_section_endpoint.dart' as _i10;
import '../endpoints/curriculum_admin_endpoint.dart' as _i11;
import '../endpoints/department_endpoint.dart' as _i12;
import '../endpoints/email_idp_endpoint.dart' as _i13;
import '../endpoints/lecturer_endpoint.dart' as _i14;
import '../endpoints/student_endpoint.dart' as _i15;
import 'package:smart_course_registration_chatbot_server/src/generated/academic_term_input.dart'
    as _i16;
import 'package:smart_course_registration_chatbot_server/src/generated/course_dto.dart'
    as _i17;
import 'package:smart_course_registration_chatbot_server/src/generated/grade_draft_input.dart'
    as _i18;
import 'package:smart_course_registration_chatbot_server/src/generated/course_section_input.dart'
    as _i19;
import 'package:smart_course_registration_chatbot_server/src/generated/course_section_batch_input.dart'
    as _i20;
import 'package:smart_course_registration_chatbot_server/src/generated/term_section_plan_input.dart'
    as _i21;
import 'package:smart_course_registration_chatbot_server/src/generated/term_section_draft_input.dart'
    as _i22;
import 'package:smart_course_registration_chatbot_server/src/generated/auto_assignment_request.dart'
    as _i23;
import 'package:smart_course_registration_chatbot_server/src/generated/curriculum_draft_input.dart'
    as _i24;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i25;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i26;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'academic': _i2.AcademicEndpoint()
        ..initialize(
          server,
          'academic',
          null,
        ),
      'academicTerm': _i3.AcademicTermEndpoint()
        ..initialize(
          server,
          'academicTerm',
          null,
        ),
      'account': _i4.AccountEndpoint()
        ..initialize(
          server,
          'account',
          null,
        ),
      'adminAccount': _i5.AdminAccountEndpoint()
        ..initialize(
          server,
          'adminAccount',
          null,
        ),
      'adminDashboard': _i6.AdminDashboardEndpoint()
        ..initialize(
          server,
          'adminDashboard',
          null,
        ),
      'auditLog': _i7.AuditLogEndpoint()
        ..initialize(
          server,
          'auditLog',
          null,
        ),
      'chatbot': _i8.ChatbotEndpoint()
        ..initialize(
          server,
          'chatbot',
          null,
        ),
      'course': _i9.CourseEndpoint()
        ..initialize(
          server,
          'course',
          null,
        ),
      'courseSection': _i10.CourseSectionEndpoint()
        ..initialize(
          server,
          'courseSection',
          null,
        ),
      'curriculumAdmin': _i11.CurriculumAdminEndpoint()
        ..initialize(
          server,
          'curriculumAdmin',
          null,
        ),
      'department': _i12.DepartmentEndpoint()
        ..initialize(
          server,
          'department',
          null,
        ),
      'emailIdp': _i13.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'lecturer': _i14.LecturerEndpoint()
        ..initialize(
          server,
          'lecturer',
          null,
        ),
      'student': _i15.StudentEndpoint()
        ..initialize(
          server,
          'student',
          null,
        ),
    };
    connectors['academic'] = _i1.EndpointConnector(
      name: 'academic',
      endpoint: endpoints['academic']!,
      methodConnectors: {
        'getMyTermAnalytics': _i1.MethodConnector(
          name: 'getMyTermAnalytics',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academic'] as _i2.AcademicEndpoint)
                  .getMyTermAnalytics(
                    session,
                    termId: params['termId'],
                  ),
        ),
        'getMyProgress': _i1.MethodConnector(
          name: 'getMyProgress',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academic'] as _i2.AcademicEndpoint)
                  .getMyProgress(session),
        ),
        'getStudentProgress': _i1.MethodConnector(
          name: 'getStudentProgress',
          params: {
            'studentCode': _i1.ParameterDescription(
              name: 'studentCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academic'] as _i2.AcademicEndpoint)
                  .getStudentProgress(
                    session,
                    params['studentCode'],
                  ),
        ),
      },
    );
    connectors['academicTerm'] = _i1.EndpointConnector(
      name: 'academicTerm',
      endpoint: endpoints['academicTerm']!,
      methodConnectors: {
        'createTerm': _i1.MethodConnector(
          name: 'createTerm',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i16.AcademicTermInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academicTerm'] as _i3.AcademicTermEndpoint)
                  .createTerm(
                    session,
                    params['input'],
                  ),
        ),
        'updateTerm': _i1.MethodConnector(
          name: 'updateTerm',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i16.AcademicTermInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academicTerm'] as _i3.AcademicTermEndpoint)
                  .updateTerm(
                    session,
                    params['input'],
                  ),
        ),
        'getTermCourses': _i1.MethodConnector(
          name: 'getTermCourses',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academicTerm'] as _i3.AcademicTermEndpoint)
                  .getTermCourses(
                    session,
                    params['termId'],
                  ),
        ),
        'saveTermCourses': _i1.MethodConnector(
          name: 'saveTermCourses',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'courseIds': _i1.ParameterDescription(
              name: 'courseIds',
              type: _i1.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academicTerm'] as _i3.AcademicTermEndpoint)
                  .saveTermCourses(
                    session,
                    params['termId'],
                    params['courseIds'],
                  ),
        ),
        'suggestTermOffering': _i1.MethodConnector(
          name: 'suggestTermOffering',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academicTerm'] as _i3.AcademicTermEndpoint)
                  .suggestTermOffering(
                    session,
                    params['termId'],
                  ),
        ),
        'getTerms': _i1.MethodConnector(
          name: 'getTerms',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academicTerm'] as _i3.AcademicTermEndpoint)
                  .getTerms(session),
        ),
        'getTermDetails': _i1.MethodConnector(
          name: 'getTermDetails',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['academicTerm'] as _i3.AcademicTermEndpoint)
                  .getTermDetails(
                    session,
                    params['termId'],
                  ),
        ),
      },
    );
    connectors['account'] = _i1.EndpointConnector(
      name: 'account',
      endpoint: endpoints['account']!,
      methodConnectors: {
        'me': _i1.MethodConnector(
          name: 'me',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['account'] as _i4.AccountEndpoint).me(session),
        ),
        'logoutAll': _i1.MethodConnector(
          name: 'logoutAll',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['account'] as _i4.AccountEndpoint)
                  .logoutAll(session),
        ),
      },
    );
    connectors['adminAccount'] = _i1.EndpointConnector(
      name: 'adminAccount',
      endpoint: endpoints['adminAccount']!,
      methodConnectors: {
        'checkAccess': _i1.MethodConnector(
          name: 'checkAccess',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['adminAccount'] as _i5.AdminAccountEndpoint)
                  .checkAccess(session),
        ),
        'setActive': _i1.MethodConnector(
          name: 'setActive',
          params: {
            'accountId': _i1.ParameterDescription(
              name: 'accountId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'active': _i1.ParameterDescription(
              name: 'active',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['adminAccount'] as _i5.AdminAccountEndpoint)
                  .setActive(
                    session,
                    params['accountId'],
                    params['active'],
                  ),
        ),
      },
    );
    connectors['adminDashboard'] = _i1.EndpointConnector(
      name: 'adminDashboard',
      endpoint: endpoints['adminDashboard']!,
      methodConnectors: {
        'getSummary': _i1.MethodConnector(
          name: 'getSummary',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['adminDashboard'] as _i6.AdminDashboardEndpoint)
                      .getSummary(
                        session,
                        termId: params['termId'],
                      ),
        ),
      },
    );
    connectors['auditLog'] = _i1.EndpointConnector(
      name: 'auditLog',
      endpoint: endpoints['auditLog']!,
      methodConnectors: {
        'getLogs': _i1.MethodConnector(
          name: 'getLogs',
          params: {
            'action': _i1.ParameterDescription(
              name: 'action',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'actorAccountId': _i1.ParameterDescription(
              name: 'actorAccountId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'from': _i1.ParameterDescription(
              name: 'from',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
            'to': _i1.ParameterDescription(
              name: 'to',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
            'page': _i1.ParameterDescription(
              name: 'page',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'pageSize': _i1.ParameterDescription(
              name: 'pageSize',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auditLog'] as _i7.AuditLogEndpoint).getLogs(
                    session,
                    action: params['action'],
                    actorAccountId: params['actorAccountId'],
                    from: params['from'],
                    to: params['to'],
                    page: params['page'],
                    pageSize: params['pageSize'],
                  ),
        ),
      },
    );
    connectors['chatbot'] = _i1.EndpointConnector(
      name: 'chatbot',
      endpoint: endpoints['chatbot']!,
      methodConnectors: {
        'sendMessage': _i1.MethodConnector(
          name: 'sendMessage',
          params: {
            'message': _i1.ParameterDescription(
              name: 'message',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'conversationId': _i1.ParameterDescription(
              name: 'conversationId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'clientRequestId': _i1.ParameterDescription(
              name: 'clientRequestId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['chatbot'] as _i8.ChatbotEndpoint).sendMessage(
                    session,
                    params['message'],
                    params['conversationId'],
                    params['clientRequestId'],
                  ),
        ),
      },
    );
    connectors['course'] = _i1.EndpointConnector(
      name: 'course',
      endpoint: endpoints['course']!,
      methodConnectors: {
        'getCoursesPage': _i1.MethodConnector(
          name: 'getCoursesPage',
          params: {
            'page': _i1.ParameterDescription(
              name: 'page',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'pageSize': _i1.ParameterDescription(
              name: 'pageSize',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'isActive': _i1.ParameterDescription(
              name: 'isActive',
              type: _i1.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['course'] as _i9.CourseEndpoint).getCoursesPage(
                    session,
                    params['page'],
                    params['pageSize'],
                    isActive: params['isActive'],
                  ),
        ),
        'createCourse': _i1.MethodConnector(
          name: 'createCourse',
          params: {
            'courseDto': _i1.ParameterDescription(
              name: 'courseDto',
              type: _i1.getType<_i17.CourseDto>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['course'] as _i9.CourseEndpoint).createCourse(
                    session,
                    params['courseDto'],
                  ),
        ),
        'updateCourse': _i1.MethodConnector(
          name: 'updateCourse',
          params: {
            'courseDto': _i1.ParameterDescription(
              name: 'courseDto',
              type: _i1.getType<_i17.CourseDto>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['course'] as _i9.CourseEndpoint).updateCourse(
                    session,
                    params['courseDto'],
                  ),
        ),
        'deleteCourse': _i1.MethodConnector(
          name: 'deleteCourse',
          params: {
            'courseId': _i1.ParameterDescription(
              name: 'courseId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['course'] as _i9.CourseEndpoint).deleteCourse(
                    session,
                    params['courseId'],
                  ),
        ),
        'searchCourses': _i1.MethodConnector(
          name: 'searchCourses',
          params: {
            'query': _i1.ParameterDescription(
              name: 'query',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'page': _i1.ParameterDescription(
              name: 'page',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'pageSize': _i1.ParameterDescription(
              name: 'pageSize',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'isActive': _i1.ParameterDescription(
              name: 'isActive',
              type: _i1.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['course'] as _i9.CourseEndpoint).searchCourses(
                    session,
                    params['query'],
                    params['page'],
                    params['pageSize'],
                    isActive: params['isActive'],
                  ),
        ),
        'getCourseById': _i1.MethodConnector(
          name: 'getCourseById',
          params: {
            'courseId': _i1.ParameterDescription(
              name: 'courseId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['course'] as _i9.CourseEndpoint).getCourseById(
                    session,
                    params['courseId'],
                  ),
        ),
      },
    );
    connectors['courseSection'] = _i1.EndpointConnector(
      name: 'courseSection',
      endpoint: endpoints['courseSection']!,
      methodConnectors: {
        'setGradeEntryWindow': _i1.MethodConnector(
          name: 'setGradeEntryWindow',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'startAt': _i1.ParameterDescription(
              name: 'startAt',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
            'endAt': _i1.ParameterDescription(
              name: 'endAt',
              type: _i1.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .setGradeEntryWindow(
                        session,
                        params['sectionId'],
                        params['startAt'],
                        params['endAt'],
                      ),
        ),
        'requestGradeExtension': _i1.MethodConnector(
          name: 'requestGradeExtension',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .requestGradeExtension(
                        session,
                        params['sectionId'],
                      ),
        ),
        'decideGradeReopen': _i1.MethodConnector(
          name: 'decideGradeReopen',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'approve': _i1.ParameterDescription(
              name: 'approve',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'startAt': _i1.ParameterDescription(
              name: 'startAt',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
            'endAt': _i1.ParameterDescription(
              name: 'endAt',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .decideGradeReopen(
                        session,
                        params['sectionId'],
                        params['approve'],
                        params['reason'],
                        params['startAt'],
                        params['endAt'],
                      ),
        ),
        'getGradeWindowStatus': _i1.MethodConnector(
          name: 'getGradeWindowStatus',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getGradeWindowStatus(
                        session,
                        params['sectionId'],
                      ),
        ),
        'getTermGradeWindowStatuses': _i1.MethodConnector(
          name: 'getTermGradeWindowStatuses',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getTermGradeWindowStatuses(
                        session,
                        params['termId'],
                      ),
        ),
        'getGradeHistory': _i1.MethodConnector(
          name: 'getGradeHistory',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getGradeHistory(
                        session,
                        params['sectionId'],
                      ),
        ),
        'downloadGradeTemplate': _i1.MethodConnector(
          name: 'downloadGradeTemplate',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .downloadGradeTemplate(
                        session,
                        params['sectionId'],
                      ),
        ),
        'validateGradeFile': _i1.MethodConnector(
          name: 'validateGradeFile',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'fileBytes': _i1.ParameterDescription(
              name: 'fileBytes',
              type: _i1.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .validateGradeFile(
                        session,
                        params['sectionId'],
                        params['fileBytes'],
                      ),
        ),
        'uploadGrades': _i1.MethodConnector(
          name: 'uploadGrades',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'fileBytes': _i1.ParameterDescription(
              name: 'fileBytes',
              type: _i1.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .uploadGrades(
                        session,
                        params['sectionId'],
                        params['fileBytes'],
                      ),
        ),
        'saveGradeDrafts': _i1.MethodConnector(
          name: 'saveGradeDrafts',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'rows': _i1.ParameterDescription(
              name: 'rows',
              type: _i1.getType<List<_i18.GradeDraftInput>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .saveGradeDrafts(
                        session,
                        params['sectionId'],
                        params['rows'],
                      ),
        ),
        'lockGrades': _i1.MethodConnector(
          name: 'lockGrades',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .lockGrades(
                        session,
                        params['sectionId'],
                      ),
        ),
        'getSectionGrades': _i1.MethodConnector(
          name: 'getSectionGrades',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getSectionGrades(
                        session,
                        params['sectionId'],
                      ),
        ),
        'getRegisteredStudents': _i1.MethodConnector(
          name: 'getRegisteredStudents',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getRegisteredStudents(
                        session,
                        params['sectionId'],
                      ),
        ),
        'createSection': _i1.MethodConnector(
          name: 'createSection',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i19.CourseSectionInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .createSection(
                        session,
                        params['input'],
                      ),
        ),
        'createSectionsBatch': _i1.MethodConnector(
          name: 'createSectionsBatch',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i20.CourseSectionBatchInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .createSectionsBatch(
                        session,
                        params['input'],
                      ),
        ),
        'updateSection': _i1.MethodConnector(
          name: 'updateSection',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i19.CourseSectionInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .updateSection(
                        session,
                        params['input'],
                      ),
        ),
        'getSections': _i1.MethodConnector(
          name: 'getSections',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'teachingPhase': _i1.ParameterDescription(
              name: 'teachingPhase',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'courseId': _i1.ParameterDescription(
              name: 'courseId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'lecturerId': _i1.ParameterDescription(
              name: 'lecturerId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'status': _i1.ParameterDescription(
              name: 'status',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'query': _i1.ParameterDescription(
              name: 'query',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'page': _i1.ParameterDescription(
              name: 'page',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'pageSize': _i1.ParameterDescription(
              name: 'pageSize',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getSections(
                        session,
                        termId: params['termId'],
                        teachingPhase: params['teachingPhase'],
                        courseId: params['courseId'],
                        lecturerId: params['lecturerId'],
                        status: params['status'],
                        query: params['query'],
                        page: params['page'],
                        pageSize: params['pageSize'],
                      ),
        ),
        'getSectionDetails': _i1.MethodConnector(
          name: 'getSectionDetails',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getSectionDetails(
                        session,
                        params['sectionId'],
                      ),
        ),
        'openSection': _i1.MethodConnector(
          name: 'openSection',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .openSection(
                        session,
                        params['sectionId'],
                      ),
        ),
        'closeSection': _i1.MethodConnector(
          name: 'closeSection',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .closeSection(
                        session,
                        params['sectionId'],
                      ),
        ),
        'cancelSection': _i1.MethodConnector(
          name: 'cancelSection',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .cancelSection(
                        session,
                        params['sectionId'],
                        reason: params['reason'],
                      ),
        ),
        'openSections': _i1.MethodConnector(
          name: 'openSections',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'sectionIds': _i1.ParameterDescription(
              name: 'sectionIds',
              type: _i1.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .openSections(
                        session,
                        params['termId'],
                        params['sectionIds'],
                      ),
        ),
        'getRooms': _i1.MethodConnector(
          name: 'getRooms',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getRooms(session),
        ),
        'previewTermSections': _i1.MethodConnector(
          name: 'previewTermSections',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i21.TermSectionPlanInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .previewTermSections(
                        session,
                        params['input'],
                      ),
        ),
        'validateTermSections': _i1.MethodConnector(
          name: 'validateTermSections',
          params: {
            'draft': _i1.ParameterDescription(
              name: 'draft',
              type: _i1.getType<_i22.TermSectionDraftInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .validateTermSections(
                        session,
                        params['draft'],
                      ),
        ),
        'getDraftLecturerOptions': _i1.MethodConnector(
          name: 'getDraftLecturerOptions',
          params: {
            'draft': _i1.ParameterDescription(
              name: 'draft',
              type: _i1.getType<_i22.TermSectionDraftInput>(),
              nullable: false,
            ),
            'planKey': _i1.ParameterDescription(
              name: 'planKey',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getDraftLecturerOptions(
                        session,
                        params['draft'],
                        params['planKey'],
                      ),
        ),
        'createTermSections': _i1.MethodConnector(
          name: 'createTermSections',
          params: {
            'draft': _i1.ParameterDescription(
              name: 'draft',
              type: _i1.getType<_i22.TermSectionDraftInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .createTermSections(
                        session,
                        params['draft'],
                      ),
        ),
        'previewTermAutoAssignment': _i1.MethodConnector(
          name: 'previewTermAutoAssignment',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .previewTermAutoAssignment(
                        session,
                        params['termId'],
                      ),
        ),
        'confirmTermAutoAssignment': _i1.MethodConnector(
          name: 'confirmTermAutoAssignment',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .confirmTermAutoAssignment(
                        session,
                        params['termId'],
                      ),
        ),
        'previewAutoAssignment': _i1.MethodConnector(
          name: 'previewAutoAssignment',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i23.AutoAssignmentRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .previewAutoAssignment(
                        session,
                        params['request'],
                      ),
        ),
        'confirmAutoAssignment': _i1.MethodConnector(
          name: 'confirmAutoAssignment',
          params: {
            'request': _i1.ParameterDescription(
              name: 'request',
              type: _i1.getType<_i23.AutoAssignmentRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .confirmAutoAssignment(
                        session,
                        params['request'],
                      ),
        ),
        'getMyTeachingSections': _i1.MethodConnector(
          name: 'getMyTeachingSections',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getMyTeachingSections(
                        session,
                        termId: params['termId'],
                      ),
        ),
        'browseSections': _i1.MethodConnector(
          name: 'browseSections',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'courseId': _i1.ParameterDescription(
              name: 'courseId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .browseSections(
                        session,
                        params['termId'],
                        courseId: params['courseId'],
                      ),
        ),
        'getAvailableSections': _i1.MethodConnector(
          name: 'getAvailableSections',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .getAvailableSections(
                        session,
                        termId: params['termId'],
                      ),
        ),
        'searchAvailableSections': _i1.MethodConnector(
          name: 'searchAvailableSections',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'query': _i1.ParameterDescription(
              name: 'query',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'scope': _i1.ParameterDescription(
              name: 'scope',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'page': _i1.ParameterDescription(
              name: 'page',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'pageSize': _i1.ParameterDescription(
              name: 'pageSize',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['courseSection'] as _i10.CourseSectionEndpoint)
                      .searchAvailableSections(
                        session,
                        termId: params['termId'],
                        query: params['query'],
                        scope: params['scope'],
                        page: params['page'],
                        pageSize: params['pageSize'],
                      ),
        ),
      },
    );
    connectors['curriculumAdmin'] = _i1.EndpointConnector(
      name: 'curriculumAdmin',
      endpoint: endpoints['curriculumAdmin']!,
      methodConnectors: {
        'listCurriculums': _i1.MethodConnector(
          name: 'listCurriculums',
          params: {
            'query': _i1.ParameterDescription(
              name: 'query',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['curriculumAdmin'] as _i11.CurriculumAdminEndpoint)
                      .listCurriculums(
                        session,
                        params['query'],
                      ),
        ),
        'getVersion': _i1.MethodConnector(
          name: 'getVersion',
          params: {
            'versionId': _i1.ParameterDescription(
              name: 'versionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['curriculumAdmin'] as _i11.CurriculumAdminEndpoint)
                      .getVersion(
                        session,
                        params['versionId'],
                      ),
        ),
        'saveDraftVersion': _i1.MethodConnector(
          name: 'saveDraftVersion',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<_i24.CurriculumDraftInput>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['curriculumAdmin'] as _i11.CurriculumAdminEndpoint)
                      .saveDraftVersion(
                        session,
                        params['input'],
                      ),
        ),
        'previewVersionForAdmission': _i1.MethodConnector(
          name: 'previewVersionForAdmission',
          params: {
            'curriculumCode': _i1.ParameterDescription(
              name: 'curriculumCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'admissionYear': _i1.ParameterDescription(
              name: 'admissionYear',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['curriculumAdmin'] as _i11.CurriculumAdminEndpoint)
                      .previewVersionForAdmission(
                        session,
                        params['curriculumCode'],
                        params['admissionYear'],
                      ),
        ),
        'getStudentAssignment': _i1.MethodConnector(
          name: 'getStudentAssignment',
          params: {
            'studentCode': _i1.ParameterDescription(
              name: 'studentCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['curriculumAdmin'] as _i11.CurriculumAdminEndpoint)
                      .getStudentAssignment(
                        session,
                        params['studentCode'],
                      ),
        ),
      },
    );
    connectors['department'] = _i1.EndpointConnector(
      name: 'department',
      endpoint: endpoints['department']!,
      methodConnectors: {
        'getDepartments': _i1.MethodConnector(
          name: 'getDepartments',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['department'] as _i12.DepartmentEndpoint)
                  .getDepartments(session),
        ),
        'setLecturerDepartment': _i1.MethodConnector(
          name: 'setLecturerDepartment',
          params: {
            'lecturerId': _i1.ParameterDescription(
              name: 'lecturerId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'departmentId': _i1.ParameterDescription(
              name: 'departmentId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['department'] as _i12.DepartmentEndpoint)
                  .setLecturerDepartment(
                    session,
                    params['lecturerId'],
                    params['departmentId'],
                  ),
        ),
        'getCourseDepartments': _i1.MethodConnector(
          name: 'getCourseDepartments',
          params: {
            'courseId': _i1.ParameterDescription(
              name: 'courseId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['department'] as _i12.DepartmentEndpoint)
                  .getCourseDepartments(
                    session,
                    params['courseId'],
                  ),
        ),
        'setCourseDepartments': _i1.MethodConnector(
          name: 'setCourseDepartments',
          params: {
            'courseId': _i1.ParameterDescription(
              name: 'courseId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'departmentIds': _i1.ParameterDescription(
              name: 'departmentIds',
              type: _i1.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['department'] as _i12.DepartmentEndpoint)
                  .setCourseDepartments(
                    session,
                    params['courseId'],
                    params['departmentIds'],
                  ),
        ),
        'getEligibleLecturers': _i1.MethodConnector(
          name: 'getEligibleLecturers',
          params: {
            'courseId': _i1.ParameterDescription(
              name: 'courseId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'teachingPhase': _i1.ParameterDescription(
              name: 'teachingPhase',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['department'] as _i12.DepartmentEndpoint)
                  .getEligibleLecturers(
                    session,
                    params['courseId'],
                    params['termId'],
                    teachingPhase: params['teachingPhase'],
                  ),
        ),
      },
    );
    connectors['emailIdp'] = _i1.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startRegistration': _i1.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _i1.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _i1.ParameterDescription(
              name: 'accountRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _i1.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _i1.ParameterDescription(
              name: 'registrationToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _i1.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _i1.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _i1.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _i1.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _i1.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'newPassword': _i1.ParameterDescription(
              name: 'newPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint).login(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
        'hasAccount': _i1.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i13.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['lecturer'] = _i1.EndpointConnector(
      name: 'lecturer',
      endpoint: endpoints['lecturer']!,
      methodConnectors: {
        'getMyGradeSummary': _i1.MethodConnector(
          name: 'getMyGradeSummary',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['lecturer'] as _i14.LecturerEndpoint)
                  .getMyGradeSummary(
                    session,
                    termId: params['termId'],
                  ),
        ),
        'getLecturersPage': _i1.MethodConnector(
          name: 'getLecturersPage',
          params: {
            'query': _i1.ParameterDescription(
              name: 'query',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'page': _i1.ParameterDescription(
              name: 'page',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'pageSize': _i1.ParameterDescription(
              name: 'pageSize',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['lecturer'] as _i14.LecturerEndpoint)
                  .getLecturersPage(
                    session,
                    params['query'],
                    params['page'],
                    params['pageSize'],
                  ),
        ),
      },
    );
    connectors['student'] = _i1.EndpointConnector(
      name: 'student',
      endpoint: endpoints['student']!,
      methodConnectors: {
        'getMyStudyRoadmap': _i1.MethodConnector(
          name: 'getMyStudyRoadmap',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getMyStudyRoadmap(session),
        ),
        'getRegistrationContext': _i1.MethodConnector(
          name: 'getRegistrationContext',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getRegistrationContext(session),
        ),
        'registerSection': _i1.MethodConnector(
          name: 'registerSection',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'enrollmentType': _i1.ParameterDescription(
              name: 'enrollmentType',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .registerSection(
                    session,
                    params['sectionId'],
                    enrollmentType: params['enrollmentType'],
                  ),
        ),
        'getRegistrationPlan': _i1.MethodConnector(
          name: 'getRegistrationPlan',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getRegistrationPlan(
                    session,
                    params['termId'],
                  ),
        ),
        'checkRegistrationEligibility': _i1.MethodConnector(
          name: 'checkRegistrationEligibility',
          params: {
            'sectionId': _i1.ParameterDescription(
              name: 'sectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'enrollmentType': _i1.ParameterDescription(
              name: 'enrollmentType',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .checkRegistrationEligibility(
                    session,
                    params['sectionId'],
                    enrollmentType: params['enrollmentType'],
                  ),
        ),
        'cancelRegistration': _i1.MethodConnector(
          name: 'cancelRegistration',
          params: {
            'enrollmentId': _i1.ParameterDescription(
              name: 'enrollmentId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .cancelRegistration(
                    session,
                    params['enrollmentId'],
                  ),
        ),
        'switchSection': _i1.MethodConnector(
          name: 'switchSection',
          params: {
            'enrollmentId': _i1.ParameterDescription(
              name: 'enrollmentId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'targetSectionId': _i1.ParameterDescription(
              name: 'targetSectionId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['student'] as _i15.StudentEndpoint).switchSection(
                    session,
                    params['enrollmentId'],
                    params['targetSectionId'],
                  ),
        ),
        'getMyRegistrations': _i1.MethodConnector(
          name: 'getMyRegistrations',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getMyRegistrations(
                    session,
                    termId: params['termId'],
                  ),
        ),
        'getMyCancelledSections': _i1.MethodConnector(
          name: 'getMyCancelledSections',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getMyCancelledSections(
                    session,
                    termId: params['termId'],
                  ),
        ),
        'getMyTimetable': _i1.MethodConnector(
          name: 'getMyTimetable',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['student'] as _i15.StudentEndpoint).getMyTimetable(
                    session,
                    params['termId'],
                  ),
        ),
        'getRegistrationRecommendations': _i1.MethodConnector(
          name: 'getRegistrationRecommendations',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getRegistrationRecommendations(
                    session,
                    params['termId'],
                  ),
        ),
        'getRegistrationAdvisory': _i1.MethodConnector(
          name: 'getRegistrationAdvisory',
          params: {
            'termId': _i1.ParameterDescription(
              name: 'termId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getRegistrationAdvisory(
                    session,
                    params['termId'],
                  ),
        ),
        'getMyCurriculum': _i1.MethodConnector(
          name: 'getMyCurriculum',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['student'] as _i15.StudentEndpoint)
                  .getMyCurriculum(session),
        ),
      },
    );
    modules['serverpod_auth_idp'] = _i25.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_auth_core'] = _i26.Endpoints()
      ..initializeEndpoints(server);
  }
}

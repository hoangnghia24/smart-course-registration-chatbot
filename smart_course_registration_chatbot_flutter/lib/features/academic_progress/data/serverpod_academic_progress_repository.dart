import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'academic_progress_repository.dart';

/// Nhận lại cùng Client đã có session từ F01.
/// Không tạo Client/phiên đăng nhập mới và không dùng dữ liệu giả runtime.
class ServerpodAcademicProgressRepository
    implements AcademicProgressRepository, StudentTermAnalyticsRepository {
  ServerpodAcademicProgressRepository(Client client)
    : _getProgress = client.academic.getMyProgress,
      _getTermAnalytics = client.academic.getMyTermAnalytics;

  const ServerpodAcademicProgressRepository.fromRpc(
    this._getProgress, {
    Future<StudentTermAnalyticsDto> Function({int? termId})? getTermAnalytics,
  }) : _getTermAnalytics = getTermAnalytics;

  final Future<AcademicProgressDto?> Function() _getProgress;
  final Future<StudentTermAnalyticsDto> Function({int? termId})?
  _getTermAnalytics;

  @override
  bool get supportsTermAnalytics => _getTermAnalytics != null;

  @override
  Future<StudentTermAnalyticsDto> getMyTermAnalytics({int? termId}) {
    final rpc = _getTermAnalytics;
    if (rpc == null) {
      throw UnsupportedError('getMyTermAnalytics chưa được cấu hình RPC.');
    }
    return rpc(termId: termId);
  }

  @override
  Future<AcademicProgressDetails?> getMyProgress() async {
    final dto = await _getProgress();
    if (dto == null) return null;

    final mapped =
        dto.courses
            .map((item) {
              return AcademicCourseProgress(
                courseId: item.courseId,
                code: item.course.code,
                name: item.course.name,
                credits: item.course.credits,
                semester: _intOrNull(item.semester),
                isRequired: item.isRequired,
                groupCode: item.groupCode,
                groupName: item.groupName,
                groupOrder: _intOrNull(item.groupOrder),
                itemOrder: _intOrNull(item.itemOrder),
                status: item.status,
                statusDetail: item.statusDetail,
                score: _doubleOrNull(item.score),
                scoreStatus: item.scoreStatus,
                processScore: _doubleOrNull(item.processScore),
                finalExamScore: _doubleOrNull(item.finalExamScore),
                totalScore: _doubleOrNull(item.totalScore),
                gradeStatus: item.gradeStatus,
                submittedAt: item.submittedAt,
                attempts:
                    item.attempts
                        ?.map(
                          (attempt) => AcademicCourseAttempt(
                            enrollmentId: attempt.enrollmentId,
                            sectionId: attempt.sectionId,
                            sectionCode: attempt.sectionCode,
                            termId: attempt.termId,
                            academicYear: attempt.academicYear,
                            termName: attempt.termName,
                            termStartAt: attempt.termStartAt,
                            processScore: _doubleOrNull(attempt.processScore),
                            finalExamScore: _doubleOrNull(
                              attempt.finalExamScore,
                            ),
                            totalScore: _doubleOrNull(attempt.totalScore),
                            gradeStatus: attempt.gradeStatus,
                            resultStatus: attempt.resultStatus,
                            submittedAt: attempt.submittedAt,
                          ),
                        )
                        .toList(growable: false) ??
                    const [],
              );
            })
            .toList(growable: false)
          ..sort(_compareCourses);

    return AcademicProgressDetails(
      curriculumVersionId: _intOrNull(dto.curriculumVersionId),
      totalCredits: _doubleOrNull(dto.totalCredits),
      earnedCredits: _doubleOrNull(dto.earnedCredits),
      remainingCredits: _doubleOrNull(dto.remainingCredits),
      creditStatus: dto.creditStatus,
      gpa: _doubleOrNull(dto.gpa),
      gpa4: _doubleOrNull(dto.gpa4),
      gpaStatus: dto.gpaStatus,
      academicStatus: dto.academicStatus,
      academicStatusLabel: dto.academicStatusLabel,
      courses: mapped,
      years: dto.years ?? const [],
    );
  }
}

int? _intOrNull(Object? value) => value is num ? value.toInt() : null;
double? _doubleOrNull(Object? value) => value is num ? value.toDouble() : null;

int _compareCourses(AcademicCourseProgress a, AcademicCourseProgress b) {
  const last = 0x7fffffff;
  final aHasGroup = (a.groupCode ?? a.groupName ?? '').trim().isNotEmpty;
  final bHasGroup = (b.groupCode ?? b.groupName ?? '').trim().isNotEmpty;
  if (aHasGroup != bHasGroup) return aHasGroup ? -1 : 1;
  final byGroup = (a.groupOrder ?? last).compareTo(b.groupOrder ?? last);
  if (byGroup != 0) return byGroup;
  final byGroupName = (a.groupCode ?? a.groupName ?? '').compareTo(
    b.groupCode ?? b.groupName ?? '',
  );
  if (byGroupName != 0) return byGroupName;
  final byItem = (a.itemOrder ?? last).compareTo(b.itemOrder ?? last);
  if (byItem != 0) return byItem;
  final bySemester = (a.semester ?? last).compareTo(b.semester ?? last);
  return bySemester != 0 ? bySemester : a.code.compareTo(b.code);
}

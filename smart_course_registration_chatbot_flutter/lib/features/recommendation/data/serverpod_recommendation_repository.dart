import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../academic_progress/data/academic_progress_repository.dart';
import '../../academic_progress/academic_credit_presentation.dart';
import '../../academic_progress/data/academic_progress_session_repository.dart';
import '../../curriculum_lookup/data/curriculum_lookup_repository.dart';
import 'recommendation_repository.dart';

/// The registration context selects the only term accepted by the F24 RPC.
abstract interface class RegistrationRecommendationSource {
  Future<RegistrationContextDto> getRegistrationContext();
  Future<List<RegistrationRecommendationDto>> getRegistrationRecommendations(
    int termId,
  );
}

abstract interface class RegistrationAdvisorySource
    implements RegistrationRecommendationSource {
  Future<RegistrationAdvisoryDto> getRegistrationAdvisory(int termId);
}

class ServerpodRegistrationRecommendationSource
    implements RegistrationAdvisorySource {
  const ServerpodRegistrationRecommendationSource(this.client);
  final Client client;

  @override
  Future<RegistrationContextDto> getRegistrationContext() =>
      client.student.getRegistrationContext();

  @override
  Future<List<RegistrationRecommendationDto>> getRegistrationRecommendations(
    int termId,
  ) => client.student.getRegistrationRecommendations(termId);

  @override
  Future<RegistrationAdvisoryDto> getRegistrationAdvisory(int termId) =>
      client.student.getRegistrationAdvisory(termId);
}

/// Combines official registration advice with F04/F23 progress presentation.
class ServerpodRecommendationRepository
    implements RecommendationRepository, RefreshableRecommendationRepository {
  const ServerpodRecommendationRepository.fromRepositories({
    required this.curriculum,
    required this.progress,
    this.registration,
  });

  final CurriculumLookupRepository curriculum;
  final AcademicProgressRepository progress;
  final RegistrationRecommendationSource? registration;

  @override
  Future<RecommendationOverview?> refreshOverview() async {
    final source = progress;
    if (source is AcademicProgressSessionRepository) {
      try {
        await source.refresh();
      } catch (error) {
        if (_isAuthorizationError(error)) rethrow;
        // getOverview keeps the existing partial F04 result on network errors.
      }
    }
    return getOverview();
  }

  @override
  Future<RecommendationOverview?> getOverview() async {
    final source = registration;
    if (source == null) return _getAcademicOverview();

    final context = await source.getRegistrationContext();
    if (context.status == 'MULTIPLE_OPEN_TERMS') {
      throw StateError('MULTIPLE_OPEN_TERMS');
    }
    if (context.status != 'OPEN' && context.status != 'CLOSED') {
      throw StateError('REGISTRATION_CONTEXT_INVALID');
    }
    var closed = context.status == 'CLOSED';
    final termId = context.term?.id;
    if (!closed && termId == null) {
      throw StateError('REGISTRATION_CONTEXT_INVALID');
    }
    List<RegistrationRecommendationDto> suggestions = const [];
    var hasAdvisory = false;
    if (!closed) {
      try {
        if (source is RegistrationAdvisorySource) {
          final advisory = await source.getRegistrationAdvisory(termId!);
          if (advisory.termId != termId) {
            throw StateError('REGISTRATION_ADVISORY_TERM_MISMATCH');
          }
          suggestions = advisory.items;
          hasAdvisory = true;
        } else {
          suggestions = await source.getRegistrationRecommendations(termId!);
        }
      } on AppException catch (error) {
        if (error.code != 'REGISTRATION_CLOSED') rethrow;
        closed = true; // Window closed between context and recommendation RPC.
      }
    }

    RecommendationOverview? academic;
    var academicUnavailable = false;
    try {
      academic = await _getAcademicOverview();
    } catch (error) {
      if (_isAuthorizationError(error)) rethrow;
      academicUnavailable = true;
    }
    final mapped = suggestions
        .map((item) => _fromRegistrationDto(item, hasAdvisory: hasAdvisory))
        .toList(growable: false);
    return RecommendationOverview(
      courses: List.unmodifiable(mapped),
      hasCurriculum: academic?.hasCurriculum ?? false,
      hasProgress: academic?.hasProgress ?? false,
      curriculumName: academic?.curriculumName,
      curriculumVersion: academic?.curriculumVersion,
      earnedCredits: academic?.earnedCredits,
      totalCredits: academic?.totalCredits,
      failedCourseCount: academic?.failedCourseCount,
      partialMessage: academicUnavailable
          ? 'Chưa tải được thông tin CTĐT và tiến độ học tập.'
          : academic?.partialMessage,
      isOfficialRecommendation: true,
      registrationWindowClosed: closed,
      semesterId: termId,
    );
  }

  RecommendationCourse _fromRegistrationDto(
    RegistrationRecommendationDto dto, {
    required bool hasAdvisory,
  }) {
    final reasonCode = dto.reasonCode.trim();
    final reason = dto.reason.trim();
    return RecommendationCourse(
      courseId: dto.courseId,
      code: dto.courseCode,
      name: dto.courseName,
      credits: dto.credits,
      semester: dto.curriculumSemester,
      isRequired: dto.isRequired,
      reasonCode: reasonCode.isEmpty ? null : reasonCode,
      reasonCodes: reasonCode.isEmpty ? const [] : [reasonCode],
      explanations: reason.isEmpty ? const [] : [reason],
      eligible: hasAdvisory ? dto.eligible : null,
      eligibilityStatus: hasAdvisory ? dto.eligibilityStatus : null,
      priorityRank: hasAdvisory ? dto.priorityRank : null,
      conditions: List.unmodifiable(
        (hasAdvisory
                ? dto.checks ?? const <RegistrationConditionDto>[]
                : const <RegistrationConditionDto>[])
            .map(_mapCondition),
      ),
      evidence: List.unmodifiable(
        (hasAdvisory
                ? dto.evidence ?? const <RegistrationEvidenceDto>[]
                : const <RegistrationEvidenceDto>[])
            .map(
              (item) => RecommendationEvidence(
                code: item.code,
                value: item.value,
                sectionId: item.sectionId,
              ),
            ),
      ),
      sectionChecks: List.unmodifiable(
        (hasAdvisory
                ? dto.sectionChecks ?? const <RegistrationSectionCheckDto>[]
                : const <RegistrationSectionCheckDto>[])
            .map(
              (item) => RecommendationSectionCheck(
                sectionId: item.sectionId,
                eligibilityStatus: item.eligibilityStatus,
                conditions: List.unmodifiable(
                  item.result.checks.map(_mapCondition),
                ),
              ),
            ),
      ),
      availableClassCount: dto.sections.length,
    );
  }

  RecommendationCondition _mapCondition(RegistrationConditionDto item) =>
      RecommendationCondition(
        code: item.code,
        title: item.title,
        status: item.status,
        isBlocking: item.isBlocking,
        message: item.message,
        errorCode: item.errorCode,
      );

  Future<RecommendationOverview?> _getAcademicOverview() async {
    CurriculumDetails? curriculumDetails;
    AcademicProgressDetails? progressDetails;
    bool curriculumFailed = false;
    bool progressFailed = false;
    Object? firstError;

    // Một API lỗi mạng thì vẫn hiển thị dữ liệu thực từ API còn lại (nếu có).
    // Lỗi đăng nhập/quyền truy cập KHÔNG được che bằng dữ liệu bộ nhớ.
    try {
      curriculumDetails = await curriculum.getMyCurriculum();
    } catch (error) {
      if (_isAuthorizationError(error)) rethrow;
      curriculumFailed = true;
      firstError = error;
    }
    try {
      progressDetails = await progress.getMyProgress();
    } catch (error) {
      if (_isAuthorizationError(error)) rethrow;
      progressFailed = true;
      firstError ??= error;
    }

    if (curriculumFailed && progressFailed) {
      throw StateError('F04_AND_F23_FAILED: $firstError');
    }
    if (curriculumDetails == null && progressDetails == null) return null;

    // Chỉ dùng mã môn để đối chiếu trạng thái. Nếu trùng mã trong F23,
    // KHÔNG đoán trạng thái nào là chính xác.
    final progressByCode = <String, AcademicCourseProgress>{};
    final duplicateProgressCodes = <String>{};
    for (final item in progressDetails?.courses ?? <AcademicCourseProgress>[]) {
      final key = item.code.trim().toUpperCase();
      if (key.isEmpty) continue;
      if (progressByCode.containsKey(key)) duplicateProgressCodes.add(key);
      progressByCode[key] = item;
    }

    final output = <RecommendationCourse>[];
    if (curriculumDetails != null) {
      // Chỉ hiển thị các môn thuộc CTĐT do F04 trả về.
      for (final course in curriculumDetails.items) {
        final codeKey = course.code.trim().toUpperCase();
        final progressItem = duplicateProgressCodes.contains(codeKey)
            ? null
            : progressByCode[codeKey];
        output.add(
          RecommendationCourse(
            code: course.code,
            name: course.name,
            credits: course.credits,
            semester: course.semester,
            isRequired: course.isRequired,
            groupName: course.groupName,
            progressStatus: progressItem?.status,
            lastAcademicScore: progressItem?.scoreStatus == 'AVAILABLE'
                ? progressItem?.score
                : null,
            // TUYỆT ĐỐI không suy diễn eligibility từ NOT_STARTED/FAILED.
            eligibilityStatus: null,
            reasonCode: null,
            priorityRank: null,
          ),
        );
      }
    } else {
      // Nếu F04 chưa gán CTĐT nhưng F23 có dữ liệu, hiển thị nguồn F23,
      // KHÔNG gọi đây là danh sách môn được phép đăng ký.
      for (final course
          in progressDetails?.courses ?? <AcademicCourseProgress>[]) {
        output.add(
          RecommendationCourse(
            code: course.code,
            name: course.name,
            credits: course.credits,
            semester: course.semester,
            isRequired: course.isRequired,
            groupName: course.groupName,
            progressStatus: course.status,
            lastAcademicScore: course.scoreStatus == 'AVAILABLE'
                ? course.score
                : null,
          ),
        );
      }
    }

    final notes = <String>[];
    if (curriculumFailed) notes.add('Không tải được chương trình đào tạo F04.');
    if (progressFailed) notes.add('Không tải được tiến độ học tập F23.');
    if (curriculumDetails == null) notes.add('Chưa có thông tin CTĐT từ F04.');
    if (progressDetails == null) notes.add('Chưa có thông tin tiến độ từ F23.');
    if (duplicateProgressCodes.isNotEmpty) {
      notes.add(
        'Một số mã môn trùng trong F23 nên trạng thái học tập chưa được ghép.',
      );
    }

    return RecommendationOverview(
      courses: List.unmodifiable(output),
      hasCurriculum: curriculumDetails != null,
      hasProgress: progressDetails != null,
      curriculumName: curriculumDetails?.name,
      earnedCredits: progressDetails?.confirmedEarnedCredits,
      totalCredits: progressDetails?.confirmedTotalCredits,
      failedCourseCount: progressDetails?.courses
          .where((c) => c.status == 'FAILED')
          .length,
      curriculumVersion: curriculumDetails?.versionCode,
      partialMessage: notes.isEmpty ? null : notes.join(' '),
    );
  }
}

bool _isAuthorizationError(Object error) {
  final value = error.toString().toUpperCase();
  return value.contains('AUTH_REQUIRED') ||
      value.contains('UNAUTHENTICATED') ||
      value.contains('FORBIDDEN') ||
      value.contains('ACCOUNT_INACTIVE') ||
      value.contains('ACCOUNT_NOT_PROVISIONED');
}

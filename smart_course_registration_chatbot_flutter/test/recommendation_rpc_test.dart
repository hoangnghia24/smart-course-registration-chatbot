import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/data/curriculum_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/data/serverpod_recommendation_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/recommendation_screen.dart';

class _Curriculum implements CurriculumLookupRepository {
  @override
  Future<CurriculumDetails?> getMyCurriculum() async => null;
}

class _Progress implements AcademicProgressRepository {
  @override
  Future<AcademicProgressDetails?> getMyProgress() async => null;
}

class _Source implements RegistrationRecommendationSource {
  _Source(this.context, this.items);
  RegistrationContextDto context;
  List<RegistrationRecommendationDto> items;
  Object? failure;
  int recommendationCalls = 0;
  int? requestedTerm;

  @override
  Future<RegistrationContextDto> getRegistrationContext() async => context;

  @override
  Future<List<RegistrationRecommendationDto>> getRegistrationRecommendations(
    int termId,
  ) async {
    recommendationCalls++;
    requestedTerm = termId;
    if (failure != null) throw failure!;
    return items;
  }
}

RegistrationContextDto _context(String status, {int? termId}) =>
    RegistrationContextDto(
      status: status,
      serverTime: DateTime.utc(2026, 12, 6),
      term: termId == null
          ? null
          : AcademicTerm(
              id: termId,
              academicYear: '2026-2027',
              termName: 'HK1',
              status: 'ACTIVE',
              maxCreditsPerTerm: 24,
              startAt: DateTime.utc(2026, 9, 1),
              endAt: DateTime.utc(2027, 1, 31),
            ),
    );

RegistrationRecommendationDto _item(String code, String reasonCode) =>
    RegistrationRecommendationDto(
      courseId: code == 'CS101' ? 1 : 2,
      courseCode: code,
      courseName: 'Môn $code',
      credits: 3,
      curriculumSemester: 2,
      isRequired: reasonCode == 'RETAKE_REQUIRED',
      reasonCode: reasonCode,
      reason: 'Lý do từ Backend cho $code',
      sections: const [],
    );

ServerpodRecommendationRepository _repository(_Source source) =>
    ServerpodRecommendationRepository.fromRepositories(
      curriculum: _Curriculum(),
      progress: _Progress(),
      registration: source,
    );

void main() {
  test(
    'F24 maps the open term and backend reasons without F27 or eligibility',
    () async {
      final source = _Source(_context('OPEN', termId: 47), [
        _item('CS101', 'RETAKE_REQUIRED'),
        _item('CS102', 'ELECTIVE_RETAKE_OPTION'),
      ]);
      final overview = (await _repository(source).getOverview())!;
      expect(source.requestedTerm, 47);
      expect(overview.isOfficialRecommendation, isTrue);
      expect(overview.registrationWindowClosed, isFalse);
      expect(overview.courses.map((course) => course.code), ['CS101', 'CS102']);
      expect(overview.courses.map((course) => course.credits), [3, 3]);
      expect(overview.courses.map((course) => course.reasonCode), [
        'RETAKE_REQUIRED',
        'ELECTIVE_RETAKE_OPTION',
      ]);
      expect(overview.courses.first.explanations, [
        'Lý do từ Backend cho CS101',
      ]);
      expect(
        overview.courses.every((course) => course.eligible == null),
        isTrue,
      );
      expect(
        overview.courses.every((course) => course.priorityRank == null),
        isTrue,
      );
    },
  );

  test(
    'open empty result remains empty; closed window makes no suggestion RPC',
    () async {
      final empty = _Source(_context('OPEN', termId: 47), []);
      final emptyOverview = (await _repository(empty).getOverview())!;
      expect(emptyOverview.courses, isEmpty);
      expect(empty.recommendationCalls, 1);

      final closed = _Source(_context('CLOSED'), [
        _item('CS101', 'RETAKE_REQUIRED'),
      ]);
      final closedOverview = (await _repository(closed).getOverview())!;
      expect(closedOverview.registrationWindowClosed, isTrue);
      expect(closedOverview.courses, isEmpty);
      expect(closed.recommendationCalls, 0);
    },
  );

  test(
    'window closing between context and RPC is distinct from other errors',
    () async {
      final source = _Source(
        _context('OPEN', termId: 47),
        [],
      )..failure = AppException(code: 'REGISTRATION_CLOSED', message: 'closed');
      final closed = (await _repository(source).getOverview())!;
      expect(closed.registrationWindowClosed, isTrue);
      expect(closed.courses, isEmpty);
      source.failure = StateError('offline');
      await expectLater(_repository(source).getOverview(), throwsStateError);
    },
  );

  testWidgets('closed window and API error show distinct UI with retry', (
    tester,
  ) async {
    final source = _Source(_context('CLOSED'), []);
    await tester.pumpWidget(
      MaterialApp(home: RecommendationScreen(repository: _repository(source))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f24-window-closed')), findsOneWidget);
    expect(find.byKey(const ValueKey('f24-course-CS101')), findsNothing);

    source.context = _context('OPEN', termId: 47);
    source.failure = StateError('offline');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      MaterialApp(home: RecommendationScreen(repository: _repository(source))),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f24-error')), findsOneWidget);
    source.failure = null;
    source.items = [_item('CS101', 'ELECTIVE_RETAKE_OPTION')];
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('f24-error')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('f24-course-CS101')));
    expect(find.byKey(const ValueKey('f24-course-CS101')), findsOneWidget);
    expect(find.byKey(const ValueKey('f24-retake-CS101')), findsOneWidget);
    expect(find.byKey(const ValueKey('f24-priority-CS101')), findsNothing);
  });
}

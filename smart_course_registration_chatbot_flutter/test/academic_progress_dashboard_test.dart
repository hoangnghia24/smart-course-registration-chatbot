import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_dashboard_card.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/academic_progress_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/academic_progress_session_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/academic_progress/data/serverpod_academic_progress_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/curriculum_lookup/data/curriculum_lookup_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/data/serverpod_recommendation_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/recommendation/recommendation_screen.dart';

class _FakeRepository implements AcademicProgressRepository {
  _FakeRepository(this.load);
  final Future<AcademicProgressDetails?> Function() load;
  int calls = 0;

  @override
  Future<AcademicProgressDetails?> getMyProgress() {
    calls++;
    return load();
  }
}

class _EmptyCurriculum implements CurriculumLookupRepository {
  @override
  Future<CurriculumDetails?> getMyCurriculum() async => null;
}

ServerpodRecommendationRepository _recommendations(
  AcademicProgressRepository progress,
) => ServerpodRecommendationRepository.fromRepositories(
  curriculum: _EmptyCurriculum(),
  progress: progress,
);

AcademicProgressDetails _credits(double earned, double total) =>
    AcademicProgressDetails(
      totalCredits: total,
      earnedCredits: earned,
      remainingCredits: total - earned,
      creditStatus: 'CONFIRMED',
      gpaStatus: 'NO_DATA',
      courses: const [],
    );

const _confirmed = AcademicProgressDetails(
  totalCredits: 150.5,
  earnedCredits: 86.5,
  remainingCredits: 64,
  creditStatus: 'CONFIRMED',
  gpaStatus: 'NO_DATA',
  courses: [],
);

Future<void> _show(
  WidgetTester tester,
  AcademicProgressRepository repository,
) async {
  await tester.pumpWidget(
    AcademicProgressRepositoryScope(
      repository: repository,
      child: const MaterialApp(
        home: Scaffold(body: AcademicProgressDashboardCard()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _showDashboardAndF24(
  WidgetTester tester,
  AcademicProgressSessionRepository session,
) async {
  final recommendations = _recommendations(session);
  await tester.pumpWidget(
    AcademicProgressRepositoryScope(
      repository: session,
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                const AcademicProgressDashboardCard(),
                TextButton(
                  key: const ValueKey('open-f24'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecommendationScreen(
                        repository: recommendations,
                      ),
                    ),
                  ),
                  child: const Text('Open F24'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Dashboard, F23 and F24 share one progress request', (
    tester,
  ) async {
    final source = _FakeRepository(() async => _confirmed);
    final session = AcademicProgressSessionRepository(source);
    await _showDashboardAndF24(tester, session);
    expect(source.calls, 1);
    await tester.tap(find.byKey(const ValueKey('dashboard-academic-progress')));
    await tester.pumpAndSettle();
    expect(find.byType(AcademicProgressScreen), findsOneWidget);
    expect(source.calls, 1);
    await tester.tap(find.byKey(const ValueKey('f23-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-f24')));
    await tester.pumpAndSettle();
    expect(find.textContaining('86.5/150.5 tín chỉ'), findsOneWidget);
    expect(source.calls, 1);
  });

  testWidgets('F24 opened first shares its snapshot with Dashboard and F23', (
    tester,
  ) async {
    final source = _FakeRepository(() async => _credits(86.25, 150.5));
    final session = AcademicProgressSessionRepository(source);
    await tester.pumpWidget(
      MaterialApp(
        home: RecommendationScreen(repository: _recommendations(session)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('86.25/150.5 tín chỉ'), findsOneWidget);
    expect(source.calls, 1);
    await _showDashboardAndF24(tester, session);
    expect(find.text('86.25'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dashboard-academic-progress')));
    await tester.pumpAndSettle();
    expect(source.calls, 1);
  });

  test(
    'Concurrent Dashboard, F23 and F24 loads use one in-flight request',
    () async {
      final pending = Completer<AcademicProgressDetails?>();
      final source = _FakeRepository(() => pending.future);
      final session = AcademicProgressSessionRepository(source);
      final dashboard = session.getMyProgress();
      final f23 = session.getMyProgress();
      final f24 = _recommendations(session).getOverview();
      await Future<void>.delayed(Duration.zero);
      expect(source.calls, 1);
      pending.complete(_confirmed);
      expect(await dashboard, _confirmed);
      expect(await f23, _confirmed);
      expect((await f24)?.earnedCredits, 86.5);
      expect(session.snapshot, _confirmed);
    },
  );

  testWidgets('F24 retry refreshes shared snapshot after failed request', (
    tester,
  ) async {
    var sourceCalls = 0;
    final source = _FakeRepository(() async {
      if (sourceCalls++ == 0) throw StateError('network');
      return _confirmed;
    });
    final session = AcademicProgressSessionRepository(source);
    await tester.pumpWidget(
      MaterialApp(
        home: RecommendationScreen(repository: _recommendations(session)),
      ),
    );
    await tester.pumpAndSettle();
    expect(source.calls, 1);
    expect(find.byKey(const ValueKey('f24-unavailable')), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.textContaining('86.5/150.5 tín chỉ'), findsOneWidget);
    expect(source.calls, 2);
    expect(session.snapshot?.earnedCredits, 86.5);
    await _showDashboardAndF24(tester, session);
    expect(find.text('86.5'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('dashboard-academic-progress')));
    await tester.pumpAndSettle();
    expect(source.calls, 2);
  });

  testWidgets(
    'F24 pull refresh updates the shared Dashboard and F23 snapshot',
    (
      tester,
    ) async {
      var calls = 0;
      final source = _FakeRepository(
        () async =>
            ++calls == 1 ? _credits(86.5, 150.5) : _credits(90.5, 150.5),
      );
      final session = AcademicProgressSessionRepository(source);
      await tester.pumpWidget(
        MaterialApp(
          home: RecommendationScreen(repository: _recommendations(session)),
        ),
      );
      await tester.pumpAndSettle();
      expect(source.calls, 1);
      await tester.drag(
        find.byKey(const ValueKey('f24-scroll')),
        const Offset(0, 350),
      );
      await tester.pumpAndSettle();
      expect(source.calls, 2);
      expect(find.textContaining('90.5/150.5 tín chỉ'), findsOneWidget);
      expect(session.snapshot?.earnedCredits, 90.5);
      await _showDashboardAndF24(tester, session);
      expect(find.text('90.5'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('dashboard-academic-progress')),
      );
      await tester.pumpAndSettle();
      expect(source.calls, 2);
    },
  );

  testWidgets('Dashboard hiển thị tín chỉ thật, mở F23 dùng chung request', (
    tester,
  ) async {
    final source = _FakeRepository(() async => _confirmed);
    final session = AcademicProgressSessionRepository(source);
    await _show(tester, session);
    expect(find.text('86.5'), findsOneWidget);
    expect(find.text('150.5'), findsOneWidget);
    expect(find.text('64'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('dashboard-progress-bar')),
      findsOneWidget,
    );
    expect(source.calls, 1);

    await tester.tap(find.text('Xem kết quả học tập'));
    await tester.pumpAndSettle();
    expect(find.byType(AcademicProgressScreen), findsOneWidget);
    expect(source.calls, 1);
  });

  testWidgets('Dashboard giữ số 0 đã xác nhận và không có GPA giả', (
    tester,
  ) async {
    await _show(
      tester,
      _FakeRepository(
        () async => const AcademicProgressDetails(
          totalCredits: 150,
          earnedCredits: 0,
          remainingCredits: 150,
          creditStatus: 'CONFIRMED',
          gpaStatus: 'NO_DATA',
          courses: [],
        ),
      ),
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('GPA'), findsNothing);
  });

  testWidgets('Dashboard hoàn thành toàn bộ hiển thị tiến độ 100%', (
    tester,
  ) async {
    await _show(
      tester,
      _FakeRepository(
        () async => const AcademicProgressDetails(
          totalCredits: 150,
          earnedCredits: 150,
          remainingCredits: 0,
          creditStatus: 'CONFIRMED',
          gpaStatus: 'NO_DATA',
          courses: [],
        ),
      ),
    );
    final bar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('dashboard-progress-bar')),
    );
    expect(bar.value, 1);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Dashboard không chia cho 0 hoặc vượt giới hạn thanh tiến độ', (
    tester,
  ) async {
    await _show(tester, _FakeRepository(() async => _credits(0, 0)));
    expect(find.text('0'), findsNWidgets(3));
    expect(find.byKey(const ValueKey('dashboard-progress-bar')), findsNothing);

    await _show(tester, _FakeRepository(() async => _credits(160, 150)));
    final bar = tester.widget<LinearProgressIndicator>(
      find.byKey(const ValueKey('dashboard-progress-bar')),
    );
    expect(bar.value, 1);
    expect(find.text('160'), findsOneWidget);
  });

  testWidgets('Dashboard ẩn số khi creditStatus không xác định', (
    tester,
  ) async {
    await _show(
      tester,
      _FakeRepository(
        () async => const AcademicProgressDetails(
          totalCredits: 150,
          earnedCredits: 86,
          remainingCredits: 64,
          creditStatus: 'UNKNOWN',
          gpaStatus: 'NO_DATA',
          courses: [],
        ),
      ),
    );
    expect(find.text('86'), findsNothing);
    expect(find.text('150'), findsNothing);
    expect(find.byKey(const ValueKey('dashboard-progress-bar')), findsNothing);
    expect(
      find.byKey(const ValueKey('dashboard-credit-status')),
      findsOneWidget,
    );
  });

  testWidgets('Dashboard ẩn mọi số khi POLICY_PENDING', (tester) async {
    await _show(
      tester,
      _FakeRepository(
        () async => const AcademicProgressDetails(
          totalCredits: 150,
          earnedCredits: 86,
          remainingCredits: 64,
          creditStatus: 'POLICY_PENDING',
          gpaStatus: 'NO_DATA',
          courses: [],
        ),
      ),
    );
    expect(find.text('86'), findsNothing);
    expect(find.text('150'), findsNothing);
    expect(find.byKey(const ValueKey('dashboard-progress-bar')), findsNothing);
    expect(find.textContaining('quy tắc môn tự chọn'), findsOneWidget);
  });

  testWidgets('Dashboard loading, lỗi và retry thành công', (tester) async {
    final pending = Completer<AcademicProgressDetails?>();
    var calls = 0;
    final source = _FakeRepository(() {
      calls++;
      if (calls == 1) return pending.future;
      return Future.value(_confirmed);
    });
    await tester.pumpWidget(
      AcademicProgressRepositoryScope(
        repository: AcademicProgressSessionRepository(source),
        child: const MaterialApp(
          home: Scaffold(body: AcademicProgressDashboardCard()),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('dashboard-progress-loading')),
      findsOneWidget,
    );
    pending.completeError(Exception('network'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('dashboard-progress-error')),
      findsOneWidget,
    );
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('86.5'), findsOneWidget);
    expect(source.calls, 2);
  });

  testWidgets('Dashboard empty không tạo số 0', (tester) async {
    await _show(tester, _FakeRepository(() async => null));
    expect(
      find.byKey(const ValueKey('dashboard-progress-empty')),
      findsOneWidget,
    );
    expect(find.text('0'), findsNothing);
  });

  test('Cache gộp request, refresh và clear loại response cũ', () async {
    final old = Completer<AcademicProgressDetails?>();
    final source = _FakeRepository(() => old.future);
    final session = AcademicProgressSessionRepository(source);
    final first = session.getMyProgress();
    final same = session.getMyProgress();
    expect(source.calls, 1);
    expect(identical(first, same), isTrue);
    session.clear();

    final newSource = Completer<AcademicProgressDetails?>();
    // A second session models logout/account switch; the old response is isolated.
    final next = AcademicProgressSessionRepository(
      _FakeRepository(() => newSource.future),
    );
    final current = next.getMyProgress();
    newSource.complete(_confirmed);
    expect(await current, _confirmed);
    old.complete(
      const AcademicProgressDetails(
        creditStatus: 'CONFIRMED',
        gpaStatus: 'NO_DATA',
        courses: [],
      ),
    );
    await first;
    expect(session.snapshot, isNull);
    expect(next.snapshot, _confirmed);
    expect(await next.getMyProgress(), _confirmed);
    await next.refresh();
    expect(next.hasLoaded, isTrue);
  });

  test('Mapper giữ số tín chỉ thập phân từ DTO', () async {
    final repository = ServerpodAcademicProgressRepository.fromRpc(
      () async => AcademicProgressDto(
        curriculumVersionId: 1,
        totalCredits: 150.5,
        earnedCredits: 86.25,
        remainingCredits: 64.25,
        creditStatus: 'CONFIRMED',
        gpaStatus: 'NO_DATA',
        courses: [],
      ),
    );
    final details = await repository.getMyProgress();
    expect(details?.totalCredits, 150.5);
    expect(details?.earnedCredits, 86.25);
    expect(details?.remainingCredits, 64.25);
  });
}

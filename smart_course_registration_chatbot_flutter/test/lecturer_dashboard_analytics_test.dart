import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/grade_entry/data/grade_entry_view_models.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer/lecturer_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/data/lecturer_timetable_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/lecturer_timetable_repository_scope.dart';

const lecturer = F01User(
  accountId: 51,
  role: F01Role.lecturer,
  status: 'active',
  name: 'Giảng viên kiểm thử',
  lecturerCode: 'GV051',
);
final now = DateTime.utc(2026, 12, 2, 17); // 03/12 tại Việt Nam.

AcademicTerm term(int id, DateTime start, DateTime end) => AcademicTerm(
  id: id,
  academicYear: '2026–2027',
  termName: 'Học kỳ $id',
  status: 'ACTIVE',
  maxCreditsPerTerm: 24,
  startAt: start,
  endAt: end,
  phase1StartAt: start,
  phase1EndAt: end,
);

CourseSectionDto section(
  int id,
  int termId,
  int enrollment,
  int capacity, {
  String status = 'OPEN',
  String? name,
}) => CourseSectionDto(
  id: id,
  sectionCode: 'SEC-$id',
  courseId: id,
  courseCode: 'CODE-$id',
  courseName: name ?? 'Học phần $id',
  credits: 3,
  termId: termId,
  academicYear: '2026–2027',
  termName: 'Học kỳ $termId',
  teachingPhase: 1,
  lecturerId: 51,
  lecturerCode: 'GV051',
  capacity: capacity,
  minimumEnrollment: 0,
  reservedSeats: 0,
  currentEnrollment: enrollment,
  availableSeats: capacity - enrollment,
  autoAssignmentCapacity: capacity,
  status: status,
  timetable: [
    TimetableSlotDto(
      dayOfWeek: 4,
      startPeriod: 2,
      endPeriod: 4,
      room: 'A5-301',
    ),
  ],
);

class TeachingRepository implements LecturerTimetableRepository {
  TeachingRepository(this.terms, this.sections);
  final List<AcademicTerm> terms;
  final List<CourseSectionDto> sections;
  bool fail = false;
  int sectionCalls = 0;

  @override
  Future<List<AcademicTerm>> getTerms() async {
    if (fail) throw StateError('offline');
    return terms;
  }

  @override
  Future<List<CourseSectionDto>> getMyTeachingSections() async {
    sectionCalls++;
    if (fail) throw StateError('offline');
    return sections;
  }
}

class WindowsRepository implements GradeEntryRepository {
  final states = <int, GradeWindowStatus>{};
  final failures = <int>{};
  final calls = <int>[];

  @override
  Future<GradeWindowStatus> status(int sectionId) async {
    calls.add(sectionId);
    if (failures.contains(sectionId)) throw StateError('offline');
    return states[sectionId]!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

GradeWindowStatus window(int id, String state) => GradeWindowStatus(
  sectionId: id,
  state: state,
  serverNow: now,
  canUpload: state == 'extension' || state == 'reopened',
  canExtend: false,
  startAt: DateTime.utc(2026, 12, 1),
  endAt: DateTime.utc(2026, 12, 5),
  extensionEndAt: state == 'extension' ? DateTime.utc(2026, 12, 8) : null,
  reopenEndAt: state == 'reopened' ? DateTime.utc(2026, 12, 10) : null,
);

Future<void> pumpDashboard(
  WidgetTester tester,
  TeachingRepository teaching,
  WindowsRepository grades, {
  F01User? user = lecturer,
  double width = 393,
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    LecturerTimetableRepositoryScope(
      repository: teaching,
      child: GradeEntryRepositoryScope(
        repository: grades,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: LecturerDashboard(authenticatedUser: user, now: () => now),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final first = term(1, DateTime.utc(2026, 12, 1), DateTime.utc(2027, 1, 31));
  final second = term(2, DateTime.utc(2027, 2, 1), DateTime.utc(2027, 5, 31));

  testWidgets('without a verified lecturer, no mock or protected RPC is used', (
    tester,
  ) async {
    final teaching = TeachingRepository([first], [section(1, 1, 23, 40)]);
    await pumpDashboard(tester, teaching, WindowsRepository(), user: null);
    expect(teaching.sectionCalls, 0);
    expect(
      find.text('Chưa có phiên giảng viên được xác thực.'),
      findsOneWidget,
    );
    expect(find.text('Nhu cầu mở lớp'), findsNothing);
    expect(find.text('Chức năng nhanh'), findsNothing);
  });

  testWidgets(
    'real enrollment visits exclude cancelled sections and show today schedule',
    (tester) async {
      final teaching = TeachingRepository(
        [first],
        [
          section(1, 1, 23, 40),
          section(
            2,
            1,
            10,
            20,
            name:
                'Học phần với tên dài để kiểm tra cách xuống dòng của biểu đồ sĩ số',
          ),
          section(3, 1, 99, 100, status: 'CANCELLED'),
        ],
      );
      final grades = WindowsRepository()
        ..states[1] = window(1, 'extension')
        ..states[2] = window(2, 'reopened');
      await pumpDashboard(tester, teaching, grades);
      expect(find.text('Lượt sinh viên'), findsOneWidget);
      expect(find.text('33'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.textContaining('23/40'), findsOneWidget);
      expect(find.textContaining('10/20'), findsOneWidget);
      expect(find.textContaining('99/100'), findsNothing);
      expect(find.textContaining('Tiết 2–4'), findsWidgets);
      await tester.ensureVisible(
        find.byKey(const ValueKey('lecturer-grade-window-card')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đang gia hạn'), findsOneWidget);
      expect(find.text('Được mở lại'), findsOneWidget);
      expect(find.textContaining('Gia hạn đến:'), findsOneWidget);
      expect(find.textContaining('Mở lại đến:'), findsOneWidget);
      expect(grades.calls, containsAll([1, 2]));
    },
  );

  testWidgets(
    'term selection updates counts and loads only its grade windows',
    (tester) async {
      final teaching = TeachingRepository(
        [first, second],
        [
          section(1, 1, 23, 40),
          section(4, 2, 9, 20),
        ],
      );
      final grades = WindowsRepository()
        ..states[1] = window(1, 'open')
        ..states[4] = window(4, 'upcoming');
      await pumpDashboard(tester, teaching, grades);
      await tester.tap(find.byKey(const ValueKey('lecturer-term-selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2026–2027 · Học kỳ 2').last);
      await tester.pumpAndSettle();
      expect(find.text('9'), findsOneWidget);
      expect(find.textContaining('9/20'), findsOneWidget);
      expect(find.textContaining('23/40'), findsNothing);
      expect(grades.calls.last, 4);
    },
  );

  testWidgets('load error can retry without inventing statistics', (
    tester,
  ) async {
    final teaching = TeachingRepository([first], [section(1, 1, 23, 40)])
      ..fail = true;
    await pumpDashboard(tester, teaching, WindowsRepository());
    expect(
      find.text('Không tải được học kỳ và lớp phụ trách.'),
      findsOneWidget,
    );
    expect(find.text('—'), findsWidgets);
    teaching.fail = false;
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('lecturer-term-card')),
        matching: find.text('Thử lại'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('23/40'), findsOneWidget);
  });

  testWidgets(
    'responsive widths and text scales keep cards and scrolling valid',
    (tester) async {
      final teaching = TeachingRepository([first], [section(1, 1, 23, 40)]);
      final grades = WindowsRepository()..states[1] = window(1, 'open');
      for (final width in [320.0, 360.0, 393.0, 432.0]) {
        for (final scale in [1.0, 1.3, 2.0]) {
          await pumpDashboard(
            tester,
            teaching,
            grades,
            width: width,
            scale: scale,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '$width px, ${scale}x',
          );
          await tester.ensureVisible(
            find.byKey(const ValueKey('lecturer-grade-window-card')),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$width px, ${scale}x scrolled',
          );
        }
      }
    },
  );
}

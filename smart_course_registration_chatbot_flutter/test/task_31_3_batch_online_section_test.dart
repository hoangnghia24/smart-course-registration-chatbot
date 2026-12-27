import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/serverpod_section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_batch_form_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_form_validator.dart';

class _FakeBatchSectionRepo extends SectionManagementRepository {
  _FakeBatchSectionRepo({
    required this.terms,
    required this.coursesByTerm,
    required this.onCreateBatch,
  });

  final List<AdminSectionTermOption> terms;
  final Map<int, List<AdminSectionCourseOption>> coursesByTerm;
  final Future<List<AdminCourseSection>> Function(AdminSectionBatchInput input)
  onCreateBatch;

  final List<AdminSectionBatchInput> batchCalls = [];

  @override
  bool get supportsBatchCreation => true;

  @override
  bool get supportsLecturerCatalog => true;

  @override
  Future<List<AdminSectionTermOption>> getTerms() async => terms;

  @override
  Future<List<AdminSectionCourseOption>> getTermCourses(int termId) async =>
      coursesByTerm[termId] ?? const [];

  @override
  Future<List<AdminSectionLecturerOption>> getEligibleLecturers({
    required int courseId,
    required int termId,
  }) async => const [
    AdminSectionLecturerOption(id: 7, code: 'GV01', name: 'TS. Nguyễn Văn A'),
  ];

  @override
  Future<List<AdminCourseSection>> createSectionsBatch(
    AdminSectionBatchInput input,
  ) {
    batchCalls.add(input);
    return onCreateBatch(input);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

CourseSectionDto _rpcSection({
  required int id,
  required String code,
  required String deliveryMode,
}) => CourseSectionDto(
  id: id,
  sectionCode: code,
  courseId: 1,
  courseCode: 'CS101',
  courseName: 'Nhập môn lập trình',
  credits: 3,
  termId: 1,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 7,
  lecturerCode: 'GV01',
  lecturerName: 'TS. Nguyễn Văn A',
  capacity: 40,
  minimumEnrollment: 10,
  reservedSeats: 0,
  currentEnrollment: 0,
  availableSeats: 40,
  autoAssignmentCapacity: 0,
  status: 'DRAFT',
  deliveryMode: deliveryMode,
  timetable: const [],
);

AdminCourseSection _adminSection({
  required int id,
  required String code,
  required String deliveryMode,
}) => AdminCourseSection(
  id: id,
  sectionCode: code,
  courseId: 1,
  courseCode: 'CS101',
  courseName: 'Nhập môn lập trình',
  credits: 3,
  termId: 1,
  academicYear: '2026-2027',
  termName: 'HK1',
  teachingPhase: 1,
  lecturerId: 7,
  lecturerCode: 'GV01',
  lecturerName: 'TS. Nguyễn Văn A',
  capacity: 40,
  minimumEnrollment: 10,
  status: 'DRAFT',
  deliveryMode: deliveryMode,
  timetable: const [],
);

Future<void> _chooseLecturer(WidgetTester tester) async {
  final tile = find.byKey(const ValueKey('f11-batch-lecturer-7'));
  await tester.scrollUntilVisible(
    tile,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

void main() {
  const term1 = AdminSectionTermOption(
    id: 1,
    academicYear: '2026-2027',
    termName: 'HK1',
    status: 'ACTIVE',
  );
  const term2 = AdminSectionTermOption(
    id: 2,
    academicYear: '2026-2027',
    termName: 'HK2',
    status: 'ACTIVE',
  );
  const onlineCourse = AdminSectionCourseOption(
    id: 10,
    code: 'CS101',
    name: 'Lý thuyết Tin học',
    credits: 3,
    isActive: true,
    canOpenOnline: true,
  );
  const onsiteOnlyCourse = AdminSectionCourseOption(
    id: 20,
    code: 'CS202',
    name: 'Thực hành Mạng máy tính',
    credits: 3,
    isActive: true,
    canOpenOnline: false,
  );
  // Missing/unspecified canOpenOnline defaults to false (never inferred)
  const unspecifiedOnlineCourse = AdminSectionCourseOption(
    id: 30,
    code: 'CS303',
    name: 'Kỹ thuật phần mềm',
    credits: 3,
    isActive: true,
  );

  group('TASK 31.3 — Batch deliveryMode repository & validator', () {
    test(
      'ServerpodSectionManagementRepository forwards ONSITE/ONLINE deliveryMode and rejects invalid values',
      () async {
        CourseSectionBatchInput? captured;
        final repo = ServerpodSectionManagementRepository.fromRpc(
          getSections:
              ({
                termId,
                teachingPhase,
                courseId,
                lecturerId,
                status,
                query,
                required page,
                required pageSize,
              }) async => CourseSectionPageDto(
                items: const [],
                total: 0,
                page: page,
                pageSize: pageSize,
              ),
          getSectionDetails: (_) async =>
              _rpcSection(id: 1, code: 'CS101-01', deliveryMode: 'ONSITE'),
          createSection: (_) async =>
              _rpcSection(id: 1, code: 'CS101-01', deliveryMode: 'ONSITE'),
          createSectionsBatch: (input) async {
            captured = input;
            return [
              _rpcSection(
                id: 101,
                code: 'CS101-01',
                deliveryMode: input.deliveryMode ?? 'ONSITE',
              ),
              _rpcSection(
                id: 102,
                code: 'CS101-02',
                deliveryMode: input.deliveryMode ?? 'ONSITE',
              ),
            ];
          },
          updateSection: (_) async =>
              _rpcSection(id: 1, code: 'CS101-01', deliveryMode: 'ONSITE'),
          openSection: (_) async =>
              _rpcSection(id: 1, code: 'CS101-01', deliveryMode: 'ONSITE'),
          closeSection: (_) async =>
              _rpcSection(id: 1, code: 'CS101-01', deliveryMode: 'ONSITE'),
          cancelSection: (_, {reason}) async =>
              _rpcSection(id: 1, code: 'CS101-01', deliveryMode: 'ONSITE'),
          getTerms: () async => const [],
          getCoursesPage: (_, _) async => const [],
          searchCourses: (_, _, _) async => const [],
        );

        // Default ONSITE
        final onsite = await repo.createSectionsBatch(
          const AdminSectionBatchInput(
            termId: 1,
            courseId: 10,
            teachingPhase: 1,
            count: 2,
            lecturerIds: [],
            capacity: 40,
            minimumEnrollment: 10,
          ),
        );
        expect(captured?.deliveryMode, 'ONSITE');
        expect(onsite.every((s) => !s.isOnline), isTrue);

        // ONLINE
        final online = await repo.createSectionsBatch(
          const AdminSectionBatchInput(
            termId: 1,
            courseId: 10,
            teachingPhase: 1,
            count: 2,
            lecturerIds: [],
            capacity: 40,
            minimumEnrollment: 10,
            deliveryMode: 'ONLINE',
          ),
        );
        expect(captured?.deliveryMode, 'ONLINE');
        expect(online.every((s) => s.isOnline), isTrue);

        // Invalid deliveryMode rejected
        await expectLater(
          () => repo.createSectionsBatch(
            const AdminSectionBatchInput(
              termId: 1,
              courseId: 10,
              teachingPhase: 1,
              count: 2,
              lecturerIds: [7],
              capacity: 40,
              minimumEnrollment: 10,
              deliveryMode: 'HYBRID',
            ),
          ),
          throwsArgumentError,
        );

        expect(
          SectionFormValidator.validateBatch(
            const AdminSectionBatchInput(
              termId: 1,
              courseId: 10,
              teachingPhase: 1,
              count: 2,
              lecturerIds: [7],
              capacity: 40,
              minimumEnrollment: 10,
              deliveryMode: 'HYBRID',
            ),
          ),
          isNotNull,
        );
      },
    );
  });

  group('TASK 31.3 — SectionBatchFormScreen deliveryMode UI & guards', () {
    testWidgets(
      'defaults to ONSITE, allows ONLINE when canOpenOnline=true, displays Trực tuyến on created summary, and blocks double submit',
      (tester) async {
        final completer = Completer<List<AdminCourseSection>>();
        final repo = _FakeBatchSectionRepo(
          terms: const [term1],
          coursesByTerm: const {
            1: [onlineCourse, onsiteOnlyCourse],
          },
          onCreateBatch: (_) => completer.future,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SectionBatchFormScreen(
              repository: repo,
              initialTermId: 1,
              initialCourseId: onlineCourse.id,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final onsiteChip = tester.widget<ChoiceChip>(
          find.byKey(const ValueKey('f11-batch-delivery-onsite')),
        );
        final onlineChip = tester.widget<ChoiceChip>(
          find.byKey(const ValueKey('f11-batch-delivery-online')),
        );
        expect(onsiteChip.selected, isTrue);
        expect(onlineChip.selected, isFalse);
        expect(onlineChip.onSelected, isNotNull);

        // Select ONLINE
        await tester.tap(
          find.byKey(const ValueKey('f11-batch-delivery-online')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('f11-batch-delivery-online-note')),
          findsOneWidget,
        );

        await _chooseLecturer(tester);

        // Double tap save -> only 1 RPC call
        final saveBtn = find.byKey(const ValueKey('f11-batch-save'));
        await tester.tap(saveBtn);
        await tester.pump();
        await tester.tap(saveBtn);
        await tester.pump();

        expect(repo.batchCalls, hasLength(1));
        expect(repo.batchCalls.single.deliveryMode, 'ONLINE');

        // Complete -> shows Trực tuyến pill on created sections
        completer.complete([
          _adminSection(id: 101, code: 'CS101-01', deliveryMode: 'ONLINE'),
          _adminSection(id: 102, code: 'CS101-02', deliveryMode: 'ONLINE'),
        ]);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('f11-batch-result-card')),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('f11-batch-result-card')),
          findsOneWidget,
        );
        expect(find.text('CS101-01'), findsOneWidget);
        expect(find.text('CS101-02'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('f11-batch-result-card')),
            matching: find.text('Trực tuyến'),
          ),
          findsNWidgets(2),
        );
      },
    );

    testWidgets(
      'locks ONLINE when canOpenOnline=false or unspecified, and resets ONLINE to ONSITE on course or term change',
      (tester) async {
        final repo = _FakeBatchSectionRepo(
          terms: const [term1, term2],
          coursesByTerm: const {
            1: [onlineCourse, onsiteOnlyCourse, unspecifiedOnlineCourse],
            2: [
              // Same course id=10 in term2 but canOpenOnline=false
              AdminSectionCourseOption(
                id: 10,
                code: 'CS101',
                name: 'Lý thuyết Tin học',
                credits: 3,
                isActive: true,
                canOpenOnline: false,
              ),
            ],
          },
          onCreateBatch: (input) async => [
            _adminSection(
              id: 201,
              code: 'CS202-01',
              deliveryMode: input.deliveryMode,
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SectionBatchFormScreen(
              repository: repo,
              initialTermId: 1,
              initialCourseId: onlineCourse.id,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Choose ONLINE for onlineCourse
        await tester.tap(
          find.byKey(const ValueKey('f11-batch-delivery-online')),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ChoiceChip>(
                find.byKey(const ValueKey('f11-batch-delivery-online')),
              )
              .selected,
          isTrue,
        );

        // Switch to onsiteOnlyCourse -> automatically resets to ONSITE and locks ONLINE
        await tester.tap(find.byKey(const ValueKey('f11-batch-pick-course')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Thực hành Mạng máy tính'));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<ChoiceChip>(
                find.byKey(const ValueKey('f11-batch-delivery-onsite')),
              )
              .selected,
          isTrue,
        );
        expect(
          tester
              .widget<ChoiceChip>(
                find.byKey(const ValueKey('f11-batch-delivery-online')),
              )
              .onSelected,
          isNull,
        );
        expect(
          find.byKey(const ValueKey('f11-batch-delivery-online-locked')),
          findsOneWidget,
        );

        // Switch to unspecifiedOnlineCourse -> still locked to ONSITE
        await tester.tap(find.byKey(const ValueKey('f11-batch-pick-course')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kỹ thuật phần mềm'));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ChoiceChip>(
                find.byKey(const ValueKey('f11-batch-delivery-online')),
              )
              .onSelected,
          isNull,
        );

        // Switch back to onlineCourse, pick ONLINE, then change term to term2 -> resets to ONSITE
        await tester.tap(find.byKey(const ValueKey('f11-batch-pick-course')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lý thuyết Tin học'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('f11-batch-delivery-online')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('f11-batch-term-dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('HK2 · 2026-2027').last);
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<ChoiceChip>(
                find.byKey(const ValueKey('f11-batch-delivery-onsite')),
              )
              .selected,
          isTrue,
        );
        expect(
          tester
              .widget<ChoiceChip>(
                find.byKey(const ValueKey('f11-batch-delivery-online')),
              )
              .onSelected,
          isNull,
        );

        // Submitting sends ONSITE
        await _chooseLecturer(tester);
        await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
        await tester.pumpAndSettle();
        expect(repo.batchCalls.single.deliveryMode, 'ONSITE');
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('f11-batch-result-card')),
            matching: find.text('Trực tuyến'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'displays ONLINE_NOT_ALLOWED error message from Backend cleanly in f11-batch-error',
      (tester) async {
        final repo = _FakeBatchSectionRepo(
          terms: const [term1],
          coursesByTerm: const {
            1: [onlineCourse],
          },
          onCreateBatch: (_) async {
            throw AppException(
              code: 'ONLINE_NOT_ALLOWED',
              message: 'Môn học này không cho phép mở lớp trực tuyến.',
            );
          },
        );

        await tester.pumpWidget(
          MaterialApp(
            home: SectionBatchFormScreen(
              repository: repo,
              initialTermId: 1,
              initialCourseId: onlineCourse.id,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('f11-batch-delivery-online')),
        );
        await tester.pumpAndSettle();
        await _chooseLecturer(tester);
        await tester.tap(find.byKey(const ValueKey('f11-batch-save')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('f11-batch-error')), findsOneWidget);
        expect(
          find.text('Môn học này không cho phép mở lớp trực tuyến.'),
          findsOneWidget,
        );
      },
    );
  });
}

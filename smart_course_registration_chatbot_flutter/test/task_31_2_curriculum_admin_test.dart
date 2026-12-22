import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/open_app_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/core/navigation/app_navigation.dart';
import 'package:smart_course_registration_chatbot_flutter/core/navigation/app_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/curriculum_management/curriculum_management_quick_access.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/curriculum_management/data/curriculum_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/curriculum_management/data/curriculum_management_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/curriculum_management/data/serverpod_curriculum_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/curriculum_management/domain/managed_curriculum.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/curriculum_management/presentation/curriculum_management_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/curriculum_management/presentation/curriculum_version_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/f01_auth_scope.dart';

class _FakeCurriculumRepo implements CurriculumManagementRepository {
  _FakeCurriculumRepo({
    this.listLoader,
    this.versionLoader,
    this.saveHandler,
  });

  Future<List<ManagedCurriculum>> Function(String query)? listLoader;
  Future<ManagedCurriculumVersionDetail> Function(int versionId)? versionLoader;
  Future<ManagedCurriculumVersionDetail> Function(
    ManagedCurriculumVersionDetail version,
    int expectedRevision,
  )?
  saveHandler;

  final List<String> listQueries = [];
  final List<int> versionRequests = [];
  final List<({ManagedCurriculumVersionDetail version, int expectedRevision})>
  saveCalls = [];

  @override
  Future<List<ManagedCurriculum>> listCurriculums({String query = ''}) {
    listQueries.add(query);
    return listLoader?.call(query) ?? Future.value(const []);
  }

  @override
  Future<ManagedCurriculumVersionDetail> getVersionById(int versionId) {
    versionRequests.add(versionId);
    return versionLoader!.call(versionId);
  }

  @override
  Future<ManagedCurriculumVersionDetail> saveDraftVersion(
    ManagedCurriculumVersionDetail version, {
    required int expectedRevision,
  }) {
    saveCalls.add((version: version, expectedRevision: expectedRevision));
    return saveHandler!.call(version, expectedRevision);
  }
}

ManagedCurriculumVersionDetail _sampleDetail({
  int id = 12,
  F07VersionStatus status = F07VersionStatus.draft,
  int revision = 3,
  String blockName = 'Kiến thức đại cương',
}) => ManagedCurriculumVersionDetail(
  summary: ManagedCurriculumVersionSummary(
    id: id,
    curriculumId: 3,
    versionCode: 'V2027',
    effectiveYear: 2027,
    status: status,
    totalCreditsRequired: 150,
  ),
  curriculumName: 'Công nghệ thông tin',
  curriculumCode: 'CNTT',
  revision: revision,
  blocks: [
    ManagedKnowledgeBlock(
      id: 1,
      code: 'DC',
      name: blockName,
      displayOrder: 1,
      requiredCredits: 6,
      items: const [
        ManagedCourseItem(
          courseId: 101,
          courseCode: 'CS101',
          courseName: 'Nhập môn lập trình',
          credits: 3,
          semester: 1,
          isRequired: true,
          itemOrder: 1,
        ),
        ManagedCourseItem(
          courseId: 102,
          courseCode: 'CS102',
          courseName: 'Cấu trúc dữ liệu',
          credits: 3,
          semester: 2,
          isRequired: true,
          itemOrder: 2,
        ),
      ],
    ),
  ],
);

void main() {
  group('TASK 31.2 — Admin Drawer, route & role guard', () {
    test(
      'destinationsByRole includes adminCurricula only for Admin, never Student or Lecturer',
      () {
        expect(
          destinationsByRole[F01Role.admin],
          contains(AppScreen.adminCurricula),
        );
        expect(
          destinationsByRole[F01Role.student],
          isNot(contains(AppScreen.adminCurricula)),
        );
        expect(
          destinationsByRole[F01Role.lecturer],
          isNot(contains(AppScreen.adminCurricula)),
        );
        expect(AppScreen.adminCurricula.icon, isNotNull);
      },
    );

    testWidgets(
      'Admin can open adminCurricula route via openAppScreen; Student and Lecturer are blocked',
      (tester) async {
        final adminRepo = _FakeCurriculumRepo(
          listLoader: (_) async => const [
            ManagedCurriculum(
              id: 3,
              code: 'CNTT',
              name: 'Công nghệ thông tin',
              majorCode: '7480201',
              versions: [],
            ),
          ],
        );
        const adminUser = F01User(
          accountId: 1,
          role: F01Role.admin,
          status: 'ACTIVE',
          name: 'Admin',
        );

        await tester.pumpWidget(
          F01AuthScope(
            currentRole: F01Role.admin,
            authenticatedUser: adminUser,
            isServerMode: true,
            child: CurriculumManagementRepositoryScope(
              repository: adminRepo,
              child: MaterialApp(
                key: const ValueKey('app-admin'),
                home: Builder(
                  builder: (context) => Scaffold(
                    body: ElevatedButton(
                      onPressed: () =>
                          openAppScreen(context, AppScreen.adminCurricula),
                      child: const Text('Mở CTĐT'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Mở CTĐT'));
        await tester.pumpAndSettle();
        expect(find.text('Quản lý chương trình đào tạo'), findsOneWidget);
        expect(find.text('Công nghệ thông tin'), findsOneWidget);
        expect(adminRepo.listQueries, ['']);

        // Student and Lecturer must be blocked and never invoke repository
        for (final role in [F01Role.student, F01Role.lecturer]) {
          final blockedRepo = _FakeCurriculumRepo();
          final user = F01User(
            accountId: 2,
            role: role,
            status: 'ACTIVE',
            name: role.name,
          );

          await tester.pumpWidget(
            F01AuthScope(
              currentRole: role,
              authenticatedUser: user,
              isServerMode: true,
              child: CurriculumManagementRepositoryScope(
                repository: blockedRepo,
                child: MaterialApp(
                  home: Builder(
                    builder: (context) => Scaffold(
                      body: ElevatedButton(
                        onPressed: () =>
                            CurriculumManagementQuickAccess.open(context),
                        child: const Text('Thử mở'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Thử mở'));
          await tester.pumpAndSettle();
          expect(find.byType(CurriculumManagementScreen), findsNothing);
          expect(blockedRepo.listQueries, isEmpty);
        }
      },
    );
  });

  group('TASK 31.2 — ServerpodCurriculumManagementRepository mapping', () {
    test(
      'maps listCurriculums, getVersion, and saveDraftVersion losslessly including expectedRevision and ungrouped items',
      () async {
        String? capturedQuery;
        CurriculumDraftInput? capturedDraft;

        final repo = ServerpodCurriculumManagementRepository.fromRpc(
          listCurriculums: (query) async {
            capturedQuery = query;
            return [
              AdminCurriculumDto(
                id: 3,
                code: 'CNTT',
                name: 'Công nghệ thông tin',
                majorCode: '7480201',
                status: 'ACTIVE',
                versions: [
                  AdminCurriculumVersionSummaryDto(
                    id: 12,
                    curriculumId: 3,
                    versionCode: 'V2027',
                    effectiveYear: 2027,
                    status: 'DRAFT',
                    totalCreditsRequired: null,
                    revision: 5,
                    studentCount: 0,
                  ),
                  AdminCurriculumVersionSummaryDto(
                    id: 13,
                    curriculumId: 3,
                    versionCode: 'V2025',
                    effectiveYear: 2025,
                    status: 'PUBLISHED',
                    totalCreditsRequired: 150,
                    revision: 2,
                    studentCount: 120,
                  ),
                  AdminCurriculumVersionSummaryDto(
                    id: 14,
                    curriculumId: 3,
                    versionCode: 'V2020',
                    effectiveYear: 2020,
                    status: 'UNKNOWN_FUTURE_STATUS',
                    totalCreditsRequired: 140,
                    revision: 1,
                    studentCount: 10,
                  ),
                ],
              ),
            ];
          },
          getVersion: (versionId) async => AdminCurriculumVersionDetailDto(
            summary: AdminCurriculumVersionSummaryDto(
              id: versionId,
              curriculumId: 3,
              versionCode: 'V2027',
              effectiveYear: 2027,
              status: 'DRAFT',
              totalCreditsRequired: null,
              revision: 5,
              studentCount: 0,
            ),
            curriculumCode: 'CNTT',
            curriculumName: 'Công nghệ thông tin',
            majorCode: '7480201',
            groups: [
              AdminCurriculumGroupDto(
                groupCode: 'CSN',
                groupName: 'Cơ sở ngành',
                groupOrder: 2,
              ),
              AdminCurriculumGroupDto(
                groupCode: 'DC',
                groupName: 'Đại cương',
                groupOrder: 1,
              ),
            ],
            items: [
              AdminCurriculumItemDto(
                courseId: 101,
                courseCode: 'CS101',
                courseName: 'Nhập môn lập trình',
                credits: 3,
                semester: 1,
                isRequired: true,
                groupCode: 'DC',
                itemOrder: 10,
              ),
              AdminCurriculumItemDto(
                courseId: 205,
                courseCode: 'PE101',
                courseName: 'Giáo dục thể chất',
                credits: 2,
                semester: 2,
                isRequired: false,
                groupCode: null,
                itemOrder: 99,
              ),
            ],
            totalItemCredits: 5,
            requiredItemCredits: 3,
          ),
          saveDraftVersion: (input) async {
            capturedDraft = input;
            return AdminCurriculumVersionDetailDto(
              summary: AdminCurriculumVersionSummaryDto(
                id: input.versionId,
                curriculumId: 3,
                versionCode: input.versionCode,
                effectiveYear: input.effectiveYear,
                status: 'DRAFT',
                totalCreditsRequired: input.totalCreditsRequired,
                revision: input.expectedRevision + 1,
                studentCount: 0,
              ),
              curriculumCode: 'CNTT',
              curriculumName: 'Công nghệ thông tin',
              majorCode: '7480201',
              groups: input.groups,
              items: input.items,
              totalItemCredits: 5,
              requiredItemCredits: 3,
            );
          },
        );

        final list = await repo.listCurriculums(query: '  CNTT  ');
        expect(capturedQuery, 'CNTT');
        expect(list, hasLength(1));
        expect(list.single.versions[0].status, F07VersionStatus.draft);
        expect(list.single.versions[0].totalCreditsRequired, 0);
        expect(list.single.versions[1].status, F07VersionStatus.published);
        // Unknown status fails closed to read-only archived
        expect(list.single.versions[2].status, F07VersionStatus.archived);

        final detail = await repo.getVersionById(12);
        expect(detail.revision, 5);
        expect(detail.blocks, hasLength(3));
        expect(detail.blocks[0].code, 'DC');
        expect(detail.blocks[1].code, 'CSN');
        expect(detail.blocks[2].isUngrouped, isTrue);
        expect(detail.blocks[2].items.single.courseId, 205);
        expect(detail.blocks[2].items.single.itemOrder, 99);

        final saved = await repo.saveDraftVersion(detail, expectedRevision: 5);
        expect(capturedDraft, isNotNull);
        expect(capturedDraft!.versionId, 12);
        expect(capturedDraft!.expectedRevision, 5);
        expect(capturedDraft!.totalCreditsRequired, isNull);
        // Ungrouped synthetic block must NOT be sent as a real group
        expect(capturedDraft!.groups, hasLength(2));
        expect(capturedDraft!.items, hasLength(2));
        expect(capturedDraft!.items[0].courseId, 101);
        expect(capturedDraft!.items[0].groupCode, 'DC');
        expect(capturedDraft!.items[0].itemOrder, 10);
        expect(capturedDraft!.items[1].courseId, 205);
        expect(capturedDraft!.items[1].groupCode, isNull);
        expect(capturedDraft!.items[1].itemOrder, 99);
        expect(saved.revision, 6);
      },
    );
  });

  group(
    'TASK 31.2 — DRAFT save, revision conflict, PUBLISHED read-only, late response',
    () {
      testWidgets(
        'DRAFT saves with expectedRevision, updates revision after save, and blocks double submit',
        (tester) async {
          final saveCompleter = Completer<ManagedCurriculumVersionDetail>();
          var saveCount = 0;

          final repo = _FakeCurriculumRepo(
            versionLoader: (_) async => _sampleDetail(revision: 3),
            saveHandler: (version, expectedRevision) {
              saveCount++;
              if (saveCount == 1) return saveCompleter.future;
              return Future.value(
                version.copyWith(revision: expectedRevision + 1),
              );
            },
          );

          await tester.pumpWidget(
            MaterialApp(
              home: CurriculumVersionScreen(repository: repo, versionId: 12),
            ),
          );
          await tester.pumpAndSettle();

          // Edit block name -> enables save button
          await tester.tap(find.byKey(const ValueKey('f07-edit-block-1')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('f07-block-name-input')),
            'Đại cương cập nhật',
          );
          await tester.tap(find.text('Áp dụng'));
          await tester.pumpAndSettle();

          // Tap save twice while in-flight -> only 1 RPC call
          final saveBtn = find.byKey(const ValueKey('f07-save-draft'));
          await tester.tap(saveBtn);
          await tester.pump();
          await tester.tap(saveBtn);
          await tester.pump();
          expect(repo.saveCalls, hasLength(1));
          expect(repo.saveCalls.single.expectedRevision, 3);

          // Complete save -> updates revision to 4
          saveCompleter.complete(
            repo.saveCalls.single.version.copyWith(revision: 4),
          );
          await tester.pumpAndSettle();
          expect(find.text('Đã lưu bản nháp'), findsOneWidget);
          ScaffoldMessenger.of(tester.element(saveBtn)).hideCurrentSnackBar();
          await tester.pumpAndSettle();

          // Second edit -> must send updated expectedRevision = 4
          await tester.tap(find.byKey(const ValueKey('f07-edit-block-1')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('f07-block-name-input')),
            'Đại cương lần 2',
          );
          await tester.tap(find.text('Áp dụng'));
          await tester.pumpAndSettle();
          await tester.tap(saveBtn);
          await tester.pumpAndSettle();

          expect(repo.saveCalls, hasLength(2));
          expect(repo.saveCalls.last.expectedRevision, 4);
        },
      );

      testWidgets(
        'VERSION_CONFLICT shows confirmation dialog, keeps draft on keep, and reloads on confirm',
        (tester) async {
          var loadCount = 0;
          final repo = _FakeCurriculumRepo(
            versionLoader: (_) async {
              loadCount++;
              return _sampleDetail(
                revision: loadCount == 1 ? 3 : 4,
                blockName: loadCount == 1
                    ? 'Kiến thức đại cương'
                    : 'Tên mới từ Admin khác',
              );
            },
            saveHandler: (_, _) async {
              throw AppException(
                code: 'VERSION_CONFLICT',
                message: 'Phiên bản đã thay đổi.',
              );
            },
          );

          await tester.pumpWidget(
            MaterialApp(
              home: CurriculumVersionScreen(repository: repo, versionId: 12),
            ),
          );
          await tester.pumpAndSettle();

          // Modify block name
          await tester.tap(find.byKey(const ValueKey('f07-edit-block-1')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('f07-block-name-input')),
            'Bản sửa chưa lưu',
          );
          await tester.tap(find.text('Áp dụng'));
          await tester.pumpAndSettle();

          // Save -> conflict dialog appears, no auto-retry
          await tester.tap(find.byKey(const ValueKey('f07-save-draft')));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('f07-revision-conflict-dialog')),
            findsOneWidget,
          );
          expect(repo.saveCalls, hasLength(1));

          // Choose keep -> unsaved draft preserved
          await tester.tap(find.byKey(const ValueKey('f07-conflict-keep')));
          await tester.pumpAndSettle();
          expect(find.text('Bản sửa chưa lưu'), findsOneWidget);

          // Save again -> conflict dialog -> choose reload -> loads revision 4
          await tester.tap(find.byKey(const ValueKey('f07-save-draft')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('f07-conflict-reload')));
          await tester.pumpAndSettle();
          expect(find.text('Tên mới từ Admin khác'), findsOneWidget);
          expect(find.text('Bản sửa chưa lưu'), findsNothing);
          expect(repo.versionRequests, [12, 12]);
        },
      );

      testWidgets(
        'generic save error preserves unsaved draft; PUBLISHED version is strictly read-only',
        (tester) async {
          final draftRepo = _FakeCurriculumRepo(
            versionLoader: (_) async => _sampleDetail(
              status: F07VersionStatus.draft,
              revision: 1,
            ),
            saveHandler: (_, _) async => throw Exception('timeout'),
          );

          await tester.pumpWidget(
            MaterialApp(
              home: CurriculumVersionScreen(
                repository: draftRepo,
                versionId: 12,
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const ValueKey('f07-edit-block-1')));
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byKey(const ValueKey('f07-block-name-input')),
            'Giữ lại khi lỗi mạng',
          );
          await tester.tap(find.text('Áp dụng'));
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const ValueKey('f07-save-draft')));
          await tester.pumpAndSettle();
          expect(find.text('Giữ lại khi lỗi mạng'), findsOneWidget);

          // Switch to PUBLISHED repository -> read-only mode
          final publishedRepo = _FakeCurriculumRepo(
            versionLoader: (_) async => _sampleDetail(
              status: F07VersionStatus.published,
              revision: 2,
            ),
          );
          await tester.pumpWidget(
            MaterialApp(
              home: CurriculumVersionScreen(
                repository: publishedRepo,
                versionId: 12,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byKey(const ValueKey('f07-save-draft')), findsNothing);
          expect(find.byKey(const ValueKey('f07-add-block')), findsNothing);
          expect(find.byKey(const ValueKey('f07-edit-block-1')), findsNothing);
          expect(find.text('Hiệu lực'), findsOneWidget);
        },
      );

      testWidgets(
        'CurriculumManagementScreen handles error + retry and drops stale response on repository/account switch',
        (tester) async {
          final staleCompleter = Completer<List<ManagedCurriculum>>();
          final repoA = _FakeCurriculumRepo(
            listLoader: (_) => staleCompleter.future,
          );
          var repoBFailFirst = true;
          final repoB = _FakeCurriculumRepo(
            listLoader: (_) async {
              if (repoBFailFirst) {
                repoBFailFirst = false;
                throw AppException(
                  code: 'FORBIDDEN',
                  message: 'Không có quyền',
                );
              }
              return const [
                ManagedCurriculum(
                  id: 9,
                  code: 'KTPM',
                  name: 'Kỹ thuật phần mềm',
                  majorCode: '7480103',
                  versions: [],
                ),
              ];
            },
          );

          await tester.pumpWidget(
            MaterialApp(home: CurriculumManagementScreen(repository: repoA)),
          );
          await tester.pump();

          // Switch repository (simulating account switch) before repoA completes
          await tester.pumpWidget(
            MaterialApp(home: CurriculumManagementScreen(repository: repoB)),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('f07-load-error')), findsOneWidget);

          // Complete repoA's stale response -> must be ignored
          staleCompleter.complete(const [
            ManagedCurriculum(
              id: 1,
              code: 'OLD',
              name: 'CTĐT phiên cũ',
              majorCode: '0000',
              versions: [],
            ),
          ]);
          await tester.pumpAndSettle();
          expect(find.text('CTĐT phiên cũ'), findsNothing);

          // Retry on repoB succeeds
          await tester.tap(find.text('Thử lại'));
          await tester.pumpAndSettle();
          expect(find.text('Kỹ thuật phần mềm'), findsOneWidget);
        },
      );
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/data/serverpod_term_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/domain/admin_academic_term.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/term_management/presentation/term_ui.dart';

void main() {
  final start = DateTime.utc(2026, 8, 16, 17);
  final end = DateTime.utc(2027, 1, 16, 16, 59, 59, 999);
  final p1s = DateTime.utc(2026, 8, 16, 17);
  final p1e = DateTime.utc(2026, 10, 31, 16, 59, 59, 999);
  final p2s = DateTime.utc(2026, 11, 1, 17);
  final p2e = DateTime.utc(2027, 1, 16, 16, 59, 59, 999);
  final rs = DateTime.utc(2026, 8, 10, 2, 30);
  final rj = DateTime.utc(2026, 8, 11, 2, 30);
  final re = DateTime.utc(2026, 8, 15, 10, 15);
  final as = DateTime.utc(2026, 8, 17, 2, 0);
  final aj = DateTime.utc(2026, 8, 18, 2, 0);
  final ae = DateTime.utc(2026, 8, 22, 10, 45);

  AcademicTerm rpc({bool legacy = false, double credits = 24}) => AcademicTerm(
    id: 9,
    academicYear: '2026–2027',
    termName: 'Học kỳ 1',
    status: 'ACTIVE',
    maxCreditsPerTerm: credits,
    startAt: start,
    endAt: end,
    phase1StartAt: legacy ? null : p1s,
    phase1EndAt: legacy ? null : p1e,
    phase2StartAt: legacy ? null : p2s,
    phase2EndAt: legacy ? null : p2e,
    round1SeniorStartAt: legacy ? null : rs,
    round1JuniorStartAt: legacy ? null : rj,
    round1EndAt: legacy ? null : re,
    round2SeniorStartAt: legacy ? null : as,
    round2JuniorStartAt: legacy ? null : aj,
    round2EndAt: legacy ? null : ae,
  );

  late AcademicTermInput? sentCreate, sentUpdate;
  late int getTermsCalls, getTermDetailsCalls, createTermCalls, updateTermCalls;
  late ServerpodTermManagementRepository repository;

  setUp(() {
    sentCreate = null;
    sentUpdate = null;
    getTermsCalls = 0;
    getTermDetailsCalls = 0;
    createTermCalls = 0;
    updateTermCalls = 0;
    repository = ServerpodTermManagementRepository.fromRpc(
      getTerms: () async {
        getTermsCalls++;
        return [rpc(), rpc(legacy: true)];
      },
      getTermDetails: (id) async {
        getTermDetailsCalls++;
        return rpc();
      },
      createTerm: (input) async {
        createTermCalls++;
        sentCreate = input;
        return rpc(credits: input.maxCreditsPerTerm);
      },
      updateTerm: (input) async {
        updateTermCalls++;
        sentUpdate = input;
        return rpc(credits: input.maxCreditsPerTerm);
      },
    );
  });

  test(
    'getTerms và getTermDetails ánh xạ đầy đủ 15 trường, dữ liệu cũ giữ nguyên 8 trường nullable',
    () async {
      final rows = await repository.getTerms();
      expect(getTermsCalls, 1);
      expect(rows, hasLength(2));

      final full = rows.first;
      expect(full.id, 9);
      expect(full.academicYear, '2026–2027');
      expect(full.termName, 'Học kỳ 1');
      expect(full.status, 'ACTIVE');
      expect(full.maxCreditsPerTerm, 24);
      expect(full.startAt, start);
      expect(full.endAt, end);
      expect(full.phase1StartAt, p1s);
      expect(full.phase1EndAt, p1e);
      expect(full.phase2StartAt, p2s);
      expect(full.phase2EndAt, p2e);
      expect(full.round1SeniorStartAt, rs);
      expect(full.round1JuniorStartAt, rj);
      expect(full.round1EndAt, re);
      expect(full.round2SeniorStartAt, as);
      expect(full.round2JuniorStartAt, aj);
      expect(full.round2EndAt, ae);

      final legacy = rows.last;
      expect(legacy.id, 9);
      expect(legacy.phase1StartAt, isNull);
      expect(legacy.phase1EndAt, isNull);
      expect(legacy.phase2StartAt, isNull);
      expect(legacy.phase2EndAt, isNull);
      expect(legacy.round1SeniorStartAt, isNull);
      expect(legacy.round1JuniorStartAt, isNull);
      expect(legacy.round1EndAt, isNull);
      expect(legacy.round2SeniorStartAt, isNull);
      expect(legacy.round2JuniorStartAt, isNull);
      expect(legacy.round2EndAt, isNull);

      final details = await repository.getTermDetails(9);
      expect(getTermDetailsCalls, 1);
      expect(details.id, 9);
      expect(details.startAt, start);
      expect(details.endAt, end);
    },
  );

  test(
    'getTermDetails với ID bằng 0 hoặc âm bị từ chối trước khi gọi RPC',
    () async {
      await expectLater(
        () => repository.getTermDetails(0),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => repository.getTermDetails(-5),
        throwsA(isA<ArgumentError>()),
      );
      expect(getTermDetailsCalls, 0);
    },
  );

  test(
    'updateTerm với ID null, bằng 0 hoặc âm bị từ chối và không gọi RPC',
    () async {
      final base = ServerpodTermManagementRepository.mapFromRpc(rpc());
      for (final invalidId in <int?>[null, 0, -1]) {
        final invalidTerm = AdminAcademicTerm(
          id: invalidId,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
        );
        await expectLater(
          () => repository.updateTerm(invalidTerm),
          throwsA(isA<ArgumentError>()),
        );
        expect(
          () => ServerpodTermManagementRepository.toInput(
            invalidTerm,
            create: false,
          ),
          throwsA(isA<ArgumentError>()),
        );
      }
      expect(updateTermCalls, 0);
    },
  );

  test(
    'toInput, createTerm và updateTerm từ chối khi thiếu bất kỳ mốc thời gian bắt buộc nào và không gọi RPC',
    () async {
      final base = ServerpodTermManagementRepository.mapFromRpc(rpc());
      final missingCases = <AdminAcademicTerm>[
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: null,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
        ),
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: null,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
        ),
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: null,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
        ),
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: null,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
        ),
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: null,
          round1JuniorStartAt: null,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
        ),
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: null,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
        ),
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: null,
          round2JuniorStartAt: null,
          round2EndAt: base.round2EndAt,
        ),
        AdminAcademicTerm(
          id: 9,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: null,
        ),
      ];

      for (final invalidTerm in missingCases) {
        await expectLater(
          () => repository.createTerm(invalidTerm),
          throwsA(isA<ArgumentError>()),
        );
        await expectLater(
          () => repository.updateTerm(invalidTerm),
          throwsA(isA<ArgumentError>()),
        );
      }
      expect(createTermCalls, 0);
      expect(updateTermCalls, 0);
    },
  );

  test(
    'create gửi ID null, update giữ nguyên ID, bảo toàn đầy đủ 10 timestamp và tín chỉ thập phân 24.25',
    () async {
      final term = AdminAcademicTerm(
        id: 9,
        academicYear: '  2026–2027  ',
        termName: '  Học kỳ 1  ',
        status: 'ACTIVE',
        maxCreditsPerTerm: 24.25,
        startAt: start,
        endAt: end,
        phase1StartAt: p1s,
        phase1EndAt: p1e,
        phase2StartAt: p2s,
        phase2EndAt: p2e,
        round1SeniorStartAt: rs,
        round1JuniorStartAt: rj,
        round1EndAt: re,
        round2SeniorStartAt: as,
        round2JuniorStartAt: aj,
        round2EndAt: ae,
      );

      final created = await repository.createTerm(term);
      final updated = await repository.updateTerm(term);

      expect(createTermCalls, 1);
      expect(updateTermCalls, 1);
      expect(created.maxCreditsPerTerm, 24.25);
      expect(updated.maxCreditsPerTerm, 24.25);

      expect(sentCreate!.id, isNull);
      expect(sentCreate!.academicYear, '2026–2027');
      expect(sentCreate!.termName, 'Học kỳ 1');
      expect(sentCreate!.status, 'ACTIVE');
      expect(sentCreate!.maxCreditsPerTerm, 24.25);
      expect(sentCreate!.startAt, start);
      expect(sentCreate!.endAt, end);
      expect(sentCreate!.phase1StartAt, p1s);
      expect(sentCreate!.phase1EndAt, p1e);
      expect(sentCreate!.phase2StartAt, p2s);
      expect(sentCreate!.phase2EndAt, p2e);
      expect(sentCreate!.round1SeniorStartAt, rs);
      expect(sentCreate!.round1JuniorStartAt, rj);
      expect(sentCreate!.round1EndAt, re);
      expect(sentCreate!.round2SeniorStartAt, as);
      expect(sentCreate!.round2JuniorStartAt, aj);
      expect(sentCreate!.round2EndAt, ae);

      expect(sentUpdate!.id, 9);
      expect(sentUpdate!.academicYear, '2026–2027');
      expect(sentUpdate!.termName, 'Học kỳ 1');
      expect(sentUpdate!.status, 'ACTIVE');
      expect(sentUpdate!.maxCreditsPerTerm, 24.25);
      expect(sentUpdate!.startAt, start);
      expect(sentUpdate!.endAt, end);
      expect(sentUpdate!.phase1StartAt, p1s);
      expect(sentUpdate!.phase1EndAt, p1e);
      expect(sentUpdate!.phase2StartAt, p2s);
      expect(sentUpdate!.phase2EndAt, p2e);
      expect(sentUpdate!.round1SeniorStartAt, rs);
      expect(sentUpdate!.round1JuniorStartAt, rj);
      expect(sentUpdate!.round1EndAt, re);
      expect(sentUpdate!.round2SeniorStartAt, as);
      expect(sentUpdate!.round2JuniorStartAt, aj);
      expect(sentUpdate!.round2EndAt, ae);
    },
  );

  test('chuyển tiếp nguyên vẹn AppException từ RPC', () async {
    final failingRepo = ServerpodTermManagementRepository.fromRpc(
      getTerms: () async =>
          throw AppException(code: 'AUTH_REQUIRED', message: 'Expired'),
      getTermDetails: (_) async =>
          throw AppException(code: 'TERM_NOT_FOUND', message: 'Missing'),
      createTerm: (_) async =>
          throw AppException(code: 'TERM_EXISTS', message: 'Duplicate'),
      updateTerm: (_) async =>
          throw AppException(code: 'FORBIDDEN', message: 'Denied'),
    );
    final term = ServerpodTermManagementRepository.mapFromRpc(rpc());

    await expectLater(
      failingRepo.getTerms,
      throwsA(
        isA<AppException>().having((e) => e.code, 'code', 'AUTH_REQUIRED'),
      ),
    );
    await expectLater(
      () => failingRepo.getTermDetails(9),
      throwsA(
        isA<AppException>().having((e) => e.code, 'code', 'TERM_NOT_FOUND'),
      ),
    );
    await expectLater(
      () => failingRepo.createTerm(term),
      throwsA(
        isA<AppException>().having((e) => e.code, 'code', 'TERM_EXISTS'),
      ),
    );
    await expectLater(
      () => failingRepo.updateTerm(term),
      throwsA(
        isA<AppException>().having((e) => e.code, 'code', 'FORBIDDEN'),
      ),
    );
  });

  test('TermTime.initialTime và TermUi.credits hoạt động chính xác', () {
    expect(
      TermTime.initialTime('round1SeniorStartAt', null),
      const TimeOfDay(hour: 0, minute: 0),
    );
    expect(
      TermTime.initialTime('round2SeniorStartAt', null),
      const TimeOfDay(hour: 0, minute: 0),
    );
    expect(
      TermTime.initialTime('round1EndAt', null),
      const TimeOfDay(hour: 23, minute: 59),
    );
    expect(
      TermTime.initialTime('round2EndAt', null),
      const TimeOfDay(hour: 23, minute: 59),
    );

    final existingUtc = DateTime.utc(2026, 8, 10, 7, 45);
    expect(
      TermTime.initialTime('round1SeniorStartAt', existingUtc),
      const TimeOfDay(hour: 14, minute: 45),
    );

    expect(TermUi.credits(28.0), '28');
    expect(TermUi.credits(24.5), '24.5');
    expect(TermUi.credits(24.25), '24.25');
  });

  test(
    'UTC+7 round trip bảo toàn độ chính xác timestamp và không lệ thuộc timezone thiết bị',
    () {
      final instant = DateTime.utc(2026, 8, 10, 2, 30, 12, 345, 678);
      final vietnam = TermTime.inVietnam(instant);
      expect(vietnam.year, 2026);
      expect(vietnam.month, 8);
      expect(vietnam.day, 10);
      expect(vietnam.hour, 9);
      expect(vietnam.minute, 30);
      expect(vietnam.second, 12);
      expect(vietnam.millisecond, 345);
      expect(vietnam.microsecond, 678);

      expect(TermTime.fromVietnam(vietnam), instant);
      expect(TermTime.dateTime(instant), '10/08/2026 09:30');
      expect(
        TermTime.dateBoundary(DateTime(2026, 8, 17), end: false),
        DateTime.utc(2026, 8, 16, 17),
      );
      expect(
        TermTime.dateBoundary(DateTime(2026, 8, 17), end: true),
        DateTime.utc(2026, 8, 17, 16, 59, 59, 999),
      );
    },
  );

  test(
    'getTermCourses, saveTermCourses và toInput xử lý đúng courseIds (null, [], danh sách loại trùng)',
    () async {
      int? loadedTermId;
      int? savedTermId;
      List<int>? savedCourseIds;
      AcademicTermInput? createdInput;
      AcademicTermInput? updatedInput;

      final f10Repo = ServerpodTermManagementRepository.fromRpc(
        getTerms: () async => [rpc()],
        getTermDetails: (_) async => rpc(),
        createTerm: (input) async {
          createdInput = input;
          return rpc();
        },
        updateTerm: (input) async {
          updatedInput = input;
          return rpc();
        },
        getTermCourses: (termId) async {
          loadedTermId = termId;
          return [
            AcademicTermCourseDto(
              courseId: 11,
              code: 'CS101',
              name: 'Nhập môn lập trình',
              credits: 3,
              isActive: true,
              hasSections: true,
            ),
            AcademicTermCourseDto(
              courseId: 99,
              code: 'OLD999',
              name: 'Môn lịch sử ngừng mở',
              credits: 2,
              isActive: false,
              hasSections: false,
            ),
          ];
        },
        saveTermCourses: (termId, courseIds) async {
          savedTermId = termId;
          savedCourseIds = courseIds;
          return [
            AcademicTermCourseDto(
              courseId: 11,
              code: 'CS101',
              name: 'Nhập môn lập trình',
              credits: 3,
              isActive: true,
              hasSections: true,
            ),
          ];
        },
      );

      expect(f10Repo.supportsTermCoursePersistence, isTrue);

      await expectLater(
        () => f10Repo.getTermCourses(0),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => f10Repo.saveTermCourses(0, const [11]),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => f10Repo.saveTermCourses(9, const [11, 0]),
        throwsA(isA<ArgumentError>()),
      );

      final courses = await f10Repo.getTermCourses(9);
      expect(loadedTermId, 9);
      expect(courses, hasLength(2));
      expect(courses.first.hasSections, isTrue);
      expect(courses.last.isActive, isFalse);

      final saved = await f10Repo.saveTermCourses(9, const [11, 11]);
      expect(savedTermId, 9);
      expect(savedCourseIds, [11]);
      expect(saved.single.courseId, 11);

      final base = ServerpodTermManagementRepository.mapFromRpc(rpc());
      // 1) courseIds == null -> không ghi đè danh sách môn hiện có
      await f10Repo.updateTerm(base);
      expect(updatedInput!.courseIds, isNull);

      // 2) courseIds == [] -> gửi mảng rỗng để xóa toàn bộ danh sách môn hợp lệ
      await f10Repo.updateTerm(
        AdminAcademicTerm(
          id: base.id,
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
          courseIds: const [],
        ),
      );
      expect(updatedInput!.courseIds, isEmpty);

      // 3) createTerm có nhiều môn (loại trùng) và chặn ID <= 0
      await f10Repo.createTerm(
        AdminAcademicTerm(
          academicYear: base.academicYear,
          termName: base.termName,
          status: base.status,
          maxCreditsPerTerm: base.maxCreditsPerTerm,
          startAt: base.startAt,
          endAt: base.endAt,
          phase1StartAt: base.phase1StartAt,
          phase1EndAt: base.phase1EndAt,
          phase2StartAt: base.phase2StartAt,
          phase2EndAt: base.phase2EndAt,
          round1SeniorStartAt: base.round1SeniorStartAt,
          round1JuniorStartAt: base.round1JuniorStartAt,
          round1EndAt: base.round1EndAt,
          round2SeniorStartAt: base.round2SeniorStartAt,
          round2JuniorStartAt: base.round2JuniorStartAt,
          round2EndAt: base.round2EndAt,
          courseIds: const [11, 12, 11],
        ),
      );
      expect(createdInput!.courseIds, [11, 12]);

      expect(
        () => ServerpodTermManagementRepository.toInput(
          AdminAcademicTerm(
            academicYear: base.academicYear,
            termName: base.termName,
            status: base.status,
            maxCreditsPerTerm: base.maxCreditsPerTerm,
            startAt: base.startAt,
            endAt: base.endAt,
            phase1StartAt: base.phase1StartAt,
            phase1EndAt: base.phase1EndAt,
            phase2StartAt: base.phase2StartAt,
            phase2EndAt: base.phase2EndAt,
            round1SeniorStartAt: base.round1SeniorStartAt,
            round1JuniorStartAt: base.round1JuniorStartAt,
            round1EndAt: base.round1EndAt,
            round2SeniorStartAt: base.round2SeniorStartAt,
            round2JuniorStartAt: base.round2JuniorStartAt,
            round2EndAt: base.round2EndAt,
            courseIds: const [-1],
          ),
          create: true,
        ),
        throwsA(isA<ArgumentError>()),
      );
    },
  );
}

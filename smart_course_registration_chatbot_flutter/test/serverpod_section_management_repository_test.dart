import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/data/serverpod_section_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';

void main() {
  CourseSectionDto rpcSection({
    int id = 11,
    String status = 'OPEN',
    int capacity = 40,
    int current = 36,
    int available = 4,
  }) => CourseSectionDto(
    id: id,
    sectionCode: 'OOSE330679_01',
    courseId: 101,
    courseCode: 'OOSE330679',
    courseName: 'Công nghệ Phần mềm HĐT',
    credits: 3,
    termId: 2,
    academicYear: '2026-2027',
    termName: 'DEV-HK1',
    teachingPhase: 1,
    lecturerId: 7,
    lecturerCode: 'GV11001',
    lecturerName: 'Nguyễn Minh Đạo',
    capacity: capacity,
    minimumEnrollment: 25,
    reservedSeats: 4,
    currentEnrollment: current,
    availableSeats: available,
    autoAssignmentCapacity: 36,
    status: status,
    timetable: [
      TimetableSlotDto(
        id: 1,
        dayOfWeek: 1,
        startPeriod: 1,
        endPeriod: 4,
        room: 'A2-203',
      ),
      TimetableSlotDto(
        id: 2,
        dayOfWeek: 3,
        startPeriod: 1,
        endPeriod: 2,
        room: 'A2-203',
      ),
    ],
  );

  late CourseSectionInput? sentCreate;
  late CourseSectionInput? sentUpdate;
  late Map<String, Object?> lastGetSectionsArgs;
  late int getSectionsCalls,
      detailsCalls,
      createCalls,
      updateCalls,
      openCalls,
      closeCalls,
      cancelCalls;
  late ServerpodSectionManagementRepository repo;

  setUp(() {
    sentCreate = null;
    sentUpdate = null;
    lastGetSectionsArgs = {};
    getSectionsCalls = 0;
    detailsCalls = 0;
    createCalls = 0;
    updateCalls = 0;
    openCalls = 0;
    closeCalls = 0;
    cancelCalls = 0;

    repo = ServerpodSectionManagementRepository.fromRpc(
      getSections:
          ({
            int? termId,
            int? teachingPhase,
            int? courseId,
            int? lecturerId,
            String? status,
            String? query,
            required int page,
            required int pageSize,
          }) async {
            getSectionsCalls++;
            lastGetSectionsArgs = {
              'termId': termId,
              'teachingPhase': teachingPhase,
              'courseId': courseId,
              'lecturerId': lecturerId,
              'status': status,
              'query': query,
              'page': page,
              'pageSize': pageSize,
            };
            return CourseSectionPageDto(
              items: [rpcSection()],
              total: 25,
              page: page,
              pageSize: pageSize,
            );
          },
      getSectionDetails: (id) async {
        detailsCalls++;
        return rpcSection(id: id);
      },
      createSection: (input) async {
        createCalls++;
        sentCreate = input;
        return rpcSection(id: 99, status: input.status);
      },
      updateSection: (input) async {
        updateCalls++;
        sentUpdate = input;
        return rpcSection(id: input.id!, status: input.status);
      },
      openSection: (id) async {
        openCalls++;
        return rpcSection(id: id, status: 'OPEN');
      },
      closeSection: (id) async {
        closeCalls++;
        return rpcSection(id: id, status: 'CLOSED');
      },
      cancelSection: (id, {reason}) async {
        cancelCalls++;
        return rpcSection(id: id, status: 'CANCELLED');
      },
      getTerms: () async => [
        AcademicTerm(
          id: 2,
          academicYear: '2026-2027',
          termName: 'DEV-HK1',
          status: 'ACTIVE',
          maxCreditsPerTerm: 28,
          startAt: DateTime.utc(2026, 9, 1),
          endAt: DateTime.utc(2027, 1, 31),
        ),
      ],
      getCoursesPage: (page, pageSize) async => [
        CourseDto(
          id: 101,
          code: 'OOSE330679',
          name: 'Công nghệ Phần mềm HĐT',
          credits: 3,
          isActive: true,
        ),
      ],
      searchCourses: (query, page, pageSize) async => [
        CourseDto(
          id: 101,
          code: 'OOSE330679',
          name: 'Công nghệ Phần mềm HĐT',
          credits: 3,
          isActive: true,
        ),
      ],
    );
  });

  test(
    'khai báo đúng giới hạn thiếu API giảng viên và danh sách SV Admin',
    () async {
      expect(repo.supportsLecturerCatalog, isFalse);
      expect(repo.supportsAdminStudentList, isFalse);
      expect(await repo.getLecturers(), isEmpty);
    },
  );

  test(
    'getSections truyền đúng bộ lọc, phân trang và ánh xạ đầy đủ DTO lớp học phần',
    () async {
      final page = await repo.getSections(
        termId: 2,
        teachingPhase: 1,
        courseId: 101,
        status: 'open',
        page: 2,
        pageSize: 10,
      );
      expect(getSectionsCalls, 1);
      expect(lastGetSectionsArgs, {
        'termId': 2,
        'teachingPhase': 1,
        'courseId': 101,
        'lecturerId': null,
        'status': 'OPEN',
        'query': null,
        'page': 2,
        'pageSize': 10,
      });
      expect(page.total, 25);
      expect(page.totalPages, 3);
      expect(page.items, hasLength(1));

      final item = page.items.first;
      expect(item.id, 11);
      expect(item.sectionCode, 'OOSE330679_01');
      expect(item.credits, 3);
      expect(item.minimumEnrollment, 25);
      expect(item.reservedSeats, 4);
      expect(item.currentEnrollment, 36);
      expect(item.availableSeats, 4);
      expect(item.timetable, hasLength(2));
    },
  );

  test('từ chối phân trang và ID không hợp lệ trước khi gọi RPC', () async {
    await expectLater(
      () => repo.getSections(page: 0, pageSize: 20),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      () => repo.getSections(page: 1, pageSize: 101),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      () => repo.getSectionDetails(0),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      () => repo.openSection(-1),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      () => repo.closeSection(0),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      () => repo.cancelSection(0),
      throwsA(isA<ArgumentError>()),
    );
    expect(getSectionsCalls, 0);
    expect(detailsCalls, 0);
    expect(openCalls, 0);
    expect(closeCalls, 0);
    expect(cancelCalls, 0);
  });

  test(
    'createSection gửi id null, updateSection giữ id, chuẩn hóa sectionCode/room và gọi đúng RPC trạng thái',
    () async {
      final model = AdminCourseSection(
        id: 11,
        sectionCode: '  oose330679_02  ',
        courseId: 101,
        courseCode: 'OOSE330679',
        courseName: 'Công nghệ Phần mềm HĐT',
        credits: 3,
        termId: 2,
        academicYear: '2026-2027',
        termName: 'DEV-HK1',
        teachingPhase: 1,
        lecturerId: 7,
        lecturerCode: 'GV11001',
        lecturerName: 'Nguyễn Minh Đạo',
        capacity: 40,
        minimumEnrollment: 25,
        reservedSeats: 2,
        status: 'draft',
        timetable: const [
          AdminTimetableSlot(
            dayOfWeek: 2,
            startPeriod: 7,
            endPeriod: 10,
            room: '  A3-205  ',
          ),
        ],
      );

      await repo.createSection(model);
      await repo.updateSection(model);
      final opened = await repo.openSection(11);
      final closed = await repo.closeSection(11);
      final cancelled = await repo.cancelSection(11);

      expect(createCalls, 1);
      expect(sentCreate!.id, isNull);
      expect(sentCreate!.sectionCode, 'OOSE330679_02');
      expect(sentCreate!.status, 'DRAFT');
      expect(sentCreate!.timetable.single.room, 'A3-205');

      expect(updateCalls, 1);
      expect(sentUpdate!.id, 11);
      expect(opened.status, 'OPEN');
      expect(closed.status, 'CLOSED');
      expect(cancelled.status, 'CANCELLED');
      expect(openCalls, 1);
      expect(closeCalls, 1);
      expect(cancelCalls, 1);
    },
  );

  test('ánh xạ danh mục học kỳ và môn học cho bộ lọc/form', () async {
    final terms = await repo.getTerms();
    final courses = await repo.getCoursesPage();
    final searched = await repo.searchCourses(query: 'OOSE');

    expect(terms.single.label, 'DEV-HK1 · 2026-2027');
    expect(courses.single.code, 'OOSE330679');
    expect(searched.single.credits, 3);
  });

  test(
    'getTermCourses truyền đúng termId, ánh xạ AcademicTermCourseDto và chặn ID <= 0',
    () async {
      int? requestedTermId;
      final withTermCourses = ServerpodSectionManagementRepository.fromRpc(
        getSections:
            ({
              int? termId,
              int? teachingPhase,
              int? courseId,
              int? lecturerId,
              String? status,
              String? query,
              required int page,
              required int pageSize,
            }) async => CourseSectionPageDto(
              items: const [],
              total: 0,
              page: page,
              pageSize: pageSize,
            ),
        getSectionDetails: (id) async => rpcSection(id: id),
        createSection: (input) async => rpcSection(),
        updateSection: (input) async => rpcSection(),
        openSection: (id) async => rpcSection(id: id),
        closeSection: (id) async => rpcSection(id: id),
        cancelSection: (id, {reason}) async => rpcSection(id: id),
        getTerms: () async => const [],
        getTermCourses: (termId) async {
          requestedTermId = termId;
          return [
            AcademicTermCourseDto(
              courseId: 101,
              code: 'OOSE330679',
              name: 'Công nghệ Phần mềm HĐT',
              credits: 3,
              isActive: true,
              hasSections: true,
            ),
            AcademicTermCourseDto(
              courseId: 199,
              code: 'HIST199',
              name: 'Môn lịch sử ngừng mở',
              credits: 2,
              isActive: false,
              hasSections: true,
            ),
          ];
        },
        getCoursesPage: (_, _) async => const [],
        searchCourses: (_, _, _) async => const [],
      );

      await expectLater(
        () => withTermCourses.getTermCourses(0),
        throwsA(isA<ArgumentError>()),
      );
      expect(requestedTermId, isNull);

      final mapped = await withTermCourses.getTermCourses(2);
      expect(requestedTermId, 2);
      expect(mapped, hasLength(2));
      expect(mapped.first.id, 101);
      expect(mapped.first.isActive, isTrue);
      expect(mapped.first.hasSections, isTrue);
      expect(mapped.last.id, 199);
      expect(mapped.last.isActive, isFalse);
    },
  );

  test(
    'getEligibleLecturers giữ đúng thứ tự ưu tiên Backend, ánh xạ bộ môn + số lớp trong kỳ và chặn ID <= 0',
    () async {
      (int, int)? requestedArgs;
      final withDepartmentRpc = ServerpodSectionManagementRepository.fromRpc(
        getSections:
            ({
              int? termId,
              int? teachingPhase,
              int? courseId,
              int? lecturerId,
              String? status,
              String? query,
              required int page,
              required int pageSize,
            }) async => CourseSectionPageDto(
              items: const [],
              total: 0,
              page: page,
              pageSize: pageSize,
            ),
        getSectionDetails: (id) async => rpcSection(id: id),
        createSection: (input) async => rpcSection(),
        updateSection: (input) async => rpcSection(),
        openSection: (id) async => rpcSection(id: id),
        closeSection: (id) async => rpcSection(id: id),
        cancelSection: (id, {reason}) async => rpcSection(id: id),
        getTerms: () async => const [],
        getEligibleLecturers: (courseId, termId) async {
          requestedArgs = (courseId, termId);
          return [
            EligibleLecturerDto(
              lecturerId: 12,
              lecturerCode: 'GV-SE-B',
              fullName: 'Trần Thu Hà',
              departmentCode: 'CNPM',
              departmentName: 'Công nghệ phần mềm',
              matchesCourseDepartment: true,
              sectionCountInTerm: 0,
            ),
            EligibleLecturerDto(
              lecturerId: 7,
              lecturerCode: 'GV-SE-A',
              fullName: 'Nguyễn Minh Đạo',
              departmentCode: 'CNPM',
              departmentName: 'Công nghệ phần mềm',
              matchesCourseDepartment: true,
              sectionCountInTerm: 2,
            ),
          ];
        },
        getCoursesPage: (_, _) async => const [],
        searchCourses: (_, _, _) async => const [],
      );

      expect(withDepartmentRpc.supportsLecturerCatalog, isTrue);
      await expectLater(
        () => withDepartmentRpc.getEligibleLecturers(courseId: 0, termId: 2),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => withDepartmentRpc.getEligibleLecturers(courseId: 101, termId: 0),
        throwsA(isA<ArgumentError>()),
      );
      expect(requestedArgs, isNull);

      final lecturers = await withDepartmentRpc.getEligibleLecturers(
        courseId: 101,
        termId: 2,
      );
      expect(requestedArgs, (101, 2));
      expect(lecturers.map((l) => l.code), ['GV-SE-B', 'GV-SE-A']);
      expect(lecturers.first.departmentCode, 'CNPM');
      expect(lecturers.first.departmentName, 'Công nghệ phần mềm');
      expect(lecturers.first.matchesCourseDepartment, isTrue);
      expect(lecturers.first.sectionCountInTerm, 0);
      expect(lecturers.last.sectionCountInTerm, 2);
    },
  );

  test(
    'createSectionsBatch gọi batch RPC một lần duy nhất, chuẩn hóa tiền tố, giữ thứ tự lecturerIds/rỗng và trả danh sách DRAFT chưa có lịch',
    () async {
      CourseSectionBatchInput? sentBatch;
      var batchCalls = 0;
      var singleCreateCalls = 0;

      final withBatchRpc = ServerpodSectionManagementRepository.fromRpc(
        getSections:
            ({
              int? termId,
              int? teachingPhase,
              int? courseId,
              int? lecturerId,
              String? status,
              String? query,
              required int page,
              required int pageSize,
            }) async => CourseSectionPageDto(
              items: const [],
              total: 0,
              page: page,
              pageSize: pageSize,
            ),
        getSectionDetails: (id) async => rpcSection(id: id),
        createSection: (input) async {
          singleCreateCalls++;
          return rpcSection();
        },
        createSectionsBatch: (input) async {
          batchCalls++;
          sentBatch = input;
          return [
            for (var i = 0; i < input.count; i++)
              CourseSectionDto(
                id: 200 + i,
                sectionCode:
                    '${input.sectionCodePrefix ?? 'OOSE330679'}-0${i + 3}',
                courseId: input.courseId,
                courseCode: 'OOSE330679',
                courseName: 'Công nghệ Phần mềm HĐT',
                credits: 3,
                termId: input.termId,
                academicYear: '2026-2027',
                termName: 'DEV-HK1',
                teachingPhase: input.teachingPhase,
                lecturerId: input.lecturerIds.isEmpty
                    ? 12
                    : input.lecturerIds[i % input.lecturerIds.length],
                lecturerCode: 'GV-SE-B',
                lecturerName: 'Trần Thu Hà',
                capacity: input.capacity,
                minimumEnrollment: input.minimumEnrollment,
                reservedSeats: input.reservedSeats,
                currentEnrollment: 0,
                availableSeats: input.capacity,
                autoAssignmentCapacity: input.capacity - input.reservedSeats,
                status: 'DRAFT',
                timetable: const [],
              ),
          ];
        },
        updateSection: (input) async => rpcSection(),
        openSection: (id) async => rpcSection(id: id),
        closeSection: (id) async => rpcSection(id: id),
        cancelSection: (id, {reason}) async => rpcSection(id: id),
        getTerms: () async => const [],
        getCoursesPage: (_, _) async => const [],
        searchCourses: (_, _, _) async => const [],
      );

      expect(withBatchRpc.supportsBatchCreation, isTrue);

      // Chặn count ngoài 1..50 và prefix > 40 ký tự trước khi gọi RPC
      await expectLater(
        () => withBatchRpc.createSectionsBatch(
          const AdminSectionBatchInput(
            termId: 2,
            courseId: 101,
            teachingPhase: 1,
            count: 0,
            lecturerIds: [],
            capacity: 40,
            minimumEnrollment: 10,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => withBatchRpc.createSectionsBatch(
          const AdminSectionBatchInput(
            termId: 2,
            courseId: 101,
            teachingPhase: 1,
            count: 51,
            lecturerIds: [],
            capacity: 40,
            minimumEnrollment: 10,
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(batchCalls, 0);

      // 1) Phân công tự động (lecturerIds rỗng, prefix trống -> null)
      final autoCreated = await withBatchRpc.createSectionsBatch(
        const AdminSectionBatchInput(
          termId: 2,
          courseId: 101,
          teachingPhase: 1,
          count: 1,
          lecturerIds: [],
          capacity: 45,
          minimumEnrollment: 15,
          reservedSeats: 5,
          sectionCodePrefix: '   ',
        ),
      );
      expect(batchCalls, 1);
      expect(singleCreateCalls, 0);
      expect(sentBatch!.lecturerIds, isEmpty);
      expect(sentBatch!.sectionCodePrefix, isNull);
      expect(autoCreated.single.sectionCode, 'OOSE330679-03');
      expect(autoCreated.single.status, 'DRAFT');
      expect(autoCreated.single.timetable, isEmpty);

      // 2) Phân công thủ công nhiều giảng viên + tiền tố viết hoa
      final manualCreated = await withBatchRpc.createSectionsBatch(
        const AdminSectionBatchInput(
          termId: 2,
          courseId: 101,
          teachingPhase: 2,
          count: 3,
          lecturerIds: [12, 7],
          capacity: 50,
          minimumEnrollment: 20,
          reservedSeats: 0,
          sectionCodePrefix: ' clc ',
        ),
      );
      expect(batchCalls, 2);
      expect(singleCreateCalls, 0);
      expect(sentBatch!.lecturerIds, [12, 7]);
      expect(sentBatch!.sectionCodePrefix, 'CLC');
      expect(manualCreated.map((s) => s.sectionCode), [
        'CLC-03',
        'CLC-04',
        'CLC-05',
      ]);
      expect(manualCreated.every((s) => s.status == 'DRAFT'), isTrue);
      expect(manualCreated.every((s) => s.timetable.isEmpty), isTrue);
    },
  );

  test(
    'TASK 25.2: ánh xạ LecturerDto/DepartmentDto, tìm kiếm + phân trang getLecturersPage và setLecturerDepartment',
    () async {
      (String?, int, int)? lastPageArgs;
      (int, int?)? lastSetArgs;

      final withLecturerDeptRpc = ServerpodSectionManagementRepository.fromRpc(
        getSections:
            ({
              int? termId,
              int? teachingPhase,
              int? courseId,
              int? lecturerId,
              String? status,
              String? query,
              required int page,
              required int pageSize,
            }) async => CourseSectionPageDto(
              items: const [],
              total: 0,
              page: page,
              pageSize: pageSize,
            ),
        getSectionDetails: (id) async => rpcSection(id: id),
        createSection: (input) async => rpcSection(),
        updateSection: (input) async => rpcSection(),
        openSection: (id) async => rpcSection(id: id),
        closeSection: (id) async => rpcSection(id: id),
        cancelSection: (id, {reason}) async => rpcSection(id: id),
        getTerms: () async => const [],
        getCoursesPage: (_, _) async => const [],
        searchCourses: (_, _, _) async => const [],
        getDepartments: () async => [
          DepartmentDto(
            id: 1,
            code: 'CNPM',
            name: 'Công nghệ phần mềm',
            lecturerCount: 4,
            courseCount: 10,
          ),
          DepartmentDto(
            id: 2,
            code: 'TTNT',
            name: 'Trí tuệ nhân tạo',
            lecturerCount: 2,
            courseCount: 6,
          ),
        ],
        getLecturersPage: (query, page, pageSize) async {
          lastPageArgs = (query, page, pageSize);
          return LecturerPageDto(
            items: [
              LecturerDto(
                lecturerId: 33,
                lecturerCode: 'GV001',
                fullName: 'Nguyễn Minh Đạo',
                email: 'dao@school.edu.vn',
                isActive: true,
                departmentCode: 'CNPM',
                departmentName: 'Công nghệ phần mềm',
              ),
              LecturerDto(
                lecturerId: 44,
                lecturerCode: 'GV002',
                fullName: 'Trần Thu Hà',
                email: 'ha@school.edu.vn',
                isActive: false,
                departmentCode: null,
                departmentName: null,
              ),
            ],
            page: page,
            pageSize: pageSize,
            totalItems: 12,
            hasMore: true,
          );
        },
        setLecturerDepartment: (lecturerId, departmentId) async {
          lastSetArgs = (lecturerId, departmentId);
          return LecturerDto(
            lecturerId: lecturerId,
            lecturerCode: 'GV001',
            fullName: 'Nguyễn Minh Đạo',
            email: 'dao@school.edu.vn',
            isActive: true,
            departmentCode: departmentId == null ? null : 'TTNT',
            departmentName: departmentId == null ? null : 'Trí tuệ nhân tạo',
          );
        },
      );

      expect(withLecturerDeptRpc.supportsLecturerDepartmentManagement, isTrue);

      final depts = await withLecturerDeptRpc.getDepartments();
      expect(depts.map((d) => d.code), ['CNPM', 'TTNT']);
      expect(depts.first.name, 'Công nghệ phần mềm');

      final page = await withLecturerDeptRpc.getLecturersPage(
        query: '  GV00  ',
        page: 2,
        pageSize: 5,
      );
      expect(lastPageArgs, ('GV00', 2, 5));
      expect(page.totalItems, 12);
      expect(page.hasMore, isTrue);
      expect(page.items.first.lecturerId, 33);
      expect(page.items.first.departmentLabel, 'CNPM · Công nghệ phần mềm');
      expect(page.items.last.isActive, isFalse);
      expect(page.items.last.departmentLabel, 'Chưa phân bộ môn');

      // Chặn phân trang và ID không hợp lệ trước khi gọi RPC
      await expectLater(
        () => withLecturerDeptRpc.getLecturersPage(page: 0, pageSize: 20),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => withLecturerDeptRpc.getLecturersPage(page: 1, pageSize: 101),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => withLecturerDeptRpc.setLecturerDepartment(
          lecturerId: 0,
          departmentId: 1,
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => withLecturerDeptRpc.setLecturerDepartment(
          lecturerId: 33,
          departmentId: 0,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(lastSetArgs, isNull);

      // Gán bộ môn bằng lecturerId thực tế + departmentId chính thức
      final assigned = await withLecturerDeptRpc.setLecturerDepartment(
        lecturerId: 33,
        departmentId: 2,
      );
      expect(lastSetArgs, (33, 2));
      expect(assigned.departmentCode, 'TTNT');

      // Bỏ bộ môn (departmentId: null)
      final cleared = await withLecturerDeptRpc.setLecturerDepartment(
        lecturerId: 33,
        departmentId: null,
      );
      expect(lastSetArgs, (33, null));
      expect(cleared.departmentCode, isNull);
      expect(cleared.departmentLabel, 'Chưa phân bộ môn');
    },
  );

  test(
    'TASK 28.2: getSections(query), openSections và các RPC draft planning chuyển tiếp đúng tham số và validate đầu vào',
    () async {
      String? capturedQuery;
      (int, List<int>)? capturedOpenArgs;
      TermSectionDraftInput? capturedValidateDraft;
      (TermSectionDraftInput, String)? capturedLecturerOptionsArgs;
      TermSectionDraftInput? capturedCreateDraft;

      final planResult = TermSectionPlanResult(
        committed: true,
        sections: const [],
        createdSectionIds: const [101, 102],
        skippedPlanKeys: const ['K3'],
        incompleteSections: const [],
        lecturerWorkloads: const [],
        issues: const [],
      );

      final phase3Repo = ServerpodSectionManagementRepository.fromRpc(
        getSections:
            ({
              int? termId,
              int? teachingPhase,
              int? courseId,
              int? lecturerId,
              String? status,
              String? query,
              required int page,
              required int pageSize,
            }) async {
              capturedQuery = query;
              return CourseSectionPageDto(
                items: const [],
                total: 0,
                page: page,
                pageSize: pageSize,
              );
            },
        getSectionDetails: (id) async => rpcSection(id: id),
        createSection: (_) async => rpcSection(),
        updateSection: (_) async => rpcSection(),
        openSection: (id) async => rpcSection(id: id, status: 'OPEN'),
        openSections: (termId, ids) async {
          capturedOpenArgs = (termId, ids);
          return BulkStatusResult(opened: ['SEC01'], skipped: const []);
        },
        closeSection: (id) async => rpcSection(id: id, status: 'CLOSED'),
        cancelSection: (id, {reason}) async =>
            rpcSection(id: id, status: 'CANCELLED'),
        getTerms: () async => const [],
        getCoursesPage: (_, _) async => const [],
        searchCourses: (_, _, _) async => const [],
        previewTermSections: (_) async => planResult,
        validateTermSections: (draft) async {
          capturedValidateDraft = draft;
          return planResult;
        },
        getDraftLecturerOptions: (draft, planKey) async {
          capturedLecturerOptionsArgs = (draft, planKey);
          return DraftLecturerOptionsDto(
            planKey: planKey,
            scheduleKnown: true,
            options: const [],
            busyLecturers: const [],
          );
        },
        createTermSections: (draft) async {
          capturedCreateDraft = draft;
          return planResult;
        },
      );

      expect(phase3Repo.supportsBulkOpen, isTrue);

      // getSections trim query và biến chuỗi rỗng thành null
      await phase3Repo.getSections(query: '  CS101  ');
      expect(capturedQuery, 'CS101');
      await phase3Repo.getSections(query: '   ');
      expect(capturedQuery, isNull);

      // openSections khử trùng và chặn ID <= 0
      final bulkRes = await phase3Repo.openSections(10, [5, 8, 5]);
      expect(capturedOpenArgs?.$1, 10);
      expect(capturedOpenArgs?.$2, [5, 8]);
      expect(bulkRes.opened, ['SEC01']);
      expect(() => phase3Repo.openSections(0, []), throwsArgumentError);
      expect(() => phase3Repo.openSections(10, [0]), throwsArgumentError);

      // Draft planning RPCs
      final draft = TermSectionDraftInput(
        termId: 10,
        sections: const [],
        acceptWarnings: true,
      );
      await phase3Repo.validateTermSections(draft);
      expect(capturedValidateDraft?.termId, 10);

      final opts = await phase3Repo.getDraftLecturerOptions(draft, '  P1  ');
      expect(capturedLecturerOptionsArgs?.$2, 'P1');
      expect(opts.planKey, 'P1');
      expect(
        () => phase3Repo.getDraftLecturerOptions(draft, '  '),
        throwsArgumentError,
      );

      final created = await phase3Repo.createTermSections(draft);
      expect(capturedCreateDraft?.acceptWarnings, isTrue);
      expect(created.committed, isTrue);
      expect(created.createdSectionIds, [101, 102]);
      expect(created.skippedPlanKeys, ['K3']);
    },
  );

  test(
    'getRegisteredStudents ánh xạ đầy đủ ENROLLED & COMPLETED và chặn sectionId <= 0',
    () async {
      int? capturedSectionId;
      final withStudentsRepo = ServerpodSectionManagementRepository.fromRpc(
        getSections:
            ({
              int? termId,
              int? teachingPhase,
              int? courseId,
              int? lecturerId,
              String? status,
              String? query,
              required int page,
              required int pageSize,
            }) async => CourseSectionPageDto(
              items: const [],
              total: 0,
              page: page,
              pageSize: pageSize,
            ),
        getSectionDetails: (id) async => rpcSection(id: id),
        createSection: (_) async => rpcSection(),
        updateSection: (_) async => rpcSection(),
        openSection: (id) async => rpcSection(id: id, status: 'OPEN'),
        closeSection: (id) async => rpcSection(id: id, status: 'CLOSED'),
        cancelSection: (id, {reason}) async =>
            rpcSection(id: id, status: 'CANCELLED'),
        getTerms: () async => const [],
        getCoursesPage: (_, _) async => const [],
        searchCourses: (_, _, _) async => const [],
        getRegisteredStudents: (sectionId) async {
          capturedSectionId = sectionId;
          return [
            RegisteredStudentDto(
              studentId: 1,
              studentCode: '22110001',
              studentName: 'SV A',
              schoolEmail: 'a@school.edu.vn',
              enrollmentId: 10,
              registeredAt: DateTime.utc(2026, 8, 20),
              status: 'ENROLLED',
            ),
            RegisteredStudentDto(
              studentId: 2,
              studentCode: '22110002',
              studentName: 'SV B',
              schoolEmail: 'b@school.edu.vn',
              enrollmentId: 11,
              registeredAt: DateTime.utc(2026, 8, 21),
              status: 'COMPLETED',
            ),
          ];
        },
      );

      expect(withStudentsRepo.supportsAdminStudentList, isTrue);
      await expectLater(
        () => withStudentsRepo.getRegisteredStudents(0),
        throwsArgumentError,
      );
      final students = await withStudentsRepo.getRegisteredStudents(88);
      expect(capturedSectionId, 88);
      expect(students, hasLength(2));
      expect(students[0].status, 'ENROLLED');
      expect(students[0].statusLabel, 'Đang học');
      expect(students[1].status, 'COMPLETED');
      expect(students[1].statusLabel, 'Đã hoàn thành');
    },
  );
}

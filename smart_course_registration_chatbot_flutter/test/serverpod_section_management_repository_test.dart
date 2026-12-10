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
      cancelSection: (id) async {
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
        cancelSection: (id) async => rpcSection(id: id),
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
}

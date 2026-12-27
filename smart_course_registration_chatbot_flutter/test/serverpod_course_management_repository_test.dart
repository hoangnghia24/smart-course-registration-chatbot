import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/data/serverpod_course_management_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/course_management/domain/admin_course.dart';

CourseDto sampleDto({int? id = 7, String? description = 'Mô tả'}) => CourseDto(
  id: id,
  code: 'CS101',
  name: 'Lập trình cơ bản',
  credits: 3,
  description: description,
  isActive: true,
);

ServerpodCourseManagementRepository createTestRepository({
  Future<List<CourseDto>> Function(int, int, {bool? isActive})? page,
  Future<List<CourseDto>> Function(String, int, int, {bool? isActive})? search,
  Future<CourseDto> Function(int)? detail,
  Future<CourseDto> Function(CourseDto)? create,
  Future<CourseDto> Function(CourseDto)? update,
  Future<bool> Function(int)? deactivate,
}) => ServerpodCourseManagementRepository.fromRpc(
  getCoursesPage: page ?? (p, s, {isActive}) async => [sampleDto()],
  searchCourses: search ?? (q, p, s, {isActive}) async => [sampleDto()],
  getCourseById: detail ?? (id) async => sampleDto(id: id),
  createCourse: create ?? (dto) async => dto,
  updateCourse: update ?? (dto) async => dto,
  deleteCourse: deactivate ?? (id) async => true,
);

void main() {
  group('F06 Serverpod adapter', () {
    test('Lấy danh sách: truyền đúng pagination và map DTO', () async {
      int? page;
      int? pageSize;
      bool? active;
      final repo = createTestRepository(
        page: (p, s, {isActive}) async {
          page = p;
          pageSize = s;
          active = isActive;
          return [sampleDto(description: null)];
        },
      );
      final items = await repo.getPage(page: 2, isActive: true);
      expect(page, 2);
      expect(pageSize, 20);
      expect(active, isTrue);
      expect(items, hasLength(1));
      expect(items.single.id, 7);
      expect(items.single.code, 'CS101');
      expect(items.single.description, isNull);
      expect(items.single.isActive, isTrue);
    });

    test('Search trim và truyền đúng tham số', () async {
      String? received;
      final repo = createTestRepository(
        search: (q, p, s, {isActive}) async {
          received = '$q/$p/$s/$isActive';
          return [sampleDto()];
        },
      );
      final items = await repo.search(
        query: '  CS101  ',
        page: 3,
        pageSize: 10,
        isActive: false,
      );
      expect(received, 'CS101/3/10/false');
      expect(items.single.credits, 3);
    });

    test('Search rỗng trả về [] mà không gửi RPC', () async {
      var calls = 0;
      final repo = createTestRepository(
        search: (q, p, s, {isActive}) async {
          calls++;
          return [];
        },
      );
      expect(await repo.search(query: '   '), isEmpty);
      expect(calls, 0);
    });

    test('GetById forward courseId và trả domain model', () async {
      final repo = createTestRepository(
        detail: (id) async => sampleDto(id: id),
      );
      final item = await repo.getById(42);
      expect(item.id, 42);
      expect(item.name, 'Lập trình cơ bản');
    });

    test('Create không gửi ID của domain model', () async {
      CourseDto? sent;
      final repo = createTestRepository(
        create: (dto) async {
          sent = dto;
          return sampleDto(id: 99);
        },
      );
      final created = await repo.create(
        const AdminCourse(
          id: 25,
          code: 'CS101',
          name: 'Lập trình cơ bản',
          credits: 3,
        ),
      );
      expect(sent!.id, isNull);
      expect(created.id, 99);
    });

    test('Update bảo toàn ID, không tự normalize tên mã', () async {
      CourseDto? sent;
      final repo = createTestRepository(
        update: (dto) async {
          sent = dto;
          return dto;
        },
      );
      final edited = await repo.update(
        const AdminCourse(
          id: 8,
          code: 'CS101',
          name: 'Lập trình nâng cao',
          credits: 4,
        ),
      );
      expect(sent!.id, 8);
      expect(sent!.credits, 4);
      expect(edited.name, 'Lập trình nâng cao');
    });

    test('Update thiếu ID bị chặn trước RPC', () async {
      var called = false;
      final repo = createTestRepository(
        update: (dto) async {
          called = true;
          return dto;
        },
      );
      await expectLater(
        repo.update(const AdminCourse(code: 'CS1', name: 'Môn', credits: 2)),
        throwsArgumentError,
      );
      expect(called, isFalse);
    });

    test('Deactivate trả nguyên false từ BE', () async {
      int? sent;
      final repo = createTestRepository(
        deactivate: (id) async {
          sent = id;
          return false;
        },
      );
      expect(await repo.deactivate(5), isFalse);
      expect(sent, 5);
    });

    test('Forward lỗi RPC, không chuyển thành danh sách rỗng', () async {
      final repo = createTestRepository(
        page: (p, s, {isActive}) async {
          throw StateError('network failed');
        },
      );
      await expectLater(repo.getPage(page: 1), throwsStateError);
    });

    test('Validation phân trang và ID trước RPC', () async {
      final repo = createTestRepository();
      await expectLater(repo.getPage(page: 0), throwsArgumentError);
      await expectLater(
        repo.getPage(page: 1, pageSize: 51),
        throwsArgumentError,
      );
      await expectLater(repo.getById(0), throwsArgumentError);
      await expectLater(repo.deactivate(-1), throwsArgumentError);
    });

    test(
      'TASK 25.1: ánh xạ getDepartments, getCourseDepartments và setCourseDepartments đúng tham số RPC',
      () async {
        var getAllCalls = 0;
        int? requestedCourseId;
        int? savedCourseId;
        List<int>? savedDeptIds;

        final deptCnpm = DepartmentDto(
          id: 1,
          code: 'CNPM',
          name: 'Công nghệ phần mềm',
          lecturerCount: 5,
          courseCount: 12,
        );
        final deptTtnt = DepartmentDto(
          id: 2,
          code: 'TTNT',
          name: 'Trí tuệ nhân tạo',
          lecturerCount: 3,
          courseCount: 8,
        );

        final repo = ServerpodCourseManagementRepository.fromRpc(
          getCoursesPage: (p, s, {isActive}) async => [sampleDto()],
          searchCourses: (q, p, s, {isActive}) async => [sampleDto()],
          getCourseById: (id) async => sampleDto(id: id),
          createCourse: (dto) async => dto,
          updateCourse: (dto) async => dto,
          deleteCourse: (id) async => true,
          getDepartments: () async {
            getAllCalls++;
            return [deptCnpm, deptTtnt];
          },
          getCourseDepartments: (courseId) async {
            requestedCourseId = courseId;
            return [deptCnpm];
          },
          setCourseDepartments: (courseId, departmentIds) async {
            savedCourseId = courseId;
            savedDeptIds = departmentIds;
            return [
              if (departmentIds.contains(1)) deptCnpm,
              if (departmentIds.contains(2)) deptTtnt,
            ];
          },
        );

        expect(repo.supportsCourseDepartments, isTrue);

        final all = await repo.getDepartments();
        expect(getAllCalls, 1);
        expect(all, hasLength(2));
        expect(all.first.code, 'CNPM');
        expect(all.first.name, 'Công nghệ phần mềm');
        expect(all.first.lecturerCount, 5);
        expect(all.first.courseCount, 12);

        final current = await repo.getCourseDepartments(15);
        expect(requestedCourseId, 15);
        expect(current.single.id, 1);

        // Chặn courseId <= 0 hoặc departmentId <= 0 trước khi gọi RPC
        await expectLater(repo.getCourseDepartments(0), throwsArgumentError);
        await expectLater(
          repo.setCourseDepartments(0, const [1]),
          throwsArgumentError,
        );
        await expectLater(
          repo.setCourseDepartments(15, const [1, 0]),
          throwsArgumentError,
        );
        expect(savedCourseId, isNull);

        // Lưu nhiều bộ môn (loại bỏ ID trùng lặp)
        final updated = await repo.setCourseDepartments(15, const [1, 2, 1]);
        expect(savedCourseId, 15);
        expect(savedDeptIds, [1, 2]);
        expect(updated.map((d) => d.code), ['CNPM', 'TTNT']);

        // Lưu rỗng -> môn học dùng chung
        final cleared = await repo.setCourseDepartments(15, const []);
        expect(savedDeptIds, isEmpty);
        expect(cleared, isEmpty);
      },
    );
  });
}

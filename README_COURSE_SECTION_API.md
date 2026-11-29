# Course Section API

Backend: Serverpod 3.4.13. Các API dưới đây là Serverpod RPC, phía Flutter nên gọi qua package `smart_course_registration_chatbot_client` đã được generate thay vì tự ghép REST URL.

## Quyền truy cập

- `admin`: tạo/cập nhật học kỳ, lớp học phần, đổi trạng thái và phân lớp tự động.
- `lecturer`: xem các lớp được phân công.
- `student`: xem lớp `OPEN` thuộc CTĐT chính thức của mình.

Mọi endpoint đều yêu cầu đăng nhập và dùng `AccountGuard` hiện có.

## AcademicTermEndpoint

### `createTerm(AcademicTermInput input) -> AcademicTerm`

### `updateTerm(AcademicTermInput input) -> AcademicTerm`

`id` phải bỏ trống khi tạo và bắt buộc khi cập nhật. Mỗi học kỳ có đúng hai khoảng giảng dạy; `maxCreditsPerTerm` áp dụng cho toàn học kỳ và mặc định là `28`.

```json
{
  "academicYear": "2026-2027",
  "termName": "HK1",
  "status": "PLANNED",
  "maxCreditsPerTerm": 28,
  "startAt": "2026-09-01T00:00:00Z",
  "endAt": "2027-01-31T23:59:59Z",
  "phase1StartAt": "2026-09-01T00:00:00Z",
  "phase1EndAt": "2026-10-31T23:59:59Z",
  "phase2StartAt": "2026-11-01T00:00:00Z",
  "phase2EndAt": "2027-01-31T23:59:59Z",
  "registrationStartAt": "2026-08-01T00:00:00Z",
  "registrationEndAt": "2026-08-15T23:59:59Z",
  "adjustmentStartAt": "2026-08-16T00:00:00Z",
  "adjustmentEndAt": "2026-08-31T23:59:59Z"
}
```

### `getTerms() -> List<AcademicTerm>`

### `getTermDetails(int termId) -> AcademicTerm`

Trạng thái học kỳ: `PLANNED`, `ACTIVE`, `CLOSED`, `COMPLETED`.

## CourseSectionEndpoint

### `createSection(CourseSectionInput input) -> CourseSectionDto`

### `updateSection(CourseSectionInput input) -> CourseSectionDto`

`id` phải bỏ trống khi tạo và bắt buộc khi cập nhật. Cập nhật lớp sẽ thay toàn bộ danh sách `timetable` trong cùng transaction.

```json
{
  "courseId": 12,
  "termId": 4,
  "teachingPhase": 1,
  "lecturerId": 7,
  "sectionCode": "INPR130285-01",
  "capacity": 50,
  "minimumEnrollment": 15,
  "reservedSeats": 10,
  "status": "DRAFT",
  "timetable": [
    {"dayOfWeek": 2, "startPeriod": 1, "endPeriod": 3, "room": "A101"},
    {"dayOfWeek": 5, "startPeriod": 4, "endPeriod": 6, "room": "A101"}
  ]
}
```

`dayOfWeek`: `1` (Thứ Hai) đến `7` (Chủ Nhật). Tiết đầu và cuối được tính bao gồm cả hai đầu; do đó `1-3` trùng `3-5`.

Trạng thái lớp: `DRAFT`, `OPEN`, `CLOSED`, `IN_PROGRESS`, `COMPLETED`, `CANCELLED`.

Các trường sĩ số trả về:

- `currentEnrollment`: đếm trực tiếp Enrollment có trạng thái `ENROLLED`.
- `availableSeats = max(0, capacity - currentEnrollment)`.
- `autoAssignmentCapacity = capacity - reservedSeats`.

### `getSections(...) -> CourseSectionPageDto`

Tham số tùy chọn: `termId`, `teachingPhase`, `courseId`, `lecturerId`, `status`; phân trang `page` mặc định `1`, `pageSize` mặc định `20`, tối đa `100`.

### `getSectionDetails(int sectionId) -> CourseSectionDto`

### `openSection(int sectionId) -> CourseSectionDto`

Lớp chỉ được mở khi đã có lịch học.

### `closeSection(int sectionId) -> CourseSectionDto`

### `cancelSection(int sectionId) -> CourseSectionDto`

Khi hủy lớp, các Enrollment `ENROLLED` được chuyển thành `SECTION_CANCELLED` trong cùng transaction; không xóa cứng.

### `getMyTeachingSections() -> List<CourseSectionDto>`

Chỉ dành cho lecturer; không trả lớp đã hủy.

### `getAvailableSections({int? termId}) -> List<CourseSectionDto>`

Chỉ dành cho student. Chỉ trả lớp `OPEN` có môn thuộc CTĐT chính thức của sinh viên. DTO không chứa danh sách sinh viên khác.

## Phân lớp tự động

### `previewAutoAssignment(AutoAssignmentRequest request) -> AutoAssignmentResult`

Không ghi database.

### `confirmAutoAssignment(AutoAssignmentRequest request) -> AutoAssignmentResult`

Tính lại toàn bộ điều kiện và ghi Enrollment trong transaction. Enrollment mới có `source = autoAssigned`. Chạy lại không tạo đăng ký trùng và không chuyển lớp sinh viên đã có đăng ký hiệu lực.

```json
{
  "termId": 4,
  "courseId": 12,
  "curriculumVersionId": 9,
  "admissionYear": 2026,
  "plannedSemester": 1,
  "sectionIds": [31, 32, 33]
}
```

Kết quả gồm:

```json
{
  "totalStudents": 120,
  "eligibleStudents": 118,
  "assignedStudents": 110,
  "unassignedStudents": 10,
  "sections": [
    {
      "sectionId": 31,
      "sectionCode": "INPR130285-01",
      "assignedCount": 40,
      "currentEnrollment": 0,
      "autoAssignmentCapacity": 40,
      "remainingAutoCapacity": 0,
      "availableSeats": 10
    }
  ],
  "assignments": [
    {"studentId": 101, "studentCode": "K26-0001", "sectionId": 31, "sectionCode": "INPR130285-01"}
  ],
  "unassigned": [
    {"studentId": 119, "studentCode": "K26-0119", "reason": "Không còn chỗ phân lớp tự động."}
  ],
  "confirmed": false
}
```

Hệ thống chỉ tự phân môn bắt buộc đúng học kỳ CTĐT, kiểm tra đã đạt, đăng ký hiện hữu, prerequisite, lịch học, giới hạn tín chỉ và sức chứa tự động. Lớp được chọn theo sĩ số mô phỏng thấp nhất, sau đó theo mã lớp để kết quả ổn định.

## Lỗi nghiệp vụ thường gặp

- `INVALID_TIME_RANGE`, `PHASE_OUTSIDE_TERM`, `TERM_PHASE_NOT_CONFIGURED`.
- `INVALID_CAPACITY`, `INVALID_TIMETABLE`, `SECTION_TIMETABLE_CONFLICT`.
- `LECTURER_TIMETABLE_CONFLICT`, `SECTION_INCOMPLETE`.
- `INVALID_AUTO_ASSIGNMENT_REQUEST`, `INVALID_AUTO_ASSIGNMENT_SECTIONS`.
- `AUTH_REQUIRED`, `FORBIDDEN`.

Lỗi được trả bằng `AppException` với hai trường `code` và `message`.

## Lệnh phát triển

Chạy từ `smart_course_registration_chatbot_server`:

```powershell
serverpod generate
dart analyze
dart run bin/main.dart --apply-migrations
```

Migration của tính năng đã được tạo trong `migrations/20261128220310097-course-section-management`.

Seed DEV chạy tự động khi server khởi động ở development. Để bật dữ liệu tài khoản/fixture DEV theo cơ chế hiện có:

```powershell
$env:APP_ENV = 'development'
$env:ALLOW_DEV_SEED = 'true'
dart run bin/main.dart --apply-migrations
```

Seed là idempotent, không xóa dữ liệu RAG hoặc dữ liệu sinh viên hiện hữu.

Chạy test riêng của tính năng:

```powershell
dart test test/integration/course_section_endpoint_test.dart
```

## Giới hạn hiện tại

- Chưa có API student tự đăng ký/hủy/chuyển lớp.
- Chưa có rule engine đầy đủ hay tự động tạo thêm lớp khi thiếu chỗ.
- Chưa xếp thời khóa biểu tự động và chưa quản lý phòng học thành thực thể riêng.
- Kiểm tra xung đột phòng chưa được bật; xung đột giảng viên và sinh viên đã được kiểm tra.
- `lecturerName` tạm dùng email trường vì model hiện tại chưa có trường họ tên.

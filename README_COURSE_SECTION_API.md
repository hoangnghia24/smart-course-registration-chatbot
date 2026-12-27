# Course Section API

Backend: Serverpod 3.4.13. Các API dưới đây là Serverpod RPC, phía Flutter nên gọi qua package `smart_course_registration_chatbot_client` đã được generate thay vì tự ghép REST URL.

## Quyền truy cập

- `admin`: tạo/cập nhật học kỳ, lớp học phần, đổi trạng thái và phân lớp tự động.
- `lecturer`: xem các lớp được phân công.
- `student`: xem lớp `OPEN` thuộc CTĐT chính thức của mình.

Mọi endpoint đều yêu cầu đăng nhập và dùng `AccountGuard` hiện có.

## Đăng ký học phần của sinh viên

Hợp đồng chi tiết cho FE (chữ ký RPC, DTO, mã lỗi và luồng gọi): [README_STUDENT_REGISTRATION_API.md](README_STUDENT_REGISTRATION_API.md).

Các RPC dưới đây yêu cầu đăng nhập với vai trò `student`; ID sinh viên luôn lấy từ phiên đăng nhập.

### `StudentEndpoint.registerSection(int sectionId) -> StudentEnrollmentDto`

Chỉ đăng ký khi đang trong cửa sổ đăng ký hoặc điều chỉnh của học kỳ, môn đang hoạt động (`Course.isActive` do admin quản lý), lớp có trạng thái `OPEN`, môn thuộc CTĐT đã công bố của sinh viên, các môn tiên quyết đã có kết quả đạt và công bố (môn tiên quyết nằm cùng học kỳ trong CTĐT thì chỉ cần đang đăng ký trong kỳ), tổng tín chỉ học kỳ không vượt 28 hoặc mức thấp hơn do học kỳ quy định, lịch học không trùng với đăng ký hiệu lực, lớp còn chỗ, và sinh viên chưa đăng ký lớp hoặc môn đó trong kỳ. Ghi đăng ký với `status = ENROLLED`, `source = selfRegistered`.

### `StudentEndpoint.cancelRegistration(int enrollmentId) -> StudentEnrollmentDto`

Chỉ hủy đăng ký hiệu lực của chính sinh viên trong cửa sổ đăng ký hoặc điều chỉnh. Lưu lịch sử bằng `status = CANCELLED` và `cancelledAt`.

### `StudentEndpoint.switchSection(int enrollmentId, int targetSectionId) -> StudentEnrollmentDto`

Chỉ chuyển sang lớp khác cùng môn, cùng học kỳ. Lớp đích phải mở, còn chỗ, lịch không trùng với các lớp còn lại và đáp ứng các điều kiện đăng ký. Hủy đăng ký cũ và tạo đăng ký mới trong một transaction; nếu thất bại, đăng ký cũ vẫn hiệu lực.

### `StudentEndpoint.getMyRegistrations({int? termId}) -> List<StudentEnrollmentDto>`

Chỉ khả dụng trong cửa sổ đăng ký hoặc điều chỉnh của học kỳ duy nhất đang mở. Trả đăng ký và lịch sử của kỳ này, kèm lớp, giảng viên, lịch học, `status` và `isOfficial`. `termId` khác kỳ mở hoặc hết hạn trả `REGISTRATION_CLOSED`. FE chỉ hiển thị bản ghi `isOfficial`.

### `StudentEndpoint.getMyCancelledSections({int? termId}) -> List<StudentEnrollmentDto>`

Chỉ đọc, **không phụ thuộc đợt đăng ký**: dùng được cả sau khi đóng đợt để hiển thị cảnh báo trên Student Dashboard. Trả các đăng ký `SECTION_CANCELLED` của sinh viên (mới hủy trước), kèm `cancelledAt` và `cancelReason` (nullable; cũng có ở `section.cancelReason`). `termId` null = mọi học kỳ; `termId` không tồn tại trả `TERM_NOT_FOUND`.

### `StudentEndpoint.getMyTimetable(int termId) -> List<StudentEnrollmentDto>`

Trả các lớp sinh viên đang học hoặc đã học xong trong kỳ (lượt học `ENROLLED` hoặc `COMPLETED`, trừ lớp bị hủy), gồm các tiết học và giảng viên. `status` ở đây luôn là `ENROLLED`; kết quả học tập lấy từ Academic Progress.
F18 giữ quyền truy vấn theo học kỳ kể cả sau khi đóng đăng ký.

### `StudentEndpoint.getRegistrationRecommendations(int termId) -> List<RegistrationRecommendationDto>`

Gợi ý các môn chưa đạt hoặc chưa học trong CTĐT đã công bố, ưu tiên môn bắt buộc cần học lại, rồi các môn bắt buộc khác, rồi môn tự chọn. Mỗi môn có lý do và danh sách lớp `OPEN` thực sự đăng ký được tại thời điểm truy vấn: còn chỗ, không trùng lịch, đáp ứng tiên quyết và giới hạn tín chỉ. Chỉ trả gợi ý trong thời hạn đăng ký hoặc điều chỉnh; khi sinh viên thực hiện đăng ký, server kiểm tra lại toàn bộ điều kiện trong transaction.

### `CourseSectionEndpoint.getRegisteredStudents(int sectionId) -> List<RegisteredStudentDto>`

Giảng viên phụ trách lớp và Admin xem được. Danh sách gồm sinh viên `ENROLLED` và `COMPLETED`, nên lớp đã công bố điểm vẫn còn đủ sinh viên.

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

Quy tắc giữa các học kỳ:

- `academicYear` có dạng `YYYY-YYYY` với hai năm liên tiếp (`INVALID_TERM`).
- Chỉ một học kỳ được `ACTIVE`; phải đóng học kỳ cũ trước (`INVALID_TERM_STATUS`).
- Thời gian các học kỳ không được trùng nhau (`TERM_DATES_OVERLAP`).

### `getTerms() -> List<AcademicTerm>`

### `getTermDetails(int termId) -> AcademicTerm`

Trạng thái học kỳ: `PLANNED`, `ACTIVE`, `CLOSED`, `COMPLETED`.

## CourseSectionEndpoint

### `createSection(CourseSectionInput input) -> CourseSectionDto`

### `updateSection(CourseSectionInput input) -> CourseSectionDto`

Đổi trạng thái bị chặn bằng `INVALID_SECTION_STATUS` (đọc `message` để biết lý do) khi: lớp đã hủy có đăng ký `SECTION_CANCELLED` được chuyển sang trạng thái khác (áp dụng cả với `openSection`, `closeSection`), hoặc lớp còn sinh viên được chuyển về `DRAFT`.

`id` phải bỏ trống khi tạo và bắt buộc khi cập nhật. Cập nhật lớp sẽ thay toàn bộ danh sách `timetable` trong cùng transaction.

- Mỗi ngày có 12 tiết; tiết ngoài khoảng 1–12 trả lỗi `INVALID_TIMETABLE`.
- Không giảm `capacity` xuống dưới số sinh viên đang học lớp (`INVALID_CAPACITY`).
- Đổi lịch, đợt học hoặc học kỳ mà trùng lịch lớp khác của sinh viên đang học lớp thì trả lỗi `STUDENT_TIMETABLE_CONFLICT`; `message` nêu MSSV và mã lớp bị trùng (tối đa 10 sinh viên).

**Quy tắc bộ môn:** giảng viên chỉ được phân công dạy môn thuộc bộ môn của mình (xem [Bộ môn](#bộ-môn)). Khi tạo lớp, hoặc khi cập nhật lớp mà đổi giảng viên hay đổi môn, nếu sai bộ môn sẽ trả lỗi `LECTURER_DEPARTMENT_MISMATCH`. Lớp đã phân công từ trước khi có quy tắc vẫn sửa được các thông tin khác.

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

- `currentEnrollment`: đếm Enrollment có trạng thái `ENROLLED` hoặc `COMPLETED` (sinh viên đã có điểm vẫn giữ chỗ).
- `availableSeats = max(0, capacity - currentEnrollment)`.
- Với sinh viên học đúng kế hoạch lần đầu, `getRegistrationPlan`, `getAvailableSections` và `searchAvailableSections` trả `availableSeats = max(0, capacity - reservedSeats - currentEnrollment)`, đúng số chỗ sinh viên đó đăng ký được.
- `autoAssignmentCapacity = capacity - reservedSeats`.

**Tạo lớp không cần chờ điểm kỳ trước.** Chỉ phân lớp tự động mới yêu cầu học kỳ gần nhất có sinh viên học trước đó đã công bố điểm cho mọi sinh viên của mọi lớp không bị hủy; còn thiếu thì trả lỗi `PREVIOUS_GRADES_NOT_FINAL`, `message` nêu số lớp và mã các lớp chưa chốt.

### `createSectionsBatch(CourseSectionBatchInput input) -> List<CourseSectionDto>`

Admin tạo nhiều lớp của cùng một môn, học kỳ và đợt trong một lần. Sau đó sửa từng lớp bằng `updateSection` (thêm lịch, đổi giảng viên, sức chứa...) rồi `openSection`.

- Mỗi lần tạo từ 1 đến 50 lớp. Tất cả ở trạng thái `DRAFT`, **chưa có lịch**, 0 sinh viên.
- Mã lớp tự sinh theo dạng `<tiền tố>-NN`. Tiền tố mặc định là mã môn, được viết hoa, tối đa 40 ký tự. Số thứ tự nối tiếp số lớn nhất đã có của tiền tố đó trong học kỳ (kể cả lớp đã hủy). Ví dụ học kỳ đã có `CS201-02` thì lần tạo 3 lớp tiếp theo ra `CS201-03..05`.
- `lecturerIds` được gán xoay vòng: lớp 1 nhận phần tử đầu, lớp 2 nhận phần tử thứ hai... Truyền 1 phần tử thì mọi lớp cùng giảng viên. Mỗi giảng viên trong danh sách đều phải đúng bộ môn của môn.
- Để `lecturerIds` rỗng thì server tự chọn: lấy các giảng viên đang hoạt động được dạy môn này (đúng bộ môn nếu môn có gắn bộ môn), mỗi lớp giao cho người đang có ít tiết/tuần nhất trong đợt (lớp chưa có lịch tính theo số ước lượng). Nếu không có ai phù hợp thì trả lỗi `NO_ELIGIBLE_LECTURER`.
- Kiểm tra giống `createSection`: môn còn hoạt động và có trong danh sách môn mở của học kỳ, giảng viên đang hoạt động, học kỳ đã cấu hình đợt học, sĩ số hợp lệ. Chạy trong một transaction: có lỗi thì không tạo lớp nào.
- `deliveryMode` (tùy chọn): `ONSITE` (mặc định khi null) hoặc `ONLINE`, áp dụng cho mọi lớp được tạo. Lớp `ONLINE` không cần phòng khi thêm lịch và mở lớp. Giá trị khác trả `INVALID_DELIVERY_MODE`.
- Ghi một dòng nhật ký `SECTION_CREATED` cho cả lần tạo.

```json
{
  "termId": 1,
  "courseId": 12,
  "teachingPhase": 1,
  "count": 5,
  "lecturerIds": [3, 7],
  "capacity": 60,
  "minimumEnrollment": 15,
  "reservedSeats": 5,
  "sectionCodePrefix": null,
  "deliveryMode": "ONLINE"
}
```

Lỗi riêng: `INVALID_BATCH_COUNT`, `INVALID_DELIVERY_MODE`, `INVALID_SECTION_CODE` (tiền tố quá dài), `LECTURER_NOT_AVAILABLE` (có giảng viên không hoạt động), `LECTURER_DEPARTMENT_MISMATCH`, `NO_ELIGIBLE_LECTURER`.

### `getSections(...) -> CourseSectionPageDto`

Tham số tùy chọn: `termId`, `teachingPhase`, `courseId`, `lecturerId`, `status`, `query` (mã lớp, mã môn hoặc tên môn; không phân biệt hoa thường và dấu, tối đa 64 ký tự); phân trang `page` mặc định `1`, `pageSize` mặc định `20`, tối đa `100`.

### `getSectionDetails(int sectionId) -> CourseSectionDto`

### `openSection(int sectionId) -> CourseSectionDto`

Lớp chỉ được mở khi đã có lịch học. Lớp trực tiếp (`ONSITE`) còn phải có phòng đang hoạt động trong `app_room`, đủ sức chứa và không trùng phòng với lớp khác; lớp `ONLINE` không cần phòng. Cùng điều kiện áp dụng khi lưu lớp với `status = OPEN` và khi mở hàng loạt.

### `openSections(int termId, List<int> sectionIds) -> BulkStatusResult`

Mở nhiều lớp `DRAFT`; `sectionIds` rỗng nghĩa là mọi lớp `DRAFT` của kỳ. Lớp không đạt nằm trong `skipped` kèm `reasonCode`, không chặn lớp khác.

### `getRooms() -> List<Room>`

Phòng đang hoạt động, dùng để chọn phòng khi sửa lịch.

### Hình thức học

`CourseSectionInput.deliveryMode` nhận `ONSITE` hoặc `ONLINE`; bỏ trống khi tạo là `ONSITE`, khi sửa là giữ nguyên. Môn có tín chỉ thực hành hoặc `Course.onlineAllowed = false` không được học trực tuyến (`ONLINE_NOT_ALLOWED`).

## Mở lớp cho cả học kỳ

Chỉ dành cho Admin. Quy tắc và DTO chi tiết: [thiết kế mở lớp và phân lớp tự động](smart_course_registration_chatbot_server/docs/thiet-ke-mo-lop-va-phan-lop-tu-dong.md).

1. `academicTerm.suggestTermOffering(termId)`: gợi ý môn và số lớp theo CTĐT, chỉ đếm sinh viên đúng tiến độ và đã đạt môn tiên quyết (`expectedStudents` có thể bằng 0). Môn tiên quyết cùng học kỳ trong CTĐT mà sinh viên học song song được thì vẫn tính; đang học môn tiên quyết của kỳ trước, chưa có điểm, thì chưa tính.
2. `courseSection.previewTermSections(input)`: tạo bản nháp có lịch, phòng, giảng viên. Không ghi DB. Kỳ trước chưa chốt điểm thì vẫn xem trước được, `issues` có thêm **cảnh báo** `PREVIOUS_GRADES_NOT_FINAL` (không gắn `planKey`) vì số lớp gợi ý có thể ít hơn thực tế; bước 4 cần `acceptWarnings = true`.
3. `courseSection.validateTermSections(draft)` và `getDraftLecturerOptions(draft, planKey)`: kiểm tra bản nháp đã sửa, lấy giảng viên đúng bộ môn và còn rảnh cho một dòng.
4. `courseSection.createTermSections(draft)`: kiểm tra lại rồi tạo lớp `DRAFT`. Còn lỗi chặn, hoặc còn cảnh báo mà `acceptWarnings = false`, thì trả `committed = false` và không ghi gì.
5. `openSections(termId, [])`, sau đó `previewTermAutoAssignment(termId)` / `confirmTermAutoAssignment(termId)` để phân lớp mọi môn của mọi khóa. Sinh viên được xếp theo nhóm: cả nhóm có cùng một bộ lớp, chỉ môn chưa đạt tiên quyết bị bỏ ra (quy tắc R28).

### `closeSection(int sectionId) -> CourseSectionDto`

### `cancelSection(int sectionId, {String? reason}) -> CourseSectionDto`

Khi hủy lớp, các Enrollment `ENROLLED` được chuyển thành `SECTION_CANCELLED` trong cùng transaction; không xóa cứng. `reason` tùy chọn (cắt khoảng trắng, tối đa 500 ký tự, quá dài trả `INVALID_CANCEL_REASON`) được lưu vào lớp và trả trong `CourseSectionDto.cancelReason` / `StudentEnrollmentDto.cancelReason`; gọi cũ không truyền `reason` vẫn hợp lệ (`cancelReason = null`).

### `getMyTeachingSections() -> List<CourseSectionDto>`

Chỉ dành cho lecturer; không trả lớp đã hủy.

### `getAvailableSections({int? termId}) -> List<CourseSectionDto>`

Chỉ dành cho student `STUDYING` trong cửa sổ đăng ký của học kỳ duy nhất đang mở. Chỉ trả lớp `OPEN` có môn đang hoạt động và thuộc CTĐT của sinh viên trong kỳ này. `termId` khác kỳ đang mở hoặc ngoài cửa sổ trả `REGISTRATION_CLOSED`. DTO không chứa danh sách sinh viên khác; các điều kiện đăng ký cá nhân được kiểm tra ở RPC đăng ký/gợi ý.

## Bộ môn

Mỗi giảng viên thuộc một bộ môn (`Lecturer.departmentId`). Mỗi môn có thể thuộc một hoặc nhiều bộ môn (bảng `app_course_department`); ví dụ Lập trình di động thuộc cả CNPM và TTNT.

- Môn có gắn bộ môn: chỉ giảng viên thuộc một trong các bộ môn đó được dạy.
- Môn không gắn bộ môn nào (đại cương, cơ sở ngành dùng chung): giảng viên nào đang hoạt động cũng được dạy.
- Giảng viên chưa có bộ môn: chỉ dạy được môn không gắn bộ môn.

Seed tạo 5 bộ môn CNPM, HTTT, TTNT, ATTT, KTDL. Môn được gắn bộ môn theo `data/curricula.json`: môn thuộc khối chuyên ngành CNTT gắn với chuyên ngành tương ứng; môn chỉ có trong CTĐT ATTT hoặc KTDL gắn với ATTT hoặc KTDL. Seed chỉ nạp vào cơ sở dữ liệu trống, nên chỉnh sửa của Admin được giữ nguyên.

Tất cả các API dưới đây chỉ dành cho Admin (`DepartmentEndpoint`):

### `getDepartments() -> List<DepartmentDto>`

Danh sách bộ môn kèm `lecturerCount` và `courseCount`.

### `setLecturerDepartment(int lecturerId, int? departmentId) -> LecturerDto`

Gán giảng viên vào bộ môn; truyền `null` để bỏ. Không thay đổi các lớp đã phân công. Ghi nhật ký `LECTURER_DEPARTMENT_SET`.

### `getCourseDepartments(int courseId) -> List<DepartmentDto>`

### `setCourseDepartments(int courseId, List<int> departmentIds) -> List<DepartmentDto>`

Đặt lại toàn bộ danh sách bộ môn của môn; danh sách rỗng nghĩa là môn dùng chung. Ghi nhật ký `COURSE_DEPARTMENTS_SET`.

### `getEligibleLecturers(int courseId, int termId) -> List<EligibleLecturerDto>`

Danh sách giảng viên được dạy môn trong học kỳ, theo thứ tự ưu tiên: đúng bộ môn trước, rồi ít tiết/tuần trước, rồi theo mã giảng viên. Truyền thêm `teachingPhase` (tùy chọn) để tính tiết/tuần riêng của đợt đó. Màn hình chọn giảng viên nên dùng API này thay cho `getLecturersPage`.

`LecturerDto` (trong `getLecturersPage`) có thêm `departmentCode` và `departmentName`.

## Phân lớp tự động

### `previewAutoAssignment(AutoAssignmentRequest request) -> AutoAssignmentResult`

Không ghi database. Cũng như khi xác nhận, học kỳ trước phải đã chốt hết điểm (`PREVIOUS_GRADES_NOT_FINAL`).

### `confirmAutoAssignment(AutoAssignmentRequest request) -> AutoAssignmentResult`

Tính lại toàn bộ điều kiện và ghi Enrollment trong transaction. Enrollment mới có `source = autoAssigned`. Đăng ký có hiệu lực ngay, sinh viên thấy lớp trong lịch học. Chạy lại không tạo đăng ký trùng và không chuyển lớp sinh viên đã có đăng ký hiệu lực.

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

`plannedSemester` có thể bỏ trống (server tự tính) và `sectionIds` có thể rỗng (mọi lớp `DRAFT`, `OPEN`, `CLOSED` của môn trong kỳ). Chỉ lớp chính thức nhận sinh viên: lớp `DRAFT` và lớp bị loại vì lý do khác nằm trong `skippedSections`, Admin cần mở lớp trước khi phân lớp.

Hệ thống chỉ tự phân môn bắt buộc, có xếp lịch, tính vào tốt nghiệp, đúng học kỳ CTĐT và đúng chuyên ngành của sinh viên. Sinh viên đã đạt hoặc thuộc diện học lại (đã có điểm `FAILED` công bố) không được phân tự động. Hệ thống còn kiểm tra đã đạt, đăng ký hiện hữu, prerequisite, lịch học, giới hạn tín chỉ và sức chứa tự động. Lớp được chọn theo sĩ số mô phỏng thấp nhất, sau đó theo mã lớp để kết quả ổn định.

## Lỗi nghiệp vụ thường gặp

- `INVALID_TERM`, `INVALID_TERM_STATUS`, `TERM_DATES_OVERLAP`.
- `INVALID_TIME_RANGE`, `PHASE_OUTSIDE_TERM`, `TERM_PHASE_NOT_CONFIGURED`.
- `INVALID_CAPACITY`, `INVALID_TIMETABLE`, `SECTION_TIMETABLE_CONFLICT`, `STUDENT_TIMETABLE_CONFLICT`.
- `LECTURER_TIMETABLE_CONFLICT`, `SECTION_INCOMPLETE`.
- `ROOM_CONFLICT`, `ROOM_NOT_AVAILABLE`, `ROOM_CAPACITY_EXCEEDED`, `ONLINE_NOT_ALLOWED`, `INVALID_DELIVERY_MODE`.
- `TERM_PLAN_EMPTY`, `INVALID_TERM_PLAN`, `PHASE_CONFLICT_UNRESOLVED`, `NO_ACTIVE_ROOM`, `AUTO_ASSIGNMENT_CLOSED`, `PREVIOUS_GRADES_NOT_FINAL`.
- `INVALID_BATCH_COUNT` (tạo hàng loạt), `LECTURER_DEPARTMENT_MISMATCH`, `NO_ELIGIBLE_LECTURER`, `DEPARTMENT_NOT_FOUND`.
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

Dữ liệu mẫu được nạp khi server khởi động ở development và cơ sở dữ liệu còn trống; cơ sở dữ liệu đã có dữ liệu thì không bị thay đổi. Xem [docs/seed_data.md](smart_course_registration_chatbot_server/docs/seed_data.md).

Chạy test riêng của tính năng:

```powershell
dart test test/integration/course_section_endpoint_test.dart
```

## Giới hạn hiện tại

- Chưa tự động tạo thêm lớp khi thiếu chỗ.
- Danh sách phòng (`app_room`) nạp từ `data/rooms.json`; chưa có màn hình quản lý phòng.
- `lecturerName` tạm dùng email trường vì model hiện tại chưa có trường họ tên.

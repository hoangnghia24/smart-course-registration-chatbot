# Hợp đồng API đăng ký học phần cho FE

Backend dùng Serverpod 3.4.13. FE gọi các phương thức trong package `smart_course_registration_chatbot_client` đã sinh. Đây là **RPC**, không phải REST; không tự ghép URL hay gửi JSON trực tiếp tới các tên phương thức dưới đây. Ví dụ dùng biến `client` đã khởi tạo và đã đăng nhập trong ứng dụng.

## Quyền truy cập và luồng dữ liệu

| Vai trò | Quyền trong phạm vi tài liệu |
| --- | --- |
| `student` | Xem học kỳ, lớp mở, gợi ý, đăng ký, hủy, chuyển lớp, danh sách đăng ký và thời khóa biểu của chính mình. |
| `lecturer` | Xem lớp mình được phân công và danh sách sinh viên đang đăng ký các lớp đó. |

Mọi RPC dưới đây yêu cầu đăng nhập. BE lấy `studentId` hoặc `lecturerId` từ phiên xác thực; FE không truyền ID người dùng để chọn dữ liệu của người khác. Lỗi nghiệp vụ được trả qua `AppException(code, message)`.

### Luồng đăng ký đề xuất

1. Gọi `client.academicTerm.getTerms()` để chọn `termId` và đọc các mốc đăng ký/điều chỉnh.
2. Gọi `client.student.getRegistrationRecommendations(termId)` để lấy môn được gợi ý và các lớp hiện đủ điều kiện. `client.courseSection.getAvailableSections(termId: termId)` dùng khi cần duyệt **tất cả** lớp mở thuộc CTĐT; danh sách này chưa kiểm tra đủ các điều kiện đăng ký cá nhân.
3. Chọn `section.id`, gọi `client.student.registerSection(section.id)`.
4. Sau khi đăng ký, hủy hoặc chuyển lớp, tải lại `getMyRegistrations`, `getMyTimetable` và gợi ý/sĩ số nếu màn hình đang hiển thị chúng. Gợi ý và số chỗ là ảnh chụp tại thời điểm đọc; kết quả thao tác ghi mới là xác nhận cuối cùng.

## RPC cho sinh viên

| Lời gọi Dart trên `client` | Kiểu trả về | Ý nghĩa |
| --- | --- | --- |
| `academicTerm.getTerms()` | `Future<List<AcademicTerm>>` | Danh sách học kỳ; có các khoảng thời gian đăng ký và điều chỉnh. |
| `academicTerm.getTermDetails(termId)` | `Future<AcademicTerm>` | Chi tiết một học kỳ. Không tìm thấy: `TERM_NOT_FOUND`. |
| `courseSection.getAvailableSections(termId: termId)` | `Future<List<CourseSectionDto>>` | Lớp `OPEN` của môn đang hoạt động, thuộc CTĐT của sinh viên. `termId` là tùy chọn; bỏ qua để lấy tất cả kỳ. **Không** đồng nghĩa lớp đã đủ điều kiện đăng ký. |
| `courseSection.getSectionDetails(sectionId)` | `Future<CourseSectionDto>` | Chi tiết lớp mở thuộc CTĐT. Sinh viên không đọc được lớp đã đóng bằng RPC này; vẫn xem được lớp đã đăng ký qua `getMyRegistrations`. |
| `student.getRegistrationRecommendations(termId)` | `Future<List<RegistrationRecommendationDto>>` | Môn gợi ý, lý do và các lớp hiện đủ điều kiện đăng ký. Yêu cầu kỳ đang trong thời hạn đăng ký hoặc điều chỉnh. |
| `student.registerSection(sectionId)` | `Future<StudentEnrollmentDto>` | Tạo đăng ký `ENROLLED`. |
| `student.cancelRegistration(enrollmentId)` | `Future<StudentEnrollmentDto>` | Hủy **đăng ký hiệu lực của chính sinh viên**; trả về bản ghi với `status = CANCELLED`. |
| `student.switchSection(enrollmentId, targetSectionId)` | `Future<StudentEnrollmentDto>` | Chuyển sang lớp khác cùng môn và cùng kỳ; trả về **đăng ký mới** với `enrollmentId` mới. |
| `student.getMyRegistrations(termId: termId)` | `Future<List<StudentEnrollmentDto>>` | Cả đăng ký hiện tại và lịch sử. `termId` là tùy chọn; bỏ qua để lấy mọi kỳ. Mới nhất trước. |
| `student.getMyTimetable(termId)` | `Future<List<StudentEnrollmentDto>>` | Chỉ đăng ký `ENROLLED` của kỳ, trừ lớp `CANCELLED`; mỗi phần tử có `section.timetable` và giảng viên. |

Các RPC `student.getMyCurriculum()` và `academic.getMyProgress()` đã có sẵn nếu màn hình cần CTĐT hoặc tiến độ học tập. Chúng không thực hiện đăng ký.

### Điều kiện của `registerSection`

- Học kỳ chưa ở trạng thái `CLOSED`/`COMPLETED`; thời điểm hiện tại nằm **bao gồm hai đầu mốc** trong khoảng `registrationStartAt`–`registrationEndAt` hoặc `adjustmentStartAt`–`adjustmentEndAt`. Khoảng chưa cấu hình không được tính là mở.
- Sinh viên có trạng thái học vụ `ACTIVE`; CTĐT được gán có trạng thái `PUBLISHED`, môn thuộc CTĐT đó.
- Môn có `isActive = true` do admin quản lý và lớp có `status = OPEN`.
- Chưa có kết quả `PASSED` đã `PUBLISHED` và có `publishedAt` cho môn đang đăng ký; mọi môn tiên quyết đều phải có kết quả đạt đã công bố tương tự.
- Sinh viên chưa có đăng ký `ENROLLED` cho chính lớp đó hoặc một lớp khác của cùng môn trong cùng học kỳ. Đăng ký đã hủy vẫn được giữ trong lịch sử.
- Tổng tín chỉ đang đăng ký trong kỳ cộng tín chỉ môn mới không vượt `min(28, term.maxCreditsPerTerm)`.
- Không trùng ngày và tiết học với lớp đang đăng ký có khoảng giảng dạy giao nhau. `startPeriod` và `endPeriod` đều được tính; ví dụ tiết `1–3` trùng `3–5`.
- Lớp có lịch học và `currentEnrollment < capacity`. `reservedSeats` chỉ giới hạn **phân lớp tự động**, không trừ vào số chỗ sinh viên tự đăng ký.

`cancelRegistration` cũng yêu cầu đang trong cửa sổ đăng ký/điều chỉnh. `switchSection` áp dụng các kiểm tra trên cho lớp đích, bỏ đăng ký cũ ra khỏi phép tính tín chỉ và trùng lịch, rồi hủy bản ghi cũ và tạo bản ghi mới trong cùng transaction. Nếu chuyển thất bại, đăng ký cũ vẫn còn hiệu lực.

## RPC cho giảng viên

| Lời gọi Dart trên `client` | Kiểu trả về | Ý nghĩa |
| --- | --- | --- |
| `courseSection.getMyTeachingSections()` | `Future<List<CourseSectionDto>>` | Các lớp được phân công, trừ lớp `CANCELLED`. |
| `courseSection.getRegisteredStudents(sectionId)` | `Future<List<RegisteredStudentDto>>` | Chỉ sinh viên có đăng ký `ENROLLED` của lớp được phân công cho giảng viên đang đăng nhập. Lớp khác trả `FORBIDDEN`. |

## DTO và giá trị FE cần xử lý

### `RegistrationRecommendationDto`

| Trường | Kiểu | Ý nghĩa |
| --- | --- | --- |
| `courseId`, `courseCode`, `courseName` | `int`, `String`, `String` | Môn học. |
| `credits`, `curriculumSemester` | `int`, `int` | Tín chỉ môn đang dùng để đăng ký và học kỳ gợi ý trong CTĐT. |
| `isRequired` | `bool` | Môn bắt buộc trong CTĐT. |
| `reasonCode`, `reason` | `String`, `String` | Mã lý do ổn định và nội dung tiếng Việt. |
| `sections` | `List<CourseSectionDto>` | Các lớp của môn hiện đủ điều kiện; luôn có ít nhất một lớp khi môn xuất hiện trong kết quả. |

Thứ tự: môn bắt buộc cần học lại (`RETAKE_REQUIRED`), môn bắt buộc khác (`REQUIRED_CURRICULUM`), rồi môn tự chọn (`ELECTIVE_RETAKE_OPTION` hoặc `ELECTIVE_CURRICULUM`). Trong cùng mức ưu tiên, sắp theo `curriculumSemester`, rồi `courseCode`. Môn đã đạt hoặc đang học không được gợi ý. Kết quả có thể là danh sách rỗng; khi ngoài thời hạn thì trả `REGISTRATION_CLOSED`.

### `StudentEnrollmentDto`

| Trường | Kiểu | Ý nghĩa |
| --- | --- | --- |
| `enrollmentId` | `int` | ID bản ghi đăng ký; dùng để hủy hoặc chuyển lớp. **Không** dùng `section.id` thay thế. |
| `section` | `CourseSectionDto` | Môn, lớp, học kỳ, giảng viên, sĩ số và lịch học. |
| `status` | `String` | Các trạng thái hiện có: `ENROLLED`, `CANCELLED`, `SECTION_CANCELLED`, `COMPLETED`. |
| `isOfficial` | `bool` | `true` khi `status = ENROLLED` và lớp chưa bị `CANCELLED`; đây là trạng thái đăng ký hiệu lực, không phải kết quả học tập. |
| `enrollmentType` | `String` | Ví dụ `REGULAR`, `IMPROVEMENT`; luồng tự đăng ký mới tạo `REGULAR`. |
| `source` | `EnrollmentSource` | `selfRegistered` hoặc `autoAssigned`. Chuyển lớp tạo bản ghi mới `selfRegistered`. |
| `registrationOrigin` | `RegistrationOrigin` | `initial` hoặc `adjust_1` từ luồng hiện tại; enum còn có `adjust_2` cho dữ liệu khác. |
| `registeredAt`, `cancelledAt` | `DateTime`, `DateTime?` | Thời điểm đăng ký và hủy; `cancelledAt` có thể `null`. |

### `CourseSectionDto`

| Nhóm | Trường và kiểu |
| --- | --- |
| Định danh | `id: int`, `sectionCode: String`, `courseId: int`, `courseCode: String`, `courseName: String`, `credits: int` |
| Học kỳ | `termId: int`, `academicYear: String`, `termName: String`, `teachingPhase: int` (`1` hoặc `2`) |
| Giảng viên | `lecturerId: int`, `lecturerCode: String`, `lecturerName: String?` |
| Sĩ số | `capacity: int`, `minimumEnrollment: int`, `reservedSeats: int`, `currentEnrollment: int`, `availableSeats: int`, `autoAssignmentCapacity: int` |
| Trạng thái và lịch | `status: String`, `timetable: List<TimetableSlotDto>` |

`currentEnrollment` đếm đăng ký `ENROLLED`; `availableSeats = max(0, capacity - currentEnrollment)`. `lecturerName` hiện tạm là email trường, có thể `null`. Trạng thái lớp có thể là `DRAFT`, `OPEN`, `CLOSED`, `IN_PROGRESS`, `COMPLETED`, `CANCELLED`.

`TimetableSlotDto` gồm `id: int?`, `dayOfWeek: int` (`1` = Thứ Hai, `7` = Chủ Nhật), `startPeriod: int`, `endPeriod: int`, `room: String`.

### `RegisteredStudentDto`

`studentId: int`, `studentCode: String`, `schoolEmail: String`, `enrollmentId: int`, `registeredAt: DateTime`, `status: String` (danh sách này chỉ có `ENROLLED`).

### `AcademicTerm` cần cho màn hình đăng ký

`id: int?`, `academicYear: String`, `termName: String`, `status: String`, `maxCreditsPerTerm: double`, `registrationStartAt: DateTime?`, `registrationEndAt: DateTime?`, `adjustmentStartAt: DateTime?`, `adjustmentEndAt: DateTime?`. `DateTime` dùng mốc UTC từ BE; FE có thể hiển thị theo múi giờ người dùng. Trạng thái học kỳ: `PLANNED`, `ACTIVE`, `CLOSED`, `COMPLETED`.

## Mã lỗi cần xử lý

FE nên rẽ nhánh theo `code`; `message` dùng để hiển thị. Không suy luận thành công từ dữ liệu gợi ý hay sĩ số đã tải trước đó.

| Mã lỗi | Trường hợp |
| --- | --- |
| `AUTH_REQUIRED`, `ACCOUNT_NOT_PROVISIONED`, `ACCOUNT_INACTIVE`, `FORBIDDEN` | Chưa đăng nhập, chưa có tài khoản nghiệp vụ, tài khoản không hoạt động hoặc sai vai trò. |
| `STUDENT_NOT_FOUND`, `LECTURER_NOT_FOUND`, `STUDENT_INACTIVE` | Không có hồ sơ phù hợp hoặc sinh viên không ở trạng thái được đăng ký. |
| `TERM_NOT_FOUND`, `REGISTRATION_CLOSED`, `TERM_PHASE_NOT_CONFIGURED` | Kỳ không tồn tại, ngoài thời hạn, hoặc thiếu khoảng giảng dạy. |
| `SECTION_NOT_FOUND`, `SECTION_NOT_OPEN`, `SECTION_INCOMPLETE`, `SECTION_FULL` | Lớp không tồn tại, chưa mở, chưa có lịch hoặc hết chỗ. |
| `COURSE_NOT_OPEN`, `CURRICULUM_NOT_PUBLISHED`, `COURSE_NOT_IN_CURRICULUM` | Môn không hoạt động, CTĐT chưa công bố hoặc môn không thuộc CTĐT. |
| `ALREADY_ENROLLED`, `COURSE_ALREADY_ENROLLED`, `COURSE_ALREADY_PASSED` | Đã đăng ký lớp, đã đăng ký môn trong kỳ hoặc đã học đạt. |
| `PREREQUISITE_NOT_MET`, `CREDIT_LIMIT_EXCEEDED`, `TIMETABLE_CONFLICT` | Thiếu tiên quyết, vượt tín chỉ hoặc trùng lịch. |
| `ENROLLMENT_NOT_FOUND`, `INVALID_SECTION_SWITCH` | Đăng ký không còn hiệu lực/không thuộc sinh viên, hoặc lớp đích khác môn hay khác kỳ. |

## Ví dụ lời gọi từ client đã sinh

```dart
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

Future<int?> exampleRegistrationFlow(Client client, int termId) async {
  final recommendations =
      await client.student.getRegistrationRecommendations(termId);
  if (recommendations.isEmpty) return null;

  final sectionId = recommendations.first.sections.first.id;
  try {
    final enrollment = await client.student.registerSection(sectionId);
    await client.student.getMyRegistrations(termId: termId);
    await client.student.getMyTimetable(termId);
    return enrollment.enrollmentId; // Dùng ID này để hủy hoặc chuyển lớp.
  } on AppException catch (error) {
    if (error.code == 'SECTION_FULL') return null;
    rethrow; // FE xử lý các mã lỗi khác theo bảng trên.
  }
}
```

FE dùng phiên đăng nhập đã cấu hình trong ứng dụng. Mã ví dụ chỉ minh họa hợp đồng RPC, không thay đổi FE.

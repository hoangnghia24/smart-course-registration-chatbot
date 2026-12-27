# API contract: Đăng ký học phần ngoài CTĐT (TASK 17.3)

Phiên bản: 2026-12-15 · **Không có migration** · Không có breaking change.

Tài liệu dành cho FE (Flutter), trả lời đề xuất "Student Registration Three-Tab
Workflow". Package `smart_course_registration_chatbot_client` đã được generate lại.

---

## 1. Quy tắc nghiệp vụ (BE áp dụng)

- Sinh viên **đã được gán CTĐT chính thức (PUBLISHED)** được đăng ký môn ngoài CTĐT.
  Sinh viên chưa có CTĐT vẫn bị từ chối `COURSE_NOT_IN_CURRICULUM` như cũ.
- Không cần Admin phê duyệt từng môn. Chính sách bật/tắt bằng một hằng số
  `StudentRegistrationService.outsideCurriculumAllowed` (đặt `false` để chặn lại toàn bộ).
- Môn ngoài CTĐT vẫn qua **đủ các điều kiện cũ**: thời hạn đăng ký, `editablePhases`,
  trạng thái môn/lớp, kết quả học tập, tiên quyết, đăng ký trùng, giới hạn 28 tín chỉ,
  trùng lịch, sĩ số.
- Tín chỉ ngoài CTĐT **tính vào giới hạn tín chỉ học kỳ**.
- Tín chỉ ngoài CTĐT **không cộng vào tín chỉ tốt nghiệp / tiến độ CTĐT**
  (`academic.getMyProgress()` chỉ tính môn thuộc CTĐT, không đổi).
- Việc tính GPA cho môn ngoài CTĐT chưa thay đổi; chờ chính sách học vụ chính thức.
- `checkRegistrationEligibility`, `registerSection`, `switchSection`, `cancelRegistration`
  **giữ nguyên chữ ký**; dùng chung một bộ kiểm tra nên tự hỗ trợ môn ngoài CTĐT.
- Enrollment ngoài CTĐT xuất hiện ở F17 (`getMyRegistrations`), thời khóa biểu
  (`getMyTimetable`) và danh sách học kỳ như enrollment bình thường.
- Round V2 (đợt 1 sửa phase 1–2, đợt 2 chỉ phase 2) **không đổi**.
- Không có batch API (FE gọi `registerSection` tuần tự).

## 2. API mới: `courseSection.searchAvailableSections`

```dart
Future<RegistrationSectionSearchPageDto> searchAvailableSections({
  required int termId,
  required String query,
  String scope = 'OUTSIDE_CURRICULUM',
  int page = 1,
  int pageSize = 20,
});
```

| Tham số | Ý nghĩa |
|---|---|
| `termId` | Phải là học kỳ đang mở trong context đăng ký của sinh viên |
| `query` | Mã môn, tên môn hoặc mã lớp. Bỏ khoảng trắng đầu/cuối, không phân biệt hoa thường và dấu tiếng Việt. Rỗng = lấy tất cả |
| `scope` | `OUTSIDE_CURRICULUM` (mặc định), `IN_CURRICULUM`, `ALL`. Môn chỉ dành cho chuyên ngành khác trong cùng CTĐT thuộc `OUTSIDE_CURRICULUM` |
| `page`, `pageSize` | `page >= 1`, `1 <= pageSize <= 100` |

Quy tắc:
- Chỉ Student, context phải `OPEN` (lỗi giống `getRegistrationPlan`).
- Chỉ trả lớp `OPEN`, môn `isActive`, `teachingPhase` thuộc `editablePhases`.
- Sắp xếp ổn định: mã môn → mã lớp → id.
- Lớp đầy **vẫn trả** để tham khảo, với `canAttemptRegistration = false`, `reasonCode = SECTION_FULL`.

### Response

```
RegistrationSectionSearchPageDto
  items: List<RegistrationSectionSearchItemDto>
  page: int
  pageSize: int
  totalItems: int
  hasMore: bool

RegistrationSectionSearchItemDto
  section: CourseSectionDto        // DTO lớp có sẵn: id, sectionCode, courseCode, courseName,
                                   // credits, teachingPhase, lecturerName, capacity,
                                   // currentEnrollment, availableSeats, status, timetable...
  isInCurriculum: bool
  canAttemptRegistration: bool     // chỉ là gợi ý; kết quả cuối do registerSection quyết định
  reasonCode: String?              // COURSE_NOT_IN_CURRICULUM | SECTION_FULL | null
  reason: String?                  // thông báo tiếng Việt
```

Trước khi đăng ký, FE nên gọi `student.checkRegistrationEligibility(sectionId)` để
hiện danh sách điều kiện chi tiết.

## 3. Mã lỗi

Mã mới:

| Mã | Khi nào |
|---|---|
| `INVALID_SCOPE` | `scope` không thuộc 3 giá trị trên |
| `INVALID_PAGE` | `page`/`pageSize` không hợp lệ |

Mã có sẵn liên quan (giữ nguyên):

| Mã | Ý nghĩa |
|---|---|
| `REGISTRATION_CLOSED` / `REGISTRATION_NOT_YET_OPEN` / `MULTIPLE_OPEN_TERMS` | Ngoài thời gian đăng ký, học kỳ sai |
| `PHASE_LOCKED` | Phase bị khóa ở đợt hiện tại |
| `COURSE_NOT_IN_CURRICULUM` | Chưa có CTĐT chính thức, hoặc chính sách ngoài CTĐT đang tắt |
| `COURSE_NOT_OPEN` / `SECTION_NOT_OPEN` | Môn/lớp chưa mở |
| `COURSE_IN_PROGRESS` / `COURSE_ALREADY_PASSED` | Môn đang học hoặc đã đạt |
| `PREREQUISITE_NOT_MET` | Chưa đạt tiên quyết |
| `ALREADY_ENROLLED` / `COURSE_ALREADY_ENROLLED` | Trùng đăng ký / trùng học phần |
| `CREDIT_LIMIT_EXCEEDED` | Vượt 28 tín chỉ |
| `TIMETABLE_CONFLICT` | Trùng lịch |
| `INVALID_SECTION_SWITCH` | Đổi lớp sai học phần |
| `SECTION_FULL` / `PLANNED_SEATS_FULL` | Lớp đầy |
| `FORBIDDEN` | Không có quyền |

## 4. Kiểm thử

- Test tích hợp mới: `test/integration/student_registration_test.dart` —
  *outside curriculum: search by scope/query/page then register and cancel*
  (tìm theo tên có dấu, scope, phân trang, đăng ký, xuất hiện ở TKB, lớp đầy, hủy, scope sai).
- Toàn bộ test server pass.
- Dữ liệu E2E: tạo một môn `isActive` **không** nằm trong `CurriculumItem` của CTĐT
  sinh viên, mở lớp `OPEN` ở học kỳ đang mở đăng ký → gọi
  `searchAvailableSections(termId, query: '<tên môn>')`.

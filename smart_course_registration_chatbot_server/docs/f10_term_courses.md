# F10 – Môn học dự kiến mở theo học kỳ (bàn giao Backend → Flutter)

Triển khai theo "SCRC – API CONTRACT F10". Không có thay đổi nào phá vỡ client cũ.

## Model

- **Bảng `app_academic_term_course`** (`AcademicTermCourse`, chỉ dùng phía server)
  - Cột: `id`, `termId`, `courseId`.
  - Unique `(termId, courseId)`, có index `courseId`.
  - Khóa ngoại tới `app_academic_term` và `app_course` với `ON DELETE RESTRICT`.
- **`AcademicTermCourseDto`**: `courseId`, `code`, `name`, `credits`, `isActive`, `hasSections`.
  - `hasSections = true` khi môn đã có bất kỳ lớp học phần nào trong học kỳ, ở mọi trạng thái.
- **`AcademicTermInput.courseIds: List<int>?`**
  - `null`: giữ nguyên danh sách môn. Khi tạo học kỳ mới thì danh sách rỗng.
  - `[]`: bỏ chọn tất cả môn.

## RPC

| RPC | Quyền | Mô tả |
|---|---|---|
| `academicTerm.getTermCourses(termId)` | Admin | Trả danh sách môn đã chọn, sắp theo mã môn. Vẫn trả môn đã ngừng hoạt động. |
| `academicTerm.saveTermCourses(termId, courseIds)` | Admin | Thay toàn bộ danh sách môn và trả về danh sách sau khi lưu. Lưu nguyên tử. |
| `academicTerm.createTerm(input)` / `updateTerm(input)` | Admin | Nếu có `courseIds`, lưu học kỳ và danh sách môn trong cùng một transaction. |

- `courseIds` bị trùng sẽ được tự loại trùng, không báo lỗi.
- Không có API danh mục môn mới. Tiếp tục dùng `course.getCoursesPage` và `course.searchCourses`.

## Mã lỗi (`AppException.code`)

| Code | Khi nào |
|---|---|
| `FORBIDDEN` | Không phải Admin |
| `TERM_NOT_FOUND` | Học kỳ không tồn tại |
| `COURSE_NOT_FOUND` | Môn không tồn tại |
| `COURSE_INACTIVE` | Chọn mới môn đã ngừng hoạt động, hoặc F11 tạo lớp mới cho môn đã ngừng |
| `COURSE_HAS_SECTIONS` | Bỏ chọn môn đã có lớp, kể cả lớp đã hủy |
| `INVALID_COURSE_IDS` | Có ID ≤ 0 hoặc danh sách quá 1000 phần tử |
| `COURSE_NOT_OFFERED_IN_TERM` | F11 tạo lớp, hoặc đổi môn/học kỳ của lớp, sang cặp chưa được chọn |

## Ràng buộc F11

`CourseSectionService.save` chỉ kiểm tra môn (`COURSE_INACTIVE`, `COURSE_NOT_OFFERED_IN_TERM`) trong hai trường hợp:

- Tạo lớp mới.
- Đổi `courseId` hoặc `termId` của lớp.

Khi chỉ sửa thông tin khác của lớp cũ thì không bị chặn, kể cả khi môn đã ngừng hoạt động.

## Đồng thời

- **F10** (`updateTerm`, `saveTermCourses`) khóa dòng học kỳ bằng `SELECT ... FOR UPDATE` trong transaction.
- **F11** khóa theo thứ tự: lớp học phần trước, rồi học kỳ đích và học kỳ cũ theo `id` tăng dần.
- Vì cùng khóa học kỳ, việc "bỏ môn" và "tạo lớp cho môn đó" không thể cùng commit (đã có test TC15).

## Migration

- Migration: `migrations/20261209135226405-academic-term-courses`.
- Migration tạo bảng, rồi backfill mọi cặp `(termId, courseId)` khác nhau từ `app_course_section`:
  - Bao gồm cả lớp lịch sử và lớp đã hủy.
  - Dùng `ON CONFLICT DO NOTHING` để không tạo bản ghi trùng.
  - Không sửa `CourseSection` hay `Enrollment`.
- Seed cũng chạy lại bước backfill này sau khi tạo lớp.
- Trước khi chạy trên DB chung: sao lưu DB và đếm `app_course_section` / `app_enrollment` trước và sau.

## Audit (F35)

- Ghi `TERM_COURSES_UPDATED` theo kiểu best effort, sau khi commit. Lỗi ghi audit không làm hỏng thao tác chính.
- Chỉ ghi khi danh sách thực sự thay đổi.
- Nội dung ghi: `"<học kỳ> <năm>: thêm [mã…]; bỏ chọn [mã…]"`. Admin thực hiện và thời điểm nằm trong các cột sẵn có của bảng audit.

## Kiểm thử

- `test/integration/term_course_test.dart`: TC01–TC15, mã lỗi, rollback nguyên tử và audit.
- TC14/TC15 chạy transaction đồng thời thật, với `RollbackDatabase.disabled`.
- Chạy trên DB test cô lập (`config/test.yaml`, cổng 9090). Mật khẩu DB truyền qua `SERVERPOD_DATABASE_PASSWORD`.

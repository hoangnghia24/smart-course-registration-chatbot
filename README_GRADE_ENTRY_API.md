# Nhập điểm bằng Excel (BE – F19)

Các phương thức thuộc `courseSection` endpoint:

| Vai trò | Phương thức | Ý nghĩa |
| --- | --- | --- |
| Admin | `setGradeEntryWindow(sectionId, startAt, endAt)` | Đặt thời hạn nhập điểm (UTC). Không được bắt đầu trước ngày bắt đầu học kỳ theo giờ Việt Nam (`INVALID_GRADE_WINDOW`). Bị khóa khi giảng viên đã dùng lượt gia hạn. |
| Giảng viên của lớp | `downloadGradeTemplate(sectionId)` | Lấy bytes XLSX: trang `Grades` gồm `MSSV, Họ tên, Quá trình, Cuối kỳ, Tổng kết`, trang `Section` chứa mã lớp. |
| Giảng viên của lớp | `validateGradeFile(sectionId, fileBytes)` | Kiểm tra file, trả `GradePreviewDto` (dòng hợp lệ + lỗi), không lưu. |
| Giảng viên của lớp | `uploadGrades(sectionId, fileBytes)` | Lưu điểm nếu file hợp lệ và đang trong hạn; trả số sinh viên được cập nhật. |
| Giảng viên của lớp | `requestGradeExtension(sectionId)` | Tự gia hạn 3 ngày, **một lần**, chỉ sau khi hết hạn, kể cả khi lớp đã có điểm. Không cần Admin duyệt. |
| Admin, Giảng viên của lớp | `getGradeWindowStatus(sectionId)` | Trạng thái thời hạn theo giờ server (`GradeWindowStatusDto`). |
| Admin | `getTermGradeWindowStatuses(termId)` | Trạng thái thời hạn của mọi lớp trong học kỳ, sắp theo `sectionId`. Dùng cho màn danh sách thay cho việc gọi `getGradeWindowStatus` từng lớp. |
| Admin, Giảng viên của lớp | `getGradeHistory(sectionId)` | Lịch sử: `WINDOW_SET`, `EXTENSION_ACTIVATED`, `GRADES_UPLOADED`, `REOPEN_APPROVED`, `REOPEN_DENIED`. |
| Admin | `decideGradeReopen(sectionId, approve, reason, startAt?, endAt?)` | Cho phép/không cho phép mở lại sau khi hết gia hạn. Bắt buộc lý do; cho phép thì cần `startAt < endAt`. |

`getRegisteredStudents` trả thêm `studentName`.

## Trạng thái (`state`)

`unconfigured` → `upcoming` → `open` → `expired` (được gia hạn) → `extension` (3 ngày) → `awaitingAdmin` → `reopenScheduled` / `reopened`. Lớp bị hủy: `cancelled`.
Chỉ `open`, `extension`, `reopened` được tải điểm lên.

## Điểm

Mỗi sinh viên trong lớp phải có đủ 3 điểm từ 0 đến 10. Điểm Tổng kết phải nằm giữa điểm Quá trình và điểm Cuối kỳ (cho lệch 0,05 do làm tròn), vì hệ thống chưa lưu trọng số từng môn. `Enrollment.processScore`, `Enrollment.finalExamScore` lưu điểm quá trình/cuối kỳ; `Enrollment.score` là điểm tổng kết. Điểm được đánh dấu `FINALIZED`. File tối đa 100 KB.

## Bảng điểm lớp (F21)

`getSectionGrades(sectionId)` (Admin, Giảng viên của lớp) trả `SectionGradeSheetDto`. Mỗi `SectionGradeRowDto` có thêm:

- `letterGrade: String?` – điểm chữ (`A+`, `A`, `B+`, `B`, `C+`, `C`, `D+`, `D`, `F`).
- `gradePoint4: double?` – điểm học phần thang 4.

Cả hai quy đổi từ `score` bằng cùng bảng điểm dùng cho Academic Progress/GPA (`gradePoint4`, `letterGrade` trong `academic_progress_service.dart`). `null` khi chưa có điểm tổng kết.

Chạy migration `20261206022450657-grade-window-reopen` trước khi dùng.

# Nhập điểm bằng Excel (BE)

Các phương thức thuộc `courseSection` endpoint:

| Vai trò | Phương thức | Ý nghĩa |
| --- | --- | --- |
| Admin | `setGradeEntryWindow(sectionId, startAt, endAt)` | Đặt hoặc sửa khoảng thời gian nhập điểm (UTC). |
| Giảng viên của lớp | `downloadGradeTemplate(sectionId)` | Lấy bytes XLSX của danh sách sinh viên đang học lớp. |
| Giảng viên của lớp | `uploadGrades(sectionId, fileBytes)` | Gửi bytes XLSX và nhận số sinh viên được cập nhật. |
| Giảng viên của lớp | `requestGradeExtension(sectionId)` | Xin gia hạn sau khi hết hạn. |
| Admin | `reviewGradeExtension(sectionId, approve)` | Duyệt hoặc từ chối; nếu duyệt, hạn mới là 3 ngày tính từ lúc duyệt. |

Lưu bytes tải về thành file `.xlsx`. Trong sheet `Grades`, chỉ điền cột `Score` (0 đến 10), giữ nguyên mã lớp và danh sách sinh viên. Mỗi sinh viên trong lớp phải có đúng một điểm. File tối đa 100 KB theo giới hạn request Serverpod hiện tại. BE kiểm tra toàn bộ file trước khi lưu và cập nhật điểm trong một giao dịch. Điểm được đánh dấu `FINALIZED`; việc công bố điểm cho sinh viên là quy trình riêng.

Chạy migration Serverpod mới trước khi dùng các phương thức này.

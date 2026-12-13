# Dashboard API contract

Các RPC dùng session hiện hành. `adminDashboard.getSummary` chỉ cho Admin,
`lecturer.getMyGradeSummary` chỉ cho Lecturer, và
`academic.getMyTermAnalytics` chỉ cho Student. Không nhận account ID từ client.

## Admin

`adminDashboard.getSummary(int? termId)` luôn trả `generatedAt`, `accounts`
(số tài khoản `active` theo vai trò) và `academic` (course `isActive`,
curriculum `ACTIVE`). Nếu `termId == null`, `termSummary == null`. ID học kỳ
không tồn tại gây `TERM_NOT_FOUND`.

`termSummary` có đủ sáu trạng thái lớp: `DRAFT`, `OPEN`, `CLOSED`,
`IN_PROGRESS`, `COMPLETED`, `CANCELLED`. `officialEnrollmentCount` tính các
lượt `ENROLLED` hoặc `COMPLETED` trong lớp chưa hủy. Sức chứa và phân bố sĩ số
bao gồm cả lớp `CANCELLED` để cùng phạm vi với `totalSectionCount`; lớp hủy
không có lượt đăng ký chính thức. Mỗi lớp thuộc đúng một nhóm phân bố. Khi
`totalCapacity == 0`, `fillRatePercent == null`.

Ba trường `gradeNotStartedCount`, `gradeInProgressCount`,
`gradeCompletedCount` cho biết tiến độ nhập điểm; lớp không có sinh viên thuộc
`NOT_STARTED`, lớp `CANCELLED` không tham gia ba số đếm này.
`registrationWindow` dùng thời gian UTC của server và cả đợt
đăng ký/điều chỉnh. Trạng thái là `OPEN`, `NOT_YET_OPEN`, `ENDED` hoặc
`NOT_CONFIGURED`. Học kỳ `CLOSED`/`COMPLETED` không thể mở đăng ký bằng thời gian
cũ còn lưu trong database.

Ví dụ response minh họa (giá trị thực phụ thuộc database):

```json
{
  "generatedAt": "2026-12-13T12:00:00.000Z",
  "accounts": {"studentCount": 5, "lecturerCount": 1, "adminCount": 1},
  "academic": {"courseCount": 1, "curriculumCount": 1},
  "termSummary": {
    "termId": 12,
    "termName": "HK1",
    "totalSectionCount": 3,
    "sectionCountsByStatus": [
    {"statusCode":"DRAFT","statusName":"Nháp","count":0},
    {"statusCode":"OPEN","statusName":"Mở đăng ký","count":2},
    {"statusCode":"CLOSED","statusName":"Đã đóng","count":0},
    {"statusCode":"IN_PROGRESS","statusName":"Đang học","count":0},
    {"statusCode":"COMPLETED","statusName":"Hoàn thành","count":0},
    {"statusCode":"CANCELLED","statusName":"Đã hủy","count":1}
    ],
    "officialEnrollmentCount": 5,
    "totalCapacity": 15,
    "fillRatePercent": 33.33333333333333,
    "occupancyDistribution": {
      "under50": 1, "from50To79": 1, "from80To99": 0,
      "atCapacity": 0, "overCapacity": 0, "zeroCapacity": 1
    },
    "gradeNotStartedCount": 1,
    "gradeInProgressCount": 0,
    "gradeCompletedCount": 1,
    "registrationWindow": {
      "status": "OPEN", "startAt": "2026-12-13T11:00:00.000Z",
      "endAt": "2026-12-13T13:00:00.000Z",
      "serverNow": "2026-12-13T12:00:00.000Z"
    }
  }
}
```

## Lecturer

`lecturer.getMyGradeSummary(int termId)` trả ba số lớp và danh sách lớp được
phân công trong học kỳ, bỏ lớp `CANCELLED`. `gradeState` là `NOT_STARTED`,
`IN_PROGRESS` hoặc `COMPLETED`. Một bản ghi điểm hợp lệ có đủ ba điểm,
`submittedAt` và `gradeStatus` là `FINALIZED`/`PUBLISHED`. Lớp rỗng luôn
`NOT_STARTED`. `gradeWindowState` dùng cùng quy tắc với `GradeService`;
`deadline` lấy mốc của cửa sổ nhập điểm tương ứng với `gradeWindowState`.

## Student

`academic.getMyTermAnalytics(int? termId)` trả danh sách học kỳ có kết quả cá
nhân xem được, `selectedTermId` và từng lượt học của học kỳ được chọn. Nếu bỏ
`termId`, chọn học kỳ mới nhất có kết quả; nếu không có, trả danh sách rỗng.
Không tính lượt/lớp đã hủy. Điểm `FINALIZED` chỉ hiện khi đã nộp;
`resultStatus` vẫn là `PENDING` trước công bố.

`classAverageScore` chỉ tính điểm hợp lệ đã `PUBLISHED` trong đúng lớp học
phần, không trả điểm cá nhân sinh viên khác. Cần ít nhất 5 kết quả công bố để
trả trung bình. `comparisonStatus` là `AVAILABLE`, `NOT_PUBLISHED`,
`INSUFFICIENT_DATA`, `PERSONAL_NOT_PUBLISHED` hoặc `NO_SCORE`. Chưa cung cấp
`termGpa` vì chưa có chính sách GPA học kỳ được xác nhận.

`account.me` trả thêm `admissionYear` từ hồ sơ Student; tài khoản khác và hồ
sơ thiếu dữ liệu nhận `null`. Không cần migration vì cột đã tồn tại.

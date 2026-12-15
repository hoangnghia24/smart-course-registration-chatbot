# API contract: Đăng ký môn học theo đợt

Phiên bản: 2026-12-14 · Migration: `20261214073541528-registration-rounds`

Tài liệu này dành cho FE (Flutter). Phía server đã đổi xong. Package
`smart_course_registration_chatbot_client` đã được generate lại, nên FE chỉ cần
cập nhật code dùng các model và endpoint bên dưới.

---

## 1. Quy tắc nghiệp vụ

- Mỗi học kỳ có **2 đợt đăng ký**. Không còn kiểu đăng ký theo kỳ, cũng không
  còn khoảng "điều chỉnh" riêng.
- Mỗi đợt có 3 mốc giờ:
  - `SeniorStartAt`: **năm 3 trở lên** (gồm năm 5, 6…) được mở.
  - `JuniorStartAt`: **năm 1 và năm 2** được mở (thường sau năm 3+ một ngày).
  - `EndAt`: **mọi năm kết thúc cùng lúc**.
- Năm học của sinh viên = `năm đầu của academicYear của kỳ − admissionYear + 1`.
  Sinh viên thiếu `admissionYear` được xếp vào nhóm năm 1, 2.
- Mỗi lớp học phần thuộc **đợt giảng dạy** 1 hoặc 2 (`CourseSection.teachingPhase`).

| Đợt đang mở | Đăng ký, hủy, đổi lớp môn đợt giảng dạy 1 | Đăng ký, hủy, đổi lớp môn đợt giảng dạy 2 |
|---|---|---|
| Đợt 1 | Được | Được |
| Đợt 2 | **Không được** (`PHASE_LOCKED`) | Được |

- **Phân lớp tự động** theo CTĐT (admin) chỉ được *xác nhận* trước giờ mở đợt 1
  của năm 3+. Sau giờ đó server trả `AUTO_ASSIGNMENT_CLOSED`.
- Sinh viên **được tự hủy** môn đã được phân lớp tự động, theo cùng quy tắc khóa đợt
  như trên.
- **Chỗ giữ lại** (`reservedSeats`): sinh viên học đúng học kỳ kế hoạch chỉ được
  dùng `capacity − reservedSeats`. Phần `reservedSeats` dành cho người học lại,
  học vượt, học bù và học cải thiện.

Tất cả thời gian đều là **UTC**. FE tự đổi sang giờ Việt Nam khi hiển thị.

---

## 2. Thay đổi phá vỡ tương thích (breaking changes)

| Chỗ thay đổi | Trước | Sau |
|---|---|---|
| `AcademicTerm` | `registrationStartAt`, `registrationEndAt`, `adjustmentStartAt`, `adjustmentEndAt` | **Bỏ cả 4**, thay bằng 6 trường `round1*` và `round2*` (mục 3.1) |
| `AcademicTermInput` | 4 trường cũ (bắt buộc) | 6 trường mới (bắt buộc) |
| `RegistrationContextDto` | `windowType` (`INITIAL` / `ADJUSTMENT`) | **Bỏ `windowType`**. Thêm `roundNumber`, `editablePhases`, `studyYear`. Thêm status `NOT_YET_OPEN` |
| `RegistrationOrigin` | `initial`, `adjust_1`, `adjust_2` | Thêm `round_1`, `round_2` |

Các file FE đang dùng trường cũ (cần sửa):
- `features/student_registration/domain/registration_window_policy.dart`
- `features/student_registration/presentation/*`
- `features/admin/term_management/*` (form, validator, màn chi tiết, repository)
- `features/admin/dashboard/*`
- `features/student/student_dashboard_analytics.dart`

---

## 3. Model

### 3.1 `AcademicTerm` (trả về từ `getTerms`, `getTermDetails`, `createTerm`, `updateTerm`)

Trường mới, đều là `DateTime?` (UTC). Học kỳ cũ có thể có giá trị `null`.

| Trường | Ý nghĩa |
|---|---|
| `round1SeniorStartAt` | Đợt 1: giờ mở cho năm 3+ |
| `round1JuniorStartAt` | Đợt 1: giờ mở cho năm 1, 2 |
| `round1EndAt` | Đợt 1: giờ kết thúc chung |
| `round2SeniorStartAt` | Đợt 2: giờ mở cho năm 3+ |
| `round2JuniorStartAt` | Đợt 2: giờ mở cho năm 1, 2 |
| `round2EndAt` | Đợt 2: giờ kết thúc chung |

Các trường `phase1StartAt/EndAt` và `phase2StartAt/EndAt` (thời gian **giảng dạy**)
không thay đổi.

### 3.2 `AcademicTermInput` (gửi lên `createTerm`, `updateTerm`)

6 trường trên đều **bắt buộc** (`DateTime`, không null). Server kiểm tra:

| Điều kiện | Mã lỗi |
|---|---|
| Trong mỗi đợt: `JuniorStartAt` không được trước `SeniorStartAt` | `INVALID_REGISTRATION_ROUND` |
| Trong mỗi đợt: `JuniorStartAt` phải trước `EndAt` | `INVALID_TIME_RANGE` |
| `round1EndAt` phải trước `round2SeniorStartAt` | `REGISTRATION_ROUNDS_OVERLAP` |

Ví dụ (năm 3+ mở sớm hơn năm 1, 2 một ngày):

```json
{
  "round1SeniorStartAt": "2027-01-04T01:00:00.000Z",
  "round1JuniorStartAt": "2027-01-05T01:00:00.000Z",
  "round1EndAt":         "2027-01-10T16:59:59.000Z",
  "round2SeniorStartAt": "2027-03-29T01:00:00.000Z",
  "round2JuniorStartAt": "2027-03-30T01:00:00.000Z",
  "round2EndAt":         "2027-04-04T16:59:59.000Z"
}
```

### 3.3 `RegistrationContextDto`

| Trường | Kiểu | Ghi chú |
|---|---|---|
| `status` | `String` | `OPEN`, `NOT_YET_OPEN`, `CLOSED`, `MULTIPLE_OPEN_TERMS` |
| `serverTime` | `DateTime` | Giờ server (UTC). FE dùng giờ này để đếm ngược, không dùng giờ máy |
| `term` | `AcademicTerm?` | Có khi `OPEN` hoặc `NOT_YET_OPEN` |
| `roundNumber` | `int?` | `1` hoặc `2`, có khi `OPEN` hoặc `NOT_YET_OPEN` |
| `windowStartAt` | `DateTime?` | Giờ mở **riêng của sinh viên này** (theo nhóm năm) |
| `windowEndAt` | `DateTime?` | Giờ kết thúc chung của đợt |
| `editablePhases` | `List<int>?` | Các đợt giảng dạy sinh viên được thao tác: `[1, 2]` ở đợt 1, `[2]` ở đợt 2 |
| `studyYear` | `int?` | Năm học của sinh viên trong kỳ; `null` nếu thiếu năm nhập học |

Ý nghĩa từng `status`:

| `status` | Khi nào | Các trường có giá trị |
|---|---|---|
| `OPEN` | Sinh viên đang trong giờ đăng ký của mình | Tất cả |
| `NOT_YET_OPEN` | Năm 3+ đã được đăng ký, nhưng sinh viên năm 1, 2 này chưa đến giờ | Tất cả. `windowStartAt` là giờ mở của sinh viên |
| `CLOSED` | Không có đợt nào đang mở | Chỉ `status` và `serverTime` |
| `MULTIPLE_OPEN_TERMS` | Dữ liệu lỗi: nhiều học kỳ cùng mở | Chỉ `status` và `serverTime` |

Ví dụ: sinh viên năm 2 trong ngày đầu của đợt 1:

```json
{
  "status": "NOT_YET_OPEN",
  "serverTime": "2027-01-04T03:00:00.000Z",
  "term": { "id": 12, "academicYear": "2026-2027", "termName": "HK2", "...": "..." },
  "roundNumber": 1,
  "windowStartAt": "2027-01-05T01:00:00.000Z",
  "windowEndAt": "2027-01-10T16:59:59.000Z",
  "editablePhases": [1, 2],
  "studyYear": 2
}
```

### 3.4 `RegistrationOrigin` (trong `StudentEnrollmentDto.registrationOrigin`)

| Giá trị | Ý nghĩa |
|---|---|
| `round_1` | Sinh viên tự đăng ký hoặc đổi lớp trong đợt 1 |
| `round_2` | Sinh viên tự đăng ký hoặc đổi lớp trong đợt 2 |
| `initial` | Phân lớp tự động (đi cùng `source = autoAssigned`) và dữ liệu cũ |
| `adjust_1`, `adjust_2` | Chỉ còn trong dữ liệu cũ |

---

## 4. Endpoint

### 4.1 Sinh viên: `client.student.*`

| Method | Thay đổi |
|---|---|
| `getRegistrationContext()` | Trả về ngữ cảnh **theo từng sinh viên** (mục 3.3). Có thêm `NOT_YET_OPEN` |
| `registerSection(sectionId, enrollmentType)` | Lỗi mới: `REGISTRATION_NOT_YET_OPEN`, `PHASE_LOCKED`, `PLANNED_SEATS_FULL` |
| `cancelRegistration(enrollmentId)` | Lỗi mới: `REGISTRATION_NOT_YET_OPEN`, `PHASE_LOCKED` (hủy môn đợt 1 khi đang ở đợt 2). Áp dụng cả với môn được phân lớp tự động |
| `switchSection(enrollmentId, targetSectionId)` | Lỗi mới: `PHASE_LOCKED` nếu lớp cũ **hoặc** lớp mới thuộc đợt không được thao tác. Lỗi `PLANNED_SEATS_FULL` |
| `getRegistrationPlan(termId)` | `courses[].sections` **chỉ còn lớp thuộc `editablePhases`**. Ở đợt 2 không còn lớp đợt 1 |
| `checkRegistrationEligibility(sectionId, enrollmentType)` | Mục `REGISTRATION_PERIOD` có thể `FAILED` với `errorCode` là `PHASE_LOCKED` hoặc `REGISTRATION_NOT_YET_OPEN`. Mục `SECTION_CAPACITY` có thể `FAILED` với `PLANNED_SEATS_FULL` |
| `getRegistrationRecommendations(termId)` | Chỉ gợi ý lớp đăng ký được (đã loại lớp bị khóa đợt) |
| `getRegistrationAdvisory(termId)` | Lớp bị khóa đợt có `REGISTRATION_PERIOD` = `FAILED` (`PHASE_LOCKED`) |
| `getMyRegistrations(termId?)` | Vẫn trả **mọi** đăng ký trong kỳ, kể cả môn đợt 1 đã bị khóa ở đợt 2. Trả `REGISTRATION_NOT_YET_OPEN` khi sinh viên chưa đến giờ |
| `getMyTimetable(termId)` | Không đổi |

### 4.2 Lớp học phần: `client.courseSection.*`

| Method | Thay đổi |
|---|---|
| `getAvailableSections(termId?)` | Chỉ trả lớp có `teachingPhase` thuộc `editablePhases`. Lỗi mới `REGISTRATION_NOT_YET_OPEN` |
| `getSectionDetails(sectionId)` (vai trò sinh viên) | Lỗi mới `REGISTRATION_NOT_YET_OPEN` khi sinh viên chưa đến giờ |
| `previewAutoAssignment(request)` | Không đổi, gọi lúc nào cũng được |
| `confirmAutoAssignment(request)` | Lỗi mới `AUTO_ASSIGNMENT_CLOSED` nếu đã tới `round1SeniorStartAt` của kỳ |

### 4.3 Học kỳ (admin): `client.academicTerm.*`

| Method | Thay đổi |
|---|---|
| `createTerm(input)`, `updateTerm(input)` | Gửi 6 trường mới (mục 3.2) thay cho 4 trường cũ |
| `getTerms()`, `getTermDetails(termId)` | Trả 6 trường mới |

### 4.4 Dashboard admin: `client.adminDashboard.getSummary()`

`registrationWindow` (kiểu `RegistrationWindowSummaryDto`) giữ nguyên cấu trúc
nhưng đổi ý nghĩa:
- Mỗi đợt tính từ `roundXSeniorStartAt` đến `roundXEndAt`.
- `status = OPEN` khi đang trong đợt 1 hoặc đợt 2.
- `startAt` và `endAt` là của đợt đang mở hoặc đợt sắp tới.

---

## 5. Mã lỗi mới

Lỗi trả về dạng `AppException(code, message)`. `message` là tiếng Việt và có thể
hiển thị thẳng cho người dùng.

| `code` | Khi nào | Gợi ý cho FE |
|---|---|---|
| `REGISTRATION_NOT_YET_OPEN` | Sinh viên năm 1, 2 gọi trước giờ mở của mình | Hiện "Bạn được đăng ký từ `windowStartAt`" |
| `PHASE_LOCKED` | Đợt 2 mà đăng ký, hủy hoặc đổi lớp môn đợt giảng dạy 1 | Ẩn hoặc vô hiệu nút; nếu vẫn gặp thì hiện `message` |
| `PLANNED_SEATS_FULL` | Sinh viên đúng kế hoạch nhưng phần chỗ dành cho khóa đã hết (chỉ còn chỗ giữ lại) | Hiện `message`, gợi ý chọn lớp khác |
| `AUTO_ASSIGNMENT_CLOSED` | Admin xác nhận phân lớp tự động sau khi đợt 1 đã mở | Hiện `message` |
| `INVALID_REGISTRATION_ROUND` | Admin nhập giờ mở năm 1, 2 trước năm 3+ | Báo lỗi ở form |
| `REGISTRATION_ROUNDS_OVERLAP` | Admin nhập đợt 1 kết thúc sau khi đợt 2 mở | Báo lỗi ở form |

Các mã cũ vẫn giữ: `REGISTRATION_CLOSED`, `MULTIPLE_OPEN_TERMS`, `SECTION_FULL`,
`INVALID_TIME_RANGE`, …

---

## 6. Gợi ý hiển thị cho FE

1. **Màn đăng ký** gọi `getRegistrationContext()` trước:
   - `OPEN`: hiện "Đợt `roundNumber` · Mở đến `windowEndAt`", đếm ngược bằng
     `serverTime`.
   - `NOT_YET_OPEN`: hiện "Đợt `roundNumber` mở cho bạn lúc `windowStartAt`".
     Đếm ngược tới giờ đó rồi gọi lại API.
   - `CLOSED` hoặc `MULTIPLE_OPEN_TERMS`: giữ như hiện tại.
2. **Danh sách đã đăng ký**: với đăng ký có `section.teachingPhase` **không** nằm
   trong `editablePhases`, hiện nhãn "Đã khóa (đợt 1)" và ẩn nút hủy, đổi lớp.
3. Nhãn nguồn đăng ký: `source = autoAssigned` nghĩa là "Phân lớp tự động".
   Sinh viên vẫn được hủy hoặc đổi lớp, trừ khi bị khóa theo đợt.
4. **Form học kỳ (admin)**: thay 2 khoảng "đăng ký" và "điều chỉnh" bằng 2 khối
   "Đợt đăng ký 1" và "Đợt đăng ký 2". Mỗi khối có 3 ô: *Năm 3 trở lên mở lúc*,
   *Năm 1–2 mở lúc*, *Kết thúc (chung)*. Có thể tự điền ô năm 1–2 bằng ô năm 3+
   cộng 1 ngày.
5. **Phân lớp tự động (admin)**: nếu `now >= term.round1SeniorStartAt` thì vô
   hiệu nút "Xác nhận". Vẫn cho "Xem trước".

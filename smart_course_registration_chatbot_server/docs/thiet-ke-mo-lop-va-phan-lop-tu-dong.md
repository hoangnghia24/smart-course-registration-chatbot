# Thiết kế lại: mở lớp học phần theo học kỳ và phân lớp tự động

Tài liệu thiết kế cho Backend (Serverpod) và giao diện Admin (Flutter). Mục tiêu là
giảm việc mở một học kỳ từ hàng trăm thao tác thủ công xuống còn khoảng 4 bước,
dựa trên các quy tắc nghiệp vụ đã chốt ở mục 1.

- Ngày chốt: 2026-12-20
- Trạng thái: **Backend đã làm xong mục 3**; giao diện (mục 4) chưa làm
- Liên quan: [api-contract-dang-ky-theo-dot.md](api-contract-dang-ky-theo-dot.md),
  [api-contract-dang-ky-ngoai-ctdt.md](api-contract-dang-ky-ngoai-ctdt.md)

---

## 1. Quy tắc nghiệp vụ đã chốt

| Mã | Quy tắc |
|---|---|
| R1 | Hệ thống **kết hợp** phân lớp tự động và sinh viên tự đăng ký. |
| R2 | Phân lớp tự động **chỉ xét môn bắt buộc, có xếp lịch (`isScheduled`), tính vào tốt nghiệp, thuộc đúng học kỳ kế hoạch** của khóa trong học kỳ đang mở. Học kỳ kế hoạch tính bằng `resolveCohortPlannedSemester` (năm nhập học + CTĐT + `HK1`/`HK2` của năm học). |
| R3 | Phân lớp tự động **không** xét: môn tự chọn, môn chuyên ngành tự chọn, học lại, học bù, học vượt, học cải thiện, môn ngoài CTĐT. Các trường hợp này sinh viên **tự đăng ký**. |
| R4 | Sinh viên bị bỏ qua khi phân lớp nếu: không ở trạng thái `STUDYING`; đã học đạt môn; đã có đăng ký môn trong kỳ; chưa đạt tiên quyết; vượt 28 tín chỉ; mọi lớp còn chỗ đều trùng lịch; hết chỗ phân lớp. Trường hợp cần xếp mà không xếp được phải có lý do hiển thị cho Admin; ba trường hợp đầu không tính là "chưa xếp được" (mục 3.6). |
| R5 | Phân lớp tự động chỉ dùng `capacity − reservedSeats`. Phần **chỗ giữ lại** dành cho học lại, học bù, học vượt và học cải thiện (đã có trong `_validateCapacity`). |
| R6 | Chỉ được **xác nhận** phân lớp tự động **trước giờ mở đợt đăng ký 1 của năm 3+** (`round1SeniorStartAt`). Xem trước thì được lúc nào cũng được. |
| R7 | Sinh viên được tự hủy hoặc đổi lớp đã được phân, theo quy tắc khóa đợt hiện tại (đợt 1 sửa được môn đợt giảng dạy 1 và 2, đợt 2 chỉ sửa được môn đợt giảng dạy 2). |
| R8 | **Gợi ý mở lớp chỉ tính sinh viên đúng tiến độ**: số sinh viên dự kiến của một môn = sinh viên `STUDYING` thuộc các khóa có học kỳ kế hoạch chứa môn đó (theo R2) và **chưa từng có kết quả chính thức** của môn. **Không cộng** sinh viên học lại / học bù, kể cả khi môn đã rớt vẫn nằm trong học kỳ kế hoạch hiện tại. Admin tự tăng số lớp hoặc chỗ giữ lại nếu cần. |
| R9 | Số lớp gợi ý = `ceil(số sinh viên dự kiến / (sức chứa − chỗ giữ lại))`, tối thiểu 1 nếu có sinh viên dự kiến. **Sức chứa và chỗ giữ lại do Admin nhập**, dự án không đặt mức mặc định cho toàn trường. |
| R10 | Lớp do hệ thống tạo luôn ở trạng thái `DRAFT`; Admin xem lại rồi mới mở. Lớp phải có lịch học mới mở được (giữ nguyên quy tắc `SECTION_INCOMPLETE`) và thỏa R19 về phòng. |
| R11 | Không được xếp hai lớp **cùng phòng, cùng đợt giảng dạy, trùng thứ và trùng tiết** (quy tắc mới, áp dụng cho cả tạo/sửa thủ công). |
| R12 | Mã lớp theo định dạng sẵn có `<mã môn>-NN`, số thứ tự nối tiếp số lớn nhất đang có trong kỳ (dùng lại `_nextSectionCodes`). |
| R13 | Giảng viên **mặc định chọn tự động**, Admin vẫn chọn tay được (một người cho mọi lớp, hoặc nhiều người chia lần lượt). Khi tạo lớp có xếp lịch, **giảng viên được chọn cùng lúc với ca học**, không chọn trước rồi mới xếp lịch. Tiêu chí chi tiết ở mục 3.4.1. |
| R14 | Điều kiện bắt buộc để giao lớp: giảng viên đang dạy và tài khoản hoạt động; **đúng bộ môn** của môn (môn chưa gán bộ môn thì ai cũng dạy được — giữ quy tắc hiện tại); **không trùng lịch**. Định mức giảng dạy nằm ngoài phạm vi dự án nên hệ thống không giới hạn số tiết. |
| R15 | Thứ tự chọn giữa các giảng viên đủ điều kiện: (1) **ít tiết dạy mỗi tuần nhất** ở đợt giảng dạy của lớp (thay cho đếm số lớp); (2) mã giảng viên nhỏ hơn. **Không ưu tiên** người đã từng dạy môn. |
| R16 | **Lớp lưu trong DB luôn phải có giảng viên**, và hệ thống không bao giờ tự giao người vi phạm R14. Không tìm được người phù hợp → **không tạo lớp đó**; dòng vẫn nằm trong bản nháp kèm lý do để Admin chọn tay (R17) hoặc bỏ qua. Có người dạy nhưng không tìm được ca hoặc phòng → vẫn tạo lớp `DRAFT` chưa có lịch (mục 3.4.2). |
| R17 | Admin chọn tay: vẫn phải đúng bộ môn và không trùng lịch, không xét số tiết đang dạy. |
| R18 | Các khóa cùng học một môn trong kỳ nhưng CTĐT ghi **đợt giảng dạy khác nhau** → hệ thống cảnh báo và Admin phải chọn cách xử lý trước khi xem trước lớp (mục 3.3.1). |
| R19 | **Lớp học trực tiếp không đủ phòng thì không được mở.** Mọi buổi phải có phòng đang hoạt động, đủ sức chứa và không trùng (R11). Chưa đủ thì lớp nằm ở `DRAFT`, sinh viên không đăng ký được và cũng không được phân lớp vào. |
| R20 | **Lớp trực tuyến không cần phòng**, nhưng vẫn phải có thứ/tiết và giảng viên, vẫn bị kiểm tra trùng lịch giảng viên và sinh viên. Chỉ **Admin** được chọn hình thức này; hệ thống không tự chuyển lớp sang trực tuyến khi hết phòng. |
| R21 | **Môn có phần thực hành, giáo dục thể chất (gồm các môn thể thao) và giáo dục quốc phòng không được mở lớp trực tuyến**, kể cả khi hết phòng: lớp nằm ở `DRAFT` đến khi có phòng. Phần thực hành tính cả môn thuần thực hành lẫn môn lý thuyết kèm thực hành như `3(2+1)` (mục 3.7.2). |
| R22 | **Môn có thực hành học ca 5 tiết**, các môn khác học ca 3 tiết (mục 3.4, bước 1–2). Áp dụng khi xếp lịch tự động; Admin nhập lịch tay thì không bị ép độ dài ca. |
| R23 | **Học vượt không yêu cầu GPA và không giới hạn số môn**; vẫn phải đạt tiên quyết, không trùng lịch và không quá 28 tín chỉ/kỳ. |
| R24 | **Phân lớp tự động chỉ xếp vào lớp chính thức (đã mở) và có hiệu lực ngay.** Lớp `DRAFT` bị bỏ qua và nằm trong `skippedSections`; Admin phải mở lớp trước. (Chốt 2026-12-21) |
| R25 | **Chỉ phân lớp tự động khi giảng viên đã chốt hết điểm kỳ trước**: học kỳ gần nhất có sinh viên học trước kỳ đang mở phải có điểm đã công bố cho mọi sinh viên của mọi lớp không bị hủy. Còn thiếu → `PREVIOUS_GRADES_NOT_FINAL` kèm mã lớp. Tạo lớp và lập kế hoạch thì không phải chờ, chỉ có cảnh báo. (Sửa 2026-12-23) |
| R26 | **Học song song**: hai môn được CTĐT xếp cùng học kỳ thì môn sau chỉ cần môn học trước đã đạt hoặc đang đăng ký trong cùng kỳ. Phân lớp cả kỳ xếp môn học trước rồi mới xếp môn sau. (Chốt 2026-12-23) |
| R27 | **SV dự kiến phải đủ tiên quyết**: số lớp gợi ý chỉ tính sinh viên đúng tiến độ và đã đạt môn tiên quyết (hoặc học song song được theo R26). Đang học, chưa có điểm, thì chưa tính. (Chốt 2026-12-23) |
| R28 | **Phân lớp theo nhóm**: sinh viên cùng khóa, cùng CTĐT, cùng chuyên ngành trong một nhóm có cùng một bộ lớp, nên lịch học ban đầu giống nhau. Chỉ môn chưa đạt tiên quyết mới không xếp cho sinh viên đó. Sau đó sinh viên tự điều chỉnh trong đợt đăng ký và đợt điều chỉnh. (Chốt 24/12/2026) |
| R29 | **Khóa luận tốt nghiệp** chỉ đăng ký hoặc phân lớp được khi đã đạt tiểu luận chuyên ngành **và** đã tích lũy ít nhất 125 tín chỉ tính tốt nghiệp (không gồm GDTC, GDQP). Áp dụng cho mọi CTĐT, kể cả khi CTĐT không khai báo môn học trước. (Chốt 24/12/2026) |

Giữ nguyên, không đổi: quy tắc đợt đăng ký, giới hạn 28 tín chỉ, tiên quyết,
cho phép học cải thiện (`improvementAllowed = true`), cho phép môn ngoài CTĐT.

**Ngoài phạm vi dự án**: quản lý phòng học (thêm, sửa, ngừng dùng phòng); quy định sức chứa
và tỉ lệ chỗ giữ lại của trường; định mức giảng dạy của giảng viên. Dự án chỉ dùng dữ liệu
phòng có sẵn để gán cho lớp.

---

## 2. Hiện trạng và vấn đề

Luồng hiện tại để mở một học kỳ:

1. Tạo học kỳ (`academicTerm.createTerm`).
2. Tick chọn môn mở trong kỳ từ danh sách tất cả các môn (`academicTerm.saveTermCourses`). Không có gợi ý từ CTĐT.
3. Với từng môn: tạo hàng loạt N lớp `DRAFT` chưa có lịch (`courseSection.createSectionsBatch`). Admin tự đoán N.
4. Với từng lớp: mở form, nhập thứ/tiết/phòng (`updateSection`), rồi mở lớp (`openSection`).
5. Phân lớp tự động: có API `previewAutoAssignment` / `confirmAutoAssignment` nhưng **chưa có màn hình nào trên Flutter gọi tới**.

Vấn đề:

| # | Vấn đề | Hậu quả |
|---|---|---|
| P1 | Không có UI phân lớp tự động | Tính năng không dùng được. |
| P2 | API phân lớp chỉ xử lý **1 môn × 1 khóa × 1 phiên bản CTĐT** mỗi lần; client phải tự truyền `plannedSemester` và `sectionIds` | Một kỳ cần hàng chục lần gọi; dễ sai. |
| P3 | Danh sách môn mở không được gợi ý từ CTĐT | Admin phải tự tra kế hoạch đào tạo của từng khóa. |
| P4 | Số lớp do Admin đoán | Thiếu hoặc thừa lớp. |
| P5 | Lịch học nhập tay từng lớp | Số thao tác ≈ số môn × số lớp (≈ 140 form cho một kỳ). |
| P6 | Không kiểm tra trùng phòng | Hai lớp có thể cùng phòng, cùng giờ. |
| P7 | Mở lớp từng cái một | Thêm hàng trăm thao tác. |
| P8 | Giảng viên được chọn khi lớp **chưa có lịch** (`_autoLecturers` lúc tạo hàng loạt) | Đến khi nhập lịch mới bị `LECTURER_TIMETABLE_CONFLICT`, Admin phải tự đổi người. |
| P9 | Cân tải theo **số lớp**, không theo khối lượng | Lớp 2 tín chỉ và 4 tín chỉ tính như nhau; khối lượng thực tế lệch. |

---

## 3. Thiết kế Backend

Nguyên tắc chung:

- Giữ tương thích ngược: API cũ vẫn chạy; tham số mới là tùy chọn.
- Mọi thao tác ghi cho cả kỳ chạy trong **một transaction** và khóa dòng theo đúng một
  thứ tự **sinh viên → lớp → học kỳ**, trong mỗi loại theo id tăng dần. Đăng ký học phần
  vốn khóa sinh viên → lớp; khóa học kỳ trước sẽ có nguy cơ deadlock.
- Mọi API đều có chế độ **xem trước** (không ghi) trước khi **xác nhận**.
- Ghi nhật ký F35 cho mọi thao tác xác nhận.

### 3.1 Dịch vụ dùng chung: nhu cầu theo khóa (`CohortDemandService`)

Tách logic xác định "khóa nào học môn nào trong kỳ này" để cả gợi ý mở lớp (3.3)
và phân lớp cả kỳ (3.6) dùng chung.

```text
cohortsForTerm(termId) -> List<Cohort>
  Cohort = (curriculumVersionId, programCode, admissionYear, plannedSemester,
            students: List<Student> đang STUDYING)
  - Nhóm sinh viên theo (curriculumVersionId, admissionYear).
  - plannedSemester = resolveCohortPlannedSemester(admissionYear, version, term);
    null -> bỏ khóa đó, trả về trong danh sách cảnh báo "UNRESOLVED".

plannedCourses(cohort) -> List<CurriculumItem>
  - CurriculumItem của version, semester == plannedSemester,
    isRequired && isScheduled && countsTowardDegree.
  - Với CTĐT có chuyên ngành: chỉ lấy môn chung hoặc thuộc chuyên ngành của
    sinh viên (dùng lại belongsToSpecialization). Nhu cầu tính theo từng
    sinh viên, không theo cả khóa.

expectedStudents(cohort, courseId) -> int
  - Sinh viên của khóa có môn trong plannedCourses của mình
    và chưa học đạt môn (passedCourseIds), không thuộc diện học lại (retakeCourseIds).
  - Diện học lại = có điểm FAILED đã công bố và chưa lần nào đạt. Điểm chưa công bố
    và lượt học đã hủy không tính.
```

### 3.2 Sửa API phân lớp hiện có (giải quyết P2, phần nhỏ)

`AutoAssignmentRequest`:

| Trường | Thay đổi |
|---|---|
| `plannedSemester` | Đổi thành `int?`. Không truyền → server tự tính. Có truyền mà khác giá trị server tính → giữ lỗi `INVALID_AUTO_ASSIGNMENT_REQUEST` như cũ. |
| `sectionIds` | Cho phép rỗng → server lấy mọi lớp của môn trong kỳ có trạng thái `DRAFT`/`OPEN`/`CLOSED` và đã có lịch; từ giai đoạn 3 thêm điều kiện đủ phòng (R19), vì trước đó chưa có `app_room`. Lớp không đạt trả về trong `skippedSections` thay vì làm lỗi cả yêu cầu. Lớp `DRAFT` luôn bị bỏ qua (R24). |

Phân lớp từng môn dùng chung điều kiện R2, R3 với 3.1 (`autoAssignmentItemProblem`,
`SpecializationFilter`, `retakeCourseIds`). Sinh viên bị loại nằm trong `unassigned` kèm lý do,
ví dụ "Sinh viên thuộc diện học lại môn này, cần tự đăng ký.". Ở API cả kỳ, sinh viên
học lại không nằm trong `expectedStudents` lẫn `unassigned`.

Thêm vào `AutoAssignmentResult`: `skippedSections: List<AutoAssignmentSkippedSection>`
(`sectionId`, `sectionCode`, `reason`).

> Lưu ý migration: đổi `plannedSemester` sang nullable là thay đổi model sinh code;
> cần `serverpod generate` và cập nhật client Flutter.

**Nguồn dữ liệu cho bộ chọn khóa và CTĐT** (chỉ giai đoạn 1 cần; không tạo API mới):

| Ô chọn | API đã có | Cách dùng |
|---|---|---|
| CTĐT | `curriculumAdmin.listCurriculums('')` | Trả về CTĐT kèm `versions` (id, trạng thái, số sinh viên). Chỉ hiện CTĐT có phiên bản `PUBLISHED`. |
| Khóa tuyển sinh | Không cần API | FE sinh 4 năm gần nhất từ `academicYear` của học kỳ: `2026-2027` → 2023, 2024, 2025, 2026. Cho nhập năm khác. |
| Phiên bản CTĐT | `curriculumAdmin.previewVersionForAdmission(curriculumCode, admissionYear)` | Điền sẵn phiên bản server chọn cho khóa. Admin đổi được sang phiên bản `PUBLISHED` khác trong `versions`. `null` → báo "Khóa này chưa có CTĐT áp dụng" và khóa nút. |
| Môn | `academicTerm.getTermCourses(termId)` và `curriculumAdmin.getVersion(versionId)` | Lấy môn có ở cả hai nơi và `isRequired = true`, nhóm theo học kỳ của CTĐT. |

`previewVersionForAdmission` suy ra phiên bản từ năm nhập học, còn phân lớp lọc theo
phiên bản **đang gán cho từng sinh viên**; hai giá trị có thể khác nhau. Nếu kết quả có
`totalStudents = 0`, FE báo "Không có sinh viên khóa này thuộc phiên bản đã chọn" và gợi
ý đổi phiên bản. Phân lớp cả kỳ (3.6) không cần bộ chọn vì server tự nhóm sinh viên.

### 3.3 Gợi ý môn mở trong kỳ (giải quyết P3, P4)

```text
academicTerm.suggestTermOffering(termId)
  -> TermOfferingSuggestionDto
```

```yaml
class: TermOfferingSuggestionDto
fields:
  termId: int
  items: List<TermOfferingItemDto>
  unresolvedCohorts: List<TermOfferingCohortDto>   # khóa không xác định được HK kế hoạch

class: TermOfferingItemDto
fields:
  courseId: int
  code: String
  name: String
  credits: int
  teachingPhase: int?          # đợt đề xuất (3.3.1); null = Admin phải chọn
  phaseConflict: bool          # có khóa ghi đợt 1 và có khóa ghi đợt 2
  phaseOptions: List<TermOfferingPhaseDto>
  expectedStudents: int        # R8, cộng mọi khóa
  cohorts: List<TermOfferingCohortDto>
  alreadyOffered: bool         # đã có trong AcademicTermCourse
  existingSectionCount: int        # lớp chưa hủy đang có trong kỳ, = đợt 1 + đợt 2
  existingSectionCountPhase1: int
  existingSectionCountPhase2: int
  suggestedSessionPeriods: int # 5 = môn có thực hành, 3 = môn khác (R22)
  canOpenOnline: bool          # kết quả server tính theo R21

class: TermOfferingCohortDto
fields:
  curriculumVersionId: int
  programCode: String          # CNTT, ATTT, ...
  admissionYear: int
  plannedSemester: int?
  teachingPhase: int?          # đợt ghi trong CTĐT của khóa; null = không ghi
  expectedStudents: int

class: TermOfferingPhaseDto
fields:
  teachingPhase: int?          # 1, 2 hoặc null (CTĐT không ghi)
  expectedStudents: int
  cohorts: List<TermOfferingCohortDto>
```

- Sắp xếp theo `programCode`, `plannedSemester`, `code`.
- Không trả số lớp gợi ý: số này phụ thuộc sức chứa do Admin nhập, nên FE tính theo R9 từ
  `expectedStudents` ở bước 3.
- `items` gồm môn kế hoạch của các khóa **và** mọi môn đã chọn mở trong kỳ, kể cả môn
  ngoài gợi ý (`expectedStudents = 0`), để bước 3 có đủ số liệu cho mọi dòng.
- **Số lớp đã có theo đợt** lấy từ `existingSectionCountPhase1/2` ở cấp môn. Không đặt
  trong `TermOfferingPhaseDto`, vì môn có thể đã có lớp ở đợt mà không CTĐT nào ghi, khi
  đó `phaseOptions` không có dòng cho đợt ấy. FE cũng không đếm bằng
  `courseSection.getSections`: API này phân trang, không loại được lớp `CANCELLED` và
  phải gọi lại cho từng môn.
- Chỉ đọc. Admin dùng kết quả để gọi `saveTermCourses` như hiện nay.

#### 3.3.1 CTĐT ghi đợt giảng dạy khác nhau cho cùng một môn

Trong `data/curricula.json` có 9/172 môn được CTĐT này ghi đợt 1, CTĐT khác ghi đợt 2.
Ví dụ `OOPR230279` ở học kỳ 3 của CTĐT 2026: CNTT và ATTT ghi đợt 1, KTDL ghi đợt 2.

**Phát hiện**: chỉ so các khóa **thật sự học môn đó trong kỳ đang mở** (có
`expectedStudents > 0`), không so mọi CTĐT.

| Đợt ghi trong các khóa | `teachingPhase` đề xuất | `phaseConflict` |
|---|---|---|
| Cùng một đợt (có thể kèm khóa không ghi) | Đợt đó | `false` |
| Không khóa nào ghi | `null`, Admin bắt buộc chọn | `false` |
| Có cả đợt 1 và đợt 2 | Đợt có nhiều sinh viên dự kiến hơn; bằng nhau lấy đợt 1 | `true` |

**Xử lý** khi `phaseConflict = true`, Admin chọn một trong hai:

- **Gộp một đợt**: mọi lớp của môn ở cùng đợt. Các khóa ghi đợt kia học lệch CTĐT;
  giao diện nêu rõ khóa nào và bao nhiêu sinh viên.
- **Tách hai đợt**: kế hoạch có hai dòng cho cùng môn, mỗi đợt một dòng, số lớp tính
  theo từng nhóm khóa. Khóa không ghi đợt được gộp vào đợt đề xuất.

Chưa chọn (`phaseConfirmed = false`) → `previewTermSections` trả lỗi
`PHASE_CONFLICT_UNRESOLVED`. Server tự tính lại xung đột, không dựa vào `phaseConflict` do client gửi về.

### 3.4 Tạo lớp cho cả kỳ, kèm xếp lịch tự động (giải quyết P5)

```text
courseSection.previewTermSections(TermSectionPlanInput)          -> TermSectionPlanResult
courseSection.validateTermSections(TermSectionDraftInput)        -> TermSectionPlanResult
courseSection.getDraftLecturerOptions(TermSectionDraftInput, planKey)
                                                                 -> DraftLecturerOptionsDto
courseSection.createTermSections(TermSectionDraftInput)          -> TermSectionPlanResult
```

- `previewTermSections` chạy thuật toán và trả về **bản nháp**, không ghi DB.
- Bản nháp nằm ở client. Admin sửa giảng viên trên bản nháp (3.4.3), client gửi lại
  nguyên bản nháp để kiểm tra hoặc để tạo lớp. Server không lưu trạng thái tạm.
- `createTermSections` **không chạy lại thuật toán**: nó kiểm tra rồi ghi đúng những gì
  Admin đã thấy.

```yaml
class: TermSectionPlanInput
fields:
  termId: int
  autoSchedule: bool, default=true
  items: List<TermSectionPlanItem>     # duy nhất theo (courseId, teachingPhase)

class: TermSectionPlanItem
fields:
  courseId: int
  sectionCount: int            # số lớp cần THÊM (không tính lớp đã có)
  teachingPhase: int           # 1 hoặc 2
  phaseConfirmed: bool, default=false   # Admin đã xử lý xung đột đợt (3.3.1)
  sessionPeriods: int          # 3 hoặc 5, điền sẵn từ gợi ý (R22)
  capacity: int                # Admin nhập
  reservedSeats: int           # Admin nhập, có thể bằng 0
  minimumEnrollment: int
  onlineSectionCount: int, default=0    # trong sectionCount, bao nhiêu lớp trực tuyến (R20, R21)
  lecturerIds: List<int>       # rỗng = tự chọn (R13)

### Một lớp trong bản nháp. Không dùng CourseSectionDto vì DTO đó bắt buộc có id.
class: PlannedSectionDto
fields:
  planKey: String              # ổn định trong bản nháp: "<courseId>-<đợt>-<số thứ tự>"
  sectionCode: String          # mã dự kiến, R12
  courseId: int
  courseCode: String
  courseName: String
  teachingPhase: int
  sessionPeriods: int          # số tiết mỗi buổi (R22)
  capacity: int
  reservedSeats: int
  minimumEnrollment: int
  deliveryMode: String         # ONSITE, ONLINE (3.7.1)
  lecturerId: int?             # null chỉ có trong bản nháp; lớp này sẽ không được tạo
  lecturerCode: String?
  lecturerName: String?
  lecturerSource: String       # AUTO, MANUAL (chỉ định trong kế hoạch hoặc đổi tay), NONE
  weeklyPeriods: int           # từ lịch; chưa có lịch thì là số ước lượng
  timetable: List<TimetableSlotDto>     # rỗng = chưa có lịch; room rỗng = lớp trực tuyến
                                        # hoặc lớp trực tiếp chưa tìm được phòng
  scheduleReasonCode: String?  # vì sao chưa có lịch; client gửi lại nguyên giá trị

class: TermSectionDraftInput
fields:
  termId: int
  sections: List<PlannedSectionDto>     # tối đa 500
  acceptWarnings: bool, default=false   # chỉ dùng khi tạo lớp

class: TermSectionPlanResult
fields:
  committed: bool                       # true = đã ghi DB
  sections: List<PlannedSectionDto>
  createdSectionIds: List<int>          # rỗng khi chưa ghi
  skippedPlanKeys: List<String>         # lớp không được tạo vì chưa có giảng viên
  incompleteSections: List<IncompleteSectionDto>     # 3.4.2
  lecturerWorkloads: List<LecturerWorkloadDto>       # 3.4.4
  issues: List<TermPlanIssueDto>

class: TermPlanIssueDto
fields:
  severity: String             # BLOCKING, WARNING
  code: String
  message: String              # câu tiếng Việt hiển thị
  planKey: String?
  courseId: int?
  lecturerId: int?
```

Kiểm tra trước khi xem trước: môn phải được chọn mở trong kỳ (`requireOffered`), đang
hoạt động, sức chứa hợp lệ, xung đột đợt đã xử lý. **Không có giảng viên đủ điều kiện
không chặn cả kế hoạch**; riêng lớp đó xử lý theo R16.

**Thuật toán xếp lịch** (chạy trong bộ nhớ, ghi một lần):

1. **Khung giờ**: thứ 2–7 (`dayOfWeek` 1–6); chủ nhật không xếp tự động.
   - Ca 3 tiết: 1–3, 4–6, 7–9, 10–12.
   - Ca 5 tiết cho môn có thực hành (R22): 1–5 và 7–11.
   - Hai loại ca chồng lên nhau (ca 1–5 trùng cả ca 1–3 và 4–6), nên kiểm tra trùng giảng
     viên, phòng và luồng phải so theo khoảng tiết (`weeklySlotsOverlap`), không so mã ca.
   - `suggestedSessionPeriods = 5` khi môn có `practiceCredits > 0` trong CTĐT `PUBLISHED`,
     hoặc là `PHYS111202`, `PRBE214262` (CTĐT ghi thiếu). Thể chất và quốc phòng vẫn là ca 3
     tiết. Admin đổi được ở bảng kế hoạch.
2. **Số buổi mỗi tuần** của một lớp:
   `ceil(tổng tiết của môn / số tuần của đợt giảng dạy / sessionPeriods)`, tổng tiết =
   `theoryPeriods + practicePeriods` của `CurriculumItem`, nếu thiếu thì
   `credits × 15` (dữ liệu CTĐT có tín chỉ LT/TH nhưng **chưa có số tiết** cho môn nào, nên luôn
   dùng công thức này). Số tuần lấy từ `phase{n}StartAt..phase{n}EndAt` của học kỳ.
   Ví dụ đợt 10 tuần: môn 3 tín chỉ lý thuyết → 2 buổi × 3 tiết; môn `3(2+1)` → 1 buổi × 5
   tiết, gồm cả phần lý thuyết và thực hành.
3. **Luồng song song theo khóa**: với mỗi khóa (3.1), lớp thứ *i* của mọi môn
   kế hoạch thuộc khóa đó được gán vào "luồng *i*" (môn tách hai đợt: đếm trong các
   lớp thuộc đợt của khóa). Các lớp trong cùng một luồng,
   cùng đợt giảng dạy **không được trùng giờ**. Khi mọi lớp của luồng đều có lịch,
   sinh viên theo luồng đó có một tổ hợp lớp không trùng lịch cho phân lớp tự động (3.6).
   Môn có ít lớp hơn số luồng của khóa thì mỗi lớp phục vụ nhiều luồng (môn một lớp phục vụ
   mọi luồng) và tránh giờ với tất cả các luồng đó; hết ca mới chỉ tránh luồng của chính nó.
4. **Chọn ca, phòng và giảng viên** cho từng lớp:
   - Ca hợp lệ: không trùng luồng và có phòng trống (R11); lớp trực tuyến không xét phòng. Lớp nhiều buổi phải tìm đủ
     mọi buổi, do **cùng một giảng viên** dạy; không giữ lịch thiếu buổi.
   - Duyệt các tổ hợp ca hợp lệ theo thứ tự cố định; với mỗi tổ hợp, lấy người đầu
     tiên theo R15 thỏa R14 ở **tất cả** các buổi. Bận được tính theo cả lớp đã có
     trong DB lẫn lớp vừa xếp trong lần chạy này. Gặp tổ hợp có người dạy thì dừng.
   - Duyệt hết mà không có người dạy → giữ tổ hợp hợp lệ đầu tiên trong **bản nháp**
     để Admin chọn người; chưa chọn thì lớp không được tạo.
   - Lớp trực tiếp mà không tổ hợp nào có phòng → tìm lại không xét phòng, giữ thứ/tiết và
     giảng viên tìm được trong bản nháp, phòng để trống, lý do `NO_FREE_ROOM`.
   - Admin chỉ định `lecturerIds` → chia lần lượt theo lớp như hiện tại, và tìm ca
     trống của đúng người được chia; không tự đổi sang người khác.
5. **Thứ tự xếp**: môn ca 5 tiết trước (ít ca để chọn hơn), rồi môn có nhiều buổi/tuần, rồi môn có ít giảng viên đủ điều kiện,
   rồi theo mã môn — ổn định, chạy lại cho cùng kết quả.
6. **Phòng** (chỉ lớp trực tiếp): chọn phòng trống nhỏ nhất có sức chứa ≥ `capacity` (xem 3.7).
7. **Không xếp được đủ**: xử lý theo R16, chi tiết ở 3.4.2. Không có bước "giao tạm"
   cho người đứng đầu danh sách.

`autoSchedule = false` → mọi lớp chưa có lịch. Admin đã chủ động bỏ xếp lịch nên giảng
viên vẫn được giao theo `rankLecturers` với số tiết ước lượng; môn không có ai
đủ điều kiện thì lớp không được tạo (R16).

#### 3.4.1 Chọn giảng viên

Thay `_autoLecturers` (chỉ đếm số lớp) bằng hàm chọn theo khối lượng, dùng chung cho
tạo lớp cả kỳ (3.4), tạo hàng loạt cũ (`createSectionsBatch`) và danh sách gợi ý
trên form (`getEligibleLecturers`).

```text
rankLecturers(courseId, termId, teachingPhase, plannedLoad) -> List<LecturerCandidate>
  Lọc (R14):
    - teachingStatus = active, tài khoản active, role = lecturer
    - canTeach(lecturer, courseDepartments)          # giữ quy tắc hiện tại
  Sắp xếp (R15):
    1. weeklyPeriods asc       # tiết/tuần ở đợt của lớp, gồm lớp vừa giao
    2. lecturerCode asc
```

- **Tiết/tuần của một lớp** = tổng `endPeriod − startPeriod + 1` của các
  `TimetableSlot` của lớp. Lớp chưa có lịch: ước lượng bằng số buổi/tuần × `sessionPeriods` (mục 3.4
  bước 2). Tách theo đợt giảng dạy: tải của đợt 1 và đợt 2 tính riêng, vì hai đợt
  không học cùng lúc.
- Cập nhật `EligibleLecturerDto`: thêm `weeklyPeriodsPhase1`, `weeklyPeriodsPhase2`;
  giữ `sectionCountInTerm` để tương thích.

#### 3.4.2 Lớp chưa có lịch hoặc chưa có giảng viên

`CourseSection.lecturerId` **giữ nguyên bắt buộc** (cả trong `CourseSectionDto`). "Chưa có giảng viên" chỉ tồn tại trong bản nháp.

| Trường hợp | Lịch + phòng trong bản nháp | Giảng viên | `reasonCodes` | Khi bấm "Tạo lớp" |
|---|---|---|---|---|
| Đủ ca, phòng, người dạy | Có | Có | Không có | Tạo |
| Có ca và phòng, môn không có ai được phép dạy | Giữ | Trống | `NO_ELIGIBLE_LECTURER` | **Không tạo** |
| Có ca và phòng, mọi người được phép dạy đều bận | Giữ | Trống | `NO_FREE_LECTURER` | **Không tạo** |
| Không có ca không trùng luồng | Trống | Theo R15, tiết ước lượng | `NO_FREE_SLOT_COHORT` | Tạo, chưa có lịch |
| Lớp trực tiếp, có ca và người dạy nhưng hết phòng | Giữ thứ/tiết, **phòng trống** | Có | `NO_FREE_ROOM` | Tạo `DRAFT` **chưa có lịch, không mở được** (R19) |
| Admin chỉ định người dạy nhưng người đó không có ca phù hợp | Trống | Người Admin chọn | `NO_FREE_LECTURER` | Tạo, chưa có lịch |
| `autoSchedule = false` | Trống | Theo R15, tiết ước lượng | `SCHEDULE_SKIPPED` | Tạo, chưa có lịch |

- Hai dòng "Theo R15": nếu cũng không có ai phù hợp thì giảng viên trống, thêm
  `NO_ELIGIBLE_LECTURER`, và lớp **không được tạo**.
- Lớp chưa có lịch nên chưa thể kiểm tra trùng giờ; việc này chạy khi Admin nhập lịch
  (`LECTURER_TIMETABLE_CONFLICT` như hiện tại).
- Lớp hết phòng (trừ môn chỉ học trực tiếp, R21): Admin có thể bấm **"Chuyển sang trực tuyến"** ngay trong bản nháp. Thứ,
  tiết và giảng viên giữ nguyên nên không phải xếp lại; `validateTermSections` kiểm tra
  lại và lớp được tạo kèm lịch. Nếu vẫn để trực tiếp, thứ/tiết **không được lưu** vì lịch
  lớp trực tiếp bắt buộc có phòng.
- Trước khi tạo, Admin có thể chọn tay người dạy cho lớp đang trống (3.4.3), ví dụ sau khi
  đổi giảng viên ở lớp khác để có người rảnh.

```yaml
class: IncompleteSectionDto
fields:
  planKey: String
  sectionCode: String
  courseId: int
  missingSchedule: bool
  missingLecturer: bool        # true = lớp sẽ không được tạo
  reasonCodes: List<String>
  message: String              # ví dụ "Cả 3 giảng viên bộ môn ATTT đều bận ở mọi ca còn phòng."
```

Một lớp chỉ có một dòng dù thiếu cả hai. Lớp thiếu thông tin **không chặn** các lớp khác.
Lý do không lưu DB. Lớp không được tạo cũng không để lại gì trong DB: số "Thêm lớp" gợi
ý của môn vẫn còn thiếu, nên lần xem trước sau sẽ tự đề xuất lại.

#### 3.4.3 Đổi giảng viên ngay trong bản nháp

```yaml
class: DraftLecturerOptionsDto
fields:
  planKey: String
  scheduleKnown: bool          # false = lớp chưa có lịch, chưa kiểm tra được trùng giờ
  options: List<DraftLecturerOptionDto>
  busyLecturers: List<BusyLecturerDto>

class: DraftLecturerOptionDto
fields:
  lecturerId: int
  lecturerCode: String
  fullName: String
  departmentCode: String?
  isCurrent: bool
  weeklyPeriodsBefore: int     # ở đợt của lớp, KHÔNG tính lớp đang đổi
  weeklyPeriodsAfter: int      # nếu nhận lớp này

class: BusyLecturerDto
fields:
  lecturerId: int
  lecturerCode: String
  fullName: String
  conflictSectionCode: String
```

**Lấy danh sách** (`getDraftLecturerOptions`), cho lớp `planKey`:

1. Lọc người đang dạy, tài khoản hoạt động, đúng bộ môn. Áp dụng cả khi lớp chưa có lịch.
2. Tập lịch bận của từng người gồm:
   - lớp trong DB không `CANCELLED`, có đợt giảng dạy giao nhau về ngày (cùng quy tắc
     `teachingPhasesOverlap`, kể cả lớp của học kỳ khác);
   - các lớp khác **trong bản nháp** đang giao cho người đó, cùng đợt; **trừ chính lớp
     đang đổi**.
3. Trùng giờ với **bất kỳ buổi nào** của lớp → chuyển sang `busyLecturers` kèm mã lớp
   bị trùng. Còn lại vào `options`.
4. `options` sắp theo R15. Không loại ai vì số tiết đang dạy.
5. Tải lịch của mọi ứng viên bằng một lần truy vấn `inSet`, so trong bộ nhớ; không gọi
   `findScheduleConflict` cho từng người vì hàm này truy vấn theo từng lớp.

**Đổi người**:

1. Client đặt `lecturerId` mới, `lecturerSource = MANUAL`. Chọn "Bỏ trống" →
   `lecturerId = null`, `NONE`, và lớp sẽ không được tạo. Ca, phòng và các lớp khác **giữ nguyên**.
2. Client gọi `validateTermSections` với cả bản nháp. Server trả lại khối lượng giảng
   viên, danh sách lớp thiếu và cảnh báo mới. Client không tự tính các số này.
3. Yêu cầu lỗi mạng → khôi phục giảng viên cũ. Nhiều lần đổi liên tiếp → chỉ nhận kết
   quả của yêu cầu mới nhất.

**Tạo lớp** (`createTermSections`), trong một transaction sau khi khóa học kỳ:

1. Kiểm tra lại toàn bộ bằng dữ liệu hiện tại. Server tự tra tên, mã, số tiết theo id;
   không dùng các trường hiển thị do client gửi.
2. Có lỗi `BLOCKING` → không ghi gì, trả `committed = false` và `issues`:
   `SECTION_CODE_EXISTS` (gồm cả trường hợp bấm tạo hai lần),
   `LECTURER_TIMETABLE_CONFLICT`, `LECTURER_DEPARTMENT_MISMATCH`,
   `LECTURER_NOT_AVAILABLE`, `ROOM_CONFLICT`, `COURSE_NOT_OFFERED_IN_TERM`.
3. Chỉ có `WARNING` (`SCHEDULE_MISSING`, `SECTION_SKIPPED`) mà
   `acceptWarnings = false` → cũng trả `committed = false` để hiện hộp thoại xác nhận.
4. Không còn vướng → ghi các lớp **có giảng viên** kèm lịch, trả `committed = true`; lớp
   chưa có giảng viên nằm trong `skippedPlanKeys`. Mã lớp giữ như bản nháp nên có thể
   nhảy số. Không còn lớp nào để ghi → `TERM_PLAN_EMPTY`.

#### 3.4.4 Khối lượng giảng viên theo hai đợt

```yaml
class: LecturerWorkloadDto
fields:
  lecturerId: int
  lecturerCode: String
  fullName: String
  departmentCode: String?
  phase1: LecturerPhaseLoadDto
  phase2: LecturerPhaseLoadDto

class: LecturerPhaseLoadDto
fields:
  existingPeriods: int         # tiết/tuần của lớp đã có trong DB
  plannedPeriods: int          # tiết/tuần của lớp trong bản nháp
  totalPeriods: int            # existing + planned
  estimatedPeriods: int        # phần của total là ước lượng (lớp chưa có lịch)
  sectionCount: int            # lớp đã có + lớp nháp
```

- Chỉ để Admin nhìn và cân đối, hệ thống không chặn hay cảnh báo theo số tiết.
- Đợt 1 và đợt 2 tính **riêng**; không cộng hai đợt thành một số, vì hai đợt
  không diễn ra cùng lúc.
- Danh sách gồm mọi giảng viên đang hoạt động của các bộ môn có môn trong kế hoạch, kể
  cả người 0 tiết, cộng với bất kỳ ai đang được giao lớp trong bản nháp.
- Lớp chưa có giảng viên không tính vào ai. Lớp `CANCELLED` không tính.
- Sắp theo bộ môn, rồi mã giảng viên.

### 3.5 Mở lớp hàng loạt (giải quyết P7)

```text
courseSection.openSections(termId, List<int> sectionIds) -> BulkStatusResult
```

- `sectionIds` rỗng → mọi lớp `DRAFT` của kỳ.
- Mở từng lớp hợp lệ; lớp thiếu lịch hoặc không đạt điều kiện phòng (R19) được bỏ qua kèm lý do,
  không làm hỏng cả yêu cầu.
- `BulkStatusResult`: `opened: List<String>`, `skipped: List<(sectionCode, reason)>`.
- Nhật ký: một dòng `SECTION_OPENED` dạng `Mở hàng loạt 120 lớp (bỏ qua 3)`.

### 3.6 Phân lớp tự động cho cả kỳ (giải quyết P1, P2)

```text
courseSection.previewTermAutoAssignment(termId)  -> TermAutoAssignmentResult
courseSection.confirmTermAutoAssignment(termId)  -> TermAutoAssignmentResult
```

Thuật toán:

1. Lấy các khóa và môn kế hoạch theo 3.1 (R2, R3).
2. Với từng sinh viên, xử lý các môn của học kỳ kế hoạch theo thứ tự **môn có ít
   lớp nhất trước** (ràng buộc chặt nhất), rồi theo mã môn.
3. Xếp **theo nhóm** (`assignment_groups.dart`, quyết định 24/12/2026): sinh viên cùng
   khóa, cùng chuyên ngành được giữ chung một nhóm nếu đủ chỗ, nếu không thì chia đều theo
   mã sinh viên thành ít nhóm nhất. **Cả nhóm học chung một bộ lớp**, nên lịch ban đầu giống
   nhau. Chỉ môn chưa đạt tiên quyết (R4) mới bị bỏ ra khỏi lịch của từng người.
   - Bộ lớp của nhóm phải đủ chỗ phân lớp (R5) và không trùng giờ; ưu tiên đợt ghi trong
     CTĐT, rồi các lớp cùng "luồng" (3.4), rồi luồng ít người.
   - Không ghép lớp riêng cho từng người. Nếu lịch không cho phép một bộ lớp đủ môn, môn đó
     được báo `SCHEDULE_CONFLICT` hoặc `NO_AUTO_SEAT` cho cả nhóm để Admin sửa lịch hoặc
     mở thêm lớp.
4. Chạy lại, hoặc phân lớp từng môn sau khi đã có lớp: nhóm được nhận ra từ các lớp đã xếp,
   nên người cùng nhóm tiếp tục vào cùng lớp. Sinh viên tự đổi lớp trong đợt đăng ký và
   điều chỉnh.
   Khóa luận tốt nghiệp chỉ xếp cho người đã đạt tiểu luận chuyên ngành và đủ 125 tín chỉ.
5. Bỏ qua (không tạo trùng) nếu sinh viên đã có đăng ký môn đó trong kỳ — chạy lại
   nhiều lần an toàn.
6. `confirm`: kiểm tra R6, khóa sinh viên → lớp → học kỳ theo thứ tự id, tính lại
   kết quả trong transaction rồi ghi `Enrollment` với
   `source = autoAssigned`, `registrationOrigin = initial`.

```yaml
class: TermAutoAssignmentResult
fields:
  termId: int
  confirmed: bool
  totalStudents: int
  assignedEnrollments: int         # số lượt sinh viên–môn xếp được trong lần chạy này
  alreadyEnrolledEnrollments: int  # số lượt đã có lớp từ trước
  unassignedEnrollments: int       # số LƯỢT chưa xếp được = unassigned.length
  unassignedStudents: int          # số SINH VIÊN duy nhất trong unassigned
  courses: List<TermAutoAssignmentCourseRow>
  unassigned: List<TermAutoAssignmentUnassigned>
  skippedSections: List<AutoAssignmentSkippedSection>

class: TermAutoAssignmentCourseRow
fields:
  courseId: int
  courseCode: String
  courseName: String
  expectedStudents: int          # R8
  assignedStudents: int          # xếp trong lần chạy này
  alreadyEnrolledStudents: int
  unassignedStudents: int
  sections: List<AutoAssignmentSectionResult>   # model đã có

class: TermAutoAssignmentUnassigned
fields:
  studentId: int
  studentCode: String
  studentName: String?
  courseId: int
  courseCode: String
  reasonCode: String     # PREREQUISITE_NOT_MET, CREDIT_LIMIT, SCHEDULE_CONFLICT,
                         # NO_AUTO_SEAT, NO_SECTION
  reason: String         # câu tiếng Việt hiển thị
```

**Cách đếm** (thay cho `unassignedCount` trước đây, vốn không rõ đếm gì):

- Một sinh viên thiếu 3 môn → `unassignedEnrollments` cộng 3, `unassignedStudents` cộng 1.
- Với mỗi môn: `expectedStudents = assignedStudents + alreadyEnrolledStudents +
  unassignedStudents`.
- Sinh viên không `STUDYING` hoặc đã học đạt môn không nằm trong số dự kiến (R8) nên
  không có trong kết quả cả kỳ. Sinh viên đã có lớp chỉ được **đếm**, không liệt kê là
  chưa xếp; nếu không, lần chạy lại sẽ báo gần như mọi sinh viên "chưa xếp được".
- API 1 môn (3.2) giữ cách cũ: `unassignedStudents` là số sinh viên của một môn và **gồm
  cả** người đã có lớp, đã đạt môn.

**Lưu trạng thái đã xác nhận**: thêm cột `autoAssignmentConfirmedAt: DateTime?` vào
`AcademicTerm` (migration thêm cột nullable). Không cần endpoint mới:
`academicTerm.getTermDetails` và `getTerms` đã trả về cả model này.

- `confirmTermAutoAssignment` ghi giờ UTC vào cột này trong cùng transaction, kể cả khi
  không có lượt mới nào. Chạy lại thì cập nhật thành lần mới nhất.
- API 1 môn **không** ghi cột này, vì mới xếp một phần của kỳ.
- `updateTerm` hiện dựng lại cả dòng từ `AcademicTermInput`, nên phải giữ giá trị cũ
  của cột này; nếu không, Admin sửa học kỳ sẽ xóa mất trạng thái.
- Không suy trạng thái từ `Enrollment.source = autoAssigned` (API 1 môn cũng tạo ra) hay
  từ nhật ký F35 (không có mã học kỳ riêng, và ghi lỗi thì bị bỏ qua).

Hiệu năng: kỳ có ~1.000 sinh viên × ~7 môn. Tải trước mọi đăng ký, lớp, lịch,
tiên quyết của kỳ bằng vài truy vấn `inSet` rồi xử lý trong bộ nhớ; không truy vấn
trong vòng lặp từng sinh viên như `_build` hiện tại.

API 1 môn cũ (3.2) giữ lại để Admin chạy lại cho riêng một môn sau khi mở thêm lớp.

### 3.7 Phòng học và kiểm tra trùng phòng (giải quyết P6)

Hiện `TimetableSlot.room` là chuỗi tự do. Đề xuất:

- Bảng mới `app_room`: `code` (duy nhất, ví dụ `A3-305`), `building`, `capacity`,
  `isActive`. Đây là **dữ liệu phòng của trường, nạp sẵn bằng seed**; dự án không có màn
  hình hay API thêm/sửa phòng. Sân bãi, nhà thi đấu cũng phải có trong dữ liệu; thiếu thì
  lớp thể chất, quốc phòng không mở được (R19).
- API chỉ đọc `courseSection.getRooms()` trả về phòng đang hoạt động, để form lớp cho chọn
  phòng từ danh sách thay vì gõ tay.
- **Không quy định loại phòng theo môn** (đã chốt). Hệ thống chỉ xét sức chứa và phòng
  trống, nên Admin cần rà phòng của lớp thể chất, thực hành khi xem trước và đổi phòng
  bằng form sửa lớp trước khi mở.
- `TimetableSlot.room` **giữ kiểu chuỗi** (không phá dữ liệu cũ); khi lưu, chuẩn hóa
  in hoa, bỏ khoảng trắng. Phòng không có trong `app_room` vẫn lưu được ở `DRAFT` (cảnh báo) nhưng **không mở được lớp**,
  để không chặn nhập liệu thủ công.
- Kiểm tra trùng phòng (R11) trong `CourseSectionService.save` và `updateSection`:
  cùng học kỳ, cùng đợt giảng dạy, cùng phòng, trùng thứ và khoảng tiết, bỏ qua lớp
  `CANCELLED`. Lỗi mới `ROOM_CONFLICT`, message nêu mã lớp bị trùng.
- Xếp lịch tự động (3.4) chỉ dùng phòng trong `app_room` đang hoạt động.

#### 3.7.1 Điều kiện phòng khi mở lớp và lớp trực tuyến

Thêm cột `deliveryMode` vào `CourseSection` (`ONSITE`/`ONLINE`, mặc định `ONSITE`, cần
migration; lớp cũ đều là `ONSITE`), `CourseSectionDto` và `CourseSectionInput`.

| Kiểm tra khi mở | `ONSITE` | `ONLINE` |
|---|---|---|
| Có thứ/tiết | Bắt buộc – `SECTION_INCOMPLETE` | Bắt buộc – `SECTION_INCOMPLETE` |
| Phòng có trong `app_room` và đang hoạt động | Bắt buộc – `ROOM_NOT_AVAILABLE` | Bỏ qua |
| Sức chứa phòng ≥ `capacity` của lớp | Bắt buộc – `ROOM_CAPACITY_EXCEEDED` | Bỏ qua |
| Không trùng phòng | Bắt buộc – `ROOM_CONFLICT` | Bỏ qua |
| Không trùng lịch giảng viên | Bắt buộc | Bắt buộc |

- Viết **một hàm dùng chung** cho `openSection`, `openSections` và lưu lớp với
  `status = OPEN`. Hiện `openSection` và lưu lớp kiểm tra riêng và chỉ xem lịch có rỗng không,
  nên sửa một chỗ sẽ còn đường lách.
- Mở lớp và lưu lịch phải khóa học kỳ (`lockTermRow`, sau khi khóa lớp) trước khi kiểm tra, để hai Admin
  không cùng lúc lấy một phòng.
- Lớp `ONLINE` lưu `room` là chuỗi rỗng; server bỏ qua phòng client gửi lên và không báo
  `INVALID_ROOM`. Cột `room` không phải đổi kiểu.
- Đổi lớp đang mở từ trực tuyến sang trực tiếp phải có phòng đạt đủ điều kiện trên. Đổi từ
  trực tiếp sang trực tuyến thì phòng được trả lại cho lớp khác.
- Lớp đã mở trước khi có quy tắc này không bị tự đóng; quy tắc áp dụng từ lần mở hoặc lưu
  tiếp theo. Dữ liệu phòng phải gồm mọi mã đang có trong `TimetableSlot`, nếu không lớp cũ
  sẽ không mở lại được.

#### 3.7.2 Môn chỉ được học trực tiếp

Một môn **không được mở trực tuyến** khi có ít nhất một trong hai điều kiện:

1. Có `CurriculumItem.practiceCredits > 0` trong ít nhất một CTĐT `PUBLISHED`. Lớp học phần
   dùng chung cho nhiều ngành, nên chỉ cần một CTĐT ghi có thực hành là cấm.
2. Môn có cờ `Course.onlineAllowed = false`. Cần cờ này cho các môn mà tín chỉ thực hành
   trong CTĐT không thể hiện được. Đánh dấu sẵn 20 môn:

| Nhóm | Môn |
|---|---|
| Giáo dục thể chất | `PHED110130`, `PHED110513`, `PHED110613`, `PHED130715` |
| Môn thể thao thuộc nhóm giáo dục thể chất | `BADM112330` (cầu lông), `BASK112330` (bóng rổ), `CHES112330` (cờ vua), `CHIN112330` (cờ tướng), `FOOT112330` (bóng đá), `KARA112330` (không thủ đạo), `PICK112330` (pickleball), `TENN112330` (quần vợt), `VOLL112330` (bóng chuyền) |
| Giáo dục quốc phòng | `GDQP008031`, `GDQP110131`, `GDQP110231`, `GDQP110331`, `GDQP110431` |
| Thực hành mà CTĐT ghi thiếu | `PHYS111202` (Thí nghiệm vật lý 1), `PRBE214262` (Thực tập điện tử căn bản) |

Cờ chỉ dùng để **cấm thêm**; `onlineAllowed = true` không mở khóa cho môn có tín chỉ thực
hành. Trong `data/curricula.json`, điều kiện 1 áp dụng cho 100/172 môn; thêm 20 môn trên
còn tối đa 52 môn mở trực tuyến được.

- Thêm cột `onlineAllowed: bool, default=true` vào `Course` (migration); migration và seed
  đánh dấu `false` cho 20 môn trên theo mã. Admin đánh dấu môn thể chất, quốc phòng mới tạo. Trong `CourseDto` là `bool?`; `null` khi cập nhật nghĩa là giữ
  nguyên, để app cũ không vô tình xóa đánh dấu.
- Một hàm dùng chung `canOpenOnline(courseId)` tính cả hai điều kiện; FE chỉ đọc kết quả
  `canOpenOnline` từ gợi ý môn mở và `AcademicTermCourseDto`, không tự suy.
- Server chặn bằng `ONLINE_NOT_ALLOWED` ở mọi nơi nhận hình thức học: xem trước
  (`onlineSectionCount > 0`), kiểm tra/tạo từ bản nháp, lưu lớp và mở lớp.
- Môn chuyển thành bị cấm khi đang có lớp trực tuyến: lớp đã mở giữ nguyên; lớp `DRAFT`
  phải chuyển sang trực tiếp mới mở được.
- Vì phần lớn môn chuyên ngành bắt buộc học trực tiếp, bản xem trước cần nêu rõ số lớp
  thiếu phòng để Admin bổ sung phòng hoặc giảm số lớp.

### 3.8 Mã lỗi mới

| Mã | Khi nào |
|---|---|
| `PREVIOUS_GRADES_NOT_FINAL` | Phân lớp khi kỳ trước còn lớp chưa công bố hết điểm (R25). Khi lập kế hoạch tạo lớp thì chỉ là cảnh báo. |
| `ROOM_CONFLICT` | Lưu/mở lớp trùng phòng với lớp khác (R11). |
| `ROOM_NOT_AVAILABLE` | Mở lớp trực tiếp mà phòng trống, không có trong `app_room` hoặc đã ngừng dùng (R19). |
| `ROOM_CAPACITY_EXCEEDED` | Mở lớp trực tiếp có sức chứa lớn hơn sức chứa phòng (R19). |
| `ONLINE_NOT_ALLOWED` | Chọn trực tuyến cho môn chỉ được học trực tiếp (R21). Chặn. |
| `TERM_PLAN_EMPTY` | `createTermSections` không có lớp nào để ghi, kể cả khi mọi lớp đều thiếu giảng viên. |
| `NO_ACTIVE_ROOM` | Bật xếp lịch tự động cho ít nhất một lớp trực tiếp nhưng chưa có phòng nào. |
| `INVALID_TERM_PLAN` | Kế hoạch hoặc bản nháp sai: trống, trùng dòng, số lượng hay số tiết không hợp lệ. |
| `INVALID_BATCH_COUNT` | Đã có — dùng thêm khi bản nháp vượt 500 lớp. |
| `INVALID_DELIVERY_MODE` | `deliveryMode` không phải `ONSITE` hoặc `ONLINE`. |
| `PHASE_CONFLICT_UNRESOLVED` | Xem trước lớp khi còn môn bị xung đột đợt chưa xử lý (R18). |
| `NO_FREE_LECTURER`, `NO_FREE_SLOT_COHORT`, `NO_FREE_ROOM`, `SCHEDULE_SKIPPED` | Lý do trong `IncompleteSectionDto` (3.4.2). Không chặn các lớp khác. |
| `LECTURER_NOT_SELECTED` | Lý do trong `IncompleteSectionDto`: Admin để trống giảng viên ở dòng đó. |
| `SECTION_NOT_FOUND`, `INVALID_SECTION_STATUS` | Đã có — `openSections` nhận lớp không thuộc kỳ, hoặc lớp không còn `DRAFT` (nằm trong `skipped`). |
| `SCHEDULE_MISSING` | Cảnh báo khi tạo: lớp sẽ được tạo nhưng chưa có lịch. |
| `SECTION_SKIPPED` | Cảnh báo khi tạo: lớp sẽ không được tạo vì chưa có giảng viên (R16). |
| `LECTURER_DEPARTMENT_MISMATCH`, `LECTURER_TIMETABLE_CONFLICT`, `NO_ELIGIBLE_LECTURER` | Đã có — giữ nguyên cho chọn tay. |
| `AUTO_ASSIGNMENT_CLOSED` | Đã có — dùng cho cả API cả kỳ (R6). |
| `PLANNED_SEMESTER_UNRESOLVED` | Đã có — trả về trong cảnh báo thay vì lỗi ở API cả kỳ. |

### 3.9 Nhật ký F35

| Hành động | Nội dung |
|---|---|
| `SECTION_CREATED` | `Tạo 140 lớp cho HK1 2026-2027 (3 lớp chưa có lịch, bỏ qua 2 lớp chưa có giảng viên)` |
| `SECTION_OPENED` | `Mở hàng loạt 137 lớp HK1 2026-2027 (bỏ qua 3)` |
| `AUTO_ASSIGNMENT_EXECUTED` | `Phân lớp tự động HK1 2026-2027: xếp 6.420 lượt; chưa xếp 112 lượt của 85 sinh viên` |

---

## 4. Thiết kế giao diện Admin (Flutter)

### 4.1 Luồng "Mở học kỳ" dạng các bước

Thêm vào màn hình chi tiết học kỳ (`term_detail_screen.dart`) một thanh tiến trình
4 bước. Mỗi bước hiện trạng thái (Chưa làm / Đang làm / Xong) tính từ dữ liệu thật,
và Admin có thể quay lại bước trước bất kỳ lúc nào.

```text
[1 Thông tin học kỳ] → [2 Môn mở] → [3 Lớp học phần] → [4 Phân lớp tự động]
```

| Bước | Xong khi |
|---|---|
| 1 | Học kỳ có đủ mốc đợt giảng dạy và đợt đăng ký. |
| 2 | Có ít nhất một môn được chọn mở. |
| 3 | Mọi môn kế hoạch đã có lớp; không còn lớp `DRAFT` thiếu lịch. |
| 4 | `autoAssignmentConfirmedAt` của học kỳ khác null. |

Trạng thái bước 4 đọc từ `academicTerm.getTermDetails(termId)` mỗi khi mở màn hình:

| `autoAssignmentConfirmedAt` | Đã tới `round1SeniorStartAt` | Hiển thị |
|---|---|---|
| Có | Chưa | **Xong** – "Đã xác nhận lúc …", vẫn chạy lại được |
| Có | Rồi | **Xong** – chỉ xem |
| Null | Chưa | **Chưa làm** |
| Null | Rồi | **Đã quá hạn** – khóa, không hiện là Xong |

### 4.2 Bước 2 – Môn mở (thay `term_course_selection_card.dart`)

- Mặc định hiển thị **danh sách gợi ý** từ `suggestTermOffering`, nhóm theo
  ngành → khóa (ví dụ "CNTT – K24 – Học kỳ 5").
- Cột: mã môn, tên, tín chỉ, đợt giảng dạy, **SV dự kiến**,
  số lớp đã có, trạng thái (đã chọn / đã có lớp).
- Nút **"Chọn tất cả môn gợi ý"**; tick/bỏ tick từng môn; ô tìm kiếm để thêm môn
  ngoài gợi ý (giữ chức năng tìm kiếm hiện có).
- Không cho bỏ chọn môn đã có lớp (giữ lỗi `COURSE_HAS_SECTIONS`).
- Banner cảnh báo nếu có khóa không xác định được học kỳ kế hoạch.
- Môn có `phaseConflict` hiện nhãn **"Lệch đợt"**; bấm vào thấy từng đợt gồm khóa nào,
  bao nhiêu sinh viên. Vẫn lưu danh sách môn được; việc xử lý nằm ở bước 3.
- Nút **Lưu** gọi `saveTermCourses` như hiện tại.

### 4.3 Bước 3 – Lớp học phần

**Bảng kế hoạch tạo lớp** (một dòng mỗi môn đã chọn):

| Mã môn | Tên | SV dự kiến | Lớp đã có | Thêm lớp | Sức chứa | Giữ lại | Đợt | Tiết/buổi | Giảng viên |
|---|---|---|---|---|---|---|---|---|---|

- "Thêm lớp" tự tính theo R9 sau khi Admin nhập sức chứa, không âm, sửa được:
  - Một dòng cho môn: số lớp gợi ý − `existingSectionCount` (lớp ở cả hai đợt).
  - Tách hai đợt: mỗi dòng lấy số lớp gợi ý của nhóm khóa đợt đó −
    `existingSectionCountPhase1` hoặc `existingSectionCountPhase2`; cột "Lớp đã có" cũng
    theo đợt.
  - FE tính lại số lớp gợi ý theo R9 khi Admin sửa sức chứa, chỗ giữ lại, hoặc khi nhóm
    khóa không ghi đợt được gộp vào đợt đề xuất.
- Sức chứa để trống cho Admin nhập, giữ lại mặc định 0; có nút "Áp dụng cho tất cả" để nhập
  một lần cho mọi môn. Chưa nhập sức chứa thì chưa xem trước được.
- Đợt và tiết/buổi (3 hoặc 5) điền sẵn từ gợi ý, sửa được.
- Môn lệch đợt: cột Đợt tô vàng, có hai lựa chọn **"Gộp vào đợt …"** (điền sẵn đợt đề
  xuất) và **"Tách hai đợt"** (thành hai dòng). Còn môn chưa chọn thì nút "Xem trước"
  bị khóa, kèm dòng "Còn n môn chưa xử lý lệch đợt" và liên kết tới môn đầu tiên.
- Giảng viên: mặc định "Tự động theo bộ môn"; có thể chọn tay (dùng lại danh sách
  `getEligibleLecturers`). Danh sách chọn tay hiển thị cho mỗi người: bộ môn
  và **tiết/tuần hiện tại** của từng đợt.
- Mỗi dòng có ô **"Số lớp trực tuyến"** (mặc định 0, không quá số "Thêm lớp"); môn có
  `canOpenOnline = false` thì khóa ở 0, kèm nhãn "Chỉ học trực tiếp".
- Công tắc **"Tự xếp thời khóa biểu"** (bật mặc định).
- Nút **"Xem trước"** → bảng các lớp sẽ tạo (mã lớp, giảng viên, thứ/tiết, phòng),
  lớp chưa có lịch tô vàng, lớp chưa có giảng viên tô đỏ với nhãn **"Sẽ không tạo"**, đều kèm lý do và có bộ lọc riêng. Nút **"Tạo lớp"** để xác nhận.
- Trong phần xem trước có thêm bảng **"Khối lượng giảng viên"**: mỗi giảng viên một
  dòng, cột tiết/tuần đợt 1, đợt 2, số lớp; sắp xếp được theo từng cột. Bấm vào một giảng viên để lọc các lớp của người đó.
- Lớp `NO_FREE_ROOM` có nhãn **"Hết phòng – chưa mở được"** và nút **"Chuyển sang trực
  tuyến"**; có thể chọn nhiều lớp để chuyển cùng lúc. Môn chỉ học trực tiếp không có nút này. Trên bảng có dòng tổng "n lớp hết
  phòng".
- **Đổi giảng viên**: bấm vào ô giảng viên của một dòng → mở danh sách tìm kiếm được
  (3.4.3). Mỗi người hiện tiết/tuần trước → sau và nhãn "Hiện tại" nếu đang
  được giao. Cuối danh sách có mục thu gọn **"Đang bận (n)"** nêu mã
  lớp bị trùng, không chọn được, và mục **"Bỏ trống (không tạo lớp)"**.
  - Lớp chưa có lịch: hiện "Chưa kiểm tra được trùng giờ vì lớp chưa có lịch".
  - Không ai phù hợp: hiện lý do thay vì danh sách trống.
  - Sau khi chọn, dòng có nhãn "Đã đổi" và nút hoàn tác về kết quả tự động.
- Quay lại sửa bảng kế hoạch rồi xem trước lại sẽ **mất các thay đổi giảng viên**; phải
  hỏi xác nhận trước.
- Nút "Tạo lớp" ghi rõ số lớp sẽ tạo, ví dụ **"Tạo 138/140 lớp"**. Có cảnh báo → hộp
  thoại tóm tắt (số lớp chưa có lịch, số lớp không được tạo) rồi mới gửi `acceptWarnings = true`. Có lỗi chặn → giữ nguyên bản
  nháp, tô đỏ các dòng lỗi.

**Sau khi tạo**:

- Danh sách lớp của kỳ có bộ lọc nhanh "Chưa có lịch", "Nháp", "Đang mở".
- Lớp chưa có lịch mở form sửa hiện có (`section_form_screen.dart`); form báo lỗi
  `ROOM_CONFLICT` ngay tại dòng lịch bị trùng.
- Form lớp có lựa chọn **Trực tiếp / Trực tuyến**; chọn trực tuyến thì ẩn ô phòng; môn
  chỉ học trực tiếp không có lựa chọn Trực tuyến. Form môn học có ô "Không cho mở trực tuyến". Mọi nơi
  hiện phòng (danh sách lớp, đăng ký, thời khóa biểu sinh viên và giảng viên, chatbot)
  hiện "Trực tuyến" thay cho phòng trống.
- Nút "Mở lớp" bị khóa khi lớp trực tiếp chưa đạt điều kiện phòng, kèm lý do.
- Chọn nhiều lớp (checkbox) + nút **"Mở các lớp đã chọn"** và
  **"Mở tất cả lớp đã đủ lịch"** → hộp thoại tóm tắt số lớp mở được / bỏ qua.

### 4.4 Bước 4 – Phân lớp tự động

- Dòng trạng thái: "Hạn xác nhận: trước 07:00 ngày 11/08/2026 (giờ mở đợt 1 năm 3+)",
  đếm ngược; quá hạn thì nút xác nhận bị khóa (R6).
- Nút **"Xem trước phân lớp"** → gọi `previewTermAutoAssignment`.
- Thẻ tổng: số sinh viên, số lượt sẽ xếp, số lượt đã có lớp, và "Chưa xếp được: **112 lượt** (85 sinh viên)".
- Tab **Theo môn**: mỗi môn một dòng (SV dự kiến, đã xếp, sĩ số từng lớp sau khi
  xếp so với chỗ phân lớp). Lớp đầy đánh dấu đỏ.
- Tab **Chưa xếp được**: bảng MSSV, họ tên, môn, lý do; lọc theo lý do; xuất Excel.
  Gợi ý hành động theo lý do: `NO_AUTO_SEAT` → "Mở thêm lớp" (quay về bước 3),
  `SCHEDULE_CONFLICT` → "Xem lịch".
- Nút **"Xác nhận phân lớp"** → hộp thoại xác nhận (số lượt, cảnh báo không hoàn tác
  hàng loạt) → gọi `confirmTermAutoAssignment` → hiện kết quả.
- Xác nhận xong thì tải lại `getTermDetails` để cập nhật thanh tiến trình.
- Chạy lại được: lần sau chỉ xếp những sinh viên chưa có lớp (ví dụ sau khi mở thêm lớp).
- Khi chưa đến bước 3 (còn lớp thiếu lịch) vẫn cho xem trước, nhưng hiện cảnh báo
  danh sách lớp bị bỏ qua.

### 4.5 Phía sinh viên (thay đổi nhỏ)

- Lớp được phân tự động đã hiện nhãn "Phân lớp tự động" (`registration_result_card.dart`); giữ nguyên.
- Trên màn hình đăng ký, thêm khối nhắc **"Môn cần học lại"** (dùng gợi ý
  `RETAKE_REQUIRED` đã có) vì học lại không được phân tự động (R3).
- Khi lớp chỉ còn chỗ giữ lại, giữ thông báo `PLANNED_SEATS_FULL` hiện có.

---

## 5. Lộ trình triển khai

Mỗi giai đoạn dùng được ngay khi xong, không phụ thuộc giai đoạn sau.

| Giai đoạn | Nội dung | BE | FE | Tiêu chí xong |
|---|---|---|---|---|
| **1** | UI phân lớp 1 môn + đơn giản hóa API | 3.2 | Màn hình phân lớp theo môn (rút gọn của 4.4) | Admin phân lớp được một môn cho một khóa mà không nhập `plannedSemester`/`sectionIds`. |
| **2** | Phân lớp cả kỳ | 3.1, 3.6 | 4.4 đầy đủ | Một lần xem trước + xác nhận xếp toàn bộ môn kế hoạch của mọi khóa; chạy lại không tạo trùng. |
| **3** | Gợi ý mở lớp, tạo lớp + xếp lịch + chọn giảng viên, mở hàng loạt, trùng phòng | 3.3, 3.4 (gồm 3.4.1–3.4.4), 3.5, 3.7 (gồm 3.7.1, 3.7.2) | 4.1, 4.2, 4.3 | Từ học kỳ trống đến toàn bộ lớp đã mở có lịch trong ≤ 4 bước; không có hai lớp trùng phòng; không lớp trực tiếp nào được mở khi thiếu phòng; không giảng viên nào trùng lịch. |

---

## 6. Kiểm thử

**Unit test (không cần DB)**

- `resolveCohortPlannedSemester` cho `HK1`/`HK2`, khóa chưa nhập học, CTĐT chưa công bố.
- Công thức R9 (làm tròn lên, chỗ giữ lại, 0 sinh viên).
- Số buổi mỗi tuần từ tổng tiết, số tuần của đợt và độ dài ca 3 hoặc 5 tiết.
- Chọn ca 5 tiết cho môn có thực hành; ca 1–5 trùng ca 1–3 và 4–6, không trùng ca 7–9.
- Kiểm tra trùng phòng: trùng một phần tiết, khác đợt giảng dạy, lớp đã hủy.
- Xếp hạng giảng viên (R15): ít tiết/tuần trước, bằng nhau theo mã; người từng dạy môn
  không được ưu tiên.
- Tính tiết/tuần tách theo đợt giảng dạy; lớp chưa có lịch dùng số ước lượng.
- Xung đột đợt (3.3.1): cùng đợt, có khóa không ghi, không khóa nào ghi, đợt 1 và đợt 2,
  số sinh viên bằng nhau; khóa không học môn trong kỳ không gây xung đột.
- Từng dòng của bảng 3.4.2 cho đúng lịch, giảng viên và `reasonCodes`.

**Integration test (`withServerpod`, DB cổng 9090)**

- `suggestTermOffering`: chỉ đếm sinh viên đúng tiến độ; sinh viên đã đạt môn và
  sinh viên học lại **không** được tính (R8); khóa UNRESOLVED nằm trong cảnh báo.
- `createTermSections`: luồng song song không trùng giờ; không trùng giảng viên,
  không trùng phòng; lớp có người dạy nhưng không xếp được lịch vẫn được tạo `DRAFT`; chạy trong
  một transaction (lỗi giữa chừng không để lại lớp nào).
- Chọn giảng viên tự động: đúng bộ môn, không trùng lịch, chia đều theo tiết/tuần; mọi người
  đều bận → dòng nháp giữ lịch, trống giảng viên, lý do `NO_FREE_LECTURER`.
- `getDraftLecturerOptions`: loại người bận vì lớp trong DB và vì lớp khác trong bản
  nháp; không tính lớp đang đổi; lớp chưa có lịch
  trả `scheduleKnown = false`.
- `createTermSections`: ghi đúng giảng viên, ca, phòng của bản nháp; gọi hai lần với cùng
  bản nháp chỉ tạo một lần; dữ liệu đổi sau khi xem trước → `committed = false`, không
  ghi gì; có lớp chưa có lịch hoặc bị bỏ qua thì cần `acceptWarnings`.
- Lớp chưa có giảng viên: không được ghi, có trong `skippedPlanKeys`, các lớp khác vẫn
  được tạo; chọn tay người dạy rồi thì tạo được; mọi lớp đều trống → `TERM_PLAN_EMPTY`.
- `openSections`: bỏ qua lớp thiếu lịch, mở phần còn lại.
- Mở lớp trực tiếp bị từ chối khi phòng trống, không có trong `app_room`, ngừng dùng, nhỏ
  hơn sĩ số hoặc trùng; kiểm tra trên cả ba đường `openSection`, `openSections` và lưu với
  `status = OPEN`. Lớp trực tuyến không phòng thì mở được nhưng vẫn bị chặn khi trùng lịch
  giảng viên.
- Môn có tín chỉ thực hành ở một trong nhiều CTĐT, và môn chỉ bị cấm bằng cờ (thể chất, quốc phòng): chọn trực tuyến bị từ chối ở xem trước, tạo, lưu và mở lớp; hết phòng thì
  ở `DRAFT`. Cập nhật môn không gửi `onlineAllowed` thì đánh dấu giữ nguyên.
- Hết phòng: bản nháp giữ thứ/tiết; để trực tiếp → tạo `DRAFT` chưa có lịch; chuyển trực
  tuyến → tạo kèm lịch và mở được. Hai yêu cầu mở cùng phòng đồng thời → chỉ một thành công.
- `confirmTermAutoAssignment`: mỗi sinh viên đúng tiến độ có đủ môn kế hoạch khi đủ
  chỗ; không vượt `capacity − reservedSeats`; không trùng lịch; không vượt 28 tín chỉ;
  từ chối sau `round1SeniorStartAt`; gọi hai lần không tạo trùng; sinh viên học lại
  không được xếp môn đã rớt.
- Đếm kết quả: một sinh viên thiếu nhiều môn tính nhiều lượt nhưng một sinh viên; tổng
  từng môn khớp `expectedStudents`; chạy lại thì người đã có lớp không nằm trong
  `unassigned`.
- `autoAssignmentConfirmedAt`: có sau khi xác nhận cả kỳ; xem trước, API 1 môn và lần xác
  nhận bị lỗi không ghi; còn nguyên sau `updateTerm`.
- `suggestTermOffering`: đếm lớp đã có đúng theo đợt, bỏ lớp `CANCELLED`; trả cả môn đã
  chọn mở nhưng không khóa nào học.
- Đăng ký đồng thời: sinh viên tự đăng ký trong lúc Admin xác nhận không làm vượt sĩ số
  (giữ thứ tự khóa sinh viên → lớp).

**Dữ liệu thử**: seed hiện có (xem [seed_data.md](seed_data.md); khóa 2023–2026, ba ngành, học kỳ `HK1`/`HK2`
2026-2027) đủ cho các kịch bản trên; seed thêm dữ liệu phòng khi làm 3.7.
Xung đột đợt cần dữ liệu riêng trong test nếu kỳ của seed không có môn nào bị lệch.

---

## 7. Các câu hỏi đã chốt

| Câu hỏi | Quyết định |
|---|---|
| Học vượt có cần GPA hoặc giới hạn số môn? | Không (R23). |
| Ai quản lý danh sách phòng? | Dữ liệu của trường, ngoài phạm vi; dự án chỉ nạp sẵn để gán cho lớp (3.7). |
| Ca học của môn thực hành? | Ca 5 tiết (R22). |
| Sức chứa và tỉ lệ giữ lại mặc định? | Ngoài phạm vi; Admin nhập khi tạo lớp (R9). |
| Định mức giảng dạy? | Ngoài phạm vi; chỉ hiển thị tiết/tuần để tham khảo (3.4.4). |
| Ưu tiên người đã dạy môn? | Không (R15). |

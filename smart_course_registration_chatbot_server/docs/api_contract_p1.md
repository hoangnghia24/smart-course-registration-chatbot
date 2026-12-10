# Bàn giao contract BE P1

Yêu cầu ngày 10/12/2026, baseline đề xuất `cdb3b2cd96b56a018778636f01ebca0bc52b9b4e`.
Triển khai trên `develop` tại `cb588a7`, giữ các thay đổi F10 đã có sau baseline.

Phạm vi đã xác nhận: API01, API03, API04. Chỉ sửa BE, test BE và Generated Serverpod Client do BE sinh ra; không sửa Flutter. P2/P3 chỉ được rà soát ở cuối tài liệu.

## API01 — Danh mục giảng viên

```dart
Future<LecturerPageDto> lecturer.getLecturersPage(
  String? query, int page, int pageSize,
)
```

- Chỉ tài khoản Admin đang hoạt động được gọi.
- `page` bắt đầu từ **1**; `pageSize` từ **1–100**.
- `query` null/rỗng/khoảng trắng: không lọc. Tìm chuỗi con không phân biệt hoa/thường theo mã, tên hoặc email. `%`, `_`, `\` là ký tự tìm kiếm thông thường, không phải wildcard. Không tự bỏ dấu tiếng Việt.
- Tìm kiếm, đếm và phân trang tại PostgreSQL; thứ tự `lecturerCode`, sau đó `lecturerId`.
- Chỉ trả hồ sơ gắn với tài khoản có vai trò `lecturer`; có trả giảng viên ngừng hoạt động để FE biết trạng thái, nhưng không được phân công họ.

`LecturerPageDto`:

| Field | Kiểu | Ý nghĩa |
| --- | --- | --- |
| items | List<LecturerDto> | Rỗng khi không khớp hoặc quá trang cuối |
| page, pageSize | int | Tham số phân trang được chấp nhận |
| totalItems | int | Tổng số giảng viên khớp bộ lọc |
| hasMore | bool | Còn trang sau |

`LecturerDto` (tất cả non-null):

| Field | Kiểu | Ý nghĩa |
| --- | --- | --- |
| lecturerId | int | ID `app_lecturer`, dùng nguyên giá trị trong `CourseSectionInput.lecturerId`; không phải AuthUser/UserAccount ID |
| lecturerCode | String | Mã giảng viên |
| fullName | String | Tên tài khoản; dùng email nếu dữ liệu tên là null |
| email | String | Email nhà trường |
| isActive | bool | Hồ sơ `teachingStatus=active` **và** tài khoản `status=active` |

API tạo/sửa lớp kiểm tra lại hồ sơ, vai trò và trạng thái tài khoản. Tái sử dụng lỗi `LECTURER_NOT_AVAILABLE` cho giảng viên không tồn tại, ngừng hoạt động hoặc tài khoản không hợp lệ. Việc thay đổi trạng thái giảng viên không tự xóa liên kết khỏi lớp cũ.

Lỗi danh mục: `INVALID_PAGINATION`, `FORBIDDEN`, `ACCOUNT_INACTIVE`, `ACCOUNT_NOT_PROVISIONED`. `requireLogin=true` giữ cơ chế từ chối chưa xác thực của Serverpod; lớp AccountGuard dùng `AUTH_REQUIRED` khi gọi trực tiếp mà không có danh tính.

## API03 — Thành phần điểm

Giữ RPC `academic.getMyProgress()` và kiểu trả về `AcademicProgressDto?`. Chỉ Student xem dữ liệu của chính tài khoản trong session; không thêm tham số `studentId`.

Thêm năm field nullable vào `AcademicCourseProgressDto`:

| Field | Kiểu | Ý nghĩa |
| --- | --- | --- |
| processScore | double? | Điểm quá trình của lần học được chọn |
| finalExamScore | double? | Điểm cuối kỳ của cùng lần học |
| totalScore | double? | `Enrollment.score` do giảng viên nhập, không tính lại |
| gradeStatus | String? | `FINALIZED` hoặc `PUBLISHED` của lần học được chọn |
| submittedAt | DateTime? | Thời điểm nộp/cập nhật điểm lưu trên lần học đó, UTC |

Điều kiện được xem:

- `FINALIZED` có `submittedAt`: hiển thị ngay sau khi upload Excel thành công, không cần Admin duyệt.
- `PUBLISHED`: dùng điều kiện chính thức hiện hành (`publishedAt != null`, `resultStatus` là `PASSED`/`FAILED`). Dữ liệu cũ có thể không có `submittedAt`.
- Bỏ các enrollment đã hủy và enrollment thuộc lớp bị hủy. `DRAFT`, `NOT_ENTERED`, bản ghi FINALIZED chưa nộp hoặc PUBLISHED chưa đủ điều kiện không được trả điểm.

**Quy tắc nhiều lần học cập nhật ngày 11/12/2026:** `attempts` giữ tất cả lần học có điểm được phép xem, mỗi lần gắn với học kỳ thực tế. Sắp xếp theo `AcademicTerm.startAt` mới nhất; trong cùng học kỳ chọn lần nộp mới nhất bằng `submittedAt`, nếu thiếu thì `publishedAt`, rồi `registeredAt`; cuối cùng dùng enrollment ID. Năm field điểm của môn và `score` lấy cùng bản ghi đầu tiên. Không bù thành phần null bằng điểm của lần học khác. `submittedAt` trả đúng giá trị đã lưu, không thay bằng thời điểm fallback.

Điểm **0** là giá trị hợp lệ. Không có bản ghi đủ điều kiện thì cả năm field null. Serverpod có thể bỏ field null khỏi JSON; Generated Client giải mã field thiếu thành null.

`AcademicCourseProgressDto.attempts` là `List<AcademicCourseAttemptDto>?` mới, luôn được BE mới trả về (có thể rỗng). Mỗi mục có `enrollmentId`, `sectionId`, `sectionCode`, `termId`, `academicYear`, `termName`, `termStartAt`, `processScore?`, `finalExamScore?`, `totalScore?`, `gradeStatus`, `resultStatus`, `submittedAt?`. `resultStatus` là `PENDING` cho FINALIZED, chỉ là `PASSED`/`FAILED` khi đã công bố chính thức. Kỳ mới chưa có điểm không xóa điểm kỳ cũ. Điểm nháp và lượt học đã hủy không xuất hiện trong `attempts`.

`score` và `scoreStatus` của môn hiện lấy lần học có điểm được phép xem mới nhất (`AVAILABLE` khi có điểm), nên có thể hiển thị FINALIZED. GPA vẫn dùng điểm **PUBLISHED cao nhất** của mỗi môn theo chính sách cũ; tín chỉ và trạng thái đạt/chưa đạt chỉ tính từ kết quả chính thức, không thay đổi theo FINALIZED. FE cần đọc `attempts` để trình bày từng kỳ; mã Flutter hiện tại chỉ đọc `score` của môn và chưa có màn hình lịch sử theo học kỳ thực tế.

Phân quyền/lỗi giữ nguyên: `FORBIDDEN`, `ACCOUNT_INACTIVE`, `ACCOUNT_NOT_PROVISIONED`, cơ chế chưa xác thực của Serverpod. RPC vẫn trả null khi chưa có hồ sơ sinh viên/phiên bản CTĐT như trước.

## API04 — Rule Engine F27

```dart
Future<RegistrationAdvisoryDto> student.getRegistrationAdvisory(int termId)
```

Response: `RegistrationAdvisoryDto { int termId; List<RegistrationRecommendationDto> items; }`.

Chỉ Student đang học gọi cho chính mình. Dữ liệu giới hạn trong CTĐT đã công bố và chuyên ngành được phép theo service tiến độ hiện hành. Trả cả môn chưa có lớp, môn bị chặn, môn đã đạt/đang học. CTĐT không có học phần hợp lệ trả `items=[]`.

Giữ các field cũ của `RegistrationRecommendationDto`: `courseId`, `courseCode`, `courseName`, `credits`, `curriculumSemester`, `isRequired`, `reasonCode`, `reason`, `sections`. Thêm các field nullable để client cũ vẫn giải mã được:

| Field | Kiểu | Ý nghĩa |
| --- | --- | --- |
| eligible | bool? | true/false/null tương ứng ELIGIBLE/INELIGIBLE/UNKNOWN |
| eligibilityStatus | String? | Kết luận cấp môn, tổng hợp từ các lớp mở của môn trong học kỳ |
| isPriority | bool? | true cho môn bắt buộc chưa đạt/chưa học; độc lập điều kiện đăng ký |
| priorityRank | int? | Thứ tự từ 1 trong **nhóm ưu tiên của response hiện tại**; null với môn không thuộc nhóm ưu tiên |
| checks | List<RegistrationConditionDto>? | Bộ kiểm tra của một lớp đại diện, không ghép kết quả giữa nhiều lớp |
| evidence | List<RegistrationEvidenceDto>? | Dữ kiện BE thực sự dùng: bắt buộc/tự chọn, trạng thái học tập, tín chỉ khi xét từng lớp |
| sectionChecks | List<RegistrationSectionCheckDto>? | Kết quả riêng của từng lớp mở đã kiểm tra |

Các response BE mới luôn có `eligible` (trừ UNKNOWN), `eligibilityStatus`, `isPriority`, `checks`, `evidence`, `sectionChecks`. Nullable còn cho phép đọc JSON từ BE cũ; không mặc định field thiếu thành false.

`RegistrationSectionCheckDto { int sectionId; String eligibilityStatus; RegistrationEligibilityDto result; }` tái sử dụng kết quả F14: `eligible`, `registeredCredits`, `requestedCredits`, `projectedCredits`, `maxAllowedCredits`, `checks`. Mỗi `RegistrationConditionDto` giữ nguyên `code`, `title`, `status`, `isBlocking`, `message`, `errorCode?`.

`RegistrationEvidenceDto { String code; String value; int? sectionId; }`:

- `CURRICULUM_REQUIREMENT`: `REQUIRED`/`ELECTIVE`.
- `ACADEMIC_STATUS`: trạng thái tiến độ mà quy tắc ưu tiên đã dùng.
- `CREDIT_LIMIT`: chuỗi `registeredCredits + requestedCredits / maxAllowedCredits` cho `sectionId`; các số có kiểu double chính thức nằm trong `sectionChecks.result`. Chuỗi này trình bày phép đối chiếu tổng tín chỉ với giới hạn, không phải biểu thức để FE tự tính.

Quy tắc kết luận:

1. Có ít nhất một lớp vượt qua toàn bộ Rule Engine: `ELIGIBLE`, `eligible=true`.
2. Chưa có lớp đạt, nhưng có lớp chưa đủ dữ liệu: `UNKNOWN`, `eligible=null`.
3. Các lớp đều có điều kiện bị chặn rõ ràng, hoặc không có lớp mở: `INELIGIBLE`, `eligible=false`.

Thiếu lịch (`SECTION_INCOMPLETE`) hoặc cấu hình đợt học (`TERM_PHASE_NOT_CONFIGURED`) tạo UNKNOWN nếu không có lỗi chặn đã biết ở lớp đó. `sectionChecks.result.eligible` vẫn là false trong trường hợp này: RPC đăng ký luôn chặn khi chưa thể kiểm tra đầy đủ.

`checks` lấy nguyên bộ kiểm tra của lớp ELIGIBLE đầu tiên; nếu không có thì lớp UNKNOWN đầu tiên; cuối cùng là lớp đầu tiên theo `sectionCode`. Không có lớp mở trả check `SECTION_STATUS/FAILED`, `errorCode=NO_OPEN_SECTIONS`. `sections` chỉ chứa các lớp **thực sự đủ điều kiện**; lý do chặn từng lớp nằm trong `sectionChecks`.

Ưu tiên giữ thứ tự F24: `RETAKE_REQUIRED`, môn bắt buộc khác, môn tự chọn; sau đó học kỳ CTĐT và mã môn. `RETAKE_REQUIRED` chỉ dành cho môn bắt buộc chưa đạt; `ELECTIVE_RETAKE_OPTION` không biến thành bắt buộc và không có priorityRank. `reasonCode` giữ mã lý do học tập/ưu tiên hiện hành; mã chặn nằm trong `checks.errorCode`. `reason` bổ sung thông báo chặn của lớp đại diện.

Eligibility này xét đăng ký **REGULAR**, như F24 hiện hành. Môn đã đạt bị chặn REGULAR; muốn học cải thiện tiếp tục dùng `checkRegistrationEligibility(sectionId, enrollmentType: 'IMPROVEMENT')` đã có. Không bổ sung thao tác mới.

F27 cho phép đọc học kỳ đã đóng đăng ký và trả check `REGISTRATION_CLOSED`. F24 vẫn giữ lỗi này ở cấp RPC, vẫn chỉ trả các môn có ít nhất một lớp đủ điều kiện, cùng cách sắp xếp/lý do cũ; chỉ bổ sung metadata nullable. Cả hai dùng cùng `_evaluate` với thao tác đăng ký. Khi đăng ký, BE vẫn kiểm tra lại dưới khóa; advisory không giữ chỗ và không ghi enrollment. Không gọi LLM.

Lỗi RPC: lỗi xác thực/phân quyền ở trên, `STUDENT_NOT_FOUND`, `STUDENT_INACTIVE`, `TERM_NOT_FOUND`, `CURRICULUM_NOT_PUBLISHED`. Những lỗi điều kiện đăng ký (tiên quyết, trùng lịch, quá tín chỉ, hết chỗ...) nằm trong checks; F27 không nuốt lỗi dữ liệu bất thường.

## Generated Client, migration và kiểm thử

- Serverpod/package giữ nguyên **3.4.13**, không nâng dependency.
- Sinh client/server/test caller bằng `serverpod generate` trong thư mục server.
- Không đổi model có `table`, không có migration mới. Môi trường test mới vẫn cần áp các migration đã có; `withServerpod` tự thực hiện.
- Database test riêng theo `config/test.yaml`, cổng **9090**, tên `smart_course_registration_chatbot_test`. Truyền mật khẩu bằng `SERVERPOD_DATABASE_PASSWORD`; không dùng DB development/production.

```powershell
# Chạy tại smart_course_registration_chatbot_server.
serverpod generate
dart analyze
dart test --concurrency=1 --reporter=expanded
```

Các kiểm thử P1 nằm trong `test/integration/course_section_endpoint_test.dart` và `test/integration/student_registration_test.dart`. Tái sử dụng fixture và RPC caller của Serverpod, chạy trên PostgreSQL thật; kiểm tra cả upload Excel → FINALIZED → tiến độ, quyền xem điểm, điểm 0, nhiều lần học, tiên quyết, học lại bắt buộc/tự chọn, dữ liệu thiếu, nhiều lớp, đăng ký lại sau thay đổi sĩ số và tính tương thích F24.

Response mẫu tại [api_contract_p1_examples](api_contract_p1_examples/) được ghi từ kết quả RPC qua harness tích hợp Serverpod và DB test thật, bằng tài khoản/dữ liệu fixture. Đây không phải dữ liệu production hoặc bản ghi HTTP ngoài môi trường test. Tái tạo:

```powershell
$env:P1_EXAMPLE_DIR = 'docs/api_contract_p1_examples'
dart test test/integration/course_section_endpoint_test.dart test/integration/student_registration_test.dart --concurrency=1 --reporter=expanded
Remove-Item Env:P1_EXAMPLE_DIR
```

Postman CLI trên máy là 1.76.0, chưa đăng nhập và không có lệnh `status`. Không tra Context Graph/workspace bên ngoài, không tạo workspace hay thay contract đã tích hợp. Nguồn kiểm chứng ở đây là code/Generated Client cùng kiểm thử runtime BE trong repository.

Kết quả ngày 11/12/2026 (giờ Việt Nam):

- `dart test --concurrency=1`: **142/142 passed**, exit 0; gồm các suite đăng ký, F10, chatbot, học vụ, phân quyền và cạnh tranh giao dịch hiện có.
- `dart analyze` server: không có error/warning; còn một lint `info` có sẵn `prefer_function_declarations_over_variables` ở `test/services/grade_window_status_test.dart:90`, không sửa ngoài phạm vi.
- `dart analyze` Generated Client: **No issues found**.
- `git diff --check`: đạt. Thư mục Flutter không thay đổi.
- Không triển khai production hoặc kiểm thử qua HTTP với tài khoản production. Response mẫu được ghi từ RPC test như mô tả ở trên.

Sau điều chỉnh lịch sử học lại ngày 11/12/2026, kiểm thử mới dùng hai học kỳ thực tế: kỳ 1 trượt 3 điểm, kỳ 2 học lại 7 điểm. Kiểm tra danh sách `attempts` giữ cả hai kết quả, khi kỳ 2 chưa có điểm thì kỳ 1 vẫn hiện, khi điểm kỳ 2 `FINALIZED` thì `score` là 7 nhưng GPA vẫn là 3, sau khi PUBLISHED GPA là 7. Kiểm tra cả sửa điểm kỳ cũ muộn, hủy enrollment kỳ mới và quyền sinh viên khác.

## Phương án P2/P3 — chưa triển khai

| Hạng mục | Hiện trạng đã đọc | Phương án cần duyệt |
| --- | --- | --- |
| API02 Admin Student List | `getRegisteredStudents` chỉ cho giảng viên phụ trách; `enrolledRoster` chỉ lấy ENROLLED, cùng quy tắc đếm sĩ số | Mở quyền Admin trên RPC cũ, giữ ràng buộc Lecturer, từ chối Student. Cần chốt danh sách chỉ sinh viên đang đăng ký hay cả COMPLETED/CANCELLED và phạm vi quản trị |
| API05 môn dùng chung F37 | CTĐT đã có isRequired, nhóm, membership/chuyên ngành; chưa có tiêu chí chính thức “dùng chung giữa các CTĐT” | Chốt có cần bộ lọc riêng không. Nếu cần, xác định tiêu chí và cấp lưu Course/CurriculumItem trước; không suy từ tên, mã hoặc nhóm đại cương |
| API06 nguồn chatbot | RagService có record nội bộ nhưng trả context String; cache/retry đang lưu câu trả lời dạng chuỗi | Trả gói answer + nguồn thực tế đã dùng, bảo toàn trong cache/retry cùng clientRequestId. Chốt metadata duyệt/hiệu lực và cách xác minh mức hỗ trợ SUPPORTED/PARTIAL; chỉ lấy nguồn được truy xuất là chưa đủ để khẳng định toàn bộ câu trả lời được hỗ trợ |
| API07 an toàn F10 | Đã có transaction, khóa dòng học kỳ, bảo vệ môn đã có lớp; chưa có optimistic version/idempotency cho ghi học kỳ | Một revision cho học kỳ và danh sách môn; mọi RPC ghi cùng tăng revision, nhận expectedVersion. clientRequestId kèm hash payload và kết quả ghi cùng transaction. Cần chốt cách client cũ không gửi version hoạt động; giữ ghi không điều kiện sẽ không bảo vệ hoàn toàn trước ghi đè. Cần migration và kiểm thử retry/concurrency riêng |

Không thay đổi API02/05/06/07, không thêm màn hình hoặc tính năng đã loại khỏi phạm vi.

# Task 11.4 — Study Roadmap V1.1, bổ sung Database

Bàn giao ngày **14/12/2026**, giờ Việt Nam. Đã bổ sung schema, cập nhật API,
generate Serverpod 3.4.13, chạy test và **áp vào DB development** theo yêu cầu.
Không sửa Flutter, không nâng dependency, chưa commit.

## Kết quả

```dart
final StudyRoadmapResponse? roadmap =
    await client.student.getMyStudyRoadmap();
```

- Chỉ Student đang hoạt động được gọi; sinh viên được lấy từ session, không có
  tham số studentId/versionId. Thiếu hồ sơ trả `STUDENT_NOT_FOUND`.
- `Student.curriculumVersionId = null` trả **null qua RPC thật**. ID tham chiếu
  hỏng vẫn là lỗi dữ liệu, không được coi là “chưa phân công”.
- Có chương trình nhưng chưa có học kỳ → `semesters: []`. Có học kỳ trống →
  giữ học kỳ với danh sách rỗng. Có ô tự chọn được ghi rõ nhưng chưa có rổ môn
  → giữ tên và định mức của ô, `groupId/groupCode = null`, `courses: []`.
- Dữ liệu chưa có nguồn chính thức trả `null`/`[]` theo contract. Không tạo số
  tiết bằng cách nhân tín chỉ, không tự suy luận loại quan hệ.
- `requireLogin` và `AccountGuard` hiện có xử lý quyền/phiên đăng nhập.
- Mỗi hồ sơ có tối đa một phiên bản chương trình; unique `userAccountId` và
  một FK phiên bản loại bỏ trạng thái nhiều chương trình hiện hành mơ hồ.
  Không thêm bảng phân công nhiều chương trình, không tự chọn bản mới nhất.

6 DTO giữ đúng tên: `StudyRoadmapResponse`, `StudyRoadmapProgram`,
`StudyRoadmapSemester`, `StudyRoadmapElectiveGroup`, `StudyRoadmapCourse`,
`StudyRoadmapCourseReference`.

Nullable field được Generated Client khôi phục thành null. Serializer chuẩn
Serverpod 3.4.13 có thể bỏ key null trên JSON wire; không sửa tay generated.

## Schema và ánh xạ DTO

Migration mới: **`20261213190551913-study-roadmap-v11`**.

| Thay đổi DB | Ánh xạ / mục đích |
| --- | --- |
| `app_student.curriculumVersionId` cho phép NULL | Trạng thái chưa phân công; giữ FK và unique tài khoản hiện có |
| `app_curriculum.majorName` nullable | `program.majorName`, độc lập tên chương trình/hệ đào tạo |
| `app_curriculum_item.theoryPeriods/practicePeriods` nullable | Số tiết LT/TH chính thức; không dùng các cột tín chỉ để thay thế |
| Bảng `app_curriculum_semester` | Phiên bản + `semesterNumber` unique, `semesterCode/semesterTitle` nullable; giữ được học kỳ chưa có môn |
| `app_curriculum_plan_slot.slotType/courseId` nullable | Phân biệt COURSE/ELECTIVE và liên kết chính xác học phần của dòng kế hoạch |
| Bảng `app_curriculum_course_relation` | Quan hệ đã xác minh theo phiên bản: `courseId`, `relatedCourseId`, `relationType`, `displayOrder`, `sourcePage` |
| Unique quan hệ gồm cả `relationType` | Cùng một cặp môn có thể có các loại quan hệ độc lập, không bị index cũ chặn |

| Field DTO còn lại | Nguồn |
| --- | --- |
| `program.curriculumId/Code/Name`, `majorCode` | `app_curriculum.id/code/name/majorCode` |
| `curriculumVersionId/Code`, `effectiveYear` | Phiên bản được gán, không lấy phiên bản mới nhất |
| `facultyName` | `curriculum.facultyId → app_faculty.name` |
| `specializationName` | `student.specializationId → app_specialization.name`, kiểm tra cùng phiên bản |
| `totalCredits` | `app_curriculum_version.totalCreditsRequired`, không cộng các môn |
| `semesters` | Bảng học kỳ, cộng các học kỳ có item được xếp lịch/slot thực tế để tương thích dữ liệu cũ |
| `semesterCode/Title` | Metadata bảng học kỳ; title thiếu dùng nhãn hiển thị “Học kỳ N”, code thiếu giữ null |
| `requiredCourses` | Item `isRequired=true AND isScheduled=true` |
| `electiveGroups` | Nhóm từ kế hoạch hoặc từ item tự chọn đã xếp lịch; không tạo học kỳ từ item ước lượng `isScheduled=false` |
| `groupId/Code/Name` | `app_curriculum_group.id/groupCode/groupName` |
| `requiredCredits/minCourses/selectionNote/displayOrder` | Cột tương ứng của nhóm; displayOrder lấy `groupOrder` |
| `courses` trong nhóm | Item tự chọn thuộc nhóm/nhóm con, có xét membership bổ sung và chuyên ngành |
| Ô tự chọn chưa liên kết nhóm | `slotType=ELECTIVE`: lấy `label`, `credits`, `slotOrder` thật; không dựng rổ môn giả |
| `courseId/Code/Name` | `app_course.id/code`; tên ưu tiên `CurriculumItem.courseName`, thiếu mới dùng `Course.name` |
| `credits` | Snapshot `CurriculumItem.credits`, thiếu dùng `Course.credits` như API cũ |
| `course.displayOrder` | `CurriculumItem.itemOrder` |
| Ba danh sách quan hệ | Chỉ đọc `app_curriculum_course_relation` với đúng phiên bản và nhãn PREREQUISITE / PRIOR / EQUIVALENT |
| Field CourseReference | `relatedCourseId → app_course.id/code/name` |

Học kỳ sắp tăng dần; môn theo itemOrder, nhóm theo thứ tự đã lưu; giá trị thứ
tự null nằm cuối. Quan hệ dùng displayOrder, mã môn là tiêu chí phụ. Không tự
đảo chiều quan hệ tương đương. Nhóm có mặt ở nhiều học kỳ giữ nguyên định mức
của nhóm; FE không cộng lặp định mức đó để tính tổng toàn khóa.

## Dữ liệu chính thức đã bổ sung

Đã đối chiếu 7 PDF tại `F:/TLCN/CTDT`, gồm `k23-cntt.pdf`, `k23-attt.pdf`,
`k23-KTDL.pdf`, `k26-cntt.pdf`, `k26-attt.pdf`, `k26-ktdl.pdf`,
`k26-cntt-JP.pdf`. Script kiểm tra SHA-256 với `sourceSha256` trong catalog
trước khi trích xuất, chỉ lấy quan hệ có nhãn loại rõ ràng trong ô dữ liệu.
Các dòng tiếp nối của một ô nhiều dòng được ghép theo cột, không đoán mã môn.

| Dữ liệu nhập vào development | Số lượng / nguồn |
| --- | --- |
| Tên ngành | 4; CNTT-JP có tên ngành “Công nghệ thông tin”, tách khỏi tên hệ đào tạo |
| Học kỳ | 56, từ các học kỳ có dữ liệu lịch/kế hoạch đã tồn tại |
| Dòng kế hoạch có slotType và liên kết courseId khi là COURSE | 400, dựa vào `courseCode` trong catalog đã trích từ PDF; không ghép theo tên |
| Quan hệ đã xác minh | 24 PRIOR: CNTT 2023 = 5, KTDL 2023 = 5, CNTT 2026 = 7, CNTT-JP 2026 = 7 |
| Quan hệ cũ dùng cho F17 | Giữ nguyên toàn bộ 321 dòng, không chuyển loại hay thay điều kiện đăng ký |

Các bảng PDF hiện ghi LT/TH theo **tín chỉ**, chưa cung cấp số tiết cụ thể cho
từng môn: cột số tiết mới vẫn null. Quan hệ không có nhãn loại rõ, mã tham
chiếu không xác minh được và tương đương MOOC theo tỷ lệ không được tự chuyển
thành quan hệ toàn phần giữa hai Course. Chưa có PREREQUISITE/EQUIVALENT đủ
rõ trong phần nguồn đã xác minh để nhập; các danh sách này hiện rỗng. Schema
và API đã hỗ trợ đủ cả ba loại khi có dữ liệu chính thức bổ sung.

`data/curricula.json` chỉ thêm `majorName` và `roadmapRelations`. Đã kiểm tra
so sánh sâu với bản HEAD: **mọi field có từ trước giữ nguyên**, gồm tín chỉ,
nhóm, môn, kế hoạch và prerequisites cũ. Seed cho DB mới lưu các metadata
mới; DB đã có dữ liệu dùng script backfill riêng, không chạy lại seed demo.

## Bảo toàn F17 và các chức năng hiện có

- F17 vẫn dùng `app_prerequisite` và quy tắc đăng ký hiện tại. Bảng quan hệ
  lộ trình tách riêng để việc phân loại lại từ nguồn không thay đổi F17.
- `StudentRegistrationService` chỉ thêm kiểm tra null trước khi đọc phiên
  bản. Sinh viên chưa được gán bị từ chối đăng ký với lỗi nghiệp vụ hiện có
  `COURSE_NOT_IN_CURRICULUM`; không có Null/TypeError hoặc CTĐT được đoán.
- Những nơi đọc phiên bản khác được sửa null-safety tối thiểu. API admin
  xem phân công cũ trả `CURRICULUM_NOT_ASSIGNED` cho trạng thái mới; admin
  vẫn có thể gán phiên bản qua chức năng đổi phiên bản hiện có.
- Sao chép phiên bản giữ học kỳ, số tiết, liên kết kế hoạch và quan hệ mới.
  Lưu draft giữ số tiết của các môn còn tồn tại.
- RPC lộ trình không ghi DB, không tạo Enrollment, không gọi
  AutoAssignmentService, không có scheduler/cron/đăng ký tự động mới.
- Không thay mật khẩu hoặc role tài khoản development.

## Migration, backfill và triển khai

Đã thử trên DB riêng trước, sau đó áp thành công vào development. Bản sao lưu
trước thay đổi: `F:/TLCN/db_backups/before_study_roadmap_v11_20261214.dump`.
Không đưa bản sao DB, `.env` hoặc mật khẩu vào gói file bàn giao.

Development trước đó thiếu migration F10 có sẵn
`20261209135226405-academic-term-courses`. Đã áp migration này trước migration
mới: tạo bảng `app_academic_term_course` và điền 164 liên kết từ lớp học đã
tồn tại theo SQL có sẵn trong repo. Không sửa nội dung migration F10.

Đối với DB đã có dữ liệu, sau khi áp migration bằng quy trình Serverpod hiện
có, chạy tại thư mục server:

```powershell
# Với cấu hình Docker local của repo:
Get-Content scripts/backfill_study_roadmap.sql -Raw |
  docker compose exec -T postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1'
```

Backfill nằm trong transaction. Dòng kế hoạch phải khớp phiên bản, file
nguồn, thứ tự, học kỳ, tên và tín chỉ; nếu không khớp thì báo lỗi và rollback.
Chỉ điền metadata chưa có, không ghi đè các field mới đã được sửa. Chạy lại
không sinh thêm bản ghi trùng. Không tự chạy AppSeed trên DB thật cho task này.

Khi dựng lại catalog từ PDF, chạy thêm bước enrichment sau script cũ:

```powershell
python scripts/build_curricula_catalog.py F:/TLCN/CTDT
python scripts/build_study_roadmap_data.py F:/TLCN/CTDT
```

Script thứ hai tạo các field nguồn mới và `backfill_study_roadmap.sql` từ
template. Không sinh hoặc sửa điều kiện tiên quyết F17. Không cần Python hay
PDF để chạy server; catalog và SQL đã được đưa vào gói bàn giao.

## Kết quả kiểm thử

Môi trường: Dart 3.13.5, Serverpod 3.4.13, PostgreSQL 16. Các fixture/test seed
chạy trong DB test cô lập, không chèn dữ liệu mẫu vào development.

| Kiểm tra | Kết quả |
| --- | --- |
| `serverpod generate`, `serverpod create-migration --tag study-roadmap-v11` | Thành công; client/server/test caller được generate, không sửa tay |
| `dart analyze` BE | Không error/warning; còn 1 lint info cũ ở `grade_window_status_test.dart:90` |
| `dart analyze` Client | No issues found |
| `dart compile kernel bin/main.dart` | Thành công |
| Test roadmap | **28/28 passed** |
| Roadmap + student registration | **61/61 passed**, gồm hai test bảo vệ F17 mới |
| Toàn bộ BE: `dart test --concurrency=1 --reporter=expanded` | **176 passed, 1 failed**: test Dashboard cũ bên dưới |
| HTTP Generated Client trên bản sao và development | **10/10** tổ hợp phiên bản/chuyên ngành, bao phủ 7 phiên bản |
| So sánh HTTP eligibility trước/sau nhập metadata | **30/30 response giống nhau**; kết quả development cũng khớp |
| Fingerprint dữ liệu nghiệp vụ trước/sau migration + backfill | Tất cả bảng/field cũ giữ nguyên; chỉ loại các field mới và bảng F10 vừa bổ sung khỏi phép so sánh |
| API read-only | Gọi lặp không đổi bất kỳ bảng `app_*`, không thêm Enrollment |
| Backfill chạy lần hai | UPDATE 0, INSERT 0; không trùng bản ghi |
| Kế hoạch sai dữ liệu trên DB test | Backfill bị từ chối và rollback cả metadata đã update trước đó |
| DB mới hoàn toàn + seed + F01 password login + HTTP roadmap | Đạt; 56 học kỳ, 24 quan hệ đúng nguồn, trả đúng CTĐT của tài khoản test |
| `git diff --check` | Đạt |

Test mới kiểm tra null qua RPC thật, học kỳ trống lưu độc lập, mã/tên học kỳ,
LT/TH có dữ liệu hoặc null, tên ngành riêng, nhóm tự chọn rỗng/nhiều môn/định
mức, ô tự chọn chưa có nhóm, thứ tự, chuyên ngành/membership, sao chép phiên
bản, cùng cặp môn có ba loại quan hệ, không lấy quan hệ của F17/phiên bản khác,
quyền và cô lập sinh viên, lỗi dữ liệu, không ghi DB.

Lỗi toàn bộ suite vẫn là lỗi đã có ở
`test/integration/dashboard_api_test.dart`, tại
`admin_dashboard_endpoint.dart:21`: `SET TRANSACTION ISOLATION LEVEL must be
called before any query` (25001). Không sửa Dashboard ngoài phạm vi task.
Toàn bộ test đăng ký/F17 đạt.

HTTP development dùng session test cấp bởi Serverpod và thu hồi sau từng
lượt, không sửa thông tin tài khoản. Đăng nhập bằng mật khẩu được kiểm thử
riêng trên tài khoản seed trong DB test mới; chưa xác nhận mật khẩu đang dùng
của từng tài khoản development.

## Danh sách file

Gói ZIP gồm toàn bộ thay đổi Task 11.4 từ commit nền `d31557d`, bao gồm phần
RPC/DTO của lượt trước và phần DB bổ sung lần này. Chưa tạo commit mới.
Danh sách đầy đủ được ghi bên dưới, đường dẫn tính từ repository root.

Tổng cộng: **58 file**.

```text
smart_course_registration_chatbot_client/lib/src/protocol/client.dart
smart_course_registration_chatbot_client/lib/src/protocol/protocol.dart
smart_course_registration_chatbot_client/lib/src/protocol/study_roadmap_course_reference.dart
smart_course_registration_chatbot_client/lib/src/protocol/study_roadmap_course.dart
smart_course_registration_chatbot_client/lib/src/protocol/study_roadmap_elective_group.dart
smart_course_registration_chatbot_client/lib/src/protocol/study_roadmap_program.dart
smart_course_registration_chatbot_client/lib/src/protocol/study_roadmap_response.dart
smart_course_registration_chatbot_client/lib/src/protocol/study_roadmap_semester.dart
smart_course_registration_chatbot_server/data/curricula.json
smart_course_registration_chatbot_server/docs/task_11_4_study_roadmap.md
smart_course_registration_chatbot_server/lib/src/endpoints/chatbot_endpoint.dart
smart_course_registration_chatbot_server/lib/src/endpoints/student_endpoint.dart
smart_course_registration_chatbot_server/lib/src/generated/curriculum_course_relation.dart
smart_course_registration_chatbot_server/lib/src/generated/curriculum_item.dart
smart_course_registration_chatbot_server/lib/src/generated/curriculum_plan_slot.dart
smart_course_registration_chatbot_server/lib/src/generated/curriculum_semester.dart
smart_course_registration_chatbot_server/lib/src/generated/curriculum.dart
smart_course_registration_chatbot_server/lib/src/generated/endpoints.dart
smart_course_registration_chatbot_server/lib/src/generated/protocol.dart
smart_course_registration_chatbot_server/lib/src/generated/protocol.yaml
smart_course_registration_chatbot_server/lib/src/generated/student.dart
smart_course_registration_chatbot_server/lib/src/generated/study_roadmap_course_reference.dart
smart_course_registration_chatbot_server/lib/src/generated/study_roadmap_course.dart
smart_course_registration_chatbot_server/lib/src/generated/study_roadmap_elective_group.dart
smart_course_registration_chatbot_server/lib/src/generated/study_roadmap_program.dart
smart_course_registration_chatbot_server/lib/src/generated/study_roadmap_response.dart
smart_course_registration_chatbot_server/lib/src/generated/study_roadmap_semester.dart
smart_course_registration_chatbot_server/lib/src/models/curriculum_course_relation.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/curriculum_item.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/curriculum_plan_slot.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/curriculum_semester.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/curriculum.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/student.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/study_roadmap_course_reference.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/study_roadmap_course.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/study_roadmap_elective_group.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/study_roadmap_program.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/study_roadmap_response.spy.yaml
smart_course_registration_chatbot_server/lib/src/models/study_roadmap_semester.spy.yaml
smart_course_registration_chatbot_server/lib/src/services/academic_advisory_service.dart
smart_course_registration_chatbot_server/lib/src/services/academic_progress_service.dart
smart_course_registration_chatbot_server/lib/src/services/curriculum/curriculum_admin_service.dart
smart_course_registration_chatbot_server/lib/src/services/curriculum/curriculum_read_service.dart
smart_course_registration_chatbot_server/lib/src/services/curriculum/study_roadmap_service.dart
smart_course_registration_chatbot_server/lib/src/services/seed/app_seed.dart
smart_course_registration_chatbot_server/lib/src/services/student_registration_service.dart
smart_course_registration_chatbot_server/migrations/20261213190551913-study-roadmap-v11/definition_project.json
smart_course_registration_chatbot_server/migrations/20261213190551913-study-roadmap-v11/definition.json
smart_course_registration_chatbot_server/migrations/20261213190551913-study-roadmap-v11/definition.sql
smart_course_registration_chatbot_server/migrations/20261213190551913-study-roadmap-v11/migration.json
smart_course_registration_chatbot_server/migrations/20261213190551913-study-roadmap-v11/migration.sql
smart_course_registration_chatbot_server/migrations/migration_registry.txt
smart_course_registration_chatbot_server/scripts/backfill_study_roadmap.sql
smart_course_registration_chatbot_server/scripts/build_study_roadmap_data.py
smart_course_registration_chatbot_server/scripts/study_roadmap_backfill.template.sql
smart_course_registration_chatbot_server/test/integration/student_registration_test.dart
smart_course_registration_chatbot_server/test/integration/study_roadmap_test.dart
smart_course_registration_chatbot_server/test/integration/test_tools/serverpod_test_tools.dart
```

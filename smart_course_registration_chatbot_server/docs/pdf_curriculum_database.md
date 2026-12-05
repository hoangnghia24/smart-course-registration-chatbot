# Cơ sở dữ liệu chương trình đào tạo – Khoa Công nghệ Thông tin (K23–K26)

Dữ liệu chương trình đào tạo được lấy từ 7 file PDF chính thức. Cấu trúc bảng
mô phỏng đúng cách PDF trình bày: khối kiến thức → nhóm/rổ tự chọn → học phần,
chuyên ngành, kế hoạch giảng dạy theo học kỳ/đợt, và điều kiện học trước.

## Phạm vi

| Ngành (`app_curriculum.code`) | Hệ | Mã ngành | Phiên bản | Khóa áp dụng | Chuyên ngành (từ HK5, năm 3) | Tổng TC |
| --- | --- | --- | --- | --- | --- | --- |
| Công nghệ thông tin (`CNTT`) | Đại trà | 7480201 | 2023 (`k23-cntt.pdf`) | 2023, 2024, 2025 | CNPM, HTTT, TTNT | 150 |
| Công nghệ thông tin (`CNTT`) | Đại trà | 7480201 | 2026 (`k26-cntt.pdf`) | 2026 | CNPM, HTTT, TTNT | 150 |
| An toàn thông tin (`ATTT`) | Đại trà | 7480202 | 2023 (`k23-attt.pdf`), 2026 (`k26-attt.pdf`) | 2023–2025 / 2026 | – | 150 |
| Kỹ thuật dữ liệu (`KTDL`) | Đại trà | 7480203 | 2023 (`k23-KTDL.pdf`), 2026 (`k26-ktdl.pdf`) | 2023–2025 / 2026 | – | 150 |
| CNTT chất lượng cao tiếng Nhật (`CNTT-JP`) | Chất lượng cao tiếng Nhật | 7480201 | 2026 (`k26-cntt-JP.pdf`) | 2026 | CNPM, HTTT, TTNT | 160 |

- Cả 4 ngành thuộc khoa `FIT` (Khoa Công nghệ Thông tin, bảng `app_faculty`).
- Khóa 2023–2025 dùng chung một phiên bản `2023`, vì chương trình các năm này
  không thay đổi. CNTT-JP chỉ có bản 2026.
- Ba chuyên ngành của CNTT (Công nghệ phần mềm, Hệ thống thông tin, Trí tuệ
  nhân tạo) nằm **trong** ngành CNTT, không phải ngành riêng. PDF K23 CNTT còn
  in hướng "Mạng và an ninh mạng"; hướng này không được nhập, theo phạm vi đề
  tài là 3 chuyên ngành.

## Mô hình

```mermaid
erDiagram
  app_faculty ||--o{ app_curriculum : has
  app_curriculum ||--o{ app_curriculum_version : has
  app_curriculum_version ||--o{ app_specialization : offers
  app_curriculum_version ||--o{ app_curriculum_group : "khối kiến thức"
  app_curriculum_group ||--o{ app_curriculum_group : "parentGroupId"
  app_specialization ||--o{ app_curriculum_group : "khối của chuyên ngành"
  app_curriculum_version ||--o{ app_curriculum_item : "học phần"
  app_course ||--o{ app_curriculum_item : referenced_by
  app_curriculum_item ||--o{ app_curriculum_item_membership : belongs_to
  app_curriculum_group ||--o{ app_curriculum_item_membership : contains
  app_curriculum_version ||--o{ app_curriculum_plan_slot : "kế hoạch giảng dạy"
  app_curriculum_version ||--o{ app_prerequisite : "học trước / song hành"
  app_student }o--|| app_curriculum_version : assigned_to
  app_student }o--o| app_specialization : chooses
```

| Bảng | Tương ứng trong PDF | Cột chính |
| --- | --- | --- |
| `app_faculty` | Khoa quản lý | `code`, `name` |
| `app_curriculum` | Ngành đào tạo | `code`, `name`, `majorCode`, `facultyId`, `trainingType` (Đại trà / Chất lượng cao tiếng Nhật) |
| `app_curriculum_version` | Một PDF | `versionCode` (2023/2026), `effectiveYear`, `admissionYearFrom/To`, `totalCreditsRequired`, `sourceFile`, `specializationStartSemester`, `status` |
| `app_specialization` | Chuyên ngành | `code` (CNPM/HTTT/TTNT), `name`, `startSemester` |
| `app_curriculum_group` | Khối kiến thức và nhóm tự chọn: K26 mục 9 (I, I.1 … II.3.2, III, IV, "Nhóm N"); K23 mục 7 (A/B, 7.1 … 7.5, C) | `groupCode`, `groupName`, `parentGroupId`, `groupType` (`REQUIRED` / `ELECTIVE` / `NON_DEGREE`), `requiredCredits`, `minCourses` ("chọn N học phần"), `selectionNote`, `specializationId` |
| `app_curriculum_item` | Một dòng học phần | `courseId`, `courseName` (tên in trong PDF), `credits`, `theoryCredits`/`practiceCredits` (LT/TH), `countsTowardDegree` (GDTC, GDQP, chuyên đề bổ trợ = `false`), `semester`, `teachingPhase` (đợt), `isScheduled`, `isRequired`, `groupId` (khối chính) |
| `app_curriculum_item_membership` | Một học phần có thể thuộc nhiều khối, ví dụ một môn dùng chung cho nhiều chuyên ngành | `curriculumItemId`, `groupId` |
| `app_curriculum_plan_slot` | Từng dòng của "Kế hoạch giảng dạy" (K26 mục 10, K23 mục 8), kể cả ô "Tự chọn …" chưa gắn môn | `semester`, `teachingPhase`, `label`, `credits`, `groupId`, `specializationId`, `slotOrder` |
| `app_prerequisite` | Cột "Học phần học trước/tiên quyết", "Song hành" | `courseId`, `prerequisiteCourseId`, `curriculumVersionId`, `relationType` (`PREREQUISITE` / `COREQUISITE`) |
| `app_student.specializationId` | Chuyên ngành sinh viên chọn từ năm 3 | null trước HK5 |

### Quy tắc

- **Tín chỉ tốt nghiệp.** Tổng `requiredCredits` của các khối gốc (khác
  `NON_DEGREE`) bằng `totalCreditsRequired`, tức 150, hoặc 160 với CNTT-JP.
  `scripts/check_curricula.sql` kiểm tra điều này.
- **Tiến độ học tập** (`academic_progress_service.dart`):
  - Học phần bắt buộc được tính đủ.
  - Khối tự chọn chỉ được tính tối đa `requiredCredits`.
  - Học phần `countsTowardDegree=false` không được tính.
  - Sinh viên chỉ thấy học phần chung và học phần thuộc chuyên ngành của mình.
- **Môn học trước** tính theo phiên bản của sinh viên, vì K23 và K26 khác nhau.
  Chỉ `PREREQUISITE` chặn đăng ký; `COREQUISITE` chỉ để hiển thị. Dòng có
  `curriculumVersionId = null` áp dụng cho mọi phiên bản.
- **Học phần chưa có học kỳ trong PDF** (môn tự chọn liên ngành, một số môn tự
  chọn) được ước lượng học kỳ và gắn `isScheduled=false`.
- **Sao chép phiên bản** (admin, tạo bản nháp mới) sao chép đủ chuyên ngành,
  khối, học phần, liên kết khối, kế hoạch và môn học trước.

## Nguồn dữ liệu và seed

1. Dựng lại catalog từ PDF. Chỉ cần làm khi PDF thay đổi; cần `pymupdf`:

   ```powershell
   python scripts/build_curricula_catalog.py F:/TLCN/CTDT --report
   ```

   Lệnh này ghi `data/curricula.json` (schemaVersion 2). File gồm khoa, 4 ngành
   và 7 phiên bản; mỗi phiên bản có SHA-256 của PDF gốc. `--report` in các cảnh
   báo khi đọc PDF.
2. Server tự nạp `data/curricula.json` khi khởi động nếu seed đang bật (xem
   `lib/src/services/seed/app_seed.dart`). Máy khác
   không cần PDF hay Python.
   - Mỗi phiên bản được tạo ở trạng thái `PUBLISHED`, kèm đầy đủ khối, học
     phần, kế hoạch và môn học trước.
   - Phiên bản đã tồn tại chỉ được kiểm tra, không bị ghi đè.
3. Kiểm tra:

   ```powershell
   Get-Content .\scripts\check_curricula.sql -Raw | docker compose exec -T postgres psql -U postgres -d smart-course-registration-chatbot -v ON_ERROR_STOP=1
   ```

Kết quả ngày 06/12/2026:

| Phiên bản | Chuyên ngành | Khối | Học phần | Dòng kế hoạch | Môn học trước |
| --- | --- | --- | --- | --- | --- |
| ATTT 2023 | 0 | 12 | 78 | 49 | 47 |
| ATTT 2026 | 0 | 26 | 78 | 53 | 46 |
| CNTT 2023 | 3 | 19 | 95 | 64 | 47 |
| CNTT 2026 | 3 | 31 | 93 | 64 | 52 |
| CNTT-JP 2026 | 3 | 32 | 98 | 67 | 52 |
| KTDL 2023 | 0 | 11 | 72 | 51 | 29 |
| KTDL 2026 | 0 | 21 | 71 | 52 | 48 |

### Giới hạn đã biết

- PDF KTDL 2026 có các ô "combo" tự chọn nhưng không liệt kê môn. Các dòng
  này nằm trong `app_curriculum_plan_slot` với `groupId = null`.
- PDF K23 KTDL in mã ngành cũ `52480105`; danh mục dùng mã hiện hành `7480203`.
- Màn hình admin lưu bản nháp theo DTO cũ. Các trường mới (LT/TH, đợt,
  khối cha, chuyên ngành của khối) giữ nguyên khi sao chép phiên bản, nhưng
  chưa sửa được trên giao diện.

## Làm sạch dữ liệu cũ (06/12/2026)

- Đã sao lưu database development sang
  `F:\TLCN\db_backups\before_curricula_reset_20261206.dump`. Khôi phục bằng
  `pg_restore`.
- Đã xóa toàn bộ dữ liệu ứng dụng và tài khoản đăng nhập. Hai nhóm này gồm 7
  bản `DRAFT`, 7 bản `DEV-PDF-*`, dữ liệu kiểm thử Postman và các bảng SQL thô
  `app_curriculum_source`, `app_curriculum_item_source`,
  `app_curriculum_item_group`.
- Sau đó áp migration `20261205193621284-curriculum-pdf-model` và seed lại.
- Volume Docker cũ không dùng `smart_course_registration_chatbot_server_postgres_data`
  đã được nén vào `F:\TLCN\db_backups\old_postgres_data_volume_20261206.tgz`
  trước khi xóa.

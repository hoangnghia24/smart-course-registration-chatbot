# Cơ sở dữ liệu chương trình đào tạo K23–K26

## Phạm vi và quy tắc phiên bản

| Chương trình (`app_curriculum.code`) | Mã ngành hiện hành | Phiên bản | Khóa nhập học dùng phiên bản | Chuyên ngành từ học kỳ 6 |
| --- | --- | --- | --- | --- |
| CNTT đại trà (`CNTT`) | 7480201 | 2023 | 2023, 2024, 2025 | CNPM, HTTT, TTNT, Mạng và an ninh mạng |
| CNTT đại trà (`CNTT`) | 7480201 | 2026 | 2026 | CNPM, HTTT, TTNT |
| An toàn thông tin (`ATTT`) | 7480202 | 2023, 2026 | 2023–2025 dùng 2023; 2026 dùng 2026 | Không phân nhánh trong dữ liệu này |
| Kỹ thuật dữ liệu (`KTDL`) | 7480203 | 2023, 2026 | 2023–2025 dùng 2023; 2026 dùng 2026 | Không phân nhánh trong dữ liệu này |
| CNTT Việt–Nhật (`CNTT-JP`) | 7480201 | 2026 | Chỉ 2026 | CNPM, HTTT, TTNT |

Các khóa 2024 và 2025 dùng cùng bản 2023 theo yêu cầu nghiệp vụ. Đây là quy tắc gán khóa, không phải hai PDF hoặc hai bản sao chương trình mới. PDF KTDL 2023 ghi mã ngành `52480105`; bảng nguồn giữ nguyên mã đó, còn danh mục dùng mã hiện hành `7480203` của PDF 2026. Bản CNTT Việt–Nhật 2026 yêu cầu **160 tín chỉ**; sáu phiên bản còn lại ghi **150 tín chỉ**.

## Mô hình

```mermaid
erDiagram
  app_curriculum ||--o{ app_curriculum_version : has
  app_curriculum_version ||--o{ app_curriculum_item : schedules
  app_course ||--o{ app_curriculum_item : referenced_by
  app_curriculum_version ||--o{ app_curriculum_group : has_track
  app_curriculum_item ||--o{ app_curriculum_item_group : belongs_to
  app_curriculum_group ||--o{ app_curriculum_item_group : contains
  app_curriculum_version ||--|| app_curriculum_source : cited_by
  app_curriculum_item ||--|| app_curriculum_item_source : cited_by
  app_student }o--|| app_curriculum_version : assigned_to
```

- Một `Curriculum` cho mỗi chương trình, một `CurriculumVersion` cho mỗi lần thay đổi thực sự. `effectiveYear=2023` được tra cứu cho năm nhập học 2023–2025; bản 2026 chỉ dùng từ khóa 2026.
- `CurriculumItem` là một học phần trong một phiên bản. `credits` chụp lại số tín chỉ của bản đó. Bốn mã học phần có tín chỉ khác nhau giữa các PDF, nên không được suy từ `app_course.credits` khi tính lịch sử.
- `CurriculumGroup` với mã `TRACK-*` là chuyên ngành. Bảng nối `app_curriculum_item_group` cho phép một học phần thuộc nhiều chuyên ngành. `groupId` hiện có trong `CurriculumItem` giữ nhóm đầu tiên để màn hình cũ vẫn có một nhãn; các truy vấn chính xác phải đọc bảng nối.
- `app_curriculum_source` lưu tên PDF, SHA-256, mã ngành in trong PDF và khoảng khóa áp dụng. `app_curriculum_item_source` lưu trang, tên học phần in trong phiên bản, hàng gốc và cờ tính vào tín chỉ tốt nghiệp. Điều này xử lý trường hợp một mã môn có tên khác giữa các ngành.
- Học phần chuyên ngành không được đánh dấu `isRequired` cho mọi sinh viên CNTT, vì sinh viên chỉ chọn một chuyên ngành. Cần chọn chuyên ngành cho sinh viên trước khi dùng Rule Engine để xét tốt nghiệp.

## Dữ liệu và giới hạn

`data/pdf_curricula_draft.json` chứa 7 nguồn và các hàng học phần của kế hoạch 8 học kỳ. Bộ trích xuất lưu trang và hàng gốc để kiểm tra lại. Đây là bản **DRAFT**: danh mục môn tự chọn, số môn/tín chỉ phải chọn trong từng rổ, điều kiện tiên quyết và các học phần không xếp vào kế hoạch chưa được chuẩn hóa đầy đủ. Không công bố các phiên bản này hoặc gán cho sinh viên để xét tốt nghiệp trước khi hoàn thành kiểm chứng. Tên hiển thị trong ứng dụng hiện vẫn lấy từ `app_course`; để hiện đúng tên theo từng PDF, màn hình/API cần đọc `app_curriculum_item_source.sourceName`.

## Tạo và nhập dữ liệu

### Seed development tự động

Trên máy mới, sau khi chạy migrations, server tự đọc `data/pdf_curricula_draft.json`
và `scripts/seed_pdf_curricula.sql` từ repository khi `APP_ENV=development`,
`ALLOW_DEV_SEED=true`, `SEED_PDF_DEV_DATA` không phải `false` và
`SEED_LEGACY_DEV_FIXTURES` không phải `true`. Không cần Python hoặc 7 PDF gốc
để chạy seed. Ba biến `SEED_ADMIN_PASSWORD`, `SEED_LECTURER_PASSWORD`,
`SEED_STUDENT_PASSWORD` phải là mật khẩu riêng cho môi trường DEV, mỗi mật khẩu
tối thiểu 16 ký tự. Tài khoản được cấp qua AuthServices, không ghi mật khẩu thô
vào bảng ứng dụng.

Seed tạo 7 phiên bản chính thức ở trạng thái `DRAFT` và 7 bản sao
`DEV-PDF-2023`/`DEV-PDF-2026` ở trạng thái `PUBLISHED` chỉ để tạo sinh viên
thử nghiệm. Khóa 2024–2025 gắn với `DEV-PDF-2023` của đúng chương trình;
CNTT Việt–Nhật chỉ có khóa 2026. Dữ liệu vận hành gồm 3 admin có `adminCode`,
6 giảng viên, 26 sinh viên (2 cho mỗi chương trình/khóa), một học kỳ
`DEV-PDF-HK1` năm 2026–2027, 86 lớp (A/B cho 43 môn), 86 lịch học, 52 lượt
đăng ký, 3 quan hệ môn tiên quyết, 26 cuộc trò chuyện mẫu và một audit log.
Lịch được chọn để không trùng giảng viên hay hai môn đã đăng ký của cùng sinh
viên. Cửa sổ đăng ký của học kỳ mẫu kéo dài đến 24/01/2027 để kiểm thử trong
thời gian hiện tại.

Seed không xóa hoặc cập nhật phiên bản/chủ thể khác mã `DEV-PDF-*`; nếu một mã
đã tồn tại với liên kết khác kỳ vọng, nó dừng với lỗi rõ ràng. Chạy lại server
không tạo bản ghi trùng. Dùng `scripts/check_pdf_dev_seed.sql` để kiểm tra khóa
ngoại, phiên bản, lịch học, sĩ số và liên kết đăng ký. Các bản `DEV-PDF-*` chỉ
là fixture; không dùng để xác nhận yêu cầu tốt nghiệp chính thức.

### Nhập thay thế thủ công cho database cũ

1. `python scripts/build_pdf_curricula.py F:\TLCN\CTDT` (cần `PyMuPDF`).
2. `python scripts/render_pdf_curricula_sql.py`.
3. Sao lưu PostgreSQL, rồi chạy `psql -v ON_ERROR_STOP=1 -f scripts/import_pdf_curricula.sql` trên database development khi dịch vụ PostgreSQL sẵn sàng.

Script SQL chạy trong một giao dịch: xóa các phiên bản cũ của bốn chương trình, `DEV-CNTT` và `CNTT-7480201-2026-DEMO`; xóa riêng hồ sơ sinh viên demo `DEV-SV001` cùng lịch sử chat, lớp demo và tài khoản đăng nhập; nhập lại 7 phiên bản; xóa những môn cũ không còn tham chiếu. Việc xóa demo đã được người dùng cho phép. Script **dừng trước khi thay thế** nếu có sinh viên khác gắn vào phiên bản bị thay hoặc tài khoản demo có bản ghi kiểm toán. Seed DEV/RAG cũ chỉ chạy lại khi đặt `SEED_LEGACY_DEV_FIXTURES=true`.

Ngày 05/12/2026, script đã chạy thành công trên PostgreSQL development tại `localhost:8090` sau khi sao lưu sang `F:\TLCN\CTDT\tmp\backup_before_pdf_curricula_20261205.dump`. Kiểm tra sau nhập: 4 chương trình, 7 phiên bản nháp, 370 dòng kế hoạch học kỳ, 10 nhóm chuyên ngành, 54 liên kết học phần–chuyên ngành và không còn chương trình demo. Có 12 môn thể chất/quốc phòng không nằm trong kế hoạch học kỳ đã trích; chúng vẫn ở danh mục môn học để đối chiếu với các phần ngoài tín chỉ tốt nghiệp của PDF.

Sau khi nhập, kiểm tra:

```sql
SELECT c.code, v."effectiveYear", v."totalCreditsRequired", v.status,
       count(i.id) AS teaching_plan_courses
FROM app_curriculum c JOIN app_curriculum_version v ON v."curriculumId" = c.id
LEFT JOIN app_curriculum_item i ON i."curriculumVersionId" = v.id
WHERE c.code IN ('CNTT', 'ATTT', 'KTDL', 'CNTT-JP')
GROUP BY c.code, v.id ORDER BY c.code, v."effectiveYear";
```

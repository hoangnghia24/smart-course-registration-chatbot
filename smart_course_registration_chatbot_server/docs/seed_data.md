# Dữ liệu của dự án

Toàn bộ dữ liệu nạp sẵn nằm trong ba tệp ở `data/`. Mã Dart chỉ đọc và nạp, không chứa dữ liệu.

| Tệp | Nội dung | Tạo bằng |
|---|---|---|
| `curricula.json` | 7 chương trình đào tạo (CTĐT) chính thức | `scripts/build_curricula_catalog.py` rồi `scripts/build_study_roadmap_data.py`, đọc từ 7 PDF của trường |
| `rooms.json` | 491 phòng học | Danh sách phòng của trường |
| `sample_data.json` | Sinh viên, giảng viên, học kỳ, lớp, đăng ký, điểm | `scripts/build_sample_data.py`, mô phỏng theo CTĐT |

## CTĐT áp dụng

Mỗi tài khoản sinh viên chỉ theo **một** CTĐT, xác định theo ngành và năm nhập học.

| Khóa | Nguồn |
|---|---|
| 2023, 2024, 2025 | `k23-cntt.pdf`, `k23-attt.pdf`, `k23-KTDL.pdf` |
| 2026 | `k26-cntt.pdf`, `k26-cntt-JP.pdf`, `k26-attt.pdf`, `k26-ktdl.pdf` |

API dành cho sinh viên và câu trả lời của trợ lý AI không trả phiên bản hoặc năm hiệu lực của CTĐT:

- `student.getMyCurriculum`: `version.versionCode` luôn là chuỗi rỗng, `version.effectiveYear` luôn là `0`. Hai trường còn trong DTO vì ứng dụng đang đọc; giao diện không nên hiển thị chúng.
- `student.getMyStudyRoadmap`: `curriculumVersionCode` và `effectiveYear` luôn là `null`.
- API quản lý CTĐT của Admin vẫn trả phiên bản, vì Admin cần phân biệt CTĐT khóa 2023 và khóa 2026.

### Quy tắc khi PDF tự mâu thuẫn

- Môn học trước lấy từ bảng chi tiết học phần. Chỉ khi bảng này để trống mới lấy từ bảng kế hoạch học kỳ.
- Mã môn lấy theo bảng danh mục môn. Ví dụ: PDF CNTT tiếng Nhật ghi INPR130285 ở danh mục và INPR140285 ở kế hoạch, hệ thống dùng INPR130285.
- Script dừng và báo lỗi nếu tổng tín chỉ từng học kỳ hoặc toàn khóa khác số in trong PDF.

## Khi nào dữ liệu được nạp

Seed chạy khi máy chủ khởi động, sau migration, và **chỉ nạp vào cơ sở dữ liệu trống**. Khi đã có học kỳ bất kỳ, seed không thay đổi gì. Nếu lần nạp đầu bị ngắt giữa chừng, lần khởi động sau sẽ chạy tiếp.

| Môi trường | Mặc định |
|---|---|
| `development` | Chạy, trừ khi `SEED_DATA=false` |
| `staging`, `production` | Không chạy, trừ khi `SEED_DATA=true` |

Cần đặt trong `.env`: `SEED_ADMIN_PASSWORD`, `SEED_LECTURER_PASSWORD`, `SEED_STUDENT_PASSWORD`, mỗi mật khẩu ít nhất 16 ký tự. Lần nạp đầu mất khoảng một phút.

Muốn dùng bộ dữ liệu mới trên máy đang có dữ liệu cũ thì phải bắt đầu từ một cơ sở dữ liệu trống. Hãy sao lưu trước, vì thao tác này bỏ hết dữ liệu cũ.

## Nội dung dữ liệu mẫu

- 431 sinh viên khóa 2023–2026, 31 giảng viên, 3 quản trị viên.
- 384 lớp, 13.977 lượt đăng ký trong 8 học kỳ: 6 học kỳ đã xong, HK1 2026-2027 đang học, HK2 2026-2027 đang chuẩn bị.
- Mốc thời gian theo giờ Việt Nam (00:00 và 23:59).

Đăng nhập bằng `<mã>@hcmute.edu.vn`, mật khẩu theo vai trò trong `.env`.

### Tài khoản để thử từng tình huống

| Mã | Tình huống |
|---|---|
| `qt001` | Quản trị viên |
| `gv11001`, `gv11008` | Lớp ở đủ trạng thái nhập điểm: đang mở, hết hạn, đã gia hạn, chờ Admin, mở lại, chưa tới hạn |
| `gv11020` | Lớp đông (80 và 50 sinh viên) |
| `24110003` | Sinh viên năm 3, dữ liệu đầy đủ, có một lớp bị trường hủy |
| `23111003` | Có môn rớt và môn đang học lại |
| `24112003` | Đã đăng ký đủ 28 tín chỉ |
| `26110005` | Tân sinh viên chưa đăng ký môn nào |
| `25110003` | Rớt môn tiên quyết nên bị chặn môn sau |
| `25112003` | Điểm ở nhiều trạng thái: chưa có, nháp, chốt, công bố |
| `26111003` | Còn thiếu môn của đợt 2. Đăng ký ENCO140126-01 rồi MATH143001-02 để thấy lỗi trùng lịch |
| `24110005` | Chưa chọn chuyên ngành |
| `24111003` | Bị đình chỉ học tập |
| `24110004` | Tài khoản bị khóa |

## Tạo lại các tệp

Chạy từ `smart_course_registration_chatbot_server`:

```powershell
python scripts/build_curricula_catalog.py F:/TLCN/CTDT --report
python scripts/build_study_roadmap_data.py F:/TLCN/CTDT
python scripts/build_sample_data.py --report
```

Hai lệnh đầu nhận thư mục chứa 7 PDF. Lệnh thứ hai bắt buộc chạy ngay sau đó để bổ sung tên ngành và dữ liệu lộ trình vào `curricula.json`.

Script dữ liệu mẫu cho cùng kết quả ở mỗi lần chạy, và dừng nếu có lỗi như thiếu tiên quyết, vượt 28 tín chỉ, trùng lịch, trùng phòng hoặc phòng nhỏ hơn sĩ số.

Kiểm tra CTĐT sau khi nạp: chạy `scripts/check_curricula.sql` trên cơ sở dữ liệu.

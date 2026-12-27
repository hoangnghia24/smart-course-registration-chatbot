# Smart Course Registration Chatbot

Ứng dụng di động đăng ký môn học tích hợp chatbot, dành cho Khoa CNTT.

Tài liệu này hướng dẫn tải mã nguồn và chạy đầy đủ (database, server, chatbot, ứng dụng Android) trên một máy Windows mới bằng PowerShell.

| Thành phần | Thư mục |
| --- | --- |
| Server (Serverpod 3.4.13) | `smart_course_registration_chatbot_server/` |
| Ứng dụng Flutter | `smart_course_registration_chatbot_flutter/` |
| Client sinh tự động | `smart_course_registration_chatbot_client/` |

## 1. Công cụ cần cài

- **Git**
- **Docker Desktop** (Docker Compose v2), mở lên trước khi chạy lệnh `docker`
- **Flutter 3.47.x** (đã kèm Dart)
- **Android Studio**, để có Android SDK và máy ảo
- **Ollama**, cho chatbot
- Bật **Developer Mode** của Windows, vì Flutter cần nó khi dùng plugin

```powershell
flutter doctor
```

Serverpod CLI chỉ cần khi sửa model hoặc endpoint, không cần để chạy. Nếu cài, phải đúng phiên bản với các gói của dự án:

```powershell
dart pub global activate serverpod_cli 3.4.13
```

## 2. Tải mã nguồn

Lấy nhánh `develop`, là nhánh đang phát triển:

```powershell
git clone -b develop https://github.com/hoangnghia24/smart-course-registration-chatbot.git
```

```powershell
cd smart-course-registration-chatbot
```

```powershell
flutter pub get
```

## 3. Cấu hình bí mật

Hai file dưới đây không có trên Git, đều nằm trong `smart_course_registration_chatbot_server/`:

- `.env`
- `config/passwords.yaml`

Nếu đã có máy chạy được, hãy chép hai file này sang (qua USB hoặc kênh riêng). Nếu không, tạo mới:

```powershell
cd smart_course_registration_chatbot_server
```

```powershell
Copy-Item .env.example .env
```

```powershell
Copy-Item .\config\password.example.yaml .\config\passwords.yaml
```

Trong `.env`:

- Điền `POSTGRES_PASSWORD`.
- Điền `SEED_ADMIN_PASSWORD`, `SEED_LECTURER_PASSWORD`, `SEED_STUDENT_PASSWORD`, mỗi mật khẩu ít nhất 16 ký tự.
- **Xóa các dòng `SERVERPOD_PASSWORD_*`**. Nếu giữ lại, giá trị `CHANGE_ME` ở đó sẽ ghi đè `passwords.yaml`.

Trong `config/passwords.yaml`:

- `database` phải giống hệt `POSTGRES_PASSWORD`.
- Thay các khóa mẫu còn lại bằng những chuỗi ngẫu nhiên riêng biệt.

Lệnh sau tạo một chuỗi ngẫu nhiên, mỗi khóa chạy một lần:

```powershell
$bytes = New-Object byte[] 64; [System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes); [Convert]::ToBase64String($bytes)
```

Không commit `.env` hoặc `config/passwords.yaml`.

## 4. Tải model cho chatbot

```powershell
ollama pull qwen3.5:9b
```

```powershell
ollama pull qwen3-embedding:0.6b
```

Model chat nặng khoảng 6,6 GB, nên dùng máy có GPU. Không có Ollama thì chỉ chatbot không dùng được. Có thể đổi địa chỉ hoặc model chat bằng biến `OLLAMA_BASE_URL` và `OLLAMA_MODEL`.

## 5. Chạy database và server

Các lệnh trong mục này chạy từ `smart_course_registration_chatbot_server/`.

```powershell
docker compose up -d postgres
```

```powershell
. .\scripts\load-env.ps1
```

```powershell
dart run bin/main.dart --apply-migrations
```

Docker tự tạo database `smart-course-registration-chatbot` (dấu gạch ngang) ở cổng `8090`. Server tự tạo bảng và nạp dữ liệu mẫu, lần đầu mất khoảng một phút. Giữ cửa sổ này mở.

Nếu PowerShell chặn `load-env.ps1`, chạy lệnh sau rồi thử lại:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

Kiểm tra ở một cửa sổ khác, kết quả đúng là HTTP `200` và `"database":"connected"`:

```powershell
curl.exe -i http://localhost:8082/health
```

## 6. Chạy ứng dụng

Bật máy ảo Android, mở cửa sổ mới tại thư mục gốc của dự án:

```powershell
cd smart_course_registration_chatbot_flutter
```

```powershell
flutter run
```

Máy ảo dùng sẵn địa chỉ `http://10.0.2.2:8080/` trong `assets/config.json`.

Với **điện thoại thật** cắm USB (đã bật gỡ lỗi USB):

```powershell
adb reverse tcp:8080 tcp:8080
```

```powershell
flutter run --dart-define=SERVER_URL=http://localhost:8080/
```

## 7. Dữ liệu mẫu và tài khoản

Chương trình đào tạo, phòng học và dữ liệu mẫu nằm sẵn trong `smart_course_registration_chatbot_server/data/`, không cần PDF hay Python. Dữ liệu chỉ được nạp vào database **trống**. Ở mode `development` việc nạp bật sẵn (đặt `SEED_DATA=false` để tắt); ở `staging`/`production` chỉ nạp khi `SEED_DATA=true`.

| Vai trò | Email thử | Mật khẩu trong `.env` |
| --- | --- | --- |
| Sinh viên | `24110003@hcmute.edu.vn` | `SEED_STUDENT_PASSWORD` |
| Giảng viên | `gv11001@hcmute.edu.vn` | `SEED_LECTURER_PASSWORD` |
| Admin | `qt001@hcmute.edu.vn` | `SEED_ADMIN_PASSWORD` |

Chi tiết và các tài khoản cho từng tình huống: [seed_data.md](smart_course_registration_chatbot_server/docs/seed_data.md).

## 8. Chuyển dữ liệu từ máy cũ (tùy chọn)

Git không mang theo database. Nếu dữ liệu mẫu là đủ thì bỏ qua mục này. Các lệnh chạy từ thư mục server, và máy mới phải dùng lại `.env` và `config/passwords.yaml` của máy cũ để tài khoản vẫn đăng nhập được.

Trên máy cũ:

```powershell
docker compose exec -T postgres pg_dump -U postgres -d smart-course-registration-chatbot -Fc -f /tmp/db.dump
```

```powershell
docker compose cp postgres:/tmp/db.dump .\db.dump
```

Chép `db.dump` sang thư mục server của máy mới (không commit file này). Khôi phục sau `docker compose up -d postgres` và **trước khi chạy server lần đầu**:

```powershell
docker compose cp .\db.dump postgres:/tmp/db.dump
```

```powershell
docker compose exec -T postgres pg_restore -U postgres -d smart-course-registration-chatbot /tmp/db.dump
```

## 9. Các lỗi thường gặp

| Lỗi | Cách xử lý |
| --- | --- |
| `password authentication failed` | Đối chiếu `database` trong `passwords.yaml` với mật khẩu của PostgreSQL. Sửa `.env` không đổi mật khẩu của volume Docker đã tạo trước đó. |
| `database ... does not exist` | Tên đúng là `smart-course-registration-chatbot`, dùng dấu `-`. |
| `PasswordNotFoundException` | Điền khóa còn thiếu vào `config/passwords.yaml`. |
| `Seed requires a 16+ character ...` | Đặt mật khẩu seed trong `.env` rồi chạy lại `load-env.ps1`. |
| `Database already has data` | Không phải lỗi: dữ liệu mẫu chỉ nạp vào database trống. |
| Chatbot báo không kết nối được Ollama hoặc không tìm thấy model | Mở Ollama và tải model ở mục 4. |
| Ứng dụng không kết nối được server | Kiểm tra server còn chạy và địa chỉ ở mục 6. |

Không dùng `docker compose down -v` để sửa lỗi thông thường, vì tùy chọn `-v` xóa dữ liệu.

## 10. Git workflow

Phát triển trên nhánh chức năng tách từ `develop` và tạo Pull Request, không sửa trực tiếp `main`.

```powershell
git switch develop
```

```powershell
git pull origin develop
```

```powershell
git switch -c feature/ten-chuc-nang
```

---

Tài liệu tham khảo: [Serverpod 3.4 — Configurations](https://docs.serverpod.dev/3.4.0/concepts/configuration).

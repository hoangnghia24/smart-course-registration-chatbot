# Appium E2E Tests (`Testcase_TLCN`)

Bộ kiểm thử tự động **Appium E2E** (Python + `pytest` + `UiAutomator2`) gồm **55 test cases** phủ toàn bộ ứng dụng Android Flutter (**Student, Lecturer, Admin** và **Trợ lý học vụ AI**), map trực tiếp với bộ test case Excel trong `TESTCASE_DIR`.

## 1. Tính năng tích hợp tự động
- **Ghi kết quả trực tiếp vào Excel:** Tự động cập nhật `Summary`, `Test Case Status`, `Date Tested`, `Test Data Requirement`, `Actual Results` từng bước, cột `Pass / Fail`, và tô màu tab sheet (xanh lá `Pass`, đỏ `Fail`).
- **Chụp ảnh màn hình khi có lỗi:** Chỉ lưu screenshot vào `reports/screenshots/` khi test **Fail** (nếu chạy lại **Pass** sẽ tự xóa ảnh lỗi cũ).
- **Tự động báo Bug lên Jira (`twg` CLI):** Khi `JIRA_AUTO_REPORT=true`, test Fail sẽ tự tạo/cập nhật issue loại **Bug** bằng tiếng Việt kèm ảnh chụp màn hình lên project cấu hình trong `.env` (mặc định `SCRC` trên `figrio11405.atlassian.net`).
- **Tự động ghi nhật ký kiểm thử:** Sau mỗi lần chạy `pytest`, tự động ghi thời gian, thiết bị và tổng số `PASS / FAIL / SKIP` vào `Moi_truong.txt`.

## 2. Cấu trúc thư mục
```text
appium_tests/
├── conftest.py                 # Khởi tạo driver Appium, hook Excel, Jira & Moi_truong.txt
├── pytest.ini                  # Đăng ký markers (f01, f03..f37, ui, server, tc)
├── requirements.txt            # Thư viện Python cần thiết
├── .env.example                # File cấu hình mẫu (copy thành .env trước khi chạy)
├── pages/                      # Page Objects (Login, Dashboard, CourseLookup, Curriculum)
├── utils/
│   ├── auth_helpers.py         # Helper đăng nhập theo vai trò từ .env
│   ├── excel_reader.py         # Đọc/ghi trực tiếp vào file Excel Testcase_TLCN
│   ├── jira_reporter.py        # Tạo/cập nhật Bug tiếng Việt & upload ảnh lên Jira qua twg
│   └── format_excel_template.py # Định dạng màu/viền chuẩn cho toàn bộ file Excel
└── tests/
    ├── test_f01_auth.py                                   # 13 TC (F01 Login/Logout & Auth)
    ├── test_f03_f04_f37_course_curriculum.py              #  4 TC (F03, F04, F37)
    ├── test_f05_f15_f16_f17_f18_registration_timetable.py #  5 TC (F05, F15–F18)
    ├── test_f20_f21_f23_progress.py                       #  3 TC (F20, F21, F23)
    ├── test_f06_f09_f11_admin.py                          #  3 TC (Admin F06, F09, F11)
    ├── test_f19_lecturer_grade.py                         #  2 TC (Lecturer F19)
    ├── test_group1_deep_ui.py                             # 17 TC (T02/T03/T04 sâu)
    └── test_f24_f27_f32_ai.py                             #  8 TC (AI F24, F27, F32)
```

## 3. Cài đặt môi trường Python

```powershell
cd appium_tests
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Mở `.env` và điền tài khoản test (`TEST_STUDENT_*`, `TEST_LECTURER_*`, `TEST_ADMIN_*`, `TEST_INACTIVE_*`), `TESTCASE_DIR`, và thông tin Jira (`JIRA_SITE`, `JIRA_PROJECT_KEY`, `JIRA_AUTO_REPORT`).

## 4. Chuẩn bị thiết bị & dịch vụ trước khi chạy

1. **Bật PostgreSQL Docker & Serverpod backend:**
   ```powershell
   cd ..\smart_course_registration_chatbot_server
   docker compose up -d postgres
   . .\scripts\load-env.ps1
   dart bin/main.dart --apply-migrations
   ```
2. **Mở máy ảo Android (LDPlayer / Android Emulator)**, kiểm tra `adb devices` và forward cổng `8080`:
   ```powershell
   adb reverse tcp:8080 tcp:8080
   ```
3. **Build & cài APK debug (nếu vừa kéo code mới):**
   ```powershell
   cd ..\smart_course_registration_chatbot_flutter
   flutter build apk --debug --no-pub
   adb install --no-streaming build\app\outputs\flutter-apk\app-debug.apk
   ```
4. **Mở terminal riêng và chạy Appium Server:**
   ```powershell
   appium
   ```

## 5. Các lệnh chạy kiểm thử

- Chạy toàn bộ **55 test Appium** và xuất báo cáo HTML:
  ```powershell
  .\.venv\Scripts\pytest.exe -v --html=reports/report.html --self-contained-html
  ```
- Chạy theo nhóm chức năng:
  ```powershell
  .\.venv\Scripts\pytest.exe -m ui -v      # Nhóm UI/Validation (không cần tài khoản server)
  .\.venv\Scripts\pytest.exe -m f01 -v     # Nhóm F01 Đăng nhập/Đăng xuất
  .\.venv\Scripts\pytest.exe -m "f24 or f27 or f32" -v   # Nhóm AI & Lộ trình học tập
  ```
- Chạy định dạng lại màu/viền chuẩn cho toàn bộ file Excel:
  ```powershell
  .\.venv\Scripts\python.exe utils\format_excel_template.py
  ```
- **Kiểm thử tầng Frontend & Backend bổ trợ:**
  - Flutter Widget/Unit Test (`593 tests`): `flutter test --no-pub` (trong `smart_course_registration_chatbot_flutter`)
  - Serverpod API/DB Integration (`148 tests`): `powershell -ExecutionPolicy Bypass -File smart_course_registration_chatbot_server\scripts\test-api.ps1`

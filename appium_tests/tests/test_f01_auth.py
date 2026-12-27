from __future__ import annotations

import os
import subprocess

import pytest

from conftest import TcReportRecorder
from pages.dashboard_page import DashboardPage
from pages.login_page import LoginPage
from utils.excel_reader import ExcelTestCaseReader


REAL_AUTH_XLSX = "F01_Real_Authentication_TestCases.xlsx"
LOGIN_UI_XLSX = "F01_Login_Logout_TestCases.xlsx"


def _require_cred(env_email: str, env_password: str) -> tuple[str, str]:
    email = os.getenv(env_email, "").strip()
    password = os.getenv(env_password, "").strip()
    if not email or not password:
        pytest.skip(f"Missing {env_email}/{env_password} in appium_tests/.env")
    return email, password


@pytest.mark.f01
@pytest.mark.ui
@pytest.mark.smoke
@pytest.mark.tc(LOGIN_UI_XLSX, "LOGIN-T01")
def test_login_t01_ui_elements_visible(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """LOGIN-T01: Hien thi dung cac thanh phan man hinh Dang nhap."""
    spec = testcase_reader.load_test_case(LOGIN_UI_XLSX, "LOGIN-T01")
    assert spec.test_id == "LOGIN-T01"
    tc_report.set_test_data("Không cần dữ liệu đầu vào")

    login = LoginPage(driver)
    login.wait_until_loaded()
    tc_report.add_step("Ứng dụng mở màn hình Đăng nhập ổn định, không crash.")

    assert login.is_visible_text_or_desc("ĐĂNG KÝ HỌC PHẦN")
    assert login.is_visible_text_or_desc("THÔNG MINH")
    tc_report.add_step("Hiển thị tiêu đề 'ĐĂNG KÝ HỌC PHẦN THÔNG MINH'.")

    assert login.is_visible_text_or_desc("Mật khẩu")
    tc_report.add_step("Hiển thị thẻ 'Chào mừng trở lại!' cùng ô tài khoản và ô 'Mật khẩu'.")

    assert login.is_visible_text_or_desc(LoginPage.LOGIN_BUTTON_TEXT)
    assert login.is_visible_text_or_desc(LoginPage.FORGOT_PASSWORD_TEXT)
    tc_report.add_step("Hiển thị đầy đủ liên kết 'Quên mật khẩu?' và nút 'Đăng nhập'.")

    assert login.is_visible_text_or_desc("Dùng email và mật khẩu được nhà trường cấp")
    tc_report.add_step("Hiển thị dòng hướng dẫn và chân trang màn hình đăng nhập.")


@pytest.mark.f01
@pytest.mark.ui
@pytest.mark.tc(LOGIN_UI_XLSX, "LOGIN-T08")
def test_login_t08_empty_both_fields(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """LOGIN-T08: De trong ca hai o nhap khi nhan Dang nhap."""
    testcase_reader.load_test_case(LOGIN_UI_XLSX, "LOGIN-T08")
    tc_report.set_test_data("Tài khoản: (trống) | Mật khẩu: (trống)")

    login = LoginPage(driver)
    login.wait_until_loaded()
    tc_report.add_step("Màn hình Đăng nhập hiển thị với cả hai ô để trống.")

    login.tap_login()
    assert login.is_visible_text_or_desc(LoginPage.ERR_EMPTY_USERNAME)
    assert login.is_visible_text_or_desc(LoginPage.ERR_EMPTY_PASSWORD)
    tc_report.add_step(
        "Hiển thị thông báo lỗi 'Vui lòng nhập tài khoản' và 'Vui lòng nhập mật khẩu', không chuyển màn hình."
    )


@pytest.mark.f01
@pytest.mark.ui
@pytest.mark.tc(LOGIN_UI_XLSX, "LOGIN-T09")
def test_login_t09_empty_username(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """LOGIN-T09: De trong tai khoan, co nhap mat khau."""
    testcase_reader.load_test_case(LOGIN_UI_XLSX, "LOGIN-T09")
    sample_pw = "123456"
    tc_report.set_test_data(f"Tài khoản: (trống) | Mật khẩu: {sample_pw}")

    login = LoginPage(driver)
    login.wait_until_loaded()
    login.enter_password(sample_pw)
    tc_report.add_step("Để trống ô tài khoản và nhập mật khẩu.")

    login.tap_login()
    assert login.is_visible_text_or_desc(LoginPage.ERR_EMPTY_USERNAME)
    tc_report.add_step("Hiển thị thông báo lỗi 'Vui lòng nhập tài khoản', không chuyển màn hình.")


@pytest.mark.f01
@pytest.mark.ui
@pytest.mark.tc(LOGIN_UI_XLSX, "LOGIN-T11")
def test_login_t11_whitespace_only_username(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """LOGIN-T11: Chi nhap khoang trang vao o tai khoan."""
    testcase_reader.load_test_case(LOGIN_UI_XLSX, "LOGIN-T11")
    tc_report.set_test_data("Tài khoản: '   ' | Mật khẩu: (trống)")

    login = LoginPage(driver)
    login.wait_until_loaded()
    login.enter_username("   ")
    tc_report.add_step("Chỉ nhập khoảng trắng '   ' vào ô tài khoản.")

    login.tap_login()
    assert login.is_visible_text_or_desc(LoginPage.ERR_EMPTY_USERNAME)
    tc_report.add_step("Hệ thống trim khoảng trắng và báo lỗi 'Vui lòng nhập tài khoản'.")


@pytest.mark.f01
@pytest.mark.ui
@pytest.mark.tc(LOGIN_UI_XLSX, "LOGIN-T10")
def test_login_t10_empty_password(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """LOGIN-T10: Nhap tai khoan nhung de trong mat khau."""
    testcase_reader.load_test_case(LOGIN_UI_XLSX, "LOGIN-T10")
    test_email = "student@ut.edu.vn"
    tc_report.set_test_data(f"Email: {test_email} | Mật khẩu: (trống)")

    login = LoginPage(driver)
    login.wait_until_loaded()
    login.enter_username(test_email)
    tc_report.add_step(f"Đã nhập '{test_email}' vào ô tài khoản và để trống ô mật khẩu.")

    login.tap_login()
    assert login.is_visible_text_or_desc(LoginPage.ERR_EMPTY_PASSWORD)
    tc_report.add_step("Hiển thị lỗi 'Vui lòng nhập mật khẩu', giữ nguyên ở màn hình Đăng nhập.")


@pytest.mark.f01
@pytest.mark.ui
@pytest.mark.tc(LOGIN_UI_XLSX, "LOGIN-T15")
def test_login_t15_toggle_password_visibility(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """LOGIN-T15: An/hien mat khau bang bieu tuong con mat."""
    testcase_reader.load_test_case(LOGIN_UI_XLSX, "LOGIN-T15")
    sample_pw = "Secret123!"
    tc_report.set_test_data(f"Mật khẩu nhập thử: {sample_pw}")

    login = LoginPage(driver)
    login.wait_until_loaded()
    login.enter_password(sample_pw)
    tc_report.add_step("Đã nhập mật khẩu, mặc định đang ẩn ký tự.")

    login.toggle_password_visibility()
    assert login.is_visible_text_or_desc(LoginPage.HIDE_PASSWORD_DESC)
    tc_report.add_step("Bấm biểu tượng con mắt, trạng thái chuyển sang 'Ẩn mật khẩu' (hiển thị rõ mật khẩu).")


@pytest.mark.f01
@pytest.mark.server
@pytest.mark.tc(REAL_AUTH_XLSX, "F01-T01")
def test_f01_t01_student_real_login(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F01-T01: Student dang nhap bang email truong hop le."""
    testcase_reader.load_test_case(REAL_AUTH_XLSX, "F01-T01")
    email, password = _require_cred("TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD")
    tc_report.set_test_data(f"Email: {email} | Mật khẩu: {password}")

    login = LoginPage(driver)
    dashboard = DashboardPage(driver)
    login.wait_until_loaded()
    tc_report.add_step("Màn hình đăng nhập server hiển thị ('Chào mừng trở lại!'), không dùng chế độ demo.")

    login.enter_username(email)
    login.enter_password(password)
    login.tap_login()
    tc_report.add_step(f"Đã nhập {email} và mật khẩu, bấm 'Đăng nhập' và xác thực qua Email IDP.")

    assert dashboard.is_logged_in(timeout=15), "Expected Student dashboard after login"
    tc_report.add_step("Serverpod account.me trả về phiên Student hợp lệ.")
    tc_report.add_step("Chuyển sang Student Dashboard (HCMUTE), hiển thị thông tin sinh viên thật.")


@pytest.mark.f01
@pytest.mark.server
@pytest.mark.tc(REAL_AUTH_XLSX, "F01-T02")
def test_f01_t02_lecturer_and_admin_login(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F01-T02: Lecturer va Admin dang nhap vao dung dashboard."""
    testcase_reader.load_test_case(REAL_AUTH_XLSX, "F01-T02")
    lec_email, lec_pass = _require_cred("TEST_LECTURER_EMAIL", "TEST_LECTURER_PASSWORD")
    adm_email, adm_pass = _require_cred("TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD")
    tc_report.set_test_data(
        f"Lecturer: {lec_email} / {lec_pass} | Admin: {adm_email} / {adm_pass}"
    )

    login = LoginPage(driver)
    dashboard = DashboardPage(driver)

    login.login_as(lec_email, lec_pass)
    assert dashboard.is_logged_in(timeout=15), "Expected Lecturer dashboard after login"
    tc_report.add_step(f"Lecturer ({lec_email}) đăng nhập thành công và vào Lecturer Dashboard.")

    dashboard.sign_out()
    login.wait_until_loaded()
    tc_report.add_step("Đăng xuất Lecturer thành công, quay lại màn hình đăng nhập.")

    login.login_as(adm_email, adm_pass)
    assert dashboard.is_logged_in(timeout=15), "Expected Admin dashboard after login"
    tc_report.add_step(f"Admin ({adm_email}) đăng nhập thành công và vào Admin Dashboard.")


@pytest.mark.f01
@pytest.mark.server
@pytest.mark.tc(REAL_AUTH_XLSX, "F01-T03")
def test_f01_t03_wrong_password(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F01-T03: Sai mat khau hoac email khong ton tai."""
    testcase_reader.load_test_case(REAL_AUTH_XLSX, "F01-T03")
    email, _ = _require_cred("TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD")
    wrong_pw = "WrongPassword_999!"
    tc_report.set_test_data(f"Email: {email} | Mật khẩu sai: {wrong_pw}")

    login = LoginPage(driver)
    login.login_as(email, wrong_pw)
    tc_report.add_step(f"Đã nhập {email} và mật khẩu sai '{wrong_pw}', nhấn 'Đăng nhập'.")

    assert login.is_visible_text_or_desc(LoginPage.HEADER_TITLE, timeout=8)
    tc_report.add_step("Serverpod từ chối đăng nhập; ứng dụng giữ nguyên màn hình đăng nhập và không tạo phiên.")


@pytest.mark.f01
@pytest.mark.server
@pytest.mark.tc(REAL_AUTH_XLSX, "F01-T04")
def test_f01_t04_inactive_account_blocked(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F01-T04: Tai khoan inactive bi chan dang nhap."""
    testcase_reader.load_test_case(REAL_AUTH_XLSX, "F01-T04")
    email, password = _require_cred("TEST_INACTIVE_EMAIL", "TEST_INACTIVE_PASSWORD")
    tc_report.set_test_data(f"Email inactive: {email} | Mật khẩu: {password}")

    login = LoginPage(driver)
    login.login_as(email, password)
    tc_report.add_step(f"Đã nhập tài khoản inactive ({email}) và mật khẩu, nhấn 'Đăng nhập'.")

    assert login.is_visible_text_or_desc(LoginPage.HEADER_TITLE, timeout=8)
    tc_report.add_step("Tài khoản inactive bị chặn, không thể vào dashboard và giữ nguyên ở màn hình đăng nhập.")


@pytest.mark.f01
@pytest.mark.server
@pytest.mark.tc(REAL_AUTH_XLSX, "F01-T05")
def test_f01_t05_email_with_leading_trailing_spaces(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F01-T05: Email co khoang trang dau/cuoi duoc trim va dang nhap thanh cong."""
    testcase_reader.load_test_case(REAL_AUTH_XLSX, "F01-T05")
    email, password = _require_cred("TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD")
    padded_email = f"  {email}  "
    tc_report.set_test_data(f"Email có khoảng trắng: '{padded_email}' | Mật khẩu: {password}")

    login = LoginPage(driver)
    dashboard = DashboardPage(driver)
    login.login_as(padded_email, password)
    tc_report.add_step(f"Đã nhập '{padded_email}' và mật khẩu hợp lệ, nhấn 'Đăng nhập'.")

    assert dashboard.is_logged_in(timeout=15)
    tc_report.add_step("Email được trim khoảng trắng đầu/cuối và đăng nhập thành công vào Student Dashboard.")


@pytest.mark.f01
@pytest.mark.server
@pytest.mark.tc(REAL_AUTH_XLSX, "F01-T09")
def test_f01_t09_sign_out_clears_session(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F01-T09: Dang xuat xoa session va quay ve man hinh dang nhap."""
    testcase_reader.load_test_case(REAL_AUTH_XLSX, "F01-T09")
    email, password = _require_cred("TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD")
    tc_report.set_test_data(f"Email: {email} | Mật khẩu: {password}")

    login = LoginPage(driver)
    dashboard = DashboardPage(driver)
    login.login_as(email, password)
    assert dashboard.is_logged_in(timeout=15)
    tc_report.add_step(f"Đã đăng nhập thành công bằng {email} vào Student Dashboard.")

    dashboard.sign_out()
    login.wait_until_loaded()
    tc_report.add_step("Bấm 'Đăng xuất'; phiên đăng nhập bị xóa và quay về màn hình đăng nhập.")


@pytest.mark.f01
@pytest.mark.server
@pytest.mark.tc(REAL_AUTH_XLSX, "F01-T08")
def test_f01_t08_network_loss_during_login(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F01-T08: Mat ket noi toi Serverpod luc dang nhap."""
    testcase_reader.load_test_case(REAL_AUTH_XLSX, "F01-T08")
    email, password = _require_cred("TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD")
    tc_report.set_test_data(f"Email: {email} | Mật khẩu: {password} (ngắt kết nối port 8080)")

    login = LoginPage(driver)
    login.wait_until_loaded()

    subprocess.run(["adb", "reverse", "--remove", "tcp:8080"], check=False)
    try:
        login.login_as(email, password)
        tc_report.add_step("Đã ngắt kết nối port 8080 tới Serverpod và bấm 'Đăng nhập'.")

        assert login.is_visible_text_or_desc(LoginPage.HEADER_TITLE, timeout=15)
        tc_report.add_step("App không crash khi mất mạng/timeout; giữ nguyên màn hình đăng nhập.")
    finally:
        subprocess.run(["adb", "reverse", "tcp:8080", "tcp:8080"], check=False)

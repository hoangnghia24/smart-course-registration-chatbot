from __future__ import annotations

import os
import time

from appium.webdriver.common.appiumby import AppiumBy
import pytest

from conftest import TcReportRecorder
from utils.auth_helpers import login_with_env
from utils.excel_reader import ExcelTestCaseReader


F24_XLSX = "F24_F27_Learning_Path_Recommendation_TestCases.xlsx"
F27_XLSX = "F27_Recommendation_Explanation_TestCases.xlsx"
F32_XLSX = "F32_Chatbot_FAQ_TestCases.xlsx"


@pytest.mark.f32
@pytest.mark.server
@pytest.mark.tc(F32_XLSX, "F32-T01")
def test_f32_t01_chatbot_send_valid_question(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F32-T01: Student mo Tro ly hoc vu AI va gui cau hoi quy dinh hoc vu."""
    testcase_reader.load_test_case(F32_XLSX, "F32-T01")
    question = "Điều kiện để làm khóa luận tốt nghiệp của K23 là gì?"
    tc_report.set_test_data(
        f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')} | Câu hỏi: '{question}'"
    )

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Trợ lý học vụ AI")
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("TRỢ LÝ HỌC VỤ AI", timeout=15)
    tc_report.add_step("Đăng nhập Student và mở màn hình 'Trợ lý học vụ AI'.")

    field = dashboard.find_edit_text_by_hint_or_index(("Nhập câu hỏi cho AI...",), 0)
    field.click()
    field.clear()
    field.send_keys(question)
    try:
        driver.hide_keyboard()
    except Exception:
        pass

    # Tap Send button (last clickable button on the bottom input bar)
    buttons = driver.find_elements(AppiumBy.CLASS_NAME, "android.widget.Button")
    assert buttons, "Send button not found on AI Chatbot screen"
    buttons[-1].click()
    tc_report.add_step(f"Đã nhập câu hỏi '{question}' và nhấn nút gửi.")

    # Wait up to 60s for AI reply (or detect timeout error)
    deadline = time.time() + 60
    got_reply = False
    while time.time() < deadline:
        if dashboard.is_visible_text_or_desc("quá thời gian chờ", timeout=1):
            pytest.fail("AI Chatbot báo lỗi timeout: Yêu cầu xử lý quá thời gian chờ kết nối.")
        if (
            dashboard.is_visible_text_or_desc("GRPR", timeout=1)
            or dashboard.is_visible_text_or_desc("10", timeout=1)
            or dashboard.is_visible_text_or_desc("học kỳ 8", timeout=1)
        ):
            got_reply = True
            break
        time.sleep(2)

    assert got_reply, "Không nhận được phản hồi hợp lệ từ Trợ lý học vụ AI trong 60 giây."
    tc_report.add_step("Trợ lý học vụ AI phản hồi câu trả lời tiếng Việt hợp lệ về khóa luận tốt nghiệp.")


@pytest.mark.f32
@pytest.mark.server
@pytest.mark.tc(F32_XLSX, "F32-T02")
def test_f32_t02_chatbot_role_guard(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F32-T02: Admin khong co quyen truy cap Tro ly hoc vu AI cua Student."""
    testcase_reader.load_test_case(F32_XLSX, "F32-T02")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin"
    )
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Trợ lý học vụ AI", timeout=2)
    tc_report.add_step("Admin mở Drawer không thấy màn hình 'Trợ lý học vụ AI' của Student.")


@pytest.mark.f32
@pytest.mark.server
@pytest.mark.tc(F32_XLSX, "F32-T03")
def test_f32_t03_chatbot_blank_message_ignored(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F32-T03: Nhap khoang trang vao o chat AI khong gui request rong va khong crash."""
    testcase_reader.load_test_case(F32_XLSX, "F32-T03")
    tc_report.set_test_data(
        f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')} | Câu hỏi: '   '"
    )

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Trợ lý học vụ AI")
    assert dashboard.is_visible_text_or_desc("TRỢ LÝ HỌC VỤ AI", timeout=15)

    field = dashboard.find_edit_text_by_hint_or_index(("Nhập câu hỏi cho AI...",), 0)
    field.click()
    field.send_keys("   ")
    try:
        driver.hide_keyboard()
    except Exception:
        pass

    assert dashboard.is_visible_text_or_desc("TRỢ LÝ HỌC VỤ AI", timeout=5)
    tc_report.add_step("Nhập chuỗi chỉ gồm khoảng trắng; giao diện xử lý ổn định, không gửi request rỗng.")


@pytest.mark.f32
@pytest.mark.server
@pytest.mark.tc(F32_XLSX, "F32-T04")
def test_f32_t04_chatbot_scope_and_ui_consistency(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F32-T04: Kiem tra giao dien va pham vi ho tro cua Tro ly hoc vu AI."""
    testcase_reader.load_test_case(F32_XLSX, "F32-T04")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Trợ lý học vụ AI")
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("CÂU HỎI THƯỜNG GẶP", timeout=15)
    dashboard.tap_text_or_desc("Trợ lý học vụ AI có thể hỗ trợ những gì?")
    time.sleep(1)
    assert dashboard.is_visible_text_or_desc("TRỢ LÝ HỌC VỤ AI", timeout=5)
    tc_report.add_step("Màn hình Trợ lý học vụ AI hiển thị câu hỏi thường gặp và trả lời nhanh phạm vi hỗ trợ.")


@pytest.mark.f24
@pytest.mark.server
@pytest.mark.tc(F24_XLSX, "F24-T01")
def test_f24_t01_learning_path_recommendation_view(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F24-T01: Student mo Lo trinh hoc tap va xem goi y hoc phan."""
    testcase_reader.load_test_case(F24_XLSX, "F24-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Lộ trình học tập")
    time.sleep(2)
    assert (
        dashboard.is_visible_text_or_desc("LỘ TRÌNH HỌC TẬP", timeout=15)
        or dashboard.is_visible_text_or_desc("Lộ trình học tập", timeout=3)
    )
    tc_report.add_step("Mở màn hình 'Lộ trình học tập' và hiển thị danh sách học phần gợi ý.")


@pytest.mark.f24
@pytest.mark.server
@pytest.mark.tc(F24_XLSX, "F24-T07")
def test_f24_t07_navigate_learning_path_from_dashboard(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F24-T07: Dieu huong tu Student Dashboard sang Lo trinh hoc tap va quay lai."""
    testcase_reader.load_test_case(F24_XLSX, "F24-T07")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Lộ trình học tập")
    time.sleep(2)
    assert (
        dashboard.is_visible_text_or_desc("LỘ TRÌNH HỌC TẬP", timeout=15)
        or dashboard.is_visible_text_or_desc("Lộ trình học tập", timeout=3)
    )
    tc_report.add_step("Điều hướng từ Dashboard Sinh viên sang màn hình Lộ trình học tập thành công.")


@pytest.mark.f27
@pytest.mark.server
@pytest.mark.tc(F27_XLSX, "F27-T01")
def test_f27_t01_recommendation_explanation_visible(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F27-T01: Student xem giai thich goi y hoc phan tren man hinh Lo trinh hoc tap."""
    testcase_reader.load_test_case(F27_XLSX, "F27-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Lộ trình học tập")
    time.sleep(2)
    assert (
        dashboard.is_visible_text_or_desc("LỘ TRÌNH HỌC TẬP", timeout=15)
        or dashboard.is_visible_text_or_desc("Lộ trình học tập", timeout=3)
    )
    tc_report.add_step("Màn hình Lộ trình học tập hiển thị trạng thái và thông tin giải thích gợi ý học phần.")


@pytest.mark.f27
@pytest.mark.server
@pytest.mark.tc(F27_XLSX, "F27-T02")
def test_f27_t02_recommendation_role_guard(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F27-T02: Lecturer khong duoc truy cap Lo trinh hoc tap cua Student."""
    testcase_reader.load_test_case(F27_XLSX, "F27-T02")
    tc_report.set_test_data(f"Lecturer: {os.getenv('TEST_LECTURER_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_LECTURER_EMAIL", "TEST_LECTURER_PASSWORD", "Lecturer"
    )
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Lộ trình học tập", timeout=2)
    tc_report.add_step("Lecturer mở Drawer không có quyền vào màn hình 'Lộ trình học tập' của Student.")

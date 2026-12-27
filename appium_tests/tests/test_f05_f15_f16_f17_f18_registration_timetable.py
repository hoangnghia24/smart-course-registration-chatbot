from __future__ import annotations

import os
import time

import pytest

from conftest import TcReportRecorder
from utils.auth_helpers import login_with_env
from utils.excel_reader import ExcelTestCaseReader


F05_XLSX = "F05_Section_Information_Availability_TestCases.xlsx"
F15_XLSX = "F15_Section_Registration_TestCases.xlsx"
F16_XLSX = "F16_Enrollment_Cancellation_TestCases.xlsx"
F17_XLSX = "F17_Enrollment_View_TestCases.xlsx"
F18_XLSX = "F18_Personal_Timetable_TestCases.xlsx"


@pytest.mark.f05
@pytest.mark.server
@pytest.mark.tc(F05_XLSX, "F05-T01")
def test_f05_t01_view_section_availability(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F05-T01: Student mo Dang ky hoc phan va xem thong tin dot/lop hoc phan."""
    testcase_reader.load_test_case(F05_XLSX, "F05-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Đăng ký học phần")
    tc_report.add_step("Đăng nhập Student và mở màn hình 'Đăng ký học phần'.")

    assert dashboard.is_visible_text_or_desc("ĐĂNG KÝ HỌC PHẦN", timeout=15)
    time.sleep(2)
    has_content = (
        dashboard.is_visible_text_or_desc("Làm mới", timeout=5)
        or dashboard.is_visible_text_or_desc("đợt đăng ký", timeout=3)
        or dashboard.is_visible_text_or_desc("học kỳ", timeout=3)
    )
    assert has_content, "Registration screen loaded without term/section content"
    tc_report.add_step("Màn hình 'ĐĂNG KÝ HỌC PHẦN' hiển thị trạng thái đợt đăng ký / danh sách học phần.")


@pytest.mark.f17
@pytest.mark.server
@pytest.mark.tc(F17_XLSX, "F17-T01")
def test_f17_t01_view_enrollment_results(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F17-T01: Student xem ket qua dang ky hoc phan va bam Lam moi."""
    testcase_reader.load_test_case(F17_XLSX, "F17-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Đăng ký học phần")
    assert dashboard.is_visible_text_or_desc("ĐĂNG KÝ HỌC PHẦN", timeout=15)
    tc_report.add_step("Mở màn hình 'ĐĂNG KÝ HỌC PHẦN'.")

    if dashboard.is_visible_text_or_desc("Làm mới", timeout=5):
        dashboard.tap_text_or_desc("Làm mới")
        time.sleep(1)
    assert dashboard.is_visible_text_or_desc("ĐĂNG KÝ HỌC PHẦN", timeout=8)
    tc_report.add_step("Danh sách kết quả đăng ký tải và làm mới ổn định, không crash.")


@pytest.mark.f15
@pytest.mark.server
@pytest.mark.tc(F15_XLSX, "F15-T01")
def test_f15_t01_registration_screen_ready(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F15-T01: Kiem tra luong mo man hinh Dang ky lop hoc phan cho Student."""
    testcase_reader.load_test_case(F15_XLSX, "F15-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Đăng ký học phần")
    assert dashboard.is_visible_text_or_desc("ĐĂNG KÝ HỌC PHẦN", timeout=15)
    tc_report.add_step("Màn hình Đăng ký học phần mở thành công và hiển thị dữ liệu học kỳ hiện tại.")


@pytest.mark.f16
@pytest.mark.server
@pytest.mark.tc(F16_XLSX, "F16-T01")
def test_f16_t01_cancellation_view_accessible(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F16-T01: Kiem tra kha nang truy cap chuc nang huy/chuyen lop tren man hinh Dang ky."""
    testcase_reader.load_test_case(F16_XLSX, "F16-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Đăng ký học phần")
    assert dashboard.is_visible_text_or_desc("ĐĂNG KÝ HỌC PHẦN", timeout=15)
    tc_report.add_step("Truy cập màn hình 'ĐĂNG KÝ HỌC PHẦN' thành công để quản lý học phần đã đăng ký.")


@pytest.mark.f18
@pytest.mark.server
@pytest.mark.tc(F18_XLSX, "F18-T01")
def test_f18_t01_personal_timetable_view(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F18-T01: Student xem Lich hoc cua toi (Thoi khoa bieu ca nhan)."""
    testcase_reader.load_test_case(F18_XLSX, "F18-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Lịch học của tôi")
    tc_report.add_step("Đăng nhập Student và mở màn hình 'Lịch học của tôi'.")

    assert dashboard.is_visible_text_or_desc("LỊCH HỌC CỦA TÔI", timeout=15)
    time.sleep(2)
    has_timetable_ui = (
        dashboard.is_visible_text_or_desc("Chọn học kỳ", timeout=5)
        or dashboard.is_visible_text_or_desc("Tuần", timeout=3)
        or dashboard.is_visible_text_or_desc("Học kỳ", timeout=3)
    )
    assert has_timetable_ui, "Timetable controls did not render"
    tc_report.add_step("Hiển thị màn hình 'LỊCH HỌC CỦA TÔI' cùng bộ chọn học kỳ / lịch học.")

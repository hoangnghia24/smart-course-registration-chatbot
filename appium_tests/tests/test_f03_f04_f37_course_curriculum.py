from __future__ import annotations

import os
import time

import pytest

from conftest import TcReportRecorder
from pages.course_lookup_page import CourseLookupPage
from pages.curriculum_page import CurriculumPage
from utils.auth_helpers import login_with_env
from utils.excel_reader import ExcelTestCaseReader


F03_XLSX = "F03_Course_Search_View_TestCases.xlsx"
F04_XLSX = "F04_Curriculum_View_TestCases.xlsx"
F37_XLSX = "F37_Curriculum_Course_Filtering_TestCases.xlsx"


def _login_as_student(driver):
    return login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )


@pytest.mark.f03
@pytest.mark.server
@pytest.mark.tc(F03_XLSX, "F03-T01")
def test_f03_t01_search_course_valid_keyword(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F03-T01: Student mo Tra cuu hoc phan va tim kiem mon hoc hop le."""
    testcase_reader.load_test_case(F03_XLSX, "F03-T01")
    query = "Phân tích"
    tc_report.set_test_data(
        f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')} | Từ khóa tìm kiếm: '{query}'"
    )

    dashboard = _login_as_student(driver)
    dashboard.open_drawer_screen(CourseLookupPage.SCREEN_TITLE)
    course_page = CourseLookupPage(driver)
    course_page.wait_until_loaded()
    tc_report.add_step("Đăng nhập Student và mở màn hình 'Tra cứu học phần'.")

    course_page.search(query)
    time.sleep(2)
    assert course_page.is_visible_text_or_desc(query, timeout=10)
    tc_report.add_step(f"Nhập '{query}', hệ thống hiển thị danh sách học phần phù hợp.")


@pytest.mark.f03
@pytest.mark.server
@pytest.mark.tc(F03_XLSX, "F03-T03")
def test_f03_t03_search_course_no_result_and_clear(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F03-T03: Tim kiem tu khoa khong ton tai va xoa tu khoa."""
    testcase_reader.load_test_case(F03_XLSX, "F03-T03")
    bad_query = "ZZZ_KHONG_TON_TAI_999"
    tc_report.set_test_data(
        f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')} | Từ khóa không tồn tại: '{bad_query}'"
    )

    dashboard = _login_as_student(driver)
    dashboard.open_drawer_screen(CourseLookupPage.SCREEN_TITLE)
    course_page = CourseLookupPage(driver)
    course_page.wait_until_loaded()
    tc_report.add_step("Mở màn hình 'Tra cứu học phần'.")

    course_page.search(bad_query)
    time.sleep(2)
    assert course_page.is_visible_text_or_desc("Tìm kiếm học phần")
    tc_report.add_step(f"Nhập '{bad_query}'; app xử lý trường hợp rỗng ổn định, không crash.")

    course_page.clear_search()
    tc_report.add_step("Bấm 'Xóa từ khóa', ô tìm kiếm được làm sạch.")


@pytest.mark.f04
@pytest.mark.server
@pytest.mark.tc(F04_XLSX, "F04-T01")
def test_f04_t01_view_curriculum_program(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F04-T01: Student xem Chuong trinh dao tao cua nganh."""
    testcase_reader.load_test_case(F04_XLSX, "F04-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = _login_as_student(driver)
    dashboard.open_drawer_screen(CurriculumPage.SCREEN_TITLE)
    curriculum_page = CurriculumPage(driver)
    curriculum_page.wait_until_loaded()
    tc_report.add_step("Đăng nhập Student và mở màn hình 'Chương trình đào tạo'.")

    assert curriculum_page.is_visible_text_or_desc("Học phần theo khối kiến thức", timeout=15)
    assert curriculum_page.is_visible_text_or_desc("Mã CTĐT:", timeout=5)
    tc_report.add_step("Hiển thị thông tin Chương trình đào tạo ('Mã CTĐT', 'Học phần theo khối kiến thức') và danh sách môn.")


@pytest.mark.f37
@pytest.mark.server
@pytest.mark.tc(F37_XLSX, "F37-T01")
def test_f37_t01_curriculum_course_filter_bar(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F37-T01: Kiem tra bo loc mon hoc theo nhom kien thuc trong Tra cuu hoc phan."""
    testcase_reader.load_test_case(F37_XLSX, "F37-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = _login_as_student(driver)
    dashboard.open_drawer_screen(CourseLookupPage.SCREEN_TITLE)
    course_page = CourseLookupPage(driver)
    course_page.wait_until_loaded()
    tc_report.add_step("Mở màn hình 'Tra cứu học phần'.")

    assert course_page.is_visible_text_or_desc(CourseLookupPage.RESET_FILTERS_TEXT, timeout=10)
    course_page.tap_text_or_desc(CourseLookupPage.RESET_FILTERS_TEXT)
    tc_report.add_step("Bộ lọc CTĐT/nhóm kiến thức hiển thị và thao tác 'Đặt lại bộ lọc' hoạt động bình thường.")

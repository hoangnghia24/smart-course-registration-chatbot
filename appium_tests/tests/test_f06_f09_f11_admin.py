from __future__ import annotations

import os
import time

import pytest

from conftest import TcReportRecorder
from utils.auth_helpers import login_with_env
from utils.excel_reader import ExcelTestCaseReader


F06_XLSX = "F06_Course_Catalog_Management_TestCases.xlsx"
F09_XLSX = "F09_Academic_Term_TestCases.xlsx"
F11_XLSX = "F11_Section_Management_TestCases.xlsx"


@pytest.mark.f06
@pytest.mark.server
@pytest.mark.tc(F06_XLSX, "F06-T01")
def test_f06_t01_admin_course_catalog_management(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F06-T01: Admin mo Quan ly mon hoc va tim kiem danh muc mon hoc."""
    testcase_reader.load_test_case(F06_XLSX, "F06-T01")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin"
    )
    dashboard.open_drawer_screen("Quản lý môn học")
    tc_report.add_step("Đăng nhập Admin và mở màn hình 'Quản lý môn học'.")

    assert dashboard.is_visible_text_or_desc("QUẢN LÝ MÔN HỌC", timeout=15)
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("Tìm kiếm", timeout=5)
    tc_report.add_step("Hiển thị danh mục môn học và công cụ tìm kiếm/thêm môn học cho Admin.")


@pytest.mark.f09
@pytest.mark.server
@pytest.mark.tc(F09_XLSX, "F09-T01")
def test_f09_t01_admin_academic_term_management(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F09-T01: Admin mo Quan ly hoc ky va xem danh sach hoc ky."""
    testcase_reader.load_test_case(F09_XLSX, "F09-T01")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin"
    )
    dashboard.open_drawer_screen("Quản lý học kỳ")
    tc_report.add_step("Đăng nhập Admin và mở màn hình 'Quản lý học kỳ'.")

    assert dashboard.is_visible_text_or_desc("QUẢN LÝ HỌC KỲ", timeout=15)
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("Thêm học kỳ", timeout=8)
    tc_report.add_step("Hiển thị danh sách học kỳ và nút 'Thêm học kỳ'.")


@pytest.mark.f11
@pytest.mark.server
@pytest.mark.tc(F11_XLSX, "F11-T01")
def test_f11_t01_admin_section_management(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F11-T01: Admin mo Quan ly lop hoc phan."""
    testcase_reader.load_test_case(F11_XLSX, "F11-T01")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin"
    )
    dashboard.open_drawer_screen("Quản lý lớp học phần")
    tc_report.add_step("Đăng nhập Admin và mở màn hình 'Quản lý lớp học phần'.")

    assert dashboard.is_visible_text_or_desc("QUẢN LÝ LỚP HỌC PHẦN", timeout=15)
    tc_report.add_step("Màn hình 'QUẢN LÝ LỚP HỌC PHẦN' hiển thị ổn định cho Admin.")

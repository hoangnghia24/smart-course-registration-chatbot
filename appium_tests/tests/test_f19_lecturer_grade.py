from __future__ import annotations

import os
import time

import pytest

from conftest import TcReportRecorder
from utils.auth_helpers import login_with_env
from utils.excel_reader import ExcelTestCaseReader


F19_XLSX = "F19_Grade_Entry_Lock_TestCases.xlsx"


@pytest.mark.f19
@pytest.mark.server
@pytest.mark.tc(F19_XLSX, "F19-T01")
def test_f19_t01_lecturer_sections_and_grade_entry(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F19-T01: Lecturer mo Quan ly lop hoc phan / nhap diem."""
    testcase_reader.load_test_case(F19_XLSX, "F19-T01")
    tc_report.set_test_data(f"Lecturer: {os.getenv('TEST_LECTURER_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_LECTURER_EMAIL", "TEST_LECTURER_PASSWORD", "Lecturer"
    )
    dashboard.open_drawer_screen("Quản lý lớp học phần / nhập điểm")
    tc_report.add_step("Đăng nhập Lecturer và mở màn hình 'Quản lý lớp học phần / nhập điểm'.")

    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("QUẢN LÝ LỚP HỌC PHẦN", timeout=15)
    tc_report.add_step("Hiển thị màn hình quản lý lớp học phần / nhập điểm của giảng viên.")


@pytest.mark.f19
@pytest.mark.server
@pytest.mark.tc(F19_XLSX, "F19-T02")
def test_f19_t02_lecturer_teaching_schedule(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F19-T02: Lecturer xem Lich giang day."""
    testcase_reader.load_test_case(F19_XLSX, "F19-T02")
    tc_report.set_test_data(f"Lecturer: {os.getenv('TEST_LECTURER_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_LECTURER_EMAIL", "TEST_LECTURER_PASSWORD", "Lecturer"
    )
    dashboard.open_drawer_screen("Lịch giảng dạy")
    tc_report.add_step("Đăng nhập Lecturer và mở màn hình 'Lịch giảng dạy'.")

    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("LỊCH GIẢNG DẠY", timeout=15)
    tc_report.add_step("Hiển thị màn hình 'LỊCH GIẢNG DẠY' cho giảng viên.")

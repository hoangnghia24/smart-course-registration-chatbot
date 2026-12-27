from __future__ import annotations

import os
import time

import pytest

from conftest import TcReportRecorder
from utils.auth_helpers import login_with_env
from utils.excel_reader import ExcelTestCaseReader


F20_XLSX = "F20_Academic_Progress_TestCases.xlsx"
F21_XLSX = "F21_Transcript_View_TestCases.xlsx"
F23_XLSX = "F23_Curriculum_Progress_TestCases.xlsx"


@pytest.mark.f20
@pytest.mark.server
@pytest.mark.tc(F20_XLSX, "F20-T01")
def test_f20_t01_view_academic_progress(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F20-T01: Student xem tien do hoc tap tren man hinh Ket qua hoc tap."""
    testcase_reader.load_test_case(F20_XLSX, "F20-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Kết quả học tập")
    tc_report.add_step("Đăng nhập Student và mở màn hình 'Kết quả học tập'.")

    assert dashboard.is_visible_text_or_desc("KẾT QUẢ HỌC TẬP", timeout=15)
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("Tất cả học kỳ theo CTĐT", timeout=10)
    tc_report.add_step("Hiển thị 'KẾT QUẢ HỌC TẬP' và bộ lọc 'Tất cả học kỳ theo CTĐT'.")


@pytest.mark.f21
@pytest.mark.server
@pytest.mark.tc(F21_XLSX, "F21-T01")
def test_f21_t01_view_transcript(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F21-T01: Student xem bang diem hoc phan."""
    testcase_reader.load_test_case(F21_XLSX, "F21-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Kết quả học tập")
    assert dashboard.is_visible_text_or_desc("KẾT QUẢ HỌC TẬP", timeout=15)
    tc_report.add_step("Mở màn hình 'KẾT QUẢ HỌC TẬP' thành công.")

    time.sleep(2)
    has_grade_info = (
        dashboard.is_visible_text_or_desc("GPA", timeout=5)
        or dashboard.is_visible_text_or_desc("tín chỉ", timeout=3)
        or dashboard.is_visible_text_or_desc("Tất cả học kỳ", timeout=3)
    )
    assert has_grade_info, "Transcript/GPA summary not visible"
    tc_report.add_step("Hiển thị thông tin bảng điểm / GPA / tín chỉ của sinh viên.")


@pytest.mark.f23
@pytest.mark.server
@pytest.mark.tc(F23_XLSX, "F23-T01")
def test_f23_t01_curriculum_progress_filter(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F23-T01: Student xem tien do CTĐT va mo bo loc hoc ky."""
    testcase_reader.load_test_case(F23_XLSX, "F23-T01")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(
        driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student"
    )
    dashboard.open_drawer_screen("Kết quả học tập")
    assert dashboard.is_visible_text_or_desc("KẾT QUẢ HỌC TẬP", timeout=15)
    tc_report.add_step("Mở màn hình 'KẾT QUẢ HỌC TẬP'.")

    dashboard.tap_text_or_desc("Tất cả học kỳ theo CTĐT")
    time.sleep(1)
    assert dashboard.is_visible_text_or_desc("Học kỳ", timeout=5)
    tc_report.add_step("Mở dropdown lọc học kỳ theo CTĐT thành công.")

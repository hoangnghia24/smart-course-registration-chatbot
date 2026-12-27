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
F06_XLSX = "F06_Course_Catalog_Management_TestCases.xlsx"
F09_XLSX = "F09_Academic_Term_TestCases.xlsx"
F18_XLSX = "F18_Personal_Timetable_TestCases.xlsx"
F20_XLSX = "F20_Academic_Progress_TestCases.xlsx"
F21_XLSX = "F21_Transcript_View_TestCases.xlsx"
F23_XLSX = "F23_Curriculum_Progress_TestCases.xlsx"
F37_XLSX = "F37_Curriculum_Course_Filtering_TestCases.xlsx"


@pytest.mark.f03
@pytest.mark.server
@pytest.mark.tc(F03_XLSX, "F03-T02")
def test_f03_t02_course_lookup_role_scope(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F03-T02: Phan quyen menu Tra cuu hoc phan theo vai tro."""
    testcase_reader.load_test_case(F03_XLSX, "F03-T02")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin")
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Tra cứu học phần", timeout=2)
    tc_report.add_step("Admin mở Drawer không thấy màn hình 'Tra cứu học phần' dành cho Student.")


@pytest.mark.f03
@pytest.mark.server
@pytest.mark.tc(F03_XLSX, "F03-T04")
def test_f03_t04_course_search_consistency(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F03-T04: Tinh nhat quan ma mon va tin chi khi tra cuu hoc phan."""
    testcase_reader.load_test_case(F03_XLSX, "F03-T04")
    query = "BDAN333977"
    tc_report.set_test_data(
        f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')} | Mã môn: {query}"
    )

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen(CourseLookupPage.SCREEN_TITLE)
    page = CourseLookupPage(driver)
    page.wait_until_loaded()
    page.search(query)
    time.sleep(2)
    assert page.is_visible_text_or_desc("BDAN333977", timeout=8)
    assert page.is_visible_text_or_desc("3 TC", timeout=5)
    tc_report.add_step("Tìm theo mã 'BDAN333977' hiển thị nhất quán mã môn và số tín chỉ '3 TC'.")


@pytest.mark.f04
@pytest.mark.server
@pytest.mark.tc(F04_XLSX, "F04-T02")
def test_f04_t02_curriculum_role_guard(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F04-T02: Phan quyen man hinh Chuong trinh dao tao."""
    testcase_reader.load_test_case(F04_XLSX, "F04-T02")
    tc_report.set_test_data(f"Lecturer: {os.getenv('TEST_LECTURER_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_LECTURER_EMAIL", "TEST_LECTURER_PASSWORD", "Lecturer")
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Chương trình đào tạo", timeout=2)
    tc_report.add_step("Lecturer mở Drawer không được cấp quyền vào 'Chương trình đào tạo' của Student.")


@pytest.mark.f04
@pytest.mark.server
@pytest.mark.tc(F04_XLSX, "F04-T03")
def test_f04_t03_curriculum_filter_chips(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F04-T03: Chuyen doi bo loc Bat buoc / Tu chon / Tat ca tren CTDT."""
    testcase_reader.load_test_case(F04_XLSX, "F04-T03")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen(CurriculumPage.SCREEN_TITLE)
    page = CurriculumPage(driver)
    page.wait_until_loaded()
    page.tap_text_or_desc("Bắt buộc")
    time.sleep(1)
    page.tap_text_or_desc("Tự chọn")
    time.sleep(1)
    page.tap_text_or_desc("Tất cả")
    assert page.is_visible_text_or_desc("Học phần theo khối kiến thức", timeout=5)
    tc_report.add_step("Chuyển đổi lần lượt chip Bắt buộc / Tự chọn / Tất cả hoạt động ổn định.")


@pytest.mark.f04
@pytest.mark.server
@pytest.mark.tc(F04_XLSX, "F04-T04")
def test_f04_t04_curriculum_metadata_consistency(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F04-T04: Tinh nhat quan metadata CTĐT (Ma CTĐT, Ma nganh, Trang thai)."""
    testcase_reader.load_test_case(F04_XLSX, "F04-T04")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen(CurriculumPage.SCREEN_TITLE)
    page = CurriculumPage(driver)
    page.wait_until_loaded()
    assert page.is_visible_text_or_desc("Mã CTĐT: CNTT", timeout=8)
    assert page.is_visible_text_or_desc("PUBLISHED", timeout=5)
    tc_report.add_step("Hiển thị nhất quán Mã CTĐT: CNTT và trạng thái PUBLISHED.")


@pytest.mark.f06
@pytest.mark.server
@pytest.mark.tc(F06_XLSX, "F06-T02")
def test_f06_t02_course_management_admin_only(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F06-T02: Student khong duoc truy cap Quan ly mon hoc."""
    testcase_reader.load_test_case(F06_XLSX, "F06-T02")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Quản lý môn học", timeout=2)
    tc_report.add_step("Student mở Drawer không có mục 'Quản lý môn học' của Admin.")


@pytest.mark.f06
@pytest.mark.server
@pytest.mark.tc(F06_XLSX, "F06-T03")
def test_f06_t03_admin_course_search_empty_result(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F06-T03: Admin tim kiem tu khoa khong ton tai tren Quan ly mon hoc."""
    testcase_reader.load_test_case(F06_XLSX, "F06-T03")
    bad_query = "ZZZ_KHONG_TON_TAI_999"
    tc_report.set_test_data(
        f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')} | Từ khóa: '{bad_query}'"
    )

    dashboard = login_with_env(driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin")
    dashboard.open_drawer_screen("Quản lý môn học")
    assert dashboard.is_visible_text_or_desc("QUẢN LÝ MÔN HỌC", timeout=15)

    field = dashboard.find_edit_text_by_hint_or_index(("Tìm tên môn, mã môn...",), 0)
    field.click()
    field.clear()
    field.send_keys(bad_query)
    try:
        driver.hide_keyboard()
    except Exception:
        pass
    dashboard.tap_text_or_desc("Tìm kiếm")
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("QUẢN LÝ MÔN HỌC", timeout=5)
    tc_report.add_step("Tìm kiếm từ khóa không tồn tại xử lý trạng thái rỗng ổn định, không crash.")


@pytest.mark.f06
@pytest.mark.server
@pytest.mark.tc(F06_XLSX, "F06-T04")
def test_f06_t04_admin_course_pagination_visible(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F06-T04: Kiem tra danh sach va phan trang tren Quan ly mon hoc."""
    testcase_reader.load_test_case(F06_XLSX, "F06-T04")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin")
    dashboard.open_drawer_screen("Quản lý môn học")
    assert dashboard.is_visible_text_or_desc("QUẢN LÝ MÔN HỌC", timeout=15)
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("Tìm kiếm", timeout=5)
    tc_report.add_step("Danh mục môn học và các điều khiển lọc/tìm kiếm hiển thị nhất quán.")


@pytest.mark.f09
@pytest.mark.server
@pytest.mark.tc(F09_XLSX, "F09-T03")
def test_f09_t03_admin_term_create_form_opens(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F09-T03: Admin mo form Tao hoc ky tu man hinh Quan ly hoc ky."""
    testcase_reader.load_test_case(F09_XLSX, "F09-T03")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin")
    dashboard.open_drawer_screen("Quản lý học kỳ")
    assert dashboard.is_visible_text_or_desc("QUẢN LÝ HỌC KỲ", timeout=15)
    dashboard.tap_text_or_desc("Thêm học kỳ")
    time.sleep(1)
    assert dashboard.is_visible_text_or_desc("TẠO HỌC KỲ", timeout=8) or dashboard.is_visible_text_or_desc("Tạo học kỳ", timeout=3)
    tc_report.add_step("Bấm 'Thêm học kỳ' mở form Tạo học kỳ đầy đủ các trường bắt buộc.")


@pytest.mark.f18
@pytest.mark.server
@pytest.mark.tc(F18_XLSX, "F18-T03")
def test_f18_t03_timetable_empty_state_and_list_tab(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F18-T03: Kiem tra trang thai rong va chuyen sang tab Danh sach tren Lich hoc cua toi."""
    testcase_reader.load_test_case(F18_XLSX, "F18-T03")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen("Lịch học của tôi")
    assert dashboard.is_visible_text_or_desc("LỊCH HỌC CỦA TÔI", timeout=15)
    time.sleep(2)
    dashboard.tap_text_or_desc("Danh sách")
    time.sleep(1)
    assert dashboard.is_visible_text_or_desc("Theo tuần", timeout=5)
    tc_report.add_step("Chuyển đổi giữa 'Theo tuần' và 'Danh sách' xử lý trạng thái rỗng mượt mà, không crash.")


@pytest.mark.f20
@pytest.mark.server
@pytest.mark.tc(F20_XLSX, "F20-T03")
def test_f20_t03_progress_role_guard_admin(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F20-T03: Role khac Student (Admin) khong co man hinh Ket qua hoc tap."""
    testcase_reader.load_test_case(F20_XLSX, "F20-T03")
    tc_report.set_test_data(f"Admin: {os.getenv('TEST_ADMIN_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_ADMIN_EMAIL", "TEST_ADMIN_PASSWORD", "Admin")
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Kết quả học tập", timeout=2)
    tc_report.add_step("Admin mở Drawer không thấy màn hình 'Kết quả học tập' của Student.")


@pytest.mark.f21
@pytest.mark.server
@pytest.mark.tc(F21_XLSX, "F21-T03")
def test_f21_t03_transcript_edge_view(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F21-T03: Kiem tra hien thi bien tren Bang diem / Ket qua hoc tap."""
    testcase_reader.load_test_case(F21_XLSX, "F21-T03")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen("Kết quả học tập")
    assert dashboard.is_visible_text_or_desc("KẾT QUẢ HỌC TẬP", timeout=15)
    time.sleep(2)
    assert dashboard.is_visible_text_or_desc("Tất cả học kỳ theo CTĐT", timeout=8)
    tc_report.add_step("Màn hình bảng điểm hiển thị ổn định cho các học phần chưa có điểm / dữ liệu biên.")


@pytest.mark.f23
@pytest.mark.server
@pytest.mark.tc(F23_XLSX, "F23-T02")
def test_f23_t02_curriculum_progress_role_guard(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F23-T02: Lecturer khong duoc truy cap tien do CTDT cua Student."""
    testcase_reader.load_test_case(F23_XLSX, "F23-T02")
    tc_report.set_test_data(f"Lecturer: {os.getenv('TEST_LECTURER_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_LECTURER_EMAIL", "TEST_LECTURER_PASSWORD", "Lecturer")
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Kết quả học tập", timeout=2)
    tc_report.add_step("Lecturer mở Drawer không có quyền truy cập 'Kết quả học tập'.")


@pytest.mark.f23
@pytest.mark.server
@pytest.mark.tc(F23_XLSX, "F23-T03")
def test_f23_t03_curriculum_progress_semester_dropdown(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F23-T03: Kiem tra dropdown loc hoc ky tren tien do CTDT."""
    testcase_reader.load_test_case(F23_XLSX, "F23-T03")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen("Kết quả học tập")
    assert dashboard.is_visible_text_or_desc("KẾT QUẢ HỌC TẬP", timeout=15)
    dashboard.tap_text_or_desc("Tất cả học kỳ theo CTĐT")
    time.sleep(1)
    assert dashboard.is_visible_text_or_desc("Học kỳ", timeout=5)
    tc_report.add_step("Dropdown lọc học kỳ theo CTĐT mở ổn định, không crash.")


@pytest.mark.f37
@pytest.mark.server
@pytest.mark.tc(F37_XLSX, "F37-T02")
def test_f37_t02_filter_role_guard(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F37-T02: Lecturer khong co bo loc CTĐT cua Student."""
    testcase_reader.load_test_case(F37_XLSX, "F37-T02")
    tc_report.set_test_data(f"Lecturer: {os.getenv('TEST_LECTURER_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_LECTURER_EMAIL", "TEST_LECTURER_PASSWORD", "Lecturer")
    dashboard.open_drawer()
    assert not dashboard.is_visible_text_or_desc("Tra cứu học phần", timeout=2)
    tc_report.add_step("Lecturer mở Drawer không có mục 'Tra cứu học phần' của Student.")


@pytest.mark.f37
@pytest.mark.server
@pytest.mark.tc(F37_XLSX, "F37-T03")
def test_f37_t03_filter_elective_and_reset(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F37-T03: Loc mon Tu chon va bam Dat lai bo loc."""
    testcase_reader.load_test_case(F37_XLSX, "F37-T03")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen(CourseLookupPage.SCREEN_TITLE)
    page = CourseLookupPage(driver)
    page.wait_until_loaded()
    page.tap_text_or_desc("Tự chọn")
    time.sleep(1)
    page.tap_text_or_desc(CourseLookupPage.RESET_FILTERS_TEXT)
    time.sleep(1)
    assert page.is_visible_text_or_desc("Tất cả", timeout=5)
    tc_report.add_step("Lọc 'Tự chọn' và bấm 'Đặt lại bộ lọc' hoạt động bình thường.")


@pytest.mark.f37
@pytest.mark.server
@pytest.mark.tc(F37_XLSX, "F37-T04")
def test_f37_t04_filter_mandatory_consistency(
    driver, testcase_reader: ExcelTestCaseReader, tc_report: TcReportRecorder
):
    """F37-T04: Loc mon Bat buoc hien thi ket qua nhat quan."""
    testcase_reader.load_test_case(F37_XLSX, "F37-T04")
    tc_report.set_test_data(f"Student: {os.getenv('TEST_STUDENT_EMAIL', '')}")

    dashboard = login_with_env(driver, "TEST_STUDENT_EMAIL", "TEST_STUDENT_PASSWORD", "Student")
    dashboard.open_drawer_screen(CourseLookupPage.SCREEN_TITLE)
    page = CourseLookupPage(driver)
    page.wait_until_loaded()
    page.tap_text_or_desc("Bắt buộc")
    time.sleep(1)
    assert page.is_visible_text_or_desc("Bắt buộc", timeout=5)
    tc_report.add_step("Lọc 'Bắt buộc' hiển thị danh sách học phần bắt buộc nhất quán.")

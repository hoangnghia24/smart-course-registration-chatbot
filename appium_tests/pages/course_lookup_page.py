from __future__ import annotations

from appium.webdriver.common.appiumby import AppiumBy

from pages.base_page import BasePage


class CourseLookupPage(BasePage):
    """Page Object for Tra cuu hoc phan (F03 & F37)."""

    SCREEN_TITLE = "Tra cứu học phần"
    LOADED_MARKERS = ("Tìm kiếm học phần", "TRA CỨU HỌC PHẦN")
    SEARCH_HINTS = (
        "Nhập tên, mã học phần hoặc mã lớp",
        "Nhập tên hoặc mã học phần",
    )
    CLEAR_SEARCH_DESC = "Xóa từ khóa"
    ALL_GROUPS_TEXT = "Tất cả nhóm kiến thức"
    RESET_FILTERS_TEXT = "Đặt lại bộ lọc"

    def wait_until_loaded(self) -> None:
        assert any(
            self.is_visible_text_or_desc(marker, timeout=8)
            for marker in self.LOADED_MARKERS
        ), "Course lookup screen 'Tra cứu học phần' did not appear"

    def search(self, query: str) -> None:
        field = self.find_edit_text_by_hint_or_index(self.SEARCH_HINTS, 0)
        field.click()
        field.clear()
        if query:
            field.send_keys(query)
        try:
            self.driver.hide_keyboard()
        except Exception:
            pass

    def clear_search(self) -> None:
        self.driver.find_element(
            AppiumBy.ACCESSIBILITY_ID, self.CLEAR_SEARCH_DESC
        ).click()

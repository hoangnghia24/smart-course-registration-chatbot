from __future__ import annotations

from pages.base_page import BasePage


class CurriculumPage(BasePage):
    """Page Object for Chuong trinh dao tao (F04)."""

    SCREEN_TITLE = "Chương trình đào tạo"
    LOADED_MARKERS = ("CHƯƠNG TRÌNH ĐÀO TẠO", "Chương trình đào tạo")

    def wait_until_loaded(self) -> None:
        assert any(
            self.is_visible_text_or_desc(marker, timeout=8)
            for marker in self.LOADED_MARKERS
        ), "Curriculum screen 'Chương trình đào tạo' did not appear"

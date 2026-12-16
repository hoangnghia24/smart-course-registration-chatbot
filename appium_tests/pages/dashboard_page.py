from __future__ import annotations

from appium.webdriver.common.appiumby import AppiumBy
from selenium.common.exceptions import TimeoutException
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

from pages.base_page import BasePage


class DashboardPage(BasePage):
    """Page Object for authenticated dashboards (Student / Lecturer / Admin)."""

    SIGN_OUT_TEXT = "Đăng xuất"
    LOGIN_HEADER = "Chào mừng trở lại!"

    def is_logged_in(self, timeout: int = 15) -> bool:
        xpath = (
            f'//*[contains(@text, "{self.LOGIN_HEADER}") '
            f'or contains(@content-desc, "{self.LOGIN_HEADER}")]'
        )
        try:
            WebDriverWait(self.driver, timeout).until(
                EC.invisibility_of_element_located((AppiumBy.XPATH, xpath))
            )
            return True
        except TimeoutException:
            return False

    def open_drawer(self) -> None:
        size = self.driver.get_window_size()
        self.driver.swipe(
            start_x=10,
            start_y=int(size["height"] * 0.5),
            end_x=int(size["width"] * 0.75),
            end_y=int(size["height"] * 0.5),
            duration=300,
        )

    def open_drawer_screen(self, screen_title: str) -> None:
        self.open_drawer()
        self.tap_text_or_desc(screen_title)

    def sign_out(self) -> None:
        if self.is_visible_text_or_desc(self.SIGN_OUT_TEXT, timeout=2):
            self.tap_text_or_desc(self.SIGN_OUT_TEXT)
            return

        self.open_drawer()
        self.tap_text_or_desc(self.SIGN_OUT_TEXT)

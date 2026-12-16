from __future__ import annotations

from appium.webdriver.common.appiumby import AppiumBy
from selenium.webdriver.support import expected_conditions as EC

from pages.base_page import BasePage


class LoginPage(BasePage):
    """Page Object for LoginDemoScreen (F01)."""

    HEADER_TITLE = "Chào mừng trở lại!"
    USERNAME_HINTS = ("Nhập email nhà trường", "Nhập email hoặc mã sinh viên")
    PASSWORD_HINTS = ("Nhập mật khẩu",)
    LOGIN_BUTTON_TEXT = "Đăng nhập"
    FORGOT_PASSWORD_TEXT = "Quên mật khẩu?"
    SHOW_PASSWORD_DESC = "Hiện mật khẩu"
    HIDE_PASSWORD_DESC = "Ẩn mật khẩu"

    ERR_EMPTY_USERNAME = "Vui lòng nhập tài khoản"
    ERR_INVALID_EMAIL = "Vui lòng nhập địa chỉ email hợp lệ"
    ERR_EMPTY_PASSWORD = "Vui lòng nhập mật khẩu"

    def wait_until_loaded(self) -> None:
        assert self.is_visible_text_or_desc(
            self.HEADER_TITLE, timeout=15
        ), "Login screen header 'Chào mừng trở lại!' did not appear"

    def enter_username(self, value: str) -> None:
        field = self.find_edit_text_by_hint_or_index(self.USERNAME_HINTS, 0)
        field.click()
        field.clear()
        if value:
            field.send_keys(value)

    def enter_password(self, value: str) -> None:
        field = self.find_edit_text_by_hint_or_index(self.PASSWORD_HINTS, 1)
        field.click()
        field.clear()
        if value:
            field.send_keys(value)

    def tap_login(self) -> None:
        xpath = (
            '//android.widget.Button[@content-desc="Đăng nhập" or @text="Đăng nhập"]'
        )
        self.wait.until(EC.element_to_be_clickable((AppiumBy.XPATH, xpath))).click()

    def login_as(self, username: str, password: str) -> None:
        self.wait_until_loaded()
        self.enter_username(username)
        self.enter_password(password)
        self.tap_login()

    def toggle_password_visibility(self) -> None:
        try:
            self.driver.find_element(
                AppiumBy.ACCESSIBILITY_ID, self.SHOW_PASSWORD_DESC
            ).click()
        except Exception:
            self.driver.find_element(
                AppiumBy.ACCESSIBILITY_ID, self.HIDE_PASSWORD_DESC
            ).click()

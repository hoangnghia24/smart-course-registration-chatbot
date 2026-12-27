from __future__ import annotations

from appium.webdriver.common.appiumby import AppiumBy
from appium.webdriver.webdriver import WebDriver
from appium.webdriver.webelement import WebElement
from selenium.common.exceptions import TimeoutException
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait


class BasePage:
    """Shared Appium + Flutter UiAutomator2 helpers."""

    def __init__(self, driver: WebDriver, timeout: int = 12) -> None:
        self.driver = driver
        self.wait = WebDriverWait(driver, timeout)

    def find_by_text_or_desc(self, text: str) -> WebElement:
        xpath = (
            f'//*[contains(@text, "{text}") or contains(@content-desc, "{text}")]'
        )
        return self.wait.until(EC.presence_of_element_located((AppiumBy.XPATH, xpath)))

    def is_visible_text_or_desc(self, text: str, timeout: int = 5) -> bool:
        xpath = (
            f'//*[contains(@text, "{text}") or contains(@content-desc, "{text}")]'
        )
        try:
            WebDriverWait(self.driver, timeout).until(
                EC.visibility_of_element_located((AppiumBy.XPATH, xpath))
            )
            return True
        except TimeoutException:
            return False

    def find_edit_text_by_hint_or_index(
        self, hints: tuple[str, ...], fallback_index: int
    ) -> WebElement:
        for hint in hints:
            xpath = (
                f'//android.widget.EditText[contains(@hint, "{hint}") '
                f'or contains(@text, "{hint}") '
                f'or contains(@content-desc, "{hint}")]'
            )
            matches = self.driver.find_elements(AppiumBy.XPATH, xpath)
            if matches:
                return matches[0]

        edit_texts = self.wait.until(
            lambda d: d.find_elements(AppiumBy.CLASS_NAME, "android.widget.EditText")
        )
        if fallback_index < len(edit_texts):
            return edit_texts[fallback_index]
        raise AssertionError(
            f"EditText not found for hints={hints} or index={fallback_index}"
        )

    def tap_text_or_desc(self, text: str) -> None:
        el = self.find_by_text_or_desc(text)
        el.click()

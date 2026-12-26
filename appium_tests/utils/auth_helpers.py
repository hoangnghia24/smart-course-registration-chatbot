from __future__ import annotations

import os

import pytest

from pages.dashboard_page import DashboardPage
from pages.login_page import LoginPage


def login_with_env(
    driver, email_env: str, password_env: str, role_label: str
) -> DashboardPage:
    email = os.getenv(email_env, "").strip()
    password = os.getenv(password_env, "").strip()
    if not email or not password:
        pytest.skip(f"Missing {email_env}/{password_env} in appium_tests/.env")

    login = LoginPage(driver)
    dashboard = DashboardPage(driver)
    login.login_as(email, password)
    assert dashboard.is_logged_in(timeout=15), (
        f"Expected {role_label} dashboard after login"
    )
    return dashboard

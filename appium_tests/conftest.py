from __future__ import annotations

from datetime import datetime
import os
from pathlib import Path
from typing import Generator

from appium import webdriver
from appium.options.android import UiAutomator2Options
from dotenv import load_dotenv
import pytest

from utils.excel_reader import ExcelTestCaseReader
from utils.jira_reporter import JiraReporter


ROOT_DIR = Path(__file__).resolve().parent
REPORTS_DIR = ROOT_DIR / "reports"
SCREENSHOTS_DIR = REPORTS_DIR / "screenshots"

load_dotenv(ROOT_DIR / ".env")

# Ensure local Appium server requests bypass any system HTTP_PROXY
for _no_proxy_key in ("NO_PROXY", "no_proxy"):
    _existing = os.environ.get(_no_proxy_key, "")
    _hosts = {h.strip() for h in _existing.split(",") if h.strip()}
    _hosts.update({"127.0.0.1", "localhost"})
    os.environ[_no_proxy_key] = ",".join(sorted(_hosts))

DEFAULT_APK = (
    ROOT_DIR.parent
    / "smart_course_registration_chatbot_flutter"
    / "build"
    / "app"
    / "outputs"
    / "flutter-apk"
    / "app-debug.apk"
)


class TcReportRecorder:
    """Collects actual step results and test data used during a test run."""

    def __init__(self) -> None:
        self.step_actuals: list[str] = []
        self.test_data_used: str | None = None

    def add_step(self, actual_result: str) -> None:
        self.step_actuals.append(actual_result)

    def set_test_data(self, data_desc: str) -> None:
        self.test_data_used = data_desc


@pytest.fixture(scope="function")
def tc_report(request: pytest.FixtureRequest) -> TcReportRecorder:
    recorder = TcReportRecorder()
    request.node._tc_report = recorder
    return recorder


@pytest.fixture(scope="session")
def testcase_reader() -> ExcelTestCaseReader:
    testcase_dir = os.getenv(
        "TESTCASE_DIR",
        r"C:\Users\LENOVO\Downloads\Testcase_TLCN",
    )
    return ExcelTestCaseReader(testcase_dir)


@pytest.fixture(scope="function")
def driver(request: pytest.FixtureRequest) -> Generator[webdriver.Remote, None, None]:
    options = UiAutomator2Options()
    options.platform_name = "Android"
    options.automation_name = "UiAutomator2"
    options.device_name = os.getenv("ANDROID_DEVICE_NAME", "emulator-5554")

    platform_version = os.getenv("ANDROID_PLATFORM_VERSION", "").strip()
    if platform_version:
        options.platform_version = platform_version

    apk_path = Path(os.getenv("ANDROID_APK_PATH", str(DEFAULT_APK)))
    if apk_path.exists():
        options.app = str(apk_path)

    options.app_package = os.getenv(
        "ANDROID_APP_PACKAGE",
        "com.example.smart_course_registration_chatbot_flutter",
    )
    options.app_activity = os.getenv("ANDROID_APP_ACTIVITY", ".MainActivity")
    options.no_reset = False
    options.auto_grant_permissions = True
    options.new_command_timeout = 120

    server_url = os.getenv("APPIUM_SERVER_URL", "http://127.0.0.1:4723")
    drv = webdriver.Remote(server_url, options=options)
    drv.implicitly_wait(3)

    yield drv

    rep_call = getattr(request.node, "rep_call", None)
    safe_name = request.node.name.replace("/", "_").replace(":", "_")
    screenshot_file = SCREENSHOTS_DIR / f"{safe_name}.png"
    if rep_call and rep_call.failed:
        SCREENSHOTS_DIR.mkdir(parents=True, exist_ok=True)
        drv.save_screenshot(str(screenshot_file))
        if os.getenv("JIRA_AUTO_REPORT", "false").strip().lower() == "true":
            project_key = os.getenv("JIRA_PROJECT_KEY", "SCRC").strip()
            jira_site = os.getenv("JIRA_SITE", "").strip()
            tc_marker = request.node.get_closest_marker("tc")
            tc_id = tc_marker.args[1] if tc_marker and len(tc_marker.args) >= 2 else request.node.name
            err_msg = str(rep_call.longrepr).splitlines()[-1] if rep_call.longrepr else "Appium test failed."
            issue_key = JiraReporter(project_key, site=jira_site).report_failure(
                tc_id=tc_id,
                test_name=request.node.name,
                error_message=err_msg,
                screenshot_path=screenshot_file,
            )
            if issue_key:
                print(f"\n[JIRA] Reported bug for {tc_id} -> {issue_key}")
    elif rep_call and rep_call.passed and screenshot_file.exists():
        screenshot_file.unlink()

    drv.quit()


@pytest.hookimpl(tryfirst=True, hookwrapper=True)
def pytest_runtest_makereport(item: pytest.Item, call: pytest.CallInfo[None]):
    outcome = yield
    rep = outcome.get_result()
    setattr(item, f"rep_{rep.when}", rep)

    tc_marker = item.get_closest_marker("tc")
    if tc_marker and rep.when == "call" and not rep.skipped:
        workbook_name, tc_id = tc_marker.args[:2]
        testcase_dir = os.getenv(
            "TESTCASE_DIR",
            r"C:\Users\LENOVO\Downloads\Testcase_TLCN",
        )
        reader = ExcelTestCaseReader(testcase_dir)
        if rep.passed:
            msg = "Appium test passed on Android emulator."
        else:
            msg = str(rep.longrepr).splitlines()[-1] if rep.longrepr else "Appium test failed."
        recorder: TcReportRecorder | None = getattr(item, "_tc_report", None)
        try:
            reader.write_test_result_in_place(
                workbook_name=workbook_name,
                tc_id=tc_id,
                passed=rep.passed,
                actual_msg=msg,
                step_actuals=recorder.step_actuals if recorder and recorder.step_actuals else None,
                test_data_used=recorder.test_data_used if recorder else None,
            )
        except PermissionError:
            print(
                f"\n[WARN] Cannot write to {workbook_name} ({tc_id}) - close Excel if it is open."
            )


def pytest_sessionfinish(session: pytest.Session, exitstatus: int) -> None:
    """Automatically append each pytest run summary to Moi_truong.txt."""
    if session.config.option.collectonly:
        return

    testcase_dir = Path(
        os.getenv("TESTCASE_DIR", r"C:\Users\LENOVO\Downloads\Testcase_TLCN")
    )
    log_file = testcase_dir / "Moi_truong.txt"
    if not testcase_dir.exists():
        return

    passed = 0
    failed_names: list[str] = []
    skipped = 0

    for item in session.items:
        rep_call = getattr(item, "rep_call", None)
        if rep_call is None:
            continue
        if rep_call.passed:
            passed += 1
        elif rep_call.failed:
            tc_marker = item.get_closest_marker("tc")
            tc_id = (
                tc_marker.args[1]
                if tc_marker and len(tc_marker.args) >= 2
                else item.name
            )
            failed_names.append(f"{tc_id} ({item.name})")
        elif rep_call.skipped:
            skipped += 1

    if passed == 0 and not failed_names and skipped == 0:
        return

    now_str = datetime.now().strftime("%d/%m/%Y %H:%M")
    device = os.getenv("ANDROID_DEVICE_NAME", "emulator-5554")
    appium_url = os.getenv("APPIUM_SERVER_URL", "http://127.0.0.1:4723")
    jira_project = os.getenv("JIRA_PROJECT_KEY", "SCRC")

    lines = [
        "",
        f"[Log tự động - {now_str}]",
        f"- Thiết bị/Máy ảo: LDPlayer ({device}) | Appium: {appium_url} | Jira: {jira_project}",
        f"- Kết quả chạy Appium: {passed} PASS, {len(failed_names)} FAIL, {skipped} SKIP (exit={exitstatus})",
    ]
    if failed_names:
        lines.append(f"- Danh sách FAIL: {', '.join(failed_names)}")

    try:
        with log_file.open("a", encoding="utf-8") as fh:
            fh.write("\n".join(lines) + "\n")
    except OSError:
        pass

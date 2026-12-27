from __future__ import annotations

import json
import os
from pathlib import Path
import subprocess
from typing import Optional


class JiraReporter:
    """Reports Appium test failures to Jira via the Atlassian `twg` CLI."""

    def __init__(
        self,
        project_key: str,
        site: Optional[str] = None,
        twg_bin: Optional[str] = None,
    ) -> None:
        self.project_key = project_key.strip()
        self.site = site.strip() if site else ""
        if twg_bin:
            self.twg_bin = twg_bin
        else:
            local_app_data = os.environ.get("LOCALAPPDATA", "")
            candidate = Path(local_app_data) / "Programs" / "twg" / "bin" / "twg.exe"
            self.twg_bin = str(candidate) if candidate.exists() else "twg"

    def _run_twg(self, args: list[str]) -> subprocess.CompletedProcess[str]:
        env = os.environ.copy()
        env["TWG_AGENT_DEFAULTS"] = "1"
        cmd = [self.twg_bin]
        if self.site:
            cmd.extend(["--site", self.site])
        cmd.extend(args)
        return subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            encoding="utf-8",
            env=env,
            timeout=30,
        )

    def find_open_bug(self, tc_id: str) -> Optional[str]:
        """Return existing open Jira issue key for tc_id if found."""
        jql = (
            f'project = "{self.project_key}" '
            f'AND summary ~ "{tc_id}" '
            f'AND statusCategory != Done '
            f'ORDER BY updated DESC'
        )
        res = self._run_twg(
            ["jira", "workitem", "query", "--jql", jql, "--limit", "1", "-o", "json"]
        )
        if res.returncode != 0 or not res.stdout.strip():
            return None
        try:
            data = json.loads(res.stdout)
            items = data if isinstance(data, list) else data.get("items", [])
            if items and isinstance(items[0], dict):
                return items[0].get("key")
        except Exception:
            return None
        return None

    def report_failure(
        self,
        tc_id: str,
        test_name: str,
        error_message: str,
        screenshot_path: Optional[Path] = None,
    ) -> Optional[str]:
        """Create or comment on a Jira Bug for a failed Appium test."""
        if not self.project_key:
            return None

        existing_key = self.find_open_bug(tc_id)
        description = "\n".join(
            [
                "Môi trường (Environment):",
                "- Android Emulator (LDPlayer), Appium UiAutomator2",
                "- Ứng dụng: Smart Course Registration Chatbot (`com.example.smart_course_registration_chatbot_flutter`)",
                "",
                "Điều kiện tiên quyết (Preconditions):",
                "- Serverpod backend đang chạy và kết nối được database.",
                "- Tài khoản test hợp lệ đã được cấu hình trong `.env`.",
                "",
                "Các bước tái hiện (Steps to reproduce):",
                f"1. Chạy kịch bản tự động Appium `{test_name}` (mã TC: `{tc_id}`).",
                "2. Quan sát màn hình và kiểm tra kết quả mong đợi của test case.",
                "",
                "Kết quả mong đợi (Expected result):",
                f"Test case `{tc_id}` thực hiện thành công và hiển thị đúng dữ liệu/UI theo đặc tả.",
                "",
                "Kết quả thực tế (Actual result):",
                f"{error_message}",
                "",
                "Kết quả test (Test result):",
                f"Fail khi chạy tự động `{tc_id}` (xem ảnh chụp màn hình đính kèm bên dưới).",
            ]
        )

        if existing_key:
            self._run_twg(
                [
                    "jira",
                    "workitem",
                    "comment",
                    "add",
                    "--id",
                    existing_key,
                    "--body",
                    description,
                    "--body-format",
                    "markdown",
                ]
            )
            if screenshot_path and screenshot_path.exists():
                self._run_twg(
                    [
                        "jira",
                        "workitem",
                        "attachment",
                        "upload",
                        "--issue-id",
                        existing_key,
                        "--file",
                        str(screenshot_path),
                    ]
                )
            return existing_key

        summary = f"[Appium][{tc_id}] Lỗi kiểm thử tự động: {test_name}"
        res = self._run_twg(
            [
                "jira",
                "workitem",
                "create",
                "--space",
                self.project_key,
                "--type",
                "Bug",
                "--summary",
                summary,
                "--description",
                description,
                "--description-format",
                "markdown",
                "--labels",
                "appium,tlcn",
                "-o",
                "json",
            ]
        )
        if res.returncode != 0:
            print(f"\n[WARN] Jira create failed for {tc_id}: {res.stderr.strip()}")
            return None

        created_key = None
        try:
            payload = json.loads(res.stdout)
            if isinstance(payload, dict):
                data = payload.get("data")
                if isinstance(data, list) and data:
                    created_key = data[0].get("key")
                elif isinstance(data, dict):
                    created_key = data.get("key")
                created_key = created_key or payload.get("key")
        except Exception:
            pass

        if created_key and screenshot_path and screenshot_path.exists():
            self._run_twg(
                [
                    "jira",
                    "workitem",
                    "attachment",
                    "upload",
                    "--issue-id",
                    created_key,
                    "--file",
                    str(screenshot_path),
                ]
            )
        return created_key or "CREATED"

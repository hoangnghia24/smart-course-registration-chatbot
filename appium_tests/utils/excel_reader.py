from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Optional

import openpyxl
from openpyxl.styles import PatternFill


@dataclass
class TestStep:
    step_number: str
    details: str
    expected: str


@dataclass
class TestCaseSpec:
    test_id: str
    source_file: str
    title: str = ""
    prerequisites: list[str] = field(default_factory=list)
    test_data: list[str] = field(default_factory=list)
    steps: list[TestStep] = field(default_factory=list)


class ExcelTestCaseReader:
    """Reads structured test case specifications from Testcase_TLCN .xlsx files."""

    def __init__(self, testcase_dir: str | Path) -> None:
        self.testcase_dir = Path(testcase_dir)

    def load_test_case(self, workbook_name: str, sheet_name: str) -> TestCaseSpec:
        wb_path = self.testcase_dir / workbook_name
        if not wb_path.exists():
            raise FileNotFoundError(f"Testcase workbook not found: {wb_path}")

        wb = openpyxl.load_workbook(wb_path, read_only=True, data_only=True)
        try:
            if sheet_name not in wb.sheetnames:
                raise KeyError(
                    f"Sheet '{sheet_name}' not found in {workbook_name}. "
                    f"Available: {wb.sheetnames}"
                )
            ws = wb[sheet_name]
            spec = TestCaseSpec(test_id=sheet_name, source_file=workbook_name)
            in_steps_table = False

            for row in ws.iter_rows(values_only=True):
                cells = [str(c).strip() if c is not None else "" for c in row]
                if not any(cells):
                    continue

                first = cells[0]
                if first == "Test Case ID" and len(cells) > 3 and cells[3]:
                    spec.test_id = cells[3]
                    continue

                if first.startswith("Test case") or first.startswith("Kiểm tra"):
                    spec.title = first
                    continue

                if first == "Step #":
                    in_steps_table = True
                    continue

                if in_steps_table:
                    step_no = cells[0]
                    details = cells[1] if len(cells) > 1 else ""
                    expected = cells[3] if len(cells) > 3 else ""
                    if step_no or details or expected:
                        spec.steps.append(
                            TestStep(
                                step_number=step_no,
                                details=details,
                                expected=expected,
                            )
                        )
                    continue

                if first.isdigit():
                    if len(cells) > 1 and cells[1]:
                        spec.prerequisites.append(cells[1])
                    if len(cells) > 6 and cells[6]:
                        spec.test_data.append(cells[6])

            return spec
        finally:
            wb.close()

    def write_test_result_in_place(
        self,
        workbook_name: str,
        tc_id: str,
        passed: bool,
        actual_msg: str,
        step_actuals: Optional[list[str]] = None,
        test_data_used: Optional[str] = None,
    ) -> Path:
        """Update Summary, Date Tested, Test Data, Actual Results, and Pass/Fail in Excel."""
        wb_path = self.testcase_dir / workbook_name
        if not wb_path.exists():
            raise FileNotFoundError(f"Testcase workbook not found: {wb_path}")

        summary_status = "Pass" if passed else "Fail"
        step_status = "Pass" if passed else "Fail"
        tab_color = "00B050" if passed else "FF0000"
        cell_fill = PatternFill(
            start_color="C6EFCE" if passed else "FFC7CE",
            end_color="C6EFCE" if passed else "FFC7CE",
            fill_type="solid",
        )
        now_str = datetime.now().strftime("%Y-%m-%d %H:%M")

        wb = openpyxl.load_workbook(wb_path)
        try:
            if "Summary" in wb.sheetnames:
                ws_sum = wb["Summary"]
                for row in ws_sum.iter_rows(min_row=4):
                    cell_id = str(row[0].value).strip() if row[0].value else ""
                    if cell_id == tc_id and len(row) > 4:
                        row[4].value = summary_status
                        row[4].fill = cell_fill
                        break

            if tc_id in wb.sheetnames:
                ws = wb[tc_id]
                ws.sheet_properties.tabColor = tab_color
                actual_col_idx = 5  # Column F
                status_col_idx = 8  # Column I
                test_data_col_idx = None
                in_steps = False
                step_rows = []

                for row in ws.iter_rows():
                    first = str(row[0].value).strip() if row[0].value is not None else ""

                    for idx, cell in enumerate(row):
                        val = str(cell.value).strip() if cell.value is not None else ""
                        if val == "Date Tested":
                            target_idx = idx + 2 if idx + 2 < len(row) else idx + 1
                            row[target_idx].value = now_str
                        elif val == "Test Case Status":
                            target_idx = idx + 2 if idx + 2 < len(row) else idx + 1
                            row[target_idx].value = summary_status
                        elif val == "Test Data Requirement":
                            test_data_col_idx = idx + 1

                    if test_data_used and test_data_col_idx is not None and first == "1":
                        if test_data_col_idx < len(row):
                            row[test_data_col_idx].value = test_data_used
                        test_data_col_idx = None

                    if first == "Step #":
                        in_steps = True
                        for idx, cell in enumerate(row):
                            header = str(cell.value).strip() if cell.value is not None else ""
                            if header == "Actual Results":
                                actual_col_idx = idx
                            elif "Pass" in header and "Fail" in header:
                                status_col_idx = idx
                        continue

                    if in_steps and first.isdigit():
                        step_rows.append(row)

                if step_rows:
                    for idx, row in enumerate(step_rows):
                        if step_actuals and idx < len(step_actuals):
                            if actual_col_idx < len(row):
                                row[actual_col_idx].value = step_actuals[idx]
                            if status_col_idx < len(row):
                                row[status_col_idx].value = "Pass"
                        elif step_actuals and passed:
                            if actual_col_idx < len(row):
                                row[actual_col_idx].value = step_actuals[-1]
                            if status_col_idx < len(row):
                                row[status_col_idx].value = "Pass"
                        elif step_actuals and idx == len(step_actuals) and not passed:
                            if actual_col_idx < len(row):
                                row[actual_col_idx].value = f"[FAIL] {actual_msg}"
                            if status_col_idx < len(row):
                                row[status_col_idx].value = "Fail"
                        elif step_actuals is None:
                            if actual_col_idx < len(row):
                                row[actual_col_idx].value = (
                                    actual_msg if idx == len(step_rows) - 1 else "Đã thực hiện đúng kỳ vọng."
                                )
                            if status_col_idx < len(row):
                                row[status_col_idx].value = step_status

            wb.save(wb_path)
        finally:
            wb.close()

        return wb_path

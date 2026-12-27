from __future__ import annotations

from pathlib import Path
import openpyxl
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side


FOLDER = Path(r"C:\Users\LENOVO\Downloads\Testcase_TLCN")
SKIP_FILES = {"Danh_Sach_Defect.xlsx", "Ma_Nguon_Test_Tu_Dong.xlsx"}

# Exact palette matching the reference template screenshot
CREAM_FILL = PatternFill(start_color="FFFFCC", end_color="FFFFCC", fill_type="solid")
YELLOW_FILL = PatternFill(start_color="FFFF00", end_color="FFFF00", fill_type="solid")
PASS_FILL = PatternFill(start_color="C6EFCE", end_color="C6EFCE", fill_type="solid")
FAIL_FILL = PatternFill(start_color="FFC7CE", end_color="FFC7CE", fill_type="solid")
GRAY_FILL = PatternFill(start_color="EDEDED", end_color="EDEDED", fill_type="solid")

PASS_FONT = Font(name="Calibri", size=11, bold=True, color="006100")
FAIL_FONT = Font(name="Calibri", size=11, bold=True, color="9C0006")
HEADER_FONT = Font(name="Calibri", size=11, bold=True, color="000000")
UNDERLINE_FONT = Font(
    name="Calibri", size=11, bold=True, underline="single", color="000000"
)
BODY_FONT = Font(name="Calibri", size=11, color="000000")

THIN = Side(border_style="thin", color="000000")
BOX_BORDER = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)

WRAP_LEFT = Alignment(horizontal="left", vertical="center", wrap_text=True)
WRAP_CENTER = Alignment(horizontal="center", vertical="center", wrap_text=True)

LABEL_KEYWORDS = {
    "Test Case ID",
    "Test Case Description",
    "Created By",
    "Reviewed By",
    "Version",
    "Tester's Name",
    "Date Tested",
    "Test Case Status",
    "Prerequisites",
    "Prerequisites:",
    "Test Data Requirement",
    "Test Data",
    "S #",
    "Step #",
    "Step Details",
    "Expected Results",
    "Actual Results",
}


def get_status_style(val_raw) -> tuple[PatternFill, Font]:
    val = str(val_raw or "").strip().lower()
    if val.startswith("pass"):
        return PASS_FILL, PASS_FONT
    if val.startswith("fail"):
        return FAIL_FILL, FAIL_FONT
    if "deprecated" in val or "suspended" in val:
        return GRAY_FILL, BODY_FONT
    return YELLOW_FILL, BODY_FONT


def merged_range_for(ws, row_idx: int, col_idx: int):
    for rng in ws.merged_cells.ranges:
        if rng.min_row <= row_idx <= rng.max_row and rng.min_col <= col_idx <= rng.max_col:
            return rng
    return None


def apply_fill_and_border(ws, row_idx: int, col_idx: int, fill=None, font=None, align=None) -> None:
    rng = merged_range_for(ws, row_idx, col_idx)
    if rng:
        top_left = ws.cell(rng.min_row, rng.min_col)
        if font:
            top_left.font = font
        if align:
            top_left.alignment = align
        for r in range(rng.min_row, rng.max_row + 1):
            for c in range(rng.min_col, rng.max_col + 1):
                cell = ws.cell(r, c)
                if fill:
                    cell.fill = fill
                cell.border = BOX_BORDER
    else:
        cell = ws.cell(row_idx, col_idx)
        if fill:
            cell.fill = fill
        if font:
            cell.font = font
        if align:
            cell.alignment = align
        cell.border = BOX_BORDER


def format_all() -> None:
    files_styled = 0
    sheets_styled = 0

    for f in sorted(FOLDER.glob("*.xlsx")):
        if f.name in SKIP_FILES or f.name.startswith("~$"):
            continue
        wb = openpyxl.load_workbook(f)

        for sname in wb.sheetnames:
            if sname == "Summary":
                continue
            ws = wb[sname]
            sheets_styled += 1

            actual_col = 6  # Col F
            status_col = 9  # Col I
            in_steps = False
            sheet_status = None

            for r_idx in range(1, ws.max_row + 1):
                first_val = str(ws.cell(r_idx, 1).value or "").strip()

                for c_idx in range(1, min(ws.max_column, 12) + 1):
                    val = str(ws.cell(r_idx, c_idx).value or "").strip()
                    if not val:
                        continue

                    if val in ("QA Tester's Log", "Test Conditions", "Test Scenario"):
                        apply_fill_and_border(
                            ws, r_idx, c_idx, fill=CREAM_FILL, font=UNDERLINE_FONT, align=WRAP_LEFT
                        )
                    elif val in LABEL_KEYWORDS or ("Pass" in val and "Fail" in val):
                        align = (
                            WRAP_CENTER
                            if val in ("Step #", "S #", "Step Details", "Expected Results", "Actual Results")
                            or ("Pass" in val and "Fail" in val)
                            else WRAP_LEFT
                        )
                        apply_fill_and_border(
                            ws, r_idx, c_idx, fill=CREAM_FILL, font=HEADER_FONT, align=align
                        )

                        if val == "Tester's Name":
                            val_col = c_idx + 2 if c_idx + 2 <= ws.max_column else c_idx + 1
                            apply_fill_and_border(
                                ws, r_idx, val_col, fill=YELLOW_FILL, font=BODY_FONT, align=WRAP_LEFT
                            )
                        elif val == "Date Tested":
                            val_col = c_idx + 2 if c_idx + 2 <= ws.max_column else c_idx + 1
                            apply_fill_and_border(
                                ws, r_idx, val_col, fill=YELLOW_FILL, font=BODY_FONT, align=WRAP_LEFT
                            )
                        elif val == "Test Case Status" or ("Test Case" in val and "Pass" in val):
                            val_col = c_idx + 2 if c_idx + 2 <= ws.max_column else c_idx + 1
                            st_cell = ws.cell(r_idx, val_col)
                            st_fill, st_font = get_status_style(st_cell.value)
                            apply_fill_and_border(
                                ws, r_idx, val_col, fill=st_fill, font=st_font, align=WRAP_LEFT
                            )
                            sheet_status = str(st_cell.value or "").strip().lower()

                if first_val == "Step #":
                    in_steps = True
                    ws.row_dimensions[r_idx].height = 28
                    for c_idx in range(1, min(ws.max_column, 12) + 1):
                        h = str(ws.cell(r_idx, c_idx).value or "").strip()
                        if h == "Actual Results":
                            actual_col = c_idx
                        elif "Pass" in h and "Fail" in h:
                            status_col = c_idx
                    continue

                if in_steps and first_val.isdigit():
                    apply_fill_and_border(ws, r_idx, 1, font=BODY_FONT, align=WRAP_CENTER)
                    apply_fill_and_border(ws, r_idx, 2, font=BODY_FONT, align=WRAP_LEFT)
                    apply_fill_and_border(ws, r_idx, 4, font=BODY_FONT, align=WRAP_LEFT)
                    apply_fill_and_border(
                        ws, r_idx, actual_col, fill=YELLOW_FILL, font=BODY_FONT, align=WRAP_LEFT
                    )

                    st_cell = ws.cell(r_idx, status_col)
                    st_fill, st_font = get_status_style(st_cell.value)
                    apply_fill_and_border(
                        ws, r_idx, status_col, fill=st_fill, font=st_font, align=WRAP_CENTER
                    )

                    max_len = max(
                        len(str(ws.cell(r_idx, 2).value or "")),
                        len(str(ws.cell(r_idx, 4).value or "")),
                        len(str(ws.cell(r_idx, actual_col).value or "")),
                    )
                    ws.row_dimensions[r_idx].height = max(26, min(90, 18 + (max_len // 45) * 16))

                    if sheet_status is None:
                        sv = str(st_cell.value or "").strip().lower()
                        if sv.startswith("fail"):
                            sheet_status = "fail"
                        elif sv.startswith("pass"):
                            sheet_status = "pass"

            if sheet_status:
                if sheet_status.startswith("pass"):
                    ws.sheet_properties.tabColor = "00B050"
                elif sheet_status.startswith("fail"):
                    ws.sheet_properties.tabColor = "FF0000"
                elif "deprecated" in sheet_status:
                    ws.sheet_properties.tabColor = "BFBFBF"

        wb.save(f)
        wb.close()
        files_styled += 1

    print(f"STYLED_FILES: {files_styled} | STYLED_SHEETS: {sheets_styled}")


if __name__ == "__main__":
    format_all()

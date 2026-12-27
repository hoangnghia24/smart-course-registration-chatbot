import 'package:flutter/material.dart';

import '../../../../core/curriculum/course_type_label.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/study_roadmap_models.dart';

class StudyRoadmapTableRowData {
  const StudyRoadmapTableRowData({
    required this.stt,
    required this.course,
    required this.isRequired,
    this.electiveGroupName,
  });

  final int stt;
  final StudyRoadmapCourseInfo course;
  final bool isRequired;
  final String? electiveGroupName;
}

/// Bảng học phần chuẩn đại học 11 cột đúng thứ tự quy định:
/// STT | MÃ HP | TÊN HỌC PHẦN | TC | LT | TH | LOẠI | NHÓM TỰ CHỌN |
/// HỌC PHẦN TIÊN QUYẾT | HỌC PHẦN HỌC TRƯỚC | HỌC PHẦN TƯƠNG ĐƯƠNG
class StudyRoadmapCourseTable extends StatefulWidget {
  const StudyRoadmapCourseTable({
    super.key,
    required this.semesterNumber,
    required this.rows,
    this.tableKeyPrefix = 'roadmap-table',
  });

  final int semesterNumber;
  final List<StudyRoadmapTableRowData> rows;
  final String tableKeyPrefix;

  static const List<String> columnHeaders = [
    'STT',
    'MÃ HP',
    'TÊN HỌC PHẦN',
    'TC',
    'LT',
    'TH',
    'LOẠI',
    'NHÓM TỰ CHỌN',
    'HỌC PHẦN TIÊN QUYẾT',
    'HỌC PHẦN HỌC TRƯỚC',
    'HỌC PHẦN TƯƠNG ĐƯƠNG',
  ];

  @override
  State<StudyRoadmapCourseTable> createState() =>
      _StudyRoadmapCourseTableState();
}

class _StudyRoadmapCourseTableState extends State<StudyRoadmapCourseTable> {
  static const Color _gridBorder = Color(0xFFDCE4F0);
  static const Color _zebraRow = Color(0xFFFAFBFD);

  static const List<double> _baseWidths = [
    46, // 0: STT
    108, // 1: MÃ HP
    210, // 2: TÊN HỌC PHẦN
    48, // 3: TC
    52, // 4: LT
    52, // 5: TH
    92, // 6: LOẠI
    146, // 7: NHÓM TỰ CHỌN
    190, // 8: HỌC PHẦN TIÊN QUYẾT
    190, // 9: HỌC PHẦN HỌC TRƯỚC
    190, // 10: HỌC PHẦN TƯƠNG ĐƯƠNG
  ];

  late final ScrollController _horizontalController;

  @override
  void initState() {
    super.initState();
    _horizontalController = ScrollController();
  }

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  Map<int, TableColumnWidth> _computeColumnWidths(double availableWidth) {
    final minTotal = _baseWidths.fold<double>(0, (sum, w) => sum + w);
    if (!availableWidth.isFinite || availableWidth <= minTotal) {
      return {
        for (var i = 0; i < _baseWidths.length; i++)
          i: FixedColumnWidth(_baseWidths[i]),
      };
    }

    // Trên Tablet rộng / màn hình lớn: phân bổ phần dư vào các cột văn bản
    // để tận dụng không gian và không để khoảng trắng thừa.
    final extra = availableWidth - minTotal;
    const expandableWeights = <int, double>{
      2: 0.28, // TÊN HỌC PHẦN
      7: 0.12, // NHÓM TỰ CHỌN
      8: 0.20, // HỌC PHẦN TIÊN QUYẾT
      9: 0.20, // HỌC PHẦN HỌC TRƯỚC
      10: 0.20, // HỌC PHẦN TƯƠNG ĐƯƠNG
    };

    return {
      for (var i = 0; i < _baseWidths.length; i++)
        i: FixedColumnWidth(
          _baseWidths[i] + extra * (expandableWeights[i] ?? 0),
        ),
    };
  }

  double _computeTableWidth(double availableWidth) {
    final minTotal = _baseWidths.fold<double>(0, (sum, w) => sum + w);
    if (!availableWidth.isFinite || availableWidth <= minTotal) {
      return minTotal;
    }
    return availableWidth;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final tableWidth = _computeTableWidth(availableWidth);
        final columnWidths = _computeColumnWidths(availableWidth);

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _gridBorder),
            ),
            child: Scrollbar(
              controller: _horizontalController,
              thumbVisibility: tableWidth > availableWidth,
              notificationPredicate: (notification) =>
                  notification.metrics.axis == Axis.horizontal,
              child: SingleChildScrollView(
                key: ValueKey(
                  '${widget.tableKeyPrefix}-scroll-${widget.semesterNumber}',
                ),
                controller: _horizontalController,
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: tableWidth > availableWidth ? 14 : 0,
                  ),
                  child: SizedBox(
                    width: tableWidth,
                    child: Table(
                      columnWidths: columnWidths,
                      defaultVerticalAlignment: TableCellVerticalAlignment.top,
                      border: const TableBorder(
                        horizontalInside: BorderSide(color: _gridBorder),
                        verticalInside: BorderSide(color: _gridBorder),
                      ),
                      children: [
                        _buildHeaderRow(),
                        for (var i = 0; i < widget.rows.length; i++)
                          _buildDataRow(widget.rows[i], isOdd: i.isOdd),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  TableRow _buildHeaderRow() {
    return TableRow(
      decoration: const BoxDecoration(color: AppColors.blueSoft),
      children: [
        for (var i = 0; i < StudyRoadmapCourseTable.columnHeaders.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            child: Text(
              StudyRoadmapCourseTable.columnHeaders[i],
              textAlign: _isCenteredColumn(i)
                  ? TextAlign.center
                  : TextAlign.left,
              softWrap: true,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
                height: 1.3,
              ),
            ),
          ),
      ],
    );
  }

  TableRow _buildDataRow(StudyRoadmapTableRowData row, {required bool isOdd}) {
    final course = row.course;
    final groupLabel = row.electiveGroupName?.trim() ?? '';
    final rowKeySuffix = '${widget.semesterNumber}-${course.courseCode}';

    return TableRow(
      decoration: BoxDecoration(color: isOdd ? _zebraRow : Colors.white),
      children: [
        // 0: STT
        _textCell('${row.stt}', align: TextAlign.center, muted: true),
        // 1: MÃ HP
        _textCell(
          course.courseCode,
          weight: FontWeight.w700,
          color: AppColors.primary,
        ),
        // 2: TÊN HỌC PHẦN
        _textCell(course.courseName, weight: FontWeight.w600),
        // 3: TC
        _textCell(
          '${course.credits}',
          align: TextAlign.center,
          weight: FontWeight.w700,
        ),
        // 4: LT (theoryPeriods - để trống hoàn toàn nếu null)
        _optionalIntCell(
          course.theoryPeriods,
          cellKey: ValueKey('roadmap-cell-lt-$rowKeySuffix'),
        ),
        // 5: TH (practicePeriods - để trống hoàn toàn nếu null)
        _optionalIntCell(
          course.practicePeriods,
          cellKey: ValueKey('roadmap-cell-th-$rowKeySuffix'),
        ),
        // 6: LOẠI
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Center(
            child: _CourseTypeBadge(
              isRequired: row.isRequired,
              label: courseTypeLabel(
                isRequired: row.isRequired,
                countsTowardDegree: row.course.countsTowardDegree,
                courseName: row.course.courseName,
                groupName: row.electiveGroupName,
              ),
            ),
          ),
        ),
        // 7: NHÓM TỰ CHỌN (để trống hoàn toàn nếu môn bắt buộc / không có nhóm)
        _optionalTextCell(
          groupLabel,
          cellKey: ValueKey('roadmap-cell-group-$rowKeySuffix'),
        ),
        // 8: HỌC PHẦN TIÊN QUYẾT
        _relationCell(
          course.prerequisiteCourses,
          cellKey: ValueKey('roadmap-cell-prereq-$rowKeySuffix'),
        ),
        // 9: HỌC PHẦN HỌC TRƯỚC
        _relationCell(
          course.priorCourses,
          cellKey: ValueKey('roadmap-cell-prior-$rowKeySuffix'),
        ),
        // 10: HỌC PHẦN TƯƠNG ĐƯƠNG
        _relationCell(
          course.equivalentCourses,
          cellKey: ValueKey('roadmap-cell-equiv-$rowKeySuffix'),
        ),
      ],
    );
  }

  bool _isCenteredColumn(int index) =>
      index == 0 || index == 3 || index == 4 || index == 5 || index == 6;

  Widget _textCell(
    String value, {
    TextAlign align = TextAlign.left,
    FontWeight weight = FontWeight.w500,
    Color? color,
    bool muted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      child: Text(
        value,
        textAlign: align,
        softWrap: true,
        style: TextStyle(
          color: color ?? (muted ? AppColors.mutedText : AppColors.text),
          fontSize: 12.5,
          fontWeight: weight,
          height: 1.38,
        ),
      ),
    );
  }

  Widget _optionalIntCell(int? value, {required Key cellKey}) {
    return Padding(
      key: cellKey,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      child: value == null
          ? const SizedBox.shrink()
          : Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                height: 1.38,
              ),
            ),
    );
  }

  Widget _optionalTextCell(String value, {required Key cellKey}) {
    return Padding(
      key: cellKey,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      child: value.isEmpty
          ? const SizedBox.shrink()
          : Text(
              value,
              softWrap: true,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.38,
              ),
            ),
    );
  }

  /// Quy tắc bắt buộc cho 3 cột quan hệ:
  /// - Không có dữ liệu: để trống hoàn toàn (`SizedBox.shrink()`), không render
  ///   dấu gạch ngang hay chữ "Không có".
  /// - Nhiều học phần: mỗi học phần 1 dòng riêng, tự xuống dòng, không cắt tên.
  Widget _relationCell(
    List<StudyRoadmapCourseRef> references, {
    required Key cellKey,
  }) {
    final validRefs = references
        .where((ref) => ref.displayLabel.trim().isNotEmpty)
        .toList(growable: false);

    return Padding(
      key: cellKey,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: validRefs.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < validRefs.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  Text(
                    validRefs[i].displayLabel,
                    softWrap: true,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.38,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _CourseTypeBadge extends StatelessWidget {
  const _CourseTypeBadge({required this.isRequired, required this.label});

  final bool isRequired;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isRequired ? AppColors.blueSoft : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isRequired
              ? AppColors.primary.withValues(alpha: 0.22)
              : const Color(0xFFCBD5E1),
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: isRequired ? AppColors.primary : AppColors.text,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

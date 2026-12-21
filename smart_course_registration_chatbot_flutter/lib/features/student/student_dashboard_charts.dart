import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../academic_progress/academic_credit_presentation.dart';

class CreditDonut extends StatelessWidget {
  const CreditDonut({super.key, required this.ratio, this.size = 142});

  final double ratio;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = ratio.clamp(0.0, 1.0);
    return Semantics(
      label: 'Hoàn thành ${(value * 100).round()} phần trăm tín chỉ',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              key: const ValueKey('student-credit-donut'),
              size: Size.square(size),
              painter: _CreditDonutPainter(value),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: size * 0.7,
                  child: FittedBox(
                    child: Text(
                      '${(value * 100).round()}%',
                      key: const ValueKey('student-credit-percent'),
                      style: const TextStyle(
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const Text(
                  'hoàn thành',
                  style: TextStyle(fontSize: 11, color: AppColors.mutedText),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CreditDonutPainter extends CustomPainter {
  const _CreditDonutPainter(this.ratio);
  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 9,
    );
    final background = Paint()
      ..color = AppColors.blueSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    final earned = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 14;
    canvas.drawArc(rect, 0, 2 * math.pi, false, background);
    if (ratio > 0) {
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * ratio, false, earned);
    }
  }

  @override
  bool shouldRepaint(_CreditDonutPainter oldDelegate) =>
      ratio != oldDelegate.ratio;
}

/// Có thể nhận điểm trung bình cùng lớp khi Backend bàn giao analytics API.
class CourseScoreComparison {
  const CourseScoreComparison({
    required this.enrollmentId,
    required this.courseName,
    required this.sectionCode,
    required this.gradeStatus,
    this.statusLabel,
    this.personalScore,
    this.classAverageScore,
    this.validGradedCount,
    this.comparisonStatus,
    this.processScore,
    this.finalExamScore,
  });

  final int enrollmentId;
  final String courseName;
  final String sectionCode;
  final String gradeStatus;
  final String? statusLabel;
  final double? personalScore;
  final double? classAverageScore;
  final int? validGradedCount;
  final String? comparisonStatus;
  final double? processScore;
  final double? finalExamScore;
}

class CourseComparisonChart extends StatelessWidget {
  const CourseComparisonChart({
    super.key,
    required this.items,
    this.onSelected,
  });

  final List<CourseScoreComparison> items;
  final ValueChanged<CourseScoreComparison>? onSelected;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Text('Học kỳ này chưa có điểm được phép xem.');
    }
    final chartHeight =
        160.0 +
        math.max(0.0, MediaQuery.textScalerOf(context).scale(1) - 1) * 55.0;
    final hasAverage = items.any((item) => _valid(item.classAverageScore));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _legend(AppColors.primary, 'Điểm của bạn'),
            _legend(AppColors.green, 'Trung bình lớp'),
          ],
        ),
        if (!hasAverage) ...[
          const SizedBox(height: 8),
          const Text(
            'Điểm trung bình lớp đang chờ dữ liệu chính thức.',
            key: ValueKey('student-class-average-unavailable'),
            style: TextStyle(color: AppColors.mutedText, fontSize: 11),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: chartHeight,
              width: 26,
              child: const Padding(
                padding: EdgeInsets.only(top: 25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [Text('10'), Text('5'), Text('0')],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in items) _courseBars(item, chartHeight),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _legend(Color color, String label) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        TextSpan(text: '  $label'),
      ],
    ),
    style: const TextStyle(fontSize: 11),
  );

  Widget _courseBars(CourseScoreComparison item, double chartHeight) =>
      SizedBox(
        width: 156,
        child: InkWell(
          key: ValueKey('student-result-${item.enrollmentId}'),
          onTap: onSelected == null ? null : () => onSelected!(item),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(
              children: [
                SizedBox(
                  height: chartHeight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _bar(
                        item.personalScore,
                        AppColors.primary,
                        ValueKey('student-personal-score-${item.enrollmentId}'),
                        chartHeight,
                      ),
                      const SizedBox(width: 7),
                      _bar(
                        item.classAverageScore,
                        AppColors.green,
                        ValueKey('student-class-score-${item.enrollmentId}'),
                        chartHeight,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),
                Tooltip(
                  message: item.courseName,
                  child: Text(
                    item.courseName,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Tooltip(
                  message: item.sectionCode,
                  child: Text(
                    item.sectionCode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
                Text(
                  item.statusLabel ??
                      (item.gradeStatus == 'PUBLISHED'
                          ? 'Đã công bố'
                          : 'Đã nộp · Chưa tính GPA'),
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  bool _valid(double? score) =>
      score != null && score.isFinite && score >= 0 && score <= 10;

  Widget _bar(double? score, Color color, Key key, double chartHeight) =>
      SizedBox(
        width: 39,
        height: chartHeight,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: _valid(score)
              ? Semantics(
                  label: 'Điểm ${formatCredits(score!)} trên 10',
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatCredits(score),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        key: key,
                        width: 25,
                        height: math.max(2, 120 * score / 10),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Text(
                  '—',
                  key: key,
                  style: const TextStyle(color: AppColors.mutedText),
                ),
        ),
      );
}

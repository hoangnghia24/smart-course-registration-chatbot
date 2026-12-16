import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class SectionStatusDonut extends StatelessWidget {
  const SectionStatusDonut({super.key, required this.counts, this.total});

  final Map<String, int> counts;
  final int? total;

  static const statuses = <(String, String, Color)>[
    ('DRAFT', 'Dự kiến', AppColors.amber),
    ('OPEN', 'Đang mở', AppColors.green),
    ('IN_PROGRESS', 'Đang học', AppColors.primary),
    ('CLOSED', 'Đã đóng', AppColors.purple),
    ('COMPLETED', 'Hoàn thành', AppColors.mutedText),
    ('CANCELLED', 'Đã hủy', Color(0xFFB65C5C)),
  ];

  @override
  Widget build(BuildContext context) {
    final total = this.total;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < 440 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.4;
        final donut = Semantics(
          label: total == null
              ? 'Số lớp học phần chưa được xác định'
              : 'Tổng $total lớp học phần theo trạng thái',
          child: SizedBox.square(
            dimension: 166,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  key: const ValueKey('admin-section-donut'),
                  size: const Size.square(166),
                  painter: _SectionDonutPainter(counts),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      total?.toString() ?? '—',
                      key: const ValueKey('admin-section-total'),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'lớp học phần',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        final legend = Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            for (final (code, label, color) in statuses)
              SizedBox(
                width: compact ? (constraints.maxWidth - 12) / 2 : 165,
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.text),
                      ),
                    ),
                    Text(
                      '${counts[code] ?? 0}',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
        return compact
            ? Column(
                children: [
                  donut,
                  const SizedBox(height: 18),
                  legend,
                ],
              )
            : Row(
                children: [
                  donut,
                  const SizedBox(width: 24),
                  Expanded(child: legend),
                ],
              );
      },
    );
  }
}

class _SectionDonutPainter extends CustomPainter {
  const _SectionDonutPainter(this.counts);
  final Map<String, int> counts;

  @override
  void paint(Canvas canvas, Size size) {
    final total = counts.values.fold<int>(0, (sum, count) => sum + count);
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 10,
    );
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = AppColors.blueSoft
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16,
    );
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final (code, _, color) in SectionStatusDonut.statuses) {
      final count = counts[code] ?? 0;
      if (count <= 0) continue;
      final sweep = 2 * math.pi * count / total;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_SectionDonutPainter oldDelegate) =>
      !mapEquals(counts, oldDelegate.counts);
}

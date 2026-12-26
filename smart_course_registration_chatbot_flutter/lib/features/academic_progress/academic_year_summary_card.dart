import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../core/theme/app_theme.dart';

/// Điểm trung bình và xếp loại học lực của một năm học, kèm từng học kỳ.
class AcademicYearSummaryCard extends StatelessWidget {
  const AcademicYearSummaryCard({super.key, required this.year});

  final AcademicYearSummaryDto year;

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey('year-summary-${year.academicYear}'),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Năm học ${year.academicYear}',
          style: const TextStyle(
            color: AppColors.text,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        for (final term in year.terms)
          _SummaryRow(
            label: term.termName,
            gpa: term.gpa,
            gpa4: term.gpa4,
            classification: term.classification,
            status: term.status,
            registeredCredits: term.registeredCredits,
            passedCredits: term.passedCredits,
          ),
        const Divider(height: 18, color: AppColors.border),
        _SummaryRow(
          label: 'Cả năm',
          gpa: year.gpa,
          gpa4: year.gpa4,
          classification: year.classification,
          status: year.status,
          registeredCredits: year.registeredCredits,
          passedCredits: year.passedCredits,
          emphasized: true,
        ),
      ],
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.gpa,
    required this.gpa4,
    required this.classification,
    required this.status,
    required this.registeredCredits,
    required this.passedCredits,
    this.emphasized = false,
  });

  final String label;
  final double? gpa;
  final double? gpa4;
  final String? classification;
  final String status;
  final int registeredCredits;
  final int passedCredits;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final note = switch (status) {
      'PARTIAL' => ' · tạm tính',
      'PENDING' => ' · chờ công bố điểm',
      _ => '',
    };
    return Padding(
      padding: EdgeInsets.only(top: emphasized ? 0 : 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 13,
                    fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  gpa == null
                      ? 'Chưa có điểm công bố'
                      : 'ĐTB ${gpa!.toStringAsFixed(2)}'
                            '${gpa4 == null ? '' : ' · thang 4: ${gpa4!.toStringAsFixed(2)}'}',
                  style: const TextStyle(color: AppColors.text, fontSize: 12),
                ),
                Text(
                  'Đạt $passedCredits/$registeredCredits tín chỉ$note',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (classification case final rank?) ...[
            const SizedBox(width: 8),
            ClassificationPill(rank),
          ],
        ],
      ),
    );
  }
}

/// Nhãn xếp loại học lực: Xuất sắc, Giỏi, Khá, Trung bình, Yếu, Kém.
class ClassificationPill extends StatelessWidget {
  const ClassificationPill(this.classification, {super.key});
  final String classification;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = switch (classification) {
      'Xuất sắc' || 'Giỏi' => (AppColors.green, AppColors.greenSoft),
      'Khá' => (AppColors.primary, AppColors.blueSoft),
      'Trung bình' => (AppColors.amber, AppColors.amberSoft),
      _ => (const Color(0xFFD93448), const Color(0xFFFCE9EC)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        classification,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

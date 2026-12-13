import 'package:flutter/material.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../domain/admin_course_section.dart';
import 'section_ui.dart';

/// Màn hình F11.5 (Danh sách sinh viên đã đăng ký lớp) cho Admin.
///
/// Hiện bị BLOCKED bởi hợp đồng Backend: `courseSection.getRegisteredStudents`
/// chỉ cấp quyền cho Giảng viên phụ trách lớp (`AccountGuard.requireLecturerId`).
/// Không gọi RPC trái phạm vi quyền và không hiển thị dữ liệu giả.
class SectionStudentsScreen extends StatelessWidget {
  const SectionStudentsScreen({super.key, required this.section});

  final AdminCourseSection section;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backgroundColor: SectionUi.background,
      body: SafeArea(
        child: Column(
          children: [
            SectionUi.header(context, 'Danh sách sinh viên'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Danh sách sinh viên',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: SectionUi.ink,
                    ),
                  ),
                  const Text(
                    'Sinh viên đã đăng ký lớp',
                    style: TextStyle(fontSize: 11, color: SectionUi.secondary),
                  ),
                  const SizedBox(height: 14),
                  SectionUi.accentCard(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                section.courseName,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: SectionUi.ink,
                                ),
                              ),
                            ),
                            SectionUi.statusPill(
                              section.status,
                              isFull: section.isFull,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${section.sectionCode} · ${section.credits} TC',
                          style: const TextStyle(
                            fontSize: 11,
                            color: SectionUi.secondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          SectionUi.primarySchedule(section.timetable),
                          style: const TextStyle(
                            fontSize: 11,
                            color: SectionUi.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SectionUi.occupancyBar(section),
                        const SizedBox(height: 6),
                        Text(
                          'Sĩ số tối thiểu: ${section.minimumEnrollment} · Dự phòng: ${section.reservedSeats}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: SectionUi.secondary,
                          ),
                        ),
                      ],
                    ),
                    accent: SectionUi.statusAccent(
                      section.status,
                      isFull: section.isFull,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    key: const ValueKey('f11-students-blocked'),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: SectionUi.amberSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: SectionUi.amber.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              color: SectionUi.amber,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Chưa hỗ trợ API danh sách sinh viên cho Admin',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: SectionUi.amber,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Backend hiện chỉ cung cấp API getRegisteredStudents dành riêng cho Giảng viên phụ trách lớp và chưa có endpoint danh sách sinh viên cho vai trò Quản trị viên.',
                          style: TextStyle(
                            fontSize: 12,
                            color: SectionUi.ink,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: SectionUi.outline)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: SectionUi.blueSoft,
                    foregroundColor: SectionUi.navy,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: const Text('‹ Quay lại chi tiết lớp'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

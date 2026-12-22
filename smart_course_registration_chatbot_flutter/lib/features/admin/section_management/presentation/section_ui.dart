import 'package:flutter/material.dart';

import '../../../../core/widgets/shared_app_header.dart';
import '../domain/admin_course_section.dart';

abstract final class SectionUi {
  static const navy = Color(0xFF0D47A1);
  static const background = Color(0xFFF5F7FA);
  static const ink = Color(0xFF243143);
  static const secondary = Color(0xFF68788D);
  static const outline = Color(0xFFDBE4EF);
  static const green = Color(0xFF087B52);
  static const greenSoft = Color(0xFFE0F6EB);
  static const amber = Color(0xFFA46711);
  static const amberSoft = Color(0xFFFFF0D8);
  static const red = Color(0xFFC62828);
  static const redSoft = Color(0xFFFDECEC);
  static const blueSoft = Color(0xFFE6EFFD);

  static Widget header(
    BuildContext context,
    String title, {
    bool menu = false,
    VoidCallback? onBack,
  }) => SharedAppHeader.academic(
    sectionTitle: 'ADMIN · QUẢN LÝ LỚP HỌC PHẦN',
    identityLine: 'Quản trị hệ thống · Admin',
    detail: title,
    leadingIcon: menu ? Icons.menu_rounded : Icons.arrow_back_rounded,
    leadingTooltip: 'Quay lại',
    onLeading: onBack ?? () => Navigator.maybeOf(context)?.maybePop(),
  );

  static Widget card(
    Widget child, {
    EdgeInsets padding = const EdgeInsets.all(13),
  }) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: outline),
      borderRadius: BorderRadius.circular(12),
    ),
    child: child,
  );

  static Widget accentCard(Widget child, {Color accent = navy}) => card(
    IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(child: child),
        ],
      ),
    ),
  );

  static String statusLabel(String status) => switch (status.toUpperCase()) {
    'DRAFT' => 'Nháp',
    'OPEN' => 'Đang mở',
    'CLOSED' => 'Đã đóng',
    'IN_PROGRESS' => 'Đang học',
    'COMPLETED' => 'Hoàn thành',
    'CANCELLED' => 'Đã hủy',
    _ => status,
  };

  static Color statusAccent(String status, {bool isFull = false}) {
    if (isFull) return amber;
    return switch (status.toUpperCase()) {
      'OPEN' => green,
      'DRAFT' => amber,
      'CLOSED' => navy,
      'IN_PROGRESS' => const Color(0xFF1565C0),
      'CANCELLED' => red,
      _ => secondary,
    };
  }

  static Widget statusPill(String status, {bool isFull = false}) {
    final (label, fg, bg) = isFull
        ? ('Hết chỗ', amber, amberSoft)
        : switch (status.toUpperCase()) {
            'OPEN' => ('Đang mở', green, greenSoft),
            'DRAFT' => ('Nháp', amber, amberSoft),
            'CLOSED' => ('Đã đóng', navy, blueSoft),
            'IN_PROGRESS' => ('Đang học', const Color(0xFF1565C0), blueSoft),
            'CANCELLED' => ('Đã hủy', red, redSoft),
            _ => (statusLabel(status), secondary, const Color(0xFFEDF0F4)),
          };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }

  static String dayLabel(int dayOfWeek) => switch (dayOfWeek) {
    1 => 'Thứ 2',
    2 => 'Thứ 3',
    3 => 'Thứ 4',
    4 => 'Thứ 5',
    5 => 'Thứ 6',
    6 => 'Thứ 7',
    7 => 'Chủ nhật',
    _ => 'Ngày $dayOfWeek',
  };

  static Widget deliveryPill(String deliveryMode) {
    final isOnline = deliveryMode.toUpperCase() == 'ONLINE';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOnline ? greenSoft : const Color(0xFFEDF0F4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOnline ? 'Trực tuyến' : 'Trực tiếp',
        style: TextStyle(
          color: isOnline ? green : secondary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  static String slotLine(AdminTimetableSlot slot, {bool isOnline = false}) {
    final place = isOnline
        ? 'Trực tuyến'
        : (slot.room.trim().isEmpty ? 'Chưa xếp phòng' : slot.room.trim());
    return '${dayLabel(slot.dayOfWeek)} · Tiết ${slot.startPeriod}–${slot.endPeriod} · $place';
  }

  static String primarySchedule(
    List<AdminTimetableSlot> slots, {
    bool isOnline = false,
  }) {
    if (slots.isEmpty) return 'Chưa có lịch học';
    final first = slotLine(slots.first, isOnline: isOnline);
    return slots.length > 1 ? '$first (+${slots.length - 1} buổi)' : first;
  }

  static Widget occupancyBar(AdminCourseSection section) {
    final ratio = section.capacity <= 0
        ? 0.0
        : (section.currentEnrollment / section.capacity).clamp(0.0, 1.0);
    final fillColor = section.isFull
        ? amber
        : section.status == 'CANCELLED'
        ? red
        : navy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Sĩ số đăng ký',
                style: TextStyle(fontSize: 11, color: secondary),
              ),
            ),
            Text(
              '${section.currentEnrollment}/${section.capacity} SV',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: const Color(0xFFE9EFF7),
            valueColor: AlwaysStoppedAnimation<Color>(fillColor),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../core/widgets/shared_app_header.dart';

abstract final class TermUi {
  static const navy = Color(0xFF0D47A1);
  static const background = Color(0xFFF5F7FA);
  static const ink = Color(0xFF243143);
  static const secondary = Color(0xFF68788D);
  static const outline = Color(0xFFDBE4EF);

  static Widget header(
    BuildContext context,
    String title, {
    bool menu = false,
    VoidCallback? onBack,
  }) => SharedAppHeader.academic(
    sectionTitle: 'ADMIN · QUẢN LÝ HỌC KỲ',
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
    IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(width: 3, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 11),
      Expanded(child: child),
    ])),
  );

  static Color statusAccent(String status) => switch (status) {
    'ACTIVE' => navy,
    'PLANNED' => const Color(0xFFA46711),
    'CLOSED' => const Color(0xFF3977D5),
    _ => secondary,
  };

  static String status(String value) => switch (value) {
    'PLANNED' => 'Dự kiến',
    'ACTIVE' => 'Đang diễn ra',
    'CLOSED' => 'Đã đóng',
    'COMPLETED' => 'Hoàn thành',
    _ => value,
  };

  static String credits(double value) => value.toString().replaceFirst(RegExp(r'\.0$'), '');

  static Widget statusPill(String value) {
    final (foreground, background) = switch (value) {
      'ACTIVE' => (const Color(0xFF087B52), const Color(0xFFE0F6EB)),
      'PLANNED' => (const Color(0xFFA46711), const Color(0xFFFFF0D8)),
      'CLOSED' => (navy, const Color(0xFFE6EFFD)),
      _ => (secondary, const Color(0xFFEDF0F4)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status(value),
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Tất cả timestamp được lưu ở UTC, hiển thị theo giờ Việt Nam cố định UTC+7.
abstract final class TermTime {
  static const offset = Duration(hours: 7);
  static TimeOfDay initialTime(String field, DateTime? existing) {
    if (existing != null) {
      final civil = inVietnam(existing);
      return TimeOfDay(hour: civil.hour, minute: civil.minute);
    }
    return field.endsWith('EndAt')
        ? const TimeOfDay(hour: 23, minute: 59)
        : const TimeOfDay(hour: 0, minute: 0);
  }
  static DateTime inVietnam(DateTime instant) => instant.toUtc().add(offset);
  static DateTime fromVietnam(DateTime civil) => DateTime.utc(
    civil.year,
    civil.month,
    civil.day,
    civil.hour,
    civil.minute,
    civil.second,
    civil.millisecond,
    civil.microsecond,
  ).subtract(offset);
  static DateTime dateBoundary(DateTime civil, {required bool end}) =>
      DateTime.utc(
        civil.year,
        civil.month,
        civil.day,
        end ? 23 : 0,
        end ? 59 : 0,
        end ? 59 : 0,
        end ? 999 : 0,
      ).subtract(offset);
  static String date(DateTime? value) {
    if (value == null) return 'Chưa cấu hình';
    final d = inVietnam(value);
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  static String dateTime(DateTime? value) {
    if (value == null) return 'Chưa cấu hình';
    final d = inVietnam(value);
    return '${date(value)} ${two(d.hour)}:${two(d.minute)}';
  }

  static String two(int n) => n.toString().padLeft(2, '0');
}

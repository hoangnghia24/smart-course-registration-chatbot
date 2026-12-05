/// Academic calendar helpers for the Vietnam (UTC+7) civil timezone.
///
/// Backend timestamps are instants and are transported/stored as UTC. These
/// helpers deliberately convert an instant to the UTC+7 academic calendar
/// before extracting date fields, so calendar calculations do not depend on
/// the device timezone.
abstract final class AcademicTime {
  static const offset = Duration(hours: 7);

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

  /// Returns a device-independent civil date representing the UTC+7 date.
  ///
  /// The returned value is a date-only local [DateTime] so existing calendar
  /// comparisons and Flutter date widgets retain their current semantics.
  static DateTime calendarDate(DateTime instant) {
    final civil = inVietnam(instant);
    return DateTime(civil.year, civil.month, civil.day);
  }

  static DateTime mondayOf(DateTime value) {
    final date = calendarDate(value);
    return date.subtract(Duration(days: date.weekday - DateTime.monday));
  }

  static DateTime sundayOf(DateTime value) =>
      mondayOf(value).add(const Duration(days: 6));

  static DateTime shiftWeek(DateTime monday, int weeks) =>
      mondayOf(monday).add(Duration(days: weeks * 7));

  static String date(DateTime? value) {
    if (value == null) return 'Chưa cấu hình';
    final civil = inVietnam(value);
    return '${two(civil.day)}/${two(civil.month)}/${civil.year}';
  }

  static String dateTime(DateTime? value) {
    if (value == null) return 'Chưa cấu hình';
    final civil = inVietnam(value);
    return '${date(value)} ${two(civil.hour)}:${two(civil.minute)}';
  }

  static String two(int value) => value.toString().padLeft(2, '0');
}

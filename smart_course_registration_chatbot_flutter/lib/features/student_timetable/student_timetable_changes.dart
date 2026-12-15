import 'package:flutter/foundation.dart';

/// Signals a confirmed change to the student's official enrollments.
final ValueNotifier<int> studentTimetableChanges = ValueNotifier<int>(0);

void notifyStudentTimetableChanged() {
  studentTimetableChanges.value++;
}

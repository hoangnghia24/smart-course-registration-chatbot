import 'package:smart_course_registration_chatbot_server/src/generated/protocol.dart';
import 'package:smart_course_registration_chatbot_server/src/services/grade_service.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 6, 12);

  CourseSection section({
    DateTime? start,
    DateTime? end,
    DateTime? extensionActivatedAt,
    DateTime? extensionEnd,
    DateTime? reopenStart,
    DateTime? reopenEnd,
  }) => CourseSection(
    id: 1,
    courseId: 1,
    termId: 1,
    teachingPhase: 1,
    lecturerId: 1,
    sectionCode: 'CS101-01',
    capacity: 40,
    status: 'IN_PROGRESS',
    createdAt: now,
    gradeEntryStartAt: start,
    gradeEntryEndAt: end,
    gradeExtensionActivatedAt: extensionActivatedAt,
    gradeExtensionEndAt: extensionEnd,
    gradeReopenStartAt: reopenStart,
    gradeReopenEndAt: reopenEnd,
  );

  String state(CourseSection s) => GradeService.windowStatus(s, now).state;
  final past = now.subtract(const Duration(days: 5));
  final yesterday = now.subtract(const Duration(days: 1));
  final tomorrow = now.add(const Duration(days: 1));

  test('chua thiet lap / chua den han / trong han', () {
    expect(state(section()), 'unconfigured');
    expect(state(section(start: tomorrow, end: tomorrow)), 'upcoming');
    expect(state(section(start: past, end: tomorrow)), 'open');
  });

  test('het han -> duoc gia han mot lan', () {
    final s = GradeService.windowStatus(
      section(start: past, end: yesterday),
      now,
    );
    expect(s.state, 'expired');
    expect(s.canExtend, isTrue);
    expect(s.canUpload, isFalse);
  });

  test('het han va da gia han -> khong duoc gia han nua', () {
    final s = GradeService.windowStatus(
      section(
        start: past,
        end: past,
        extensionActivatedAt: yesterday,
        extensionEnd: tomorrow,
      ),
      now,
    );
    expect(s.state, 'extension');
    expect(s.canExtend, isFalse);
  });

  test('dang gia han roi het gia han thi cho Admin', () {
    expect(
      state(
        section(
          start: past,
          end: past,
          extensionActivatedAt: yesterday,
          extensionEnd: tomorrow,
        ),
      ),
      'extension',
    );
    final waiting = GradeService.windowStatus(
      section(
        start: past,
        end: past,
        extensionActivatedAt: past,
        extensionEnd: yesterday,
      ),
      now,
    );
    expect(waiting.state, 'awaitingAdmin');
    expect(waiting.canExtend, isFalse);
  });

  test('Admin mo lai', () {
    final base = (DateTime? rs, DateTime? re) => section(
      start: past,
      end: past,
      extensionActivatedAt: past,
      extensionEnd: past,
      reopenStart: rs,
      reopenEnd: re,
    );
    expect(
      state(base(tomorrow, tomorrow.add(const Duration(days: 1)))),
      'reopenScheduled',
    );
    expect(state(base(yesterday, tomorrow)), 'reopened');
    expect(state(base(past, yesterday)), 'awaitingAdmin');
  });
}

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
    DateTime? uploadedAt,
    DateTime? lockedAt,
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
    gradeFileUploadedAt: uploadedAt,
    gradeLockedAt: lockedAt,
  );

  GradeWindowStatusDto status(CourseSection s, {bool latestTerm = true}) =>
      GradeService.windowStatus(s, now, latestTerm: latestTerm);
  String state(CourseSection s) => status(s).state;
  final past = now.subtract(const Duration(days: 5));
  final yesterday = now.subtract(const Duration(days: 1));
  final tomorrow = now.add(const Duration(days: 1));

  test('chua thiet lap / chua den han / trong han', () {
    expect(state(section()), 'unconfigured');
    expect(state(section(start: tomorrow, end: tomorrow)), 'upcoming');
    expect(state(section(start: past, end: tomorrow)), 'open');
  });

  test('het han -> duoc gia han mot lan', () {
    final s = status(section(start: past, end: yesterday));
    expect(s.state, 'expired');
    expect(s.canExtend, isTrue);
    expect(s.canUpload, isFalse);
  });

  test('het han o ky cu -> khong tu gia han, cho Admin mo lai', () {
    final old = status(section(start: past, end: yesterday), latestTerm: false);
    expect(old.state, 'awaitingAdmin');
    expect(old.canExtend, isFalse);
    expect(old.canUpload, isFalse);

    // Admin mo lai lop chua tung gia han: tai diem duoc, ky nao cung vay.
    for (final latestTerm in [true, false]) {
      final reopened = status(
        section(
          start: past,
          end: past,
          reopenStart: yesterday,
          reopenEnd: tomorrow,
        ),
        latestTerm: latestTerm,
      );
      expect(reopened.state, 'reopened');
      expect(reopened.canUpload, isTrue);
      expect(reopened.canExtend, isFalse);
    }

    // Han nhap diem chinh van dung cho moi ky.
    expect(
      status(section(start: past, end: tomorrow), latestTerm: false).state,
      'open',
    );
  });

  test('het han va da gia han -> khong duoc gia han nua', () {
    final s = status(
      section(
        start: past,
        end: past,
        extensionActivatedAt: yesterday,
        extensionEnd: tomorrow,
      ),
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
    final waiting = status(
      section(
        start: past,
        end: past,
        extensionActivatedAt: past,
        extensionEnd: yesterday,
      ),
    );
    expect(waiting.state, 'awaitingAdmin');
    expect(waiting.canExtend, isFalse);
  });

  test('Admin mo lai', () {
    CourseSection base(DateTime? rs, DateTime? re) => section(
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

  test('chi tai file mot lan, van sua duoc tren ung dung', () {
    final before = status(section(start: past, end: tomorrow));
    expect((before.canUpload, before.canEdit), (true, true));
    final after = status(
      section(start: past, end: tomorrow, uploadedAt: yesterday),
    );
    expect((after.canUpload, after.canEdit), (false, true));
    expect(after.fileUploadedAt, yesterday);
  });

  test('khoa diem -> khong sua duoc, muon sua phai gia han', () {
    for (final end in [yesterday, tomorrow]) {
      final s = status(section(start: past, end: end, lockedAt: yesterday));
      expect(s.state, 'locked');
      expect((s.canUpload, s.canEdit, s.canExtend), (false, false, true));
    }
    // Ky cu, da gia han hoac da duoc mo lai: chi Admin mo khoa duoc.
    for (final s in [
      status(
        section(start: past, end: past, lockedAt: past),
        latestTerm: false,
      ),
      status(
        section(
          start: past,
          end: past,
          extensionActivatedAt: past,
          extensionEnd: tomorrow,
          lockedAt: yesterday,
        ),
      ),
      status(
        section(
          start: past,
          end: past,
          reopenStart: past,
          reopenEnd: tomorrow,
          lockedAt: yesterday,
        ),
      ),
    ]) {
      expect((s.state, s.canEdit, s.canExtend), ('locked', false, false));
    }
  });

  test('gia han 3 ngay, khoa som thi khong mat han con lai', () {
    final in3Days = now.add(const Duration(days: 3));
    final in9Days = now.add(const Duration(days: 9));
    DateTime until(DateTime end) =>
        GradeService.extendedUntil(section(start: past, end: end), now);
    expect(until(yesterday), in3Days);
    expect(until(tomorrow), in3Days);
    expect(until(in9Days), in9Days);
  });
}

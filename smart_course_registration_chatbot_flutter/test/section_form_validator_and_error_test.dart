import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/domain/admin_course_section.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_error_message.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/section_management/presentation/section_form_validator.dart';

void main() {
  AdminCourseSection buildSection({
    int courseId = 101,
    int termId = 2,
    int teachingPhase = 1,
    int lecturerId = 7,
    String sectionCode = 'OOSE330679_01',
    int capacity = 40,
    int minimumEnrollment = 25,
    int reservedSeats = 4,
    String status = 'DRAFT',
    List<AdminTimetableSlot> timetable = const [
      AdminTimetableSlot(
        dayOfWeek: 1,
        startPeriod: 1,
        endPeriod: 4,
        room: 'A2-203',
      ),
    ],
  }) => AdminCourseSection(
    sectionCode: sectionCode,
    courseId: courseId,
    courseCode: 'OOSE330679',
    courseName: 'Công nghệ Phần mềm HĐT',
    credits: 3,
    termId: termId,
    academicYear: '2026-2027',
    termName: 'DEV-HK1',
    teachingPhase: teachingPhase,
    lecturerId: lecturerId,
    lecturerCode: 'GV11001',
    capacity: capacity,
    minimumEnrollment: minimumEnrollment,
    reservedSeats: reservedSeats,
    status: status,
    timetable: timetable,
  );

  test('dữ liệu hợp lệ vượt qua SectionFormValidator', () {
    expect(SectionFormValidator.validate(buildSection()), isNull);
    expect(
      SectionFormValidator.validate(
        buildSection(status: 'DRAFT', timetable: const []),
      ),
      isNull,
    );
  });

  test(
    'chặn thiếu môn học, học kỳ, đợt, giảng viên và mã lớp không hợp lệ',
    () {
      expect(
        SectionFormValidator.validate(buildSection(courseId: 0)),
        isNotNull,
      );
      expect(SectionFormValidator.validate(buildSection(termId: 0)), isNotNull);
      expect(
        SectionFormValidator.validate(buildSection(teachingPhase: 3)),
        isNotNull,
      );
      expect(
        SectionFormValidator.validate(buildSection(lecturerId: 0)),
        isNotNull,
      );
      expect(
        SectionFormValidator.validate(buildSection(sectionCode: '   ')),
        isNotNull,
      );
      expect(
        SectionFormValidator.validate(buildSection(sectionCode: 'A' * 51)),
        isNotNull,
      );
    },
  );

  test('chặn sĩ số tối đa/tối thiểu/dự phòng không hợp lệ', () {
    expect(SectionFormValidator.validate(buildSection(capacity: 0)), isNotNull);
    expect(
      SectionFormValidator.validate(buildSection(minimumEnrollment: -1)),
      isNotNull,
    );
    expect(
      SectionFormValidator.validate(
        buildSection(capacity: 30, minimumEnrollment: 31),
      ),
      isNotNull,
    );
    expect(
      SectionFormValidator.validate(buildSection(reservedSeats: -1)),
      isNotNull,
    );
    expect(
      SectionFormValidator.validate(
        buildSection(capacity: 30, reservedSeats: 31),
      ),
      isNotNull,
    );
  });

  test(
    'chặn lớp OPEN không có lịch học, lịch sai ngày/tiết/phòng và lịch trùng trong cùng lớp',
    () {
      expect(
        SectionFormValidator.validate(
          buildSection(status: 'OPEN', timetable: const []),
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validate(
          buildSection(
            timetable: const [
              AdminTimetableSlot(
                dayOfWeek: 8,
                startPeriod: 1,
                endPeriod: 3,
                room: 'A1',
              ),
            ],
          ),
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validate(
          buildSection(
            timetable: const [
              AdminTimetableSlot(
                dayOfWeek: 1,
                startPeriod: 5,
                endPeriod: 3,
                room: 'A1',
              ),
            ],
          ),
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validate(
          buildSection(
            timetable: const [
              AdminTimetableSlot(
                dayOfWeek: 1,
                startPeriod: 1,
                endPeriod: 3,
                room: '   ',
              ),
            ],
          ),
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validate(
          buildSection(
            timetable: const [
              AdminTimetableSlot(
                dayOfWeek: 2,
                startPeriod: 1,
                endPeriod: 4,
                room: 'A1',
              ),
              AdminTimetableSlot(
                dayOfWeek: 2,
                startPeriod: 4,
                endPeriod: 6,
                room: 'A2',
              ),
            ],
          ),
        ),
        isNotNull,
      );
    },
  );

  test('mọi mã lỗi lớp học phần đều có thông báo an toàn', () {
    for (final code in [
      'INVALID_ID',
      'INVALID_PAGINATION',
      'INVALID_TEACHING_PHASE',
      'INVALID_SECTION_CODE',
      'INVALID_CAPACITY',
      'INVALID_SECTION_STATUS',
      'SECTION_INCOMPLETE',
      'INVALID_TIMETABLE',
      'INVALID_ROOM',
      'SECTION_TIMETABLE_CONFLICT',
      'SECTION_CODE_EXISTS',
      'SECTION_NOT_FOUND',
      'COURSE_NOT_FOUND',
      'COURSE_INACTIVE',
      'COURSE_NOT_OFFERED_IN_TERM',
      'TERM_NOT_FOUND',
      'LECTURER_NOT_AVAILABLE',
      'TEACHING_PHASE_NOT_CONFIGURED',
      'TERM_PHASE_NOT_CONFIGURED',
      'INVALID_BATCH_COUNT',
      'NO_ELIGIBLE_LECTURER',
      'DEPARTMENT_NOT_FOUND',
      'LECTURER_NOT_FOUND',
      'AUTH_REQUIRED',
      'FORBIDDEN',
      'ACCOUNT_INACTIVE',
    ]) {
      final msg = sectionErrorMessage(
        AppException(code: code, message: 'secret internal trace'),
      );
      expect(msg, isNotEmpty);
      expect(msg, isNot(contains('secret')));
    }
    expect(
      sectionErrorMessage(StateError('secret')),
      isNot(contains('secret')),
    );
  });

  test(
    'LECTURER_DEPARTMENT_MISMATCH hiển thị đúng message tiếng Việt Backend trả về và có fallback an toàn',
    () {
      const beMessage =
          'Giảng viên GV-AI thuộc bộ môn Trí tuệ nhân tạo, không được dạy môn SOTE01 (bộ môn Công nghệ phần mềm).';
      expect(
        sectionErrorMessage(
          AppException(
            code: 'LECTURER_DEPARTMENT_MISMATCH',
            message: beMessage,
          ),
        ),
        beMessage,
      );
      expect(
        sectionErrorMessage(
          AppException(code: 'LECTURER_DEPARTMENT_MISMATCH', message: '   '),
        ),
        'Giảng viên không thuộc bộ môn phụ trách môn học này.',
      );
    },
  );

  test(
    'validateBatch kiểm tra giới hạn 1–50 lớp, tiền tố tối đa 40 ký tự, sĩ số và chế độ phân công giảng viên',
    () {
      AdminSectionBatchInput batch({
        int termId = 2,
        int courseId = 101,
        int teachingPhase = 1,
        int count = 1,
        List<int> lecturerIds = const [],
        int capacity = 40,
        int minimumEnrollment = 10,
        int reservedSeats = 4,
        String? prefix,
      }) => AdminSectionBatchInput(
        termId: termId,
        courseId: courseId,
        teachingPhase: teachingPhase,
        count: count,
        lecturerIds: lecturerIds,
        capacity: capacity,
        minimumEnrollment: minimumEnrollment,
        reservedSeats: reservedSeats,
        sectionCodePrefix: prefix,
      );

      // Tạo 1 lớp và 50 lớp với phân công tự động (lecturerIds rỗng)
      expect(
        SectionFormValidator.validateBatch(
          batch(count: 1, lecturerIds: const []),
          manualLecturerSelection: false,
        ),
        isNull,
      );
      expect(
        SectionFormValidator.validateBatch(
          batch(count: 50, lecturerIds: const [], prefix: 'A' * 40),
          manualLecturerSelection: false,
        ),
        isNull,
      );

      // Phân công thủ công 1 hoặc nhiều giảng viên
      expect(
        SectionFormValidator.validateBatch(
          batch(count: 5, lecturerIds: const [7, 3]),
          manualLecturerSelection: true,
        ),
        isNull,
      );

      // Chặn ngoài khoảng 1..50
      expect(
        SectionFormValidator.validateBatch(
          batch(count: 0),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validateBatch(
          batch(count: 51),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );

      // Chặn tiền tố > 40 ký tự
      expect(
        SectionFormValidator.validateBatch(
          batch(prefix: 'X' * 41),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );

      // Chặn chế độ thủ công nhưng danh sách giảng viên rỗng
      expect(
        SectionFormValidator.validateBatch(
          batch(lecturerIds: const []),
          manualLecturerSelection: true,
        ),
        isNotNull,
      );

      // Chặn thiếu học kỳ/môn học, sai đợt, sai sĩ số
      expect(
        SectionFormValidator.validateBatch(
          batch(termId: 0),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validateBatch(
          batch(courseId: 0),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validateBatch(
          batch(teachingPhase: 3),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validateBatch(
          batch(capacity: 20, minimumEnrollment: 21),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );
      expect(
        SectionFormValidator.validateBatch(
          batch(capacity: 20, reservedSeats: 25),
          manualLecturerSelection: false,
        ),
        isNotNull,
      );
    },
  );
}

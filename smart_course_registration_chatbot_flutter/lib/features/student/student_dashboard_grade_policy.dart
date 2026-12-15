import '../academic_progress/data/academic_progress_repository.dart';

/// P1 chỉ cho xem điểm đã nộp hoặc kết quả chính thức. Backend lọc dữ liệu
/// trước khi trả; bước này giữ Dashboard an toàn với response không nhất quán.
bool isVisibleStudentAttempt(AcademicCourseAttempt attempt) =>
    switch (attempt.gradeStatus) {
      'FINALIZED' => attempt.submittedAt != null,
      'PUBLISHED' =>
        attempt.resultStatus == 'PASSED' || attempt.resultStatus == 'FAILED',
      _ => false,
    };

String studentAttemptStatusLabel(AcademicCourseAttempt attempt) =>
    attempt.gradeStatus == 'PUBLISHED'
    ? 'Đã công bố'
    : 'Đã nộp · Chưa tính GPA';

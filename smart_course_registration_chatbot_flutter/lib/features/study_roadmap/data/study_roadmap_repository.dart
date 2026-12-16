import '../domain/study_roadmap_models.dart';

/// Repository chỉ đọc cho chức năng Lộ trình học tập toàn khóa của sinh viên.
///
/// Trả về `null` khi sinh viên chưa được phân công chương trình đào tạo.
abstract interface class StudyRoadmapRepository {
  Future<StudyRoadmap?> getMyStudyRoadmap();
}

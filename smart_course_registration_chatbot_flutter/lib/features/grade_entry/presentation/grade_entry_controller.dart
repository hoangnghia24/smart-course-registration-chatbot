import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../data/grade_entry_repository.dart';
import '../data/grade_entry_view_models.dart';

class GradeEntryController extends ChangeNotifier {
  GradeEntryController(this.repository, this.section);

  final GradeEntryRepository repository;
  final CourseSectionDto section;
  List<RegisteredStudentDto> students = [];
  GradeWindowStatus? window;
  GradePreview? preview;
  PickedGradeFile? selectedFile;
  String? busy;
  String? error;
  int? updatedCount;
  bool extensionActivatedLocally = false;
  bool _extensionNeedsStatusRefresh = false;
  bool _extensionBlockedForGrades = false;
  bool get supportsF19Api => repository.supportsF19Api;
  bool get canRequestExtension =>
      window?.canExtend == true &&
      !extensionActivatedLocally &&
      !_extensionNeedsStatusRefresh &&
      !_extensionBlockedForGrades &&
      busy == null;
  final Stopwatch _elapsed = Stopwatch();
  Timer? _ticker;
  bool _disposed = false;
  Duration _nextRefreshAttempt = Duration.zero;
  int _lastShownMinute = -1;

  DateTime? get estimatedServerNow => window?.serverNow.add(_elapsed.elapsed);

  DateTime? get _boundary => switch (window?.state) {
    'upcoming' => window?.startAt,
    'open' => window?.endAt,
    'extension' => window?.extensionEndAt,
    'reopenScheduled' => window?.reopenStartAt,
    'reopened' => window?.reopenEndAt,
    _ => null,
  };

  bool get canUploadNow {
    final now = estimatedServerNow;
    final boundary = _boundary;
    return window?.canUpload == true &&
        now != null &&
        (boundary == null || now.isBefore(boundary));
  }

  void _setWindow(GradeWindowStatus value) {
    if (_disposed) return;
    window = value;
    _extensionNeedsStatusRefresh = false;
    _elapsed
      ..reset()
      ..start();
    _nextRefreshAttempt = Duration.zero;
    _lastShownMinute = -1;
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      final current = window;
      final now = estimatedServerNow;
      if (current == null || now == null) return;
      final boundary = _boundary;
      if (boundary != null &&
          !now.isBefore(boundary) &&
          _elapsed.elapsed >= _nextRefreshAttempt) {
        _nextRefreshAttempt = _elapsed.elapsed + const Duration(seconds: 30);
        refreshWindow();
      }
      if (_lastShownMinute != _elapsed.elapsed.inMinutes ||
          (boundary != null && !now.isBefore(boundary))) {
        _lastShownMinute = _elapsed.elapsed.inMinutes;
        notifyListeners();
      }
    });
  }

  Future<void> load() async => _run('Đang tải danh sách...', () async {
    students = await repository.students(section.id);
    if (supportsF19Api) _setWindow(await repository.status(section.id));
  });

  Future<void> refreshWindow() async =>
      _run('Đang kiểm tra thời hạn...', () async {
        _setWindow(await repository.status(section.id));
      });

  Future<void> download() async => _run(
    'Đang tạo file Excel...',
    () => repository.download(section.id, section.sectionCode),
  );

  Future<void> selectFile() async => _run('Đang chọn file...', () async {
    final file = await repository.pickFile();
    if (file == null) return;
    if (!file.name.toLowerCase().endsWith('.xlsx')) {
      throw StateError('Chỉ hỗ trợ file .xlsx.');
    }
    selectedFile = file;
    preview = null;
    updatedCount = null;
  });

  void discardSelection() {
    selectedFile = null;
    preview = null;
    updatedCount = null;
    notifyListeners();
  }

  Future<void> validate() async => _run('Đang kiểm tra dữ liệu...', () async {
    final file = selectedFile;
    if (file == null) return;
    preview = await repository.validate(section.id, file.bytes);
  });

  Future<void> confirm() async => _run('Đang cập nhật điểm...', () async {
    final file = selectedFile;
    if (file == null || preview?.isValid != true) return;
    // The server revalidates the complete file inside the write transaction.
    updatedCount = await repository.upload(section.id, file.bytes);
  });

  Future<void> extend() async {
    if (_disposed || !canRequestExtension) return;
    busy = 'Đang kích hoạt gia hạn...';
    error = null;
    // A lost response can mean the write committed. Require a fresh server
    // status before permitting another request.
    _extensionNeedsStatusRefresh = true;
    notifyListeners();
    try {
      await repository.extend(section.id);
      extensionActivatedLocally = true;
      try {
        _setWindow(await repository.status(section.id));
      } catch (_) {
        // The write succeeded. Keep the button locked until status reloads.
      }
    } catch (e) {
      if (e is AppException && e.code == 'GRADES_ALREADY_ENTERED') {
        _extensionBlockedForGrades = true;
        error =
            'Lớp đã có điểm được nhập, không thể gia hạn. Tải lại trạng thái lớp.';
      } else {
        error = e is AppException ? e.message : e.toString();
      }
      try {
        _setWindow(await repository.status(section.id));
      } catch (_) {
        // Preserve the lock when transaction outcome cannot be verified.
      }
    } finally {
      busy = null;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _run(String label, Future<void> Function() action) async {
    if (_disposed || busy != null) return;
    busy = label;
    error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      error = e is AppException ? e.message : e.toString();
    } finally {
      busy = null;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    _elapsed.stop();
    super.dispose();
  }
}

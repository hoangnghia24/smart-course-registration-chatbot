import 'package:flutter/foundation.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../core/time/academic_time.dart';
import '../data/lecturer_timetable_repository.dart';
import '../domain/lecturer_timetable_entry.dart';
import '../domain/lecturer_timetable_filter.dart';
import '../domain/lecturer_timetable_week.dart';

enum LecturerTimetableView { week, list }

class LecturerTimetableController extends ChangeNotifier {
  LecturerTimetableController(this.repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final LecturerTimetableRepository repository;
  final DateTime Function() _now;
  List<AcademicTerm> terms = const [];
  List<LecturerTimetableEntry> entries = const [];
  AcademicTerm? selectedTerm;
  DateTime? weekStart;
  LecturerTimetableView view = LecturerTimetableView.week;
  bool loading = false;
  String? error;
  int _version = 0;
  bool _disposed = false;

  List<LecturerTimetableEntry> get termEntries {
    final term = selectedTerm;
    if (term == null) return const [];
    return entries
        .where((entry) => isVisibleSection(entry, term, _now()))
        .toList(growable: false);
  }

  List<LecturerMeeting> get meetings {
    final term = selectedTerm;
    final week = weekStart;
    if (term == null || week == null) return const [];
    return lecturerMeetingsForWeek(term, entries, week, _now());
  }

  bool get canGoPrevious =>
      selectedTerm != null &&
      weekStart != null &&
      weekStart!.isAfter(AcademicTime.mondayOf(selectedTerm!.startAt));
  bool get canGoNext =>
      selectedTerm != null &&
      weekStart != null &&
      weekStart!.isBefore(AcademicTime.mondayOf(selectedTerm!.endAt));

  Future<void> load() async {
    final request = ++_version;
    loading = true;
    error = null;
    terms = const [];
    entries = const [];
    selectedTerm = null;
    weekStart = null;
    notifyListeners();
    try {
      final loadedTerms = await repository.getTerms();
      if (_disposed || request != _version) return;
      final loadedSections = await repository.getMyTeachingSections();
      if (_disposed || request != _version) return;
      terms = List.unmodifiable(loadedTerms.where((term) => term.id != null));
      entries = List.unmodifiable(
        loadedSections.map(LecturerTimetableEntry.fromDto),
      );
      final term = currentOrNearestTerm(terms, _now());
      if (term != null) selectTerm(term);
      loading = false;
      notifyListeners();
    } catch (caught) {
      if (_disposed || request != _version) return;
      loading = false;
      error = _errorMessage(caught);
      notifyListeners();
    }
  }

  void selectTerm(AcademicTerm term) {
    selectedTerm = term;
    final today = AcademicTime.calendarDate(_now());
    final first = AcademicTime.calendarDate(term.startAt);
    final last = AcademicTime.calendarDate(term.endAt);
    weekStart = AcademicTime.mondayOf(
      !today.isBefore(first) && !today.isAfter(last) ? _now() : term.startAt,
    );
    notifyListeners();
  }

  void shift(int weeks) {
    if (weekStart == null ||
        weeks == 0 ||
        (weeks < 0 && !canGoPrevious) ||
        (weeks > 0 && !canGoNext)) {
      return;
    }
    weekStart = weekStart!.add(Duration(days: 7 * weeks));
    notifyListeners();
  }

  void today() {
    final term = selectedTerm;
    if (term == null) return;
    final current = AcademicTime.mondayOf(_now());
    final first = AcademicTime.mondayOf(term.startAt);
    final last = AcademicTime.mondayOf(term.endAt);
    weekStart = current.isBefore(first)
        ? first
        : current.isAfter(last)
        ? last
        : current;
    notifyListeners();
  }

  void setView(LecturerTimetableView value) {
    if (view == value) return;
    view = value;
    notifyListeners();
  }

  Future<void> retry() => load();

  String _errorMessage(Object caught) {
    final code = caught is AppException ? caught.code : '';
    return switch (code) {
      'AUTH_REQUIRED' => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
      'ACCOUNT_NOT_PROVISIONED' => 'Tài khoản chưa được cấp hồ sơ giảng viên.',
      'ACCOUNT_INACTIVE' => 'Tài khoản giảng viên không hoạt động.',
      'FORBIDDEN' => 'Bạn không có quyền xem lịch giảng dạy.',
      'LECTURER_NOT_FOUND' => 'Không tìm thấy hồ sơ giảng viên.',
      _ => 'Không tải được lịch giảng dạy. Vui lòng thử lại.',
    };
  }

  @override
  void dispose() {
    _version++;
    _disposed = true;
    super.dispose();
  }
}

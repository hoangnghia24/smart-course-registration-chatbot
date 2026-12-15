import 'package:flutter/foundation.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../data/student_timetable_repository.dart';
import '../domain/timetable_week.dart';

enum TimetableView { week, list }

class TimetableController extends ChangeNotifier {
  TimetableController(this.repository, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final StudentTimetableRepository repository;
  final DateTime Function() _now;

  List<AcademicTerm> terms = const [];
  List<StudentEnrollmentDto> enrollments = const [];
  AcademicTerm? selectedTerm;
  DateTime? weekStart;
  TimetableView view = TimetableView.week;
  bool termsLoading = false;
  bool timetableLoading = false;
  String? termsError;
  String? timetableError;
  int _requestVersion = 0;
  bool _disposed = false;

  List<TimetableMeeting> get meetings {
    final term = selectedTerm;
    final week = weekStart;
    if (term == null || week == null) return const [];
    return meetingsForWeek(term, enrollments, week);
  }

  bool get canGoPrevious =>
      selectedTerm != null &&
      weekStart != null &&
      weekStart!.isAfter(mondayOf(selectedTerm!.startAt));

  bool get canGoNext =>
      selectedTerm != null &&
      weekStart != null &&
      weekStart!.isBefore(mondayOf(selectedTerm!.endAt));

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> loadTerms() async {
    final request = ++_requestVersion;
    termsLoading = true;
    termsError = null;
    timetableError = null;
    terms = const [];
    selectedTerm = null;
    enrollments = const [];
    weekStart = null;
    _notify();
    try {
      final loaded = await repository.getTerms();
      if (_disposed || request != _requestVersion) return;
      terms = List.unmodifiable(loaded.where((term) => term.id != null));
      termsLoading = false;
      if (terms.isEmpty) {
        _notify();
        return;
      }
      final today = calendarDate(_now());
      final current = terms.where(
        (term) =>
            !today.isBefore(calendarDate(term.startAt)) &&
            !today.isAfter(calendarDate(term.endAt)),
      );
      final term = current.isNotEmpty ? current.first : terms.first;
      await selectTerm(term);
    } catch (_) {
      if (_disposed || request != _requestVersion) return;
      termsLoading = false;
      termsError = 'Không tải được danh sách học kỳ.';
      _notify();
    }
  }

  Future<void> selectTerm(AcademicTerm term) async {
    final request = ++_requestVersion;
    selectedTerm = term;
    enrollments = const [];
    timetableLoading = true;
    timetableError = null;
    termsError = null;
    final today = calendarDate(_now());
    final start = calendarDate(term.startAt);
    final end = calendarDate(term.endAt);
    weekStart = mondayOf(
      !today.isBefore(start) && !today.isAfter(end) ? today : start,
    );
    _notify();
    try {
      final loaded = await repository.getMyTimetable(term.id!);
      if (_disposed || request != _requestVersion) return;
      enrollments = List.unmodifiable(loaded);
      timetableLoading = false;
      _notify();
    } catch (_) {
      if (_disposed || request != _requestVersion) return;
      timetableLoading = false;
      timetableError = 'Không tải được thời khóa biểu.';
      _notify();
    }
  }

  Future<void> retry() async {
    if (selectedTerm == null) return loadTerms();
    return refresh();
  }

  /// Reloads authoritative data while keeping the current view and valid week.
  Future<void> refresh() async {
    if (_disposed || termsLoading || timetableLoading) return;
    final request = ++_requestVersion;
    final previousTermId = selectedTerm?.id;
    final previousWeek = weekStart;
    timetableLoading = true;
    timetableError = null;
    enrollments = const [];
    _notify();
    try {
      final loadedTerms = await repository.getTerms();
      if (_disposed || request != _requestVersion) return;
      terms = List.unmodifiable(loadedTerms.where((term) => term.id != null));
      final retained = terms.where((term) => term.id == previousTermId);
      final term = retained.isNotEmpty
          ? retained.first
          : terms.isEmpty
          ? null
          : terms.first;
      selectedTerm = term;
      if (term == null) {
        weekStart = null;
        timetableLoading = false;
        _notify();
        return;
      }
      if (retained.isEmpty ||
          previousWeek == null ||
          previousWeek.isBefore(mondayOf(term.startAt)) ||
          previousWeek.isAfter(mondayOf(term.endAt))) {
        weekStart = mondayOf(term.startAt);
      } else {
        weekStart = previousWeek;
      }
      final loaded = await repository.getMyTimetable(term.id!);
      if (_disposed || request != _requestVersion) return;
      enrollments = List.unmodifiable(loaded);
      timetableLoading = false;
      _notify();
    } catch (_) {
      if (_disposed || request != _requestVersion) return;
      timetableLoading = false;
      timetableError = 'Không tải được thời khóa biểu.';
      _notify();
    }
  }

  void shift(int weeks) {
    if (weekStart == null || weeks == 0) return;
    if (weeks < 0 && !canGoPrevious) return;
    if (weeks > 0 && !canGoNext) return;
    weekStart = shiftWeek(weekStart!, weeks);
    _notify();
  }

  void setView(TimetableView value) {
    if (view == value) return;
    view = value;
    _notify();
  }

  @override
  void dispose() {
    _requestVersion++;
    _disposed = true;
    super.dispose();
  }
}

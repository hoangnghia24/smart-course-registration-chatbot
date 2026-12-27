import 'package:flutter/foundation.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import 'academic_progress_repository.dart';

/// One snapshot and one in-flight request for the current authenticated session.
class AcademicProgressSessionRepository extends ChangeNotifier
    implements AcademicProgressRepository, StudentTermAnalyticsRepository {
  AcademicProgressSessionRepository(this._delegate);

  final AcademicProgressRepository _delegate;
  Future<AcademicProgressDetails?>? _request;
  int _generation = 0;

  AcademicProgressDetails? snapshot;
  Object? error;
  bool loading = false;
  bool hasLoaded = false;

  @override
  bool get supportsTermAnalytics {
    final delegate = _delegate;
    return delegate is StudentTermAnalyticsRepository &&
        (delegate as StudentTermAnalyticsRepository).supportsTermAnalytics;
  }

  @override
  Future<StudentTermAnalyticsDto> getMyTermAnalytics({int? termId}) {
    final delegate = _delegate;
    if (delegate is! StudentTermAnalyticsRepository) {
      throw UnsupportedError(
        'Repository hiện tại chưa hỗ trợ getMyTermAnalytics.',
      );
    }
    return (delegate as StudentTermAnalyticsRepository).getMyTermAnalytics(
      termId: termId,
    );
  }

  @override
  Future<AcademicProgressDetails?> getMyProgress() => _request ?? refresh();

  Future<AcademicProgressDetails?> refresh() {
    final generation = ++_generation;
    snapshot = null;
    error = null;
    loading = true;
    hasLoaded = false;
    notifyListeners();

    final request = _delegate.getMyProgress().then(
      (data) {
        if (generation == _generation) {
          snapshot = data;
          loading = false;
          hasLoaded = true;
          notifyListeners();
        }
        return data;
      },
      onError: (Object failure, StackTrace trace) {
        if (generation == _generation) {
          error = failure;
          loading = false;
          hasLoaded = true;
          notifyListeners();
        }
        Error.throwWithStackTrace(failure, trace);
      },
    );
    _request = request;
    return request;
  }

  void clear() {
    ++_generation;
    _request = null;
    snapshot = null;
    error = null;
    loading = false;
    hasLoaded = false;
    notifyListeners();
  }

  @override
  void dispose() {
    ++_generation;
    _request = null;
    super.dispose();
  }
}

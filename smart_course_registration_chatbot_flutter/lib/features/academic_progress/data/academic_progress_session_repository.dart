import 'package:flutter/foundation.dart';

import 'academic_progress_repository.dart';

/// One snapshot and one in-flight request for the current authenticated session.
class AcademicProgressSessionRepository extends ChangeNotifier
    implements AcademicProgressRepository {
  AcademicProgressSessionRepository(this._delegate);

  final AcademicProgressRepository _delegate;
  Future<AcademicProgressDetails?>? _request;
  int _generation = 0;

  AcademicProgressDetails? snapshot;
  Object? error;
  bool loading = false;
  bool hasLoaded = false;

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

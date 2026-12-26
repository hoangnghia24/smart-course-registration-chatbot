import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../data/section_management_repository.dart';
import '../domain/admin_course_section.dart';
import 'section_confirm_dialogs.dart';
import 'section_error_message.dart';
import 'section_form_validator.dart';
import 'section_ui.dart';

class _EditableSlot {
  _EditableSlot({
    this.id,
    this.dayOfWeek = 1,
    String startPeriod = '1',
    String endPeriod = '3',
    String room = '',
  }) : startController = TextEditingController(text: startPeriod),
       endController = TextEditingController(text: endPeriod),
       roomController = TextEditingController(text: room);

  final int? id;
  int dayOfWeek;
  final TextEditingController startController;
  final TextEditingController endController;
  final TextEditingController roomController;

  void dispose() {
    startController.dispose();
    endController.dispose();
    roomController.dispose();
  }
}

class SectionFormScreen extends StatefulWidget {
  const SectionFormScreen({
    super.key,
    required this.repository,
    this.sectionId,
    this.initialTermId,
    this.initialCourseId,
  });

  final SectionManagementRepository repository;
  final int? sectionId;
  final int? initialTermId;
  final int? initialCourseId;

  @override
  State<SectionFormScreen> createState() => _SectionFormScreenState();
}

class _SectionFormScreenState extends State<SectionFormScreen> {
  final _scrollController = ScrollController();
  final _generalSectionKey = GlobalKey();
  final _scheduleSectionKey = GlobalKey();
  final _code = TextEditingController();
  final _capacity = TextEditingController(text: '40');
  final _minEnrollment = TextEditingController(text: '0');
  final _reserved = TextEditingController(text: '0');
  final List<_EditableSlot> _slots = [];

  List<AdminSectionTermOption> _terms = const [];
  List<AdminSectionCourseOption> _courses = const [];
  List<AdminSectionLecturerOption> _lecturers = const [];
  List<AdminRoomOption> _rooms = const [];

  AdminSectionCourseOption? _selectedCourse;
  AdminSectionCourseOption? _initialCourse;
  int? _initialTermId;
  int? _initialLecturerId;
  String _initialLecturerCode = '';
  String? _initialLecturerName;
  int? _termId;
  int _teachingPhase = 1;
  int? _lecturerId;
  String _lecturerCode = '';
  String? _lecturerName;
  String _status = 'DRAFT';
  String _initialStatus = 'DRAFT';
  int _currentEnrollment = 0;
  String? _cancelReason;
  String _deliveryMode = 'ONSITE';

  bool _loading = true;
  bool _saving = false;
  bool _loadedOnce = false;
  bool _termCoursesLoading = false;
  bool _lecturersLoading = false;
  bool _lecturersLoaded = false;
  String? _error;
  String? _termCoursesError;
  String? _lecturersError;
  String? _roomsError;
  String? _scheduleError;
  int _request = 0;
  int _saveRequest = 0;
  int _termCoursesRequest = 0;
  int _lecturersRequest = 0;

  List<Object?>? _initialForm;

  List<Object?> get _formValues => [
    _code.text,
    _capacity.text,
    _minEnrollment.text,
    _reserved.text,
    _termId,
    _teachingPhase,
    _selectedCourse?.id,
    _lecturerId,
    _status,
    _deliveryMode,
    for (final slot in _slots)
      (
        slot.dayOfWeek,
        slot.startController.text,
        slot.endController.text,
        slot.roomController.text,
      ),
  ];

  bool get _isOnline => _deliveryMode == 'ONLINE';

  bool get _selectedCourseCanOpenOnline =>
      _selectedCourse?.canOpenOnline == true;

  bool get _editing => widget.sectionId != null;

  bool get _createBlockedByLecturerApi =>
      !_editing && !widget.repository.supportsLecturerCatalog;

  bool get _isUnchangedHistoricalOffering =>
      _editing &&
      _termId == _initialTermId &&
      _selectedCourse != null &&
      _selectedCourse!.id == _initialCourse?.id;

  bool get _canPreserveInitialLecturer =>
      _editing &&
      _termId == _initialTermId &&
      _selectedCourse != null &&
      _selectedCourse!.id == _initialCourse?.id &&
      _lecturerId != null &&
      _lecturerId == _initialLecturerId;

  List<AdminSectionLecturerOption> get _dropdownLecturerOptions {
    if (_canPreserveInitialLecturer &&
        _initialLecturerId != null &&
        !_lecturers.any((l) => l.id == _initialLecturerId)) {
      return [
        AdminSectionLecturerOption(
          id: _initialLecturerId!,
          code: _initialLecturerCode,
          name: _initialLecturerName ?? '',
          isLegacyCurrent: true,
        ),
        ..._lecturers,
      ];
    }
    return _lecturers;
  }

  List<AdminSectionCourseOption> get _selectableCourses {
    final active = _courses.where((c) => c.isActive).toList();
    if (_editing &&
        _termId == _initialTermId &&
        _initialCourse != null &&
        !active.any((c) => c.id == _initialCourse!.id)) {
      return [_initialCourse!, ...active];
    }
    return active;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant SectionFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository) ||
        oldWidget.sectionId != widget.sectionId) {
      _request++;
      _saveRequest++;
      _termCoursesRequest++;
      _lecturersRequest++;
      _saving = false;
      _loadedOnce = false;
      _initialForm = null;
      _selectedCourse = null;
      _initialCourse = null;
      _initialTermId = null;
      _initialLecturerId = null;
      _initialLecturerCode = '';
      _initialLecturerName = null;
      _courses = const [];
      _terms = const [];
      _lecturers = const [];
      _lecturersLoading = false;
      _lecturersLoaded = false;
      _error = null;
      _termCoursesError = null;
      _lecturersError = null;
      _load();
    }
  }

  @override
  void dispose() {
    _request++;
    _saveRequest++;
    _termCoursesRequest++;
    _lecturersRequest++;
    _scrollController.dispose();
    _code.dispose();
    _capacity.dispose();
    _minEnrollment.dispose();
    _reserved.dispose();
    for (final slot in _slots) {
      slot.dispose();
    }
    super.dispose();
  }

  void _clearSlots() {
    for (final slot in _slots) {
      slot.dispose();
    }
    _slots.clear();
  }

  Future<void> _load() async {
    final request = ++_request;
    final courseReq = ++_termCoursesRequest;
    final lectReq = ++_lecturersRequest;
    setState(() {
      _loading = true;
      _error = null;
      _termCoursesError = null;
      _termCoursesLoading = false;
      _lecturersError = null;
      _lecturersLoading = false;
      _lecturersLoaded = false;
    });
    try {
      final termsFuture = widget.repository.getTerms();
      final detailFuture = _editing
          ? widget.repository.getSectionDetails(widget.sectionId!)
          : Future<AdminCourseSection?>.value(null);
      final roomsFuture = widget.repository.supportsRoomCatalog
          ? widget.repository.getRooms().catchError((Object err) {
              _roomsError = sectionErrorMessage(err);
              return const <AdminRoomOption>[];
            })
          : Future<List<AdminRoomOption>>.value(const []);

      final terms = await termsFuture;
      final existing = await detailFuture;
      final loadedRooms = await roomsFuture;

      if (!mounted || request != _request) return;

      final preferredTerm =
          widget.initialTermId != null &&
              terms.any((t) => t.id == widget.initialTermId)
          ? widget.initialTermId
          : (terms.isNotEmpty ? terms.first.id : null);
      final targetTermId = existing != null ? existing.termId : preferredTerm;

      List<AdminSectionCourseOption> loadedTermCourses = const [];
      String? termCoursesError;
      if (targetTermId != null) {
        try {
          loadedTermCourses = await widget.repository.getTermCourses(
            targetTermId,
          );
        } catch (courseError) {
          termCoursesError = sectionErrorMessage(courseError);
        }
      }

      List<AdminSectionLecturerOption> loadedLecturers = const [];
      String? lecturersError;
      var lecturersLoaded = false;
      if (existing != null && widget.repository.supportsLecturerCatalog) {
        try {
          loadedLecturers = await widget.repository.getEligibleLecturers(
            courseId: existing.courseId,
            termId: existing.termId,
          );
          lecturersLoaded = true;
        } catch (lecturerError) {
          lecturersError = sectionErrorMessage(lecturerError);
        }
      }

      if (!mounted ||
          request != _request ||
          courseReq != _termCoursesRequest ||
          lectReq != _lecturersRequest) {
        return;
      }

      _clearSlots();
      if (existing != null) {
        _code.text = existing.sectionCode;
        _capacity.text = '${existing.capacity}';
        _minEnrollment.text = '${existing.minimumEnrollment}';
        _reserved.text = '${existing.reservedSeats}';
        _termId = existing.termId;
        _initialTermId = existing.termId;
        _teachingPhase = existing.teachingPhase;
        _initialLecturerId = existing.lecturerId;
        _initialLecturerCode = existing.lecturerCode;
        _initialLecturerName = existing.lecturerName;
        final matchedLecturer = loadedLecturers
            .where((l) => l.id == existing.lecturerId)
            .cast<AdminSectionLecturerOption?>()
            .firstOrNull;
        _lecturerId = existing.lecturerId;
        _lecturerCode = matchedLecturer?.code ?? existing.lecturerCode;
        _lecturerName = matchedLecturer?.name ?? existing.lecturerName;
        _status = existing.status.toUpperCase();
        _initialStatus = _status;
        _currentEnrollment = existing.currentEnrollment;
        _cancelReason = existing.cancelReason;
        _deliveryMode = existing.deliveryMode.toUpperCase() == 'ONLINE'
            ? 'ONLINE'
            : 'ONSITE';
        final matched = loadedTermCourses
            .where((c) => c.id == existing.courseId)
            .cast<AdminSectionCourseOption?>()
            .firstOrNull;
        _initialCourse =
            matched ??
            AdminSectionCourseOption(
              id: existing.courseId,
              code: existing.courseCode,
              name: existing.courseName,
              credits: existing.credits,
              isActive: true,
            );
        _selectedCourse = _initialCourse;
        for (final slot in existing.timetable) {
          _slots.add(
            _EditableSlot(
              id: slot.id,
              dayOfWeek: slot.dayOfWeek,
              startPeriod: '${slot.startPeriod}',
              endPeriod: '${slot.endPeriod}',
              room: slot.room,
            ),
          );
        }
      } else {
        _termId = targetTermId;
        _initialTermId = null;
        _initialCourse = null;
        _initialLecturerId = null;
        _initialLecturerCode = '';
        _initialLecturerName = null;
        _selectedCourse = widget.initialCourseId == null
            ? null
            : loadedTermCourses
                  .where((c) => c.id == widget.initialCourseId && c.isActive)
                  .cast<AdminSectionCourseOption?>()
                  .firstOrNull;
        _lecturerId = null;
        _lecturerCode = '';
        _lecturerName = null;
        _teachingPhase = 1;
        _status = 'DRAFT';
        _deliveryMode = 'ONSITE';
        _slots.add(_EditableSlot());
      }

      setState(() {
        _terms = terms;
        _rooms = loadedRooms;
        _courses = loadedTermCourses;
        _termCoursesError = termCoursesError;
        _termCoursesLoading = false;
        _lecturers = loadedLecturers;
        _lecturersError = lecturersError;
        _lecturersLoading = false;
        _lecturersLoaded = lecturersLoaded;
        _initialForm = _formValues;
        _loadedOnce = true;
        _loading = false;
      });
      if (!_editing &&
          _selectedCourse != null &&
          _termId != null &&
          widget.repository.supportsLecturerCatalog) {
        await _loadEligibleLecturers(
          courseId: _selectedCourse!.id,
          termId: _termId!,
        );
      }
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = sectionErrorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _onTermChanged(int? nextTermId) async {
    if (nextTermId == _termId) return;
    final courseReq = ++_termCoursesRequest;
    ++_lecturersRequest;
    final previousCourse = _selectedCourse;
    final returningToInitialOffering =
        _editing &&
        nextTermId != null &&
        nextTermId == _initialTermId &&
        _initialCourse != null;
    final preferredLecturerId = returningToInitialOffering
        ? (_lecturerId ?? _initialLecturerId)
        : ((!_editing ||
                  previousCourse?.id != _initialCourse?.id ||
                  _lecturerId != _initialLecturerId)
              ? _lecturerId
              : null);

    setState(() {
      _termId = nextTermId;
      _courses = const [];
      _termCoursesError = null;
      _termCoursesLoading = nextTermId != null;
      _lecturers = const [];
      _lecturersError = null;
      _lecturersLoading = false;
      _lecturersLoaded = false;
      _error = null;
      if (returningToInitialOffering) {
        _selectedCourse = _initialCourse;
        if (_lecturerId == null && _initialLecturerId != null) {
          _lecturerId = _initialLecturerId;
          _lecturerCode = _initialLecturerCode;
          _lecturerName = _initialLecturerName;
        }
      } else {
        _selectedCourse = null;
        if (widget.repository.supportsLecturerCatalog) {
          _lecturerId = null;
          _lecturerCode = '';
          _lecturerName = null;
        }
      }
    });
    if (nextTermId == null) return;
    await _fetchTermCourses(
      nextTermId,
      courseReq,
      previousCourse: previousCourse,
      preferredLecturerId: preferredLecturerId,
    );
  }

  Future<void> _retryTermCourses() async {
    final currentTermId = _termId;
    if (currentTermId == null || _termCoursesLoading) return;
    final courseReq = ++_termCoursesRequest;
    setState(() {
      _termCoursesLoading = true;
      _termCoursesError = null;
      _error = null;
    });
    await _fetchTermCourses(currentTermId, courseReq);
  }

  Future<void> _fetchTermCourses(
    int targetTermId,
    int courseReq, {
    AdminSectionCourseOption? previousCourse,
    int? preferredLecturerId,
  }) async {
    try {
      final loaded = await widget.repository.getTermCourses(targetTermId);
      if (!mounted || courseReq != _termCoursesRequest) return;
      AdminSectionCourseOption? nextSelected = _selectedCourse;
      if (nextSelected != null) {
        final selectedId = nextSelected.id;
        if (_editing &&
            targetTermId == _initialTermId &&
            selectedId == _initialCourse?.id) {
          final matched = loaded
              .where((c) => c.id == selectedId)
              .cast<AdminSectionCourseOption?>()
              .firstOrNull;
          if (matched != null) {
            _initialCourse = matched;
            nextSelected = matched;
          }
        } else {
          nextSelected = loaded
              .where((c) => c.id == selectedId && c.isActive)
              .cast<AdminSectionCourseOption?>()
              .firstOrNull;
        }
      } else if (previousCourse != null) {
        nextSelected = loaded
            .where((c) => c.id == previousCourse.id && c.isActive)
            .cast<AdminSectionCourseOption?>()
            .firstOrNull;
      }
      setState(() {
        _courses = loaded;
        _selectedCourse = nextSelected;
        _termCoursesLoading = false;
        _termCoursesError = null;
      });
      if (nextSelected != null && widget.repository.supportsLecturerCatalog) {
        await _loadEligibleLecturers(
          courseId: nextSelected.id,
          termId: targetTermId,
          preferredLecturerId: preferredLecturerId,
        );
      }
    } catch (error) {
      if (!mounted || courseReq != _termCoursesRequest) return;
      final keepHistorical =
          _editing &&
          targetTermId == _initialTermId &&
          _selectedCourse != null &&
          _selectedCourse!.id == _initialCourse?.id;
      setState(() {
        _courses = const [];
        if (!keepHistorical) {
          _selectedCourse = null;
        }
        _termCoursesLoading = false;
        _termCoursesError = sectionErrorMessage(error);
      });
    }
  }

  Future<void> _loadEligibleLecturers({
    required int courseId,
    required int termId,
    int? preferredLecturerId,
  }) async {
    final lectReq = ++_lecturersRequest;
    if (!widget.repository.supportsLecturerCatalog) {
      setState(() {
        _lecturers = const [];
        _lecturersLoading = false;
        _lecturersError = null;
        _lecturersLoaded = false;
      });
      return;
    }
    setState(() {
      _lecturersLoading = true;
      _lecturersError = null;
    });
    try {
      final loaded = await widget.repository.getEligibleLecturers(
        courseId: courseId,
        termId: termId,
      );
      if (!mounted || lectReq != _lecturersRequest) return;
      final candidateId = _lecturerId ?? preferredLecturerId;
      final matched = candidateId == null
          ? null
          : loaded
                .where((l) => l.id == candidateId)
                .cast<AdminSectionLecturerOption?>()
                .firstOrNull;
      setState(() {
        _lecturers = loaded;
        _lecturersLoading = false;
        _lecturersError = null;
        _lecturersLoaded = true;
        if (matched != null) {
          _lecturerId = matched.id;
          _lecturerCode = matched.code;
          _lecturerName = matched.name;
        } else if (!_canPreserveInitialLecturer) {
          _lecturerId = null;
          _lecturerCode = '';
          _lecturerName = null;
        }
      });
    } catch (error) {
      if (!mounted || lectReq != _lecturersRequest) return;
      setState(() {
        _lecturers = const [];
        _lecturersLoading = false;
        _lecturersLoaded = false;
        _lecturersError = sectionErrorMessage(error);
        if (!_canPreserveInitialLecturer) {
          _lecturerId = null;
          _lecturerCode = '';
          _lecturerName = null;
        }
      });
    }
  }

  Future<void> _retryEligibleLecturers() async {
    final currentCourse = _selectedCourse;
    final currentTermId = _termId;
    if (currentCourse == null || currentTermId == null || _lecturersLoading) {
      return;
    }
    setState(() => _error = null);
    await _loadEligibleLecturers(
      courseId: currentCourse.id,
      termId: currentTermId,
    );
  }

  Future<void> _pickCourse() async {
    if (_termId == null || _termCoursesLoading) return;
    final chosen = await showModalBottomSheet<AdminSectionCourseOption>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SectionCoursePickerSheet(
        courses: _selectableCourses,
        initialHistoricalCourseId: (_editing && _termId == _initialTermId)
            ? _initialCourse?.id
            : null,
      ),
    );
    if (chosen != null && mounted) {
      final courseChanged = chosen.id != _selectedCourse?.id;
      final wasPreservedLegacy = _canPreserveInitialLecturer;
      final previousLecturerId = wasPreservedLegacy ? null : _lecturerId;
      setState(() {
        _selectedCourse = chosen;
        _error = null;
        _scheduleError = null;
        if (courseChanged &&
            !chosen.canOpenOnline &&
            _deliveryMode == 'ONLINE') {
          _deliveryMode = 'ONSITE';
        }
        if (courseChanged && widget.repository.supportsLecturerCatalog) {
          if (_editing &&
              _termId == _initialTermId &&
              chosen.id == _initialCourse?.id &&
              _lecturerId == null &&
              _initialLecturerId != null) {
            _lecturerId = _initialLecturerId;
            _lecturerCode = _initialLecturerCode;
            _lecturerName = _initialLecturerName;
          } else if (!_canPreserveInitialLecturer) {
            _lecturerId = null;
            _lecturerCode = '';
            _lecturerName = null;
          }
        }
      });
      if (_termId != null &&
          (courseChanged || (!_lecturersLoaded && !_lecturersLoading))) {
        await _loadEligibleLecturers(
          courseId: chosen.id,
          termId: _termId!,
          preferredLecturerId: previousLecturerId,
        );
      }
    }
  }

  void _addSlot() {
    setState(() {
      _slots.add(_EditableSlot());
      _error = null;
    });
  }

  void _removeSlot(int index) {
    setState(() {
      final removed = _slots.removeAt(index);
      removed.dispose();
      _error = null;
    });
  }

  AdminCourseSection? _buildCandidate() {
    final cap = int.tryParse(_capacity.text.trim());
    final minEnroll = int.tryParse(_minEnrollment.text.trim());
    final res = int.tryParse(
      _reserved.text.trim().isEmpty ? '0' : _reserved.text.trim(),
    );
    if (cap == null || minEnroll == null || res == null) {
      _error = 'Sĩ số tối đa, tối thiểu và chỗ dự phòng phải là số nguyên.';
      return null;
    }

    final parsedSlots = <AdminTimetableSlot>[];
    for (final slot in _slots) {
      final start = int.tryParse(slot.startController.text.trim());
      final end = int.tryParse(slot.endController.text.trim());
      if (start == null || end == null) {
        _error = 'Tiết bắt đầu và tiết kết thúc phải là số nguyên.';
        return null;
      }
      parsedSlots.add(
        AdminTimetableSlot(
          id: slot.id,
          dayOfWeek: slot.dayOfWeek,
          startPeriod: start,
          endPeriod: end,
          room: slot.roomController.text.trim(),
        ),
      );
    }

    final term = _terms
        .where((t) => t.id == _termId)
        .cast<AdminSectionTermOption?>()
        .firstOrNull;
    final course = _selectedCourse;

    return AdminCourseSection(
      id: widget.sectionId,
      sectionCode: _code.text.trim().toUpperCase(),
      courseId: course?.id ?? 0,
      courseCode: course?.code ?? '',
      courseName: course?.name ?? '',
      credits: course?.credits ?? 0,
      termId: _termId ?? 0,
      academicYear: term?.academicYear ?? '',
      termName: term?.termName ?? '',
      teachingPhase: _teachingPhase,
      lecturerId: _lecturerId ?? 0,
      lecturerCode: _lecturerCode,
      lecturerName: _lecturerName,
      capacity: cap,
      minimumEnrollment: minEnroll,
      reservedSeats: res,
      status: _status,
      deliveryMode: _deliveryMode,
      cancelReason: _cancelReason,
      timetable: _isOnline
          ? parsedSlots
                .map((slot) => slot.copyWith(room: ''))
                .toList(growable: false)
          : parsedSlots,
    );
  }

  void _scrollToSection(GlobalKey? key) {
    if (key == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = key.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        alignment: 0.08,
      );
    });
  }

  Future<void> _save() async {
    if (_saving || _loading || _createBlockedByLecturerApi) return;
    if (!_isUnchangedHistoricalOffering) {
      if (_termCoursesLoading) {
        setState(() {
          _error = 'Đang tải danh sách môn mở của học kỳ. Vui lòng chờ.';
        });
        return;
      }
      if (_termCoursesError != null) {
        setState(() => _error = _termCoursesError);
        return;
      }
    }
    if (!_canPreserveInitialLecturer) {
      if (_lecturersLoading) {
        setState(() {
          _error = 'Đang tải danh sách giảng viên phù hợp. Vui lòng chờ.';
        });
        return;
      }
      if (_lecturersError != null) {
        setState(() => _error = _lecturersError);
        return;
      }
    }
    final candidate = _buildCandidate();
    if (candidate == null) {
      setState(() {});
      _scrollToSection(
        _error != null && _error!.contains('Tiết')
            ? _scheduleSectionKey
            : _generalSectionKey,
      );
      return;
    }
    final validation = SectionFormValidator.validate(candidate);
    if (validation != null) {
      final isScheduleValidation =
          validation.contains('lịch') ||
          validation.contains('Tiết') ||
          validation.contains('Phòng') ||
          validation.contains('Thứ');
      setState(() {
        _error = validation;
        _scheduleError = isScheduleValidation ? validation : null;
      });
      _scrollToSection(
        isScheduleValidation ? _scheduleSectionKey : _generalSectionKey,
      );
      return;
    }
    if (!_isUnchangedHistoricalOffering) {
      final offered = _courses
          .where((c) => c.id == candidate.courseId)
          .cast<AdminSectionCourseOption?>()
          .firstOrNull;
      if (offered == null) {
        setState(() {
          _error =
              'Môn học chưa được cấu hình mở trong học kỳ này. Vui lòng cập nhật học kỳ tại Quản lý học kỳ (F10).';
        });
        return;
      }
      if (!offered.isActive) {
        setState(() {
          _error =
              'Môn học đã ngừng hoạt động, không thể tạo lớp mới hoặc đổi sang môn này.';
        });
        return;
      }
    }

    // Chuyển sang "Đã hủy" sẽ hủy đăng ký của cả lớp nên phải hỏi như nút Hủy lớp.
    var toSave = candidate;
    if (_editing && _status == 'CANCELLED' && _initialStatus != 'CANCELLED') {
      final result = await showSectionCancelConfirmDialog(
        context,
        sectionCode: candidate.sectionCode,
        currentEnrollment: _currentEnrollment,
      );
      if (!result.confirmed || !mounted) return;
      _cancelReason = result.reason;
      toSave = _buildCandidate()!;
    }

    final saveReq = ++_saveRequest;
    setState(() {
      _saving = true;
      _error = null;
      _scheduleError = null;
    });
    try {
      if (_editing) {
        await widget.repository.updateSection(toSave);
      } else {
        await widget.repository.createSection(candidate);
      }
      if (!mounted || saveReq != _saveRequest) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _editing
                  ? 'Đã lưu thay đổi lớp học phần.'
                  : 'Đã tạo lớp học phần.',
            ),
          ),
        );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted || saveReq != _saveRequest) return;
      final message = sectionErrorMessage(error);
      final code = error is AppException ? error.code.toUpperCase() : '';
      final isScheduleErr = const {
        'ROOM_CONFLICT',
        'ROOM_NOT_AVAILABLE',
        'ROOM_CAPACITY_EXCEEDED',
        'ONLINE_NOT_ALLOWED',
        'NO_ACTIVE_ROOM',
        'SECTION_INCOMPLETE',
        'SECTION_TIMETABLE_CONFLICT',
        'LECTURER_TIMETABLE_CONFLICT',
        'INVALID_TIMETABLE',
        'INVALID_DELIVERY_MODE',
        'INVALID_ROOM',
      }.contains(code);
      setState(() {
        _error = message;
        _scheduleError = isScheduleErr ? message : null;
      });
      _scrollToSection(
        isScheduleErr ? _scheduleSectionKey : _generalSectionKey,
      );
    } finally {
      if (mounted && saveReq == _saveRequest) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      blockLeaving: _saving,
      draftChanges: Listenable.merge([
        _code,
        _capacity,
        _minEnrollment,
        _reserved,
        for (final slot in _slots) ...[
          slot.startController,
          slot.endController,
          slot.roomController,
        ],
      ]),
      hasUnsavedChanges: () =>
          _initialForm != null && !listEquals(_initialForm, _formValues),
      backgroundColor: SectionUi.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            SectionUi.header(
              context,
              _editing ? 'Chỉnh sửa lớp học phần' : 'Thêm lớp học phần',
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  Text(
                    _editing ? 'Chỉnh sửa lớp học phần' : 'Thêm lớp học phần',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: SectionUi.ink,
                    ),
                  ),
                  Text(
                    _editing
                        ? 'Cập nhật thông tin lớp hiện có'
                        : 'Tạo lớp cho học kỳ được chọn',
                    style: const TextStyle(
                      fontSize: 11,
                      color: SectionUi.secondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_error != null && !_loadedOnce)
                    Center(
                      child: Column(
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    if (_createBlockedByLecturerApi) ...[
                      Container(
                        key: const ValueKey('f11-lecturer-api-blocked'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: SectionUi.amberSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: SectionUi.amber.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: SectionUi.amber,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Chưa thể tạo lớp mới: Backend chưa cung cấp API danh mục giảng viên chính thức để chọn giảng viên phụ trách.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: SectionUi.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    KeyedSubtree(
                      key: _generalSectionKey,
                      child: _generalCard(),
                    ),
                    const SizedBox(height: 12),
                    KeyedSubtree(
                      key: _scheduleSectionKey,
                      child: _scheduleCard(),
                    ),
                    const SizedBox(height: 12),
                    _statusCard(),
                  ],
                ],
              ),
            ),
            if (!_loading && _loadedOnce)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: SectionUi.outline)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 110),
                          child: SingleChildScrollView(
                            child: Container(
                              key: const ValueKey('f11-form-error'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: SectionUi.redSoft,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFF3B7B7),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1),
                                    child: Icon(
                                      Icons.error_outline_rounded,
                                      size: 16,
                                      color: SectionUi.red,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: const TextStyle(
                                        color: SectionUi.red,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            key: const ValueKey('f11-form-cancel'),
                            onPressed: _saving
                                ? null
                                : () => Navigator.of(context).maybePop(),
                            style: FilledButton.styleFrom(
                              backgroundColor: SectionUi.blueSoft,
                              foregroundColor: SectionUi.navy,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: const Text('Hủy'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            key: const ValueKey('f11-form-save'),
                            onPressed:
                                (_saving ||
                                    _createBlockedByLecturerApi ||
                                    (!_isUnchangedHistoricalOffering &&
                                        (_termCoursesLoading ||
                                            _termCoursesError != null)) ||
                                    (!_canPreserveInitialLecturer &&
                                        (_lecturersLoading ||
                                            _lecturersError != null)))
                                ? null
                                : _save,
                            style: FilledButton.styleFrom(
                              backgroundColor: SectionUi.navy,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(
                              _saving
                                  ? 'Đang lưu...'
                                  : _editing
                                  ? 'Lưu thay đổi'
                                  : 'Tạo lớp học phần',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _generalCard() {
    final termIds = _terms.map((t) => t.id).toSet();
    final safeTermId = termIds.contains(_termId) ? _termId : null;
    final dropdownOptions = _dropdownLecturerOptions;
    final lecturerIds = dropdownOptions.map((l) => l.id).toSet();
    final safeLecturerId = lecturerIds.contains(_lecturerId)
        ? _lecturerId
        : null;
    final selectedLecturerOption = dropdownOptions
        .where((l) => l.id == safeLecturerId)
        .cast<AdminSectionLecturerOption?>()
        .firstOrNull;

    return SectionUi.card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin lớp học phần',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: SectionUi.ink,
            ),
          ),
          const SizedBox(height: 8),
          _label('Môn học *'),
          OutlinedButton(
            key: const ValueKey('f11-pick-course'),
            onPressed:
                (_saving ||
                    _termId == null ||
                    _termCoursesLoading ||
                    _termCoursesError != null)
                ? null
                : _pickCourse,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              alignment: Alignment.centerLeft,
              side: const BorderSide(color: SectionUi.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedCourse?.name ?? 'Chọn môn học',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: _selectedCourse == null
                              ? FontWeight.w400
                              : FontWeight.w600,
                          color: _selectedCourse == null
                              ? SectionUi.secondary
                              : SectionUi.ink,
                        ),
                      ),
                      if (_selectedCourse != null)
                        Text(
                          '${_selectedCourse!.code} · ${_selectedCourse!.credits} tín chỉ'
                          '${_selectedCourse!.isActive ? '' : ' · Ngừng hoạt động'}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: SectionUi.secondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.search_rounded,
                  size: 18,
                  color: SectionUi.secondary,
                ),
              ],
            ),
          ),
          if (_termCoursesLoading)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                key: const ValueKey('f11-term-courses-loading'),
                children: const [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Đang tải danh sách môn mở của học kỳ...',
                      style: TextStyle(
                        fontSize: 11,
                        color: SectionUi.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (_termCoursesError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                key: const ValueKey('f11-term-courses-error'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFF3B7B7)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _termCoursesError!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: SectionUi.red,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('f11-term-courses-retry'),
                      onPressed: _saving ? null : _retryTermCourses,
                      icon: const Icon(Icons.refresh_rounded, size: 15),
                      label: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            )
          else if (_termId != null && _courses.where((c) => c.isActive).isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                key: const ValueKey('f11-term-courses-empty'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: SectionUi.amberSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: SectionUi.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: const Text(
                  'Học kỳ này chưa có môn học đang hoạt động được cấu hình mở. Vui lòng cập nhật danh sách môn học tại Quản lý học kỳ (F10).',
                  style: TextStyle(fontSize: 11, color: SectionUi.ink),
                ),
              ),
            ),
          const SizedBox(height: 10),
          _pair(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Học kỳ *'),
                DropdownButtonFormField<int>(
                  key: const ValueKey('f11-term-dropdown'),
                  initialValue: safeTermId,
                  isExpanded: true,
                  decoration: _decoration('Chọn học kỳ'),
                  items: _terms
                      .map(
                        (t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(
                            t.label,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _saving ? null : _onTermChanged,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Đợt giảng dạy *'),
                DropdownButtonFormField<int>(
                  key: const ValueKey('f11-phase-dropdown'),
                  initialValue: _teachingPhase,
                  isExpanded: true,
                  decoration: _decoration(''),
                  items: const [
                    DropdownMenuItem(
                      value: 1,
                      child: Text('Đợt 1', style: TextStyle(fontSize: 12)),
                    ),
                    DropdownMenuItem(
                      value: 2,
                      child: Text('Đợt 2', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                  onChanged: _saving
                      ? null
                      : (v) => setState(() => _teachingPhase = v ?? 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _label('Giảng viên phụ trách *'),
          _buildLecturerField(
            dropdownOptions: dropdownOptions,
            safeLecturerId: safeLecturerId,
            selectedLecturerOption: selectedLecturerOption,
          ),
          const SizedBox(height: 10),
          _pair(
            _textField(
              'Mã lớp học phần *',
              _code,
              'Ví dụ: OOSE330679_02',
              fieldKey: const ValueKey('f11-code-field'),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Tín chỉ (môn)'),
                Container(
                  height: 40,
                  width: double.infinity,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F6FA),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: SectionUi.outline),
                  ),
                  child: Text(
                    _selectedCourse == null
                        ? '—'
                        : '${_selectedCourse!.credits}',
                    key: const ValueKey('f11-credits-readonly'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: SectionUi.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _textField(
                  'Sĩ số tối đa *',
                  _capacity,
                  '40',
                  numeric: true,
                  fieldKey: const ValueKey('f11-capacity-field'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _textField(
                  'Sĩ số tối thiểu *',
                  _minEnrollment,
                  '0',
                  numeric: true,
                  fieldKey: const ValueKey('f11-min-field'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _textField(
                  'Chỗ dự phòng',
                  _reserved,
                  '0',
                  numeric: true,
                  fieldKey: const ValueKey('f11-reserved-field'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scheduleCard() => SectionUi.card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Lịch học & hình thức',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: SectionUi.ink,
                ),
              ),
            ),
            TextButton.icon(
              key: const ValueKey('f11-add-slot'),
              onPressed: _saving ? null : _addSlot,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Thêm lịch'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _label('Hình thức giảng dạy *'),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            ChoiceChip(
              key: const ValueKey('f11-delivery-onsite'),
              label: const Text('Trực tiếp', style: TextStyle(fontSize: 11)),
              selected: !_isOnline,
              onSelected: _saving
                  ? null
                  : (_) => setState(() {
                      _deliveryMode = 'ONSITE';
                      _scheduleError = null;
                    }),
            ),
            ChoiceChip(
              key: const ValueKey('f11-delivery-online'),
              label: const Text('Trực tuyến', style: TextStyle(fontSize: 11)),
              selected: _isOnline,
              onSelected: (_saving || !_selectedCourseCanOpenOnline)
                  ? null
                  : (_) => setState(() {
                      _deliveryMode = 'ONLINE';
                      _scheduleError = null;
                    }),
            ),
          ],
        ),
        if (_selectedCourse != null && !_selectedCourseCanOpenOnline)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Môn học này chỉ được mở hình thức Trực tiếp theo quy tắc từ Backend.',
              key: ValueKey('f11-delivery-online-locked'),
              style: TextStyle(fontSize: 10, color: SectionUi.secondary),
            ),
          ),
        if (_isOnline)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Lớp trực tuyến không cần phòng học (room để trống khi lưu); vẫn cần lịch học và giảng viên.',
              key: ValueKey('f11-delivery-online-note'),
              style: TextStyle(fontSize: 10, color: SectionUi.green),
            ),
          ),
        if (_roomsError != null && !_isOnline)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Không tải được danh mục phòng: $_roomsError',
              style: const TextStyle(fontSize: 10, color: SectionUi.amber),
            ),
          ),
        if (_scheduleError != null)
          Container(
            key: const ValueKey('f11-slot-room-error'),
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8, bottom: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: SectionUi.redSoft,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF3B7B7)),
            ),
            child: Text(
              _scheduleError!,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: SectionUi.red,
              ),
            ),
          ),
        const SizedBox(height: 6),
        if (_slots.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Chưa có buổi học nào. Nhấn "+ Thêm lịch" để bổ sung.',
              style: TextStyle(fontSize: 11, color: SectionUi.secondary),
            ),
          )
        else
          for (var i = 0; i < _slots.length; i++) ...[
            if (i > 0) const Divider(height: 18, color: SectionUi.outline),
            Row(
              children: [
                Text(
                  'Buổi ${i + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SectionUi.navy,
                  ),
                ),
                const Spacer(),
                IconButton(
                  key: ValueKey('f11-remove-slot-$i'),
                  tooltip: 'Xóa buổi học',
                  onPressed: _saving ? null : () => _removeSlot(i),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: SectionUi.red,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Thứ *'),
                      DropdownButtonFormField<int>(
                        key: ValueKey('f11-slot-day-$i'),
                        initialValue: _slots[i].dayOfWeek,
                        isExpanded: true,
                        decoration: _decoration(''),
                        items: [
                          for (var d = 1; d <= 7; d++)
                            DropdownMenuItem(
                              value: d,
                              child: Text(
                                SectionUi.dayLabel(d),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                        ],
                        onChanged: _saving
                            ? null
                            : (v) => setState(
                                () => _slots[i].dayOfWeek = v ?? 1,
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _textField(
                    'Tiết BĐ *',
                    _slots[i].startController,
                    '1',
                    numeric: true,
                    fieldKey: ValueKey('f11-slot-start-$i'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _textField(
                    'Tiết KT *',
                    _slots[i].endController,
                    '4',
                    numeric: true,
                    fieldKey: ValueKey('f11-slot-end-$i'),
                  ),
                ),
              ],
            ),
            if (!_isOnline) ...[
              const SizedBox(height: 8),
              _buildRoomField(i),
            ],
          ],
        const SizedBox(height: 8),
        const Text(
          'Lịch, phòng và xung đột giảng viên được Backend kiểm tra khi lưu.',
          style: TextStyle(fontSize: 10, color: SectionUi.secondary),
        ),
      ],
    ),
  );

  Widget _buildRoomField(int index) {
    final controller = _slots[index].roomController;
    if (!widget.repository.supportsRoomCatalog || _rooms.isEmpty) {
      return _textField(
        'Phòng học *',
        controller,
        'Ví dụ: A2-203',
        fieldKey: ValueKey('f11-slot-room-$index'),
      );
    }

    final rawCurrent = controller.text.trim();
    final normalizedCurrent = rawCurrent.toUpperCase();
    final matchedRoom = _rooms
        .where((r) => r.normalizedCode == normalizedCurrent)
        .cast<AdminRoomOption?>()
        .firstOrNull;
    final hasLegacyInvalid = rawCurrent.isNotEmpty && matchedRoom == null;
    final dropdownValue = matchedRoom != null
        ? matchedRoom.code
        : (hasLegacyInvalid ? rawCurrent : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Phòng học *'),
        DropdownButtonFormField<String>(
          key: ValueKey('f11-slot-room-dropdown-$index'),
          initialValue: dropdownValue,
          isExpanded: true,
          decoration: _decoration('Chọn phòng học'),
          items: [
            if (hasLegacyInvalid)
              DropdownMenuItem<String>(
                value: rawCurrent,
                child: Text(
                  '$rawCurrent (không còn trong danh mục phòng)',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SectionUi.amber,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            for (final room in _rooms)
              DropdownMenuItem<String>(
                value: room.code,
                child: Text(
                  room.label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
          onChanged: _saving
              ? null
              : (value) {
                  setState(() {
                    controller.text = value ?? '';
                    _scheduleError = null;
                  });
                },
        ),
        if (hasLegacyInvalid)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Phòng cũ "$rawCurrent" không còn trong danh mục phòng hoạt động. Vui lòng chọn phòng mới trước khi mở lớp.',
              key: ValueKey('f11-slot-room-legacy-warning-$index'),
              style: const TextStyle(fontSize: 10, color: SectionUi.amber),
            ),
          ),
      ],
    );
  }

  Widget _statusCard() => SectionUi.card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Trạng thái *'),
        DropdownButtonFormField<String>(
          key: const ValueKey('f11-status-dropdown'),
          initialValue: SectionFormValidator.validStatuses.contains(_status)
              ? _status
              : 'DRAFT',
          isExpanded: true,
          decoration: _decoration('Chọn trạng thái'),
          items:
              const [
                    'DRAFT',
                    'OPEN',
                    'CLOSED',
                    'IN_PROGRESS',
                    'COMPLETED',
                    'CANCELLED',
                  ]
                  .map(
                    (v) => DropdownMenuItem(
                      value: v,
                      child: Text(
                        SectionUi.statusLabel(v),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  )
                  .toList(),
          onChanged: _saving
              ? null
              : (v) => setState(() => _status = v ?? 'DRAFT'),
        ),
      ],
    ),
  );

  Widget _pair(Widget left, Widget right) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < 300
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 8), right],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 10),
              Expanded(child: right),
            ],
          ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Container(
          width: 2.5,
          height: 11,
          decoration: BoxDecoration(
            color: SectionUi.navy,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: SectionUi.ink,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _textField(
    String label,
    TextEditingController controller,
    String hint, {
    bool numeric = false,
    Key? fieldKey,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      SizedBox(
        height: 40,
        child: TextField(
          key: fieldKey,
          controller: controller,
          enabled: !_saving,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          style: const TextStyle(fontSize: 12),
          decoration: _decoration(hint),
        ),
      ),
    ],
  );

  Widget _buildLecturerField({
    required List<AdminSectionLecturerOption> dropdownOptions,
    required int? safeLecturerId,
    required AdminSectionLecturerOption? selectedLecturerOption,
  }) {
    final currentDisplay = _lecturerName?.trim().isNotEmpty == true
        ? '$_lecturerName ($_lecturerCode)'
        : _lecturerCode;

    if (!widget.repository.supportsLecturerCatalog) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F6FA),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: SectionUi.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _editing
                  ? currentDisplay
                  : 'Chưa có API danh mục giảng viên chính thức',
              style: TextStyle(
                fontSize: 12,
                fontWeight: _editing ? FontWeight.w600 : FontWeight.w400,
                color: _editing ? SectionUi.ink : SectionUi.secondary,
              ),
            ),
            if (_editing)
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Text(
                  'Chưa có API danh mục giảng viên để đổi giảng viên; giữ nguyên giảng viên hiện tại khi lưu.',
                  style: TextStyle(
                    fontSize: 10,
                    color: SectionUi.secondary,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    if (_selectedCourse == null || _termId == null) {
      return Container(
        key: const ValueKey('f11-lecturer-awaiting-course'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F6FA),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: SectionUi.outline),
        ),
        child: const Text(
          'Chọn học kỳ và môn học để tải giảng viên đúng bộ môn.',
          style: TextStyle(fontSize: 11, color: SectionUi.secondary),
        ),
      );
    }

    if (_lecturersLoading) {
      return Container(
        key: const ValueKey('f11-lecturers-loading'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F6FA),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: SectionUi.outline),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _canPreserveInitialLecturer
                    ? 'Đang tải danh sách giảng viên (hiện tại: $currentDisplay)...'
                    : 'Đang tải danh sách giảng viên phù hợp...',
                style: const TextStyle(
                  fontSize: 11,
                  color: SectionUi.secondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_lecturersError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_canPreserveInitialLecturer)
            Container(
              key: const ValueKey('f11-lecturer-preserved'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6FA),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: SectionUi.outline),
              ),
              child: Text(
                'Giảng viên hiện tại: $currentDisplay (được giữ nguyên khi lưu).',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: SectionUi.ink,
                ),
              ),
            ),
          Container(
            key: const ValueKey('f11-lecturers-error'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1F1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF3B7B7)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _lecturersError!,
                    style: const TextStyle(fontSize: 11, color: SectionUi.red),
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('f11-lecturers-retry'),
                  onPressed: _saving ? null : _retryEligibleLecturers,
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_lecturers.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_canPreserveInitialLecturer)
            Container(
              key: const ValueKey('f11-lecturer-preserved'),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F6FA),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: SectionUi.outline),
              ),
              child: Text(
                'Giảng viên hiện tại: $currentDisplay (ngoài danh sách đủ điều kiện · giữ nguyên khi lưu).',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: SectionUi.ink,
                ),
              ),
            ),
          Container(
            key: const ValueKey('f11-lecturers-empty'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: SectionUi.amberSoft,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: SectionUi.amber.withValues(alpha: 0.35),
              ),
            ),
            child: const Text(
              'Không có giảng viên đang hoạt động thuộc bộ môn phụ trách môn học này.',
              style: TextStyle(fontSize: 11, color: SectionUi.ink),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InputDecorator(
          decoration: _decoration(''),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              key: const ValueKey('f11-lecturer-dropdown'),
              value: safeLecturerId,
              hint: const Text(
                'Chọn giảng viên',
                style: TextStyle(fontSize: 11, color: SectionUi.secondary),
              ),
              isExpanded: true,
              isDense: true,
              selectedItemBuilder: (_) => dropdownOptions
                  .map(
                    (l) => Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: SectionUi.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              items: dropdownOptions
                  .map(
                    (l) => DropdownMenuItem<int>(
                      value: l.id,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: SectionUi.ink,
                            ),
                          ),
                          Text(
                            l.detailSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: SectionUi.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _saving
                  ? null
                  : (v) {
                      final picked = dropdownOptions
                          .where((l) => l.id == v)
                          .cast<AdminSectionLecturerOption?>()
                          .firstOrNull;
                      setState(() {
                        _lecturerId = v;
                        _lecturerCode = picked?.code ?? '';
                        _lecturerName = picked?.name;
                        _error = null;
                      });
                    },
            ),
          ),
        ),
        if (selectedLecturerOption != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              selectedLecturerOption.isLegacyCurrent
                  ? 'Giảng viên hiện tại của lớp (ngoài danh sách đủ điều kiện · giữ nguyên nếu không đổi môn hoặc giảng viên).'
                  : 'Mã: ${selectedLecturerOption.code} · Bộ môn: ${selectedLecturerOption.departmentLabel} · Phụ trách: ${selectedLecturerOption.workloadLabel}',
              key: const ValueKey('f11-lecturer-meta'),
              style: const TextStyle(fontSize: 10, color: SectionUi.secondary),
            ),
          ),
      ],
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 11),
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: SectionUi.outline),
    ),
  );
}

class SectionCoursePickerSheet extends StatefulWidget {
  const SectionCoursePickerSheet({
    super.key,
    required this.courses,
    this.initialHistoricalCourseId,
  });

  final List<AdminSectionCourseOption> courses;
  final int? initialHistoricalCourseId;

  @override
  State<SectionCoursePickerSheet> createState() =>
      _SectionCoursePickerSheetState();
}

class _SectionCoursePickerSheetState extends State<SectionCoursePickerSheet> {
  final _search = TextEditingController();
  late List<AdminSectionCourseOption> _items;

  @override
  void initState() {
    super.initState();
    _items = List<AdminSectionCourseOption>.from(widget.courses);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _runSearch(String query) {
    final keyword = query.trim().toLowerCase();
    setState(() {
      if (keyword.isEmpty) {
        _items = List<AdminSectionCourseOption>.from(widget.courses);
      } else {
        _items = widget.courses
            .where(
              (c) =>
                  c.code.toLowerCase().contains(keyword) ||
                  c.name.toLowerCase().contains(keyword),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chọn môn học mở trong học kỳ',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: SectionUi.ink,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('f11-course-picker-search'),
                controller: _search,
                onChanged: _runSearch,
                onSubmitted: _runSearch,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Nhập mã môn hoặc tên môn...',
                  suffixIcon: IconButton(
                    onPressed: () => _runSearch(_search.text),
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: widget.courses.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Học kỳ này chưa được cấu hình môn học mở. Vui lòng cập nhật học kỳ tại Quản lý học kỳ (F10).',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : _items.isEmpty
                    ? const Center(
                        child: Text(
                          'Không tìm thấy môn học phù hợp trong danh sách môn mở của học kỳ.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final course = _items[index];
                          final isHistorical =
                              !course.isActive &&
                              course.id == widget.initialHistoricalCourseId;
                          return ListTile(
                            dense: true,
                            title: Text(
                              course.name,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${course.code} · ${course.credits} tín chỉ'
                              '${isHistorical ? ' · Môn hiện tại (ngừng hoạt động)' : ''}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            onTap: () => Navigator.of(context).pop(course),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

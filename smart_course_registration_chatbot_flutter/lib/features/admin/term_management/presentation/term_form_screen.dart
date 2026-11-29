import 'package:flutter/material.dart';
import '../data/term_management_repository.dart';
import '../domain/admin_academic_term.dart';
import 'term_error_message.dart';
import 'term_form_validator.dart';
import 'term_ui.dart';

class TermFormScreen extends StatefulWidget {
  const TermFormScreen({super.key, required this.repository, this.termId});
  final TermManagementRepository repository;
  final int? termId;
  @override
  State<TermFormScreen> createState() => _TermFormScreenState();
}

class _TermFormScreenState extends State<TermFormScreen> {
  final _year = TextEditingController(), _name = TextEditingController();
  final _credits = TextEditingController(text: '28');
  final Map<String, DateTime?> _dates = {};
  String _status = 'PLANNED';
  bool _loading = false, _saving = false, _scheduleChanged = false;
  String? _error;
  int _request = 0;

  static const _dateLabels = <String, String>{
    'startAt': 'Bắt đầu học kỳ *',
    'endAt': 'Kết thúc học kỳ *',
    'phase1StartAt': 'Bắt đầu đợt 1',
    'phase1EndAt': 'Kết thúc đợt 1',
    'phase2StartAt': 'Bắt đầu đợt 2',
    'phase2EndAt': 'Kết thúc đợt 2',
    'registrationStartAt': 'Bắt đầu đăng ký',
    'registrationEndAt': 'Kết thúc đăng ký',
    'adjustmentStartAt': 'Bắt đầu điều chỉnh',
    'adjustmentEndAt': 'Kết thúc điều chỉnh',
  };

  @override
  void initState() {
    super.initState();
    if (widget.termId != null) {
      _loading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void dispose() {
    _request++;
    _year.dispose();
    _name.dispose();
    _credits.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final term = await widget.repository.getTermDetails(widget.termId!);
      if (!mounted || request != _request) return;
      _year.text = term.academicYear;
      _name.text = term.termName;
      _credits.text = TermUi.credits(term.maxCreditsPerTerm);
      _dates.addAll({
        'startAt': term.startAt,
        'endAt': term.endAt,
        'phase1StartAt': term.phase1StartAt,
        'phase1EndAt': term.phase1EndAt,
        'phase2StartAt': term.phase2StartAt,
        'phase2EndAt': term.phase2EndAt,
        'registrationStartAt': term.registrationStartAt,
        'registrationEndAt': term.registrationEndAt,
        'adjustmentStartAt': term.adjustmentStartAt,
        'adjustmentEndAt': term.adjustmentEndAt,
      });
      setState(() {
        _status = term.status;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      setState(() {
        _error = termErrorMessage(error);
        _loading = false;
      });
    }
  }

  Future<void> _pick(String key) async {
    final existing = _dates[key];
    final civil = existing == null
        ? DateTime.now()
        : TermTime.inVietnam(existing);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: civil,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (pickedDate == null || !mounted) return;
    final hasTime =
        key.startsWith('registration') || key.startsWith('adjustment');
    DateTime instant;
    if (hasTime) {
      final time = await showTimePicker(
        context: context,
        initialTime: TermTime.initialTime(key, existing),
      );
      if (time == null || !mounted) return;
      instant = TermTime.fromVietnam(
        DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          time.hour,
          time.minute,
        ),
      );
    } else {
      instant = TermTime.dateBoundary(
        pickedDate,
        end: key.endsWith('EndAt') || key == 'endAt',
      );
    }
    setState(() {
      _dates[key] = instant;
      if (widget.termId != null &&
          (key == 'startAt' || key == 'endAt' || key.startsWith('phase'))) {
        _scheduleChanged = true;
      }
      _error = null;
    });
  }

  AdminAcademicTerm? _candidate() {
    final credits = double.tryParse(_credits.text.trim().replaceAll(',', '.'));
    if (credits == null || !credits.isFinite || credits <= 0) {
      _error = 'Giới hạn tín chỉ phải là số hữu hạn lớn hơn 0.';
      return null;
    }
    if (_dates['startAt'] == null || _dates['endAt'] == null) {
      _error = 'Vui lòng chọn ngày bắt đầu và kết thúc học kỳ.';
      return null;
    }
    return AdminAcademicTerm(
      id: widget.termId,
      academicYear: _year.text,
      termName: _name.text,
      status: _status,
      maxCreditsPerTerm: credits,
      startAt: _dates['startAt']!,
      endAt: _dates['endAt']!,
      phase1StartAt: _dates['phase1StartAt'],
      phase1EndAt: _dates['phase1EndAt'],
      phase2StartAt: _dates['phase2StartAt'],
      phase2EndAt: _dates['phase2EndAt'],
      registrationStartAt: _dates['registrationStartAt'],
      registrationEndAt: _dates['registrationEndAt'],
      adjustmentStartAt: _dates['adjustmentStartAt'],
      adjustmentEndAt: _dates['adjustmentEndAt'],
    );
  }

  Future<void> _save() async {
    if (_saving || _loading) return;
    final candidate = _candidate();
    if (candidate == null) {
      setState(() {});
      return;
    }
    final validation = TermFormValidator.validate(candidate);
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.termId == null) {
        await widget.repository.createTerm(candidate);
      } else {
        await widget.repository.updateTerm(candidate);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.termId == null ? 'Đã thêm học kỳ.' : 'Đã lưu thay đổi.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final message = termErrorMessage(error);
      setState(() => _error = message);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.termId != null;
    return Scaffold(
      backgroundColor: TermUi.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            TermUi.header(
              context,
              editing ? 'Chỉnh sửa học kỳ' : 'Thêm học kỳ mới',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                children: [
                  Text(
                    editing ? 'Chỉnh sửa học kỳ' : 'Thêm học kỳ',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: TermUi.ink,
                    ),
                  ),
                  const Text(
                    'Thiết lập thông tin và các mốc thời gian đào tạo',
                    style: TextStyle(fontSize: 11, color: TermUi.secondary),
                  ),
                  const SizedBox(height: 10),
                  if (_loading)
                    const Center(child: CircularProgressIndicator())
                  else if (_error != null && editing && _dates.isEmpty)
                    Center(
                      child: Column(
                        children: [
                          Text(_error!),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    TermUi.card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _title('Thông tin chung'),
                          _pair(
                            _textField('Năm học *', _year, 'Ví dụ: 2027–2028'),
                            _textField(
                              'Tên học kỳ *',
                              _name,
                              'Ví dụ: Học kỳ 1',
                            ),
                          ),
                          _pair(
                            _statusField(),
                            _textField(
                              'Tín chỉ tối đa *',
                              _credits,
                              '28',
                              numeric: true,
                            ),
                          ),
                          _pair(_dateField('startAt'), _dateField('endAt')),
                          const Padding(
                            padding: EdgeInsets.only(top: 7),
                            child: Text(
                              'Khi chọn ngày: bắt đầu 00:00, kết thúc 23:59:59.999 (giờ Việt Nam).',
                              style: TextStyle(
                                fontSize: 10,
                                color: TermUi.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 11),
                    TermUi.card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _title('Hai đợt giảng dạy'),
                          _pair(
                            _dateField('phase1StartAt'),
                            _dateField('phase1EndAt'),
                          ),
                          _pair(
                            _dateField('phase2StartAt'),
                            _dateField('phase2EndAt'),
                          ),
                          const Text(
                            'Ngày của từng đợt nằm trong khoảng học kỳ.',
                            style: TextStyle(
                              fontSize: 10,
                              color: TermUi.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 11),
                    TermUi.card(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _title('Các mốc đăng ký học phần'),
                          _pair(
                            _dateField('registrationStartAt'),
                            _dateField('registrationEndAt'),
                          ),
                          _pair(
                            _dateField('adjustmentStartAt'),
                            _dateField('adjustmentEndAt'),
                          ),
                          const Text(
                            'Các mốc này cần cả ngày và giờ.',
                            style: TextStyle(
                              fontSize: 10,
                              color: TermUi.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      '* Thông tin bắt buộc. Tất cả mốc thời gian cần được cấu hình trước khi lưu.',
                      style: TextStyle(fontSize: 10, color: TermUi.secondary),
                    ),
                    if (_scheduleChanged)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Thay đổi thời gian học kỳ hoặc đợt giảng dạy có thể ảnh hưởng lịch các lớp học phần đã tạo.',
                          style: TextStyle(
                            color: Color(0xFFA46711),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (TermFormValidator.windowsOverlapDates(
                      _dates['registrationStartAt'],
                      _dates['registrationEndAt'],
                      _dates['adjustmentStartAt'],
                      _dates['adjustmentEndAt'],
                    ))
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Thời gian đăng ký và điều chỉnh đang chồng lấn. Vui lòng kiểm tra.',
                          style: TextStyle(
                            color: Color(0xFFA46711),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            if (!_loading && (!editing || _dates.isNotEmpty))
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: TermUi.outline)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE6EFFD), foregroundColor: TermUi.navy),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('f10-save'),
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: TermUi.navy,
                        ),
                        child: Text(
                          _saving
                              ? 'Đang lưu...'
                              : editing
                              ? 'Lưu thay đổi'
                              : 'Lưu học kỳ',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _title(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: TermUi.ink,
      ),
    ),
  );
  Widget _pair(Widget left, Widget right) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: LayoutBuilder(builder: (context, constraints) => constraints.maxWidth < 300
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [left, const SizedBox(height: 7), right])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: left), const SizedBox(width: 10), Expanded(child: right)])),
  );
  Widget _label(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      Container(width: 2.5, height: 11, decoration: BoxDecoration(color: TermUi.navy, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 6),
      Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: TermUi.ink))),
    ]),
  );
  Widget _textField(
    String label,
    TextEditingController controller,
    String hint, {
    bool numeric = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      SizedBox(
        height: 36,
        child: TextField(
          controller: controller,
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: const TextStyle(fontSize: 12),
          decoration: _decoration(hint),
        ),
      ),
    ],
  );
  Widget _statusField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label('Trạng thái'),
      SizedBox(
        height: 36,
        child: DropdownButtonFormField<String>(
          initialValue: _status,
          isExpanded: true,
          decoration: _decoration(''),
          items: const ['PLANNED', 'ACTIVE', 'CLOSED', 'COMPLETED']
              .map(
                (v) => DropdownMenuItem(
                  value: v,
                  child: Text(
                    TermUi.status(v),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _status = v ?? 'PLANNED'),
        ),
      ),
    ],
  );
  Widget _dateField(String key) {
    final value = _dates[key];
    final hasTime =
        key.startsWith('registration') || key.startsWith('adjustment');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(_dateLabels[key]!),
        SizedBox(
          height: 36,
          child: OutlinedButton(
            key: ValueKey('f10-date-$key'),
            onPressed: _saving ? null : () => _pick(key),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              side: const BorderSide(color: TermUi.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value == null
                        ? (hasTime ? 'dd/mm/yyyy hh:mm' : 'dd/mm/yyyy')
                        : hasTime
                        ? TermTime.dateTime(value)
                        : TermTime.date(value),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: value == null
                          ? const Color(0xFF91A0B1)
                          : TermUi.ink,
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 14,
                  color: TermUi.secondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 11),
    contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: const BorderSide(color: TermUi.outline),
    ),
  );
}

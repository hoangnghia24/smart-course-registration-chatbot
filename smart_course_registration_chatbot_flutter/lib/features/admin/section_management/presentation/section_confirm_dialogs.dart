import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'section_ui.dart';

enum SectionStatusAction { open, close, cancel }

const int kMaxCancelReasonLength = 500;

typedef SectionCancelConfirmation = ({bool confirmed, String? reason});

Future<SectionCancelConfirmation> showSectionCancelConfirmDialog(
  BuildContext context, {
  required String sectionCode,
  int currentEnrollment = 0,
}) async {
  final result = await showDialog<SectionCancelConfirmation>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _SectionCancelConfirmDialog(
      sectionCode: sectionCode,
      currentEnrollment: currentEnrollment,
    ),
  );
  return result ?? (confirmed: false, reason: null);
}

class _SectionCancelConfirmDialog extends StatefulWidget {
  const _SectionCancelConfirmDialog({
    required this.sectionCode,
    required this.currentEnrollment,
  });

  final String sectionCode;
  final int currentEnrollment;

  @override
  State<_SectionCancelConfirmDialog> createState() =>
      _SectionCancelConfirmDialogState();
}

class _SectionCancelConfirmDialogState
    extends State<_SectionCancelConfirmDialog> {
  final TextEditingController _reasonController = TextEditingController();
  String? _reasonError;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _reasonController.text.trim();
    if (trimmed.length > kMaxCancelReasonLength) {
      setState(() {
        _reasonError =
            'Lý do hủy lớp không được vượt quá $kMaxCancelReasonLength ký tự.';
      });
      return;
    }
    Navigator.of(
      context,
    ).pop((confirmed: true, reason: trimmed.isEmpty ? null : trimmed));
  }

  @override
  Widget build(BuildContext context) {
    final lines = [
      if (widget.currentEnrollment > 0)
        'Hiện có ${widget.currentEnrollment} sinh viên đã đăng ký sẽ bị ảnh hưởng.'
      else
        'Sinh viên đã đăng ký sẽ bị ảnh hưởng.',
      'Backend chuyển đăng ký sang trạng thái hủy lớp.',
      'Chỉ xác nhận khi đã kiểm tra kỹ.',
    ];

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: SectionUi.redSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.priority_high_rounded,
                color: SectionUi.red,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Xác nhận hủy lớp',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: SectionUi.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.sectionCode,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: SectionUi.navy,
              ),
            ),
            const SizedBox(height: 10),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SectionUi.secondary,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('f11-cancel-reason-input'),
              controller: _reasonController,
              minLines: 2,
              maxLines: 3,
              maxLength: kMaxCancelReasonLength,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              onChanged: (value) {
                if (_reasonError != null &&
                    value.trim().length <= kMaxCancelReasonLength) {
                  setState(() => _reasonError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Lý do hủy lớp (không bắt buộc)',
                hintText: 'VD: Không đủ sĩ số tối thiểu để mở lớp',
                errorText: _reasonError,
                errorMaxLines: 2,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('f11-confirm-cancel'),
                    onPressed: () => Navigator.of(
                      context,
                    ).pop((confirmed: false, reason: null)),
                    style: FilledButton.styleFrom(
                      backgroundColor: SectionUi.blueSoft,
                      foregroundColor: SectionUi.navy,
                    ),
                    child: const Text('Quay lại'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('f11-confirm-accept'),
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: SectionUi.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Hủy lớp'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> showSectionStatusConfirmDialog(
  BuildContext context, {
  required SectionStatusAction action,
  required String sectionCode,
  int currentEnrollment = 0,
}) async {
  final (
    icon,
    iconFg,
    iconBg,
    title,
    lines,
    confirmText,
    confirmBg,
  ) = switch (action) {
    SectionStatusAction.open => (
      Icons.check_rounded,
      SectionUi.green,
      SectionUi.greenSoft,
      'Xác nhận mở lớp',
      const [
        'Lớp sẽ được mở theo điều kiện Backend.',
        'Kiểm tra lịch học trước khi xác nhận.',
      ],
      'Mở lớp',
      SectionUi.green,
    ),
    SectionStatusAction.close => (
      Icons.priority_high_rounded,
      SectionUi.amber,
      SectionUi.amberSoft,
      'Xác nhận đóng lớp',
      const [
        'Lớp sẽ được đóng theo quy định hiện hành.',
        'Bạn có chắc muốn tiếp tục?',
      ],
      'Đóng lớp',
      SectionUi.navy,
    ),
    SectionStatusAction.cancel => (
      Icons.priority_high_rounded,
      SectionUi.red,
      SectionUi.redSoft,
      'Xác nhận hủy lớp',
      [
        if (currentEnrollment > 0)
          'Hiện có $currentEnrollment sinh viên đã đăng ký sẽ bị ảnh hưởng.'
        else
          'Sinh viên đã đăng ký sẽ bị ảnh hưởng.',
        'Backend chuyển đăng ký sang trạng thái hủy lớp.',
        'Chỉ xác nhận khi đã kiểm tra kỹ.',
      ],
      'Hủy lớp',
      SectionUi.red,
    ),
  };

  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconFg, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: SectionUi.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sectionCode,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: SectionUi.navy,
            ),
          ),
          const SizedBox(height: 10),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: SectionUi.secondary,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const ValueKey('f11-confirm-cancel'),
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  style: FilledButton.styleFrom(
                    backgroundColor: SectionUi.blueSoft,
                    foregroundColor: SectionUi.navy,
                  ),
                  child: const Text('Quay lại'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('f11-confirm-accept'),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: confirmBg,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(confirmText),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  return confirmed == true;
}

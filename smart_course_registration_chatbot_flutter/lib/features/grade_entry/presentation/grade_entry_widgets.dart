import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'grade_entry_controller.dart';

const gradeEntryMuted = Color(0xFF68788D);
const gradeEntryGreen = Color(0xFF2A7A4B);
const gradeEntryRed = Color(0xFFB42318);

class GradeWindowPanel extends StatelessWidget {
  const GradeWindowPanel({super.key, required this.controller});
  final GradeEntryController controller;

  @override
  Widget build(BuildContext context) {
    final window = controller.window!;
    final state = window.state;
    final label = controller.extensionActivatedLocally && window.canExtend
        ? 'Đã kích hoạt gia hạn · đang làm mới trạng thái'
        : !controller.canEditNow &&
              (state == 'open' || state == 'extension' || state == 'reopened')
        ? 'Đã hết hạn · đang làm mới trạng thái'
        : switch (state) {
            'open' => 'Đang trong hạn',
            'extension' => 'Đang gia hạn',
            'expired' => 'Đã quá hạn',
            'reopened' => 'Được Admin mở lại',
            'upcoming' => 'Chưa đến hạn',
            'unconfigured' => 'Chưa thiết lập thời hạn',
            'locked' => 'Đã khóa điểm',
            'cancelled' => 'Lớp đã bị hủy',
            'reopenScheduled' => 'Admin đã lên lịch mở lại',
            _ => 'Đã hết hạn nhập điểm · Liên hệ Admin',
          };
    final date = window.extensionEndAt ?? window.endAt;
    final rawRemaining = date?.difference(
      controller.estimatedServerNow ?? window.serverNow,
    );
    final remaining = rawRemaining == null
        ? null
        : rawRemaining.isNegative
        ? Duration.zero
        : rawRemaining;
    return GradeEntryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: controller.canEditNow ? gradeEntryGreen : gradeEntryRed,
            ),
          ),
          if (window.lockedAt case final lockedAt?)
            Text('Khóa lúc ${formatGradeDate(lockedAt)}'),
          if (window.endAt != null)
            Text(
              'Hạn ban đầu: ${formatGradeDate(window.endAt!)}',
              style: const TextStyle(color: gradeEntryMuted),
            ),
          if (state == 'extension' && remaining != null)
            Text(
              'Còn ${remaining.inDays} ngày ${remaining.inHours % 24} giờ · đến ${formatGradeDate(window.extensionEndAt!)}',
            ),
          if (state == 'reopened' && window.reopenEndAt != null)
            Text('Mở lại đến ${formatGradeDate(window.reopenEndAt!)}'),
          if (controller.extensionActivatedLocally && window.canExtend) ...[
            const SizedBox(height: 12),
            const Text(
              'Đã kích hoạt gia hạn. Tải lại trạng thái để nhập điểm.',
            ),
            TextButton(
              onPressed: controller.busy == null
                  ? controller.refreshWindow
                  : null,
              child: const Text('Tải lại trạng thái'),
            ),
          ],
          if (window.canExtend && !controller.extensionActivatedLocally) ...[
            const SizedBox(height: 12),
            Text(
              window.isLocked
                  ? 'Muốn sửa điểm đã khóa, bạn phải gia hạn. '
                        'Mỗi lớp chỉ có một lượt gia hạn tự động 3 ngày.'
                  : 'Mỗi lớp chỉ có một lượt gia hạn tự động 3 ngày.',
            ),
            const SizedBox(height: 8),
            GradeEntryAction(
              'Gia hạn tự động 3 ngày',
              Icons.schedule,
              controller.canRequestExtension ? controller.extend : null,
            ),
          ],
          if (!window.canEdit && !window.canExtend)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                window.isLocked
                    ? 'Muốn sửa điểm đã khóa, hãy liên hệ Admin để mở lại.'
                    : 'Quyền cập nhật điểm đang bị khóa trên hệ thống.',
              ),
            ),
        ],
      ),
    );
  }
}

String formatGradeDate(DateTime utc) {
  final time = utc.toUtc().add(const Duration(hours: 7));
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.day)}/${two(time.month)}/${time.year} · ${two(time.hour)}:${two(time.minute)}';
}

class GradeEntryTitle extends StatelessWidget {
  const GradeEntryTitle(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: Color(0xFF173B69),
          ),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: gradeEntryMuted),
          ),
      ],
    ),
  );
}

class GradeEntryCard extends StatelessWidget {
  const GradeEntryCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    child: Padding(padding: const EdgeInsets.all(15), child: child),
  );
}

class GradeEntryAction extends StatelessWidget {
  const GradeEntryAction(this.label, this.icon, this.onPressed, {super.key});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
    ),
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}

class GradeEntryBusy extends StatelessWidget {
  const GradeEntryBusy(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Text(label),
      ],
    ),
  );
}

class GradeEntryMessage extends StatelessWidget {
  const GradeEntryMessage(this.label, {super.key, this.onRetry});
  final String label;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => GradeEntryCard(
    child: Column(
      children: [
        Text(label, textAlign: TextAlign.center),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    ),
  );
}

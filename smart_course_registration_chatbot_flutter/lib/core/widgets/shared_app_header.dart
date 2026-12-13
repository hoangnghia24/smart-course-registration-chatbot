import 'package:flutter/material.dart';

import '../../features/auth/data/f01_auth_gateway.dart';
import '../../features/auth/f01_auth_scope.dart';
import '../theme/app_theme.dart';
import 'app_scaffold.dart';

/// MỘT định nghĩa Header dùng chung cho toàn bộ các màn hình đã triển khai.
/// Mỗi kiểu hiển thị là cấu hình của cùng widget, không sao chép lại giao diện.
/// - academic: F03/F04/F23 và các màn hình học vụ sinh viên.
/// - dashboard: Dashboard sinh viên, giảng viên và quản trị.
/// - assistant: màn hình Chatbot (giao diện trắng theo Figma riêng).
/// - toolbar: Dashboard đơn giản/legacy dùng trong Scaffold.appBar.
enum SharedHeaderKind { academic, dashboard, assistant, toolbar }

class SharedAppHeader extends StatelessWidget implements PreferredSizeWidget {
  const SharedAppHeader.academic({
    super.key,
    required this.sectionTitle,
    required this.identityLine,
    this.detail,
    this.leadingIcon = Icons.arrow_back_rounded,
    this.onLeading,
    this.leadingKey,
    this.leadingTooltip = 'Quay lại',
    this.trailing,
  }) : kind = SharedHeaderKind.academic,
       title = 'HCMUTE',
       role = null,
       avatarIcon = Icons.person_outline_rounded,
       onNotification = null,
       onSignOut = null,
       signOutKey = null,
       avatar = null,
       status = null,
       statusColor = null;

  const SharedAppHeader.dashboard({
    super.key,
    required this.role,
    required this.identityLine,
    required this.detail,
    required this.avatarIcon,
    this.onNotification,
    this.onSignOut,
    this.signOutKey,
  }) : kind = SharedHeaderKind.dashboard,
       sectionTitle = null,
       title = 'HCMUTE',
       leadingIcon = null,
       onLeading = null,
       leadingKey = null,
       leadingTooltip = null,
       trailing = null,
       avatar = null,
       status = null,
       statusColor = null;

  const SharedAppHeader.assistant({
    super.key,
    required this.title,
    required this.status,
    this.statusColor = const Color(0xFF986B20),
    required this.avatar,
    this.onLeading,
    this.leadingKey,
    this.trailing,
  }) : kind = SharedHeaderKind.assistant,
       sectionTitle = null,
       identityLine = null,
       detail = null,
       role = null,
       avatarIcon = null,
       leadingIcon = Icons.arrow_back_ios_new_rounded,
       leadingTooltip = 'Quay lại',
       onNotification = null,
       onSignOut = null,
       signOutKey = null;

  const SharedAppHeader.toolbar({
    super.key,
    required this.title,
    this.trailing,
  }) : kind = SharedHeaderKind.toolbar,
       sectionTitle = null,
       identityLine = null,
       detail = null,
       role = null,
       avatarIcon = null,
       leadingIcon = null,
       onLeading = null,
       leadingKey = null,
       leadingTooltip = null,
       avatar = null,
       status = null,
       statusColor = null,
       onNotification = null,
       onSignOut = null,
       signOutKey = null;

  static const Color primary = AppColors.primary;
  static const Color subtle = Color(0xFFCFDFFF);

  final SharedHeaderKind kind;
  final String? sectionTitle;
  final String? title;
  final String? identityLine;
  final String? detail;
  final String? role;
  final String? status;
  final Color? statusColor;
  final IconData? leadingIcon;
  final VoidCallback? onLeading;
  final Key? leadingKey;
  final String? leadingTooltip;
  final Widget? trailing;
  final Widget? avatar;
  final IconData? avatarIcon;
  final VoidCallback? onNotification;
  final VoidCallback? onSignOut;
  final Key? signOutKey;

  @override
  Size get preferredSize => kind == SharedHeaderKind.toolbar
      ? const Size.fromHeight(kToolbarHeight)
      : Size.zero;

  @override
  Widget build(BuildContext context) {
    final chrome = AppPageChrome.maybeOf(context);
    final user = F01AuthScope.maybeOf(context)?.authenticatedUser;
    if (chrome != null && user != null) {
      return _buildSignedInHeader(chrome, user);
    }
    return switch (kind) {
      SharedHeaderKind.academic => _buildAcademic(),
      SharedHeaderKind.dashboard => _buildDashboard(),
      SharedHeaderKind.assistant => _buildAssistant(),
      SharedHeaderKind.toolbar => AppBar(
        title: Text(title ?? 'HCMUTE'),
        actions: trailing == null ? null : [trailing!],
      ),
    };
  }

  Widget _buildSignedInHeader(AppPageChrome chrome, F01User user) {
    final assistant = kind == SharedHeaderKind.assistant;
    final foreground = assistant ? AppColors.text : Colors.white;
    final secondary = assistant ? const Color(0xFF7B8798) : subtle;
    final code = switch (user.role) {
      F01Role.student => user.studentCode?.trim(),
      F01Role.lecturer => user.lecturerCode?.trim(),
      F01Role.admin => user.accountId.toString(),
    };
    final codeLabel = switch (user.role) {
      F01Role.student => 'MSSV',
      F01Role.lecturer => 'MSGV',
      F01Role.admin => 'Mã tài khoản',
    };
    final back = chrome.back ?? onLeading;
    final avatarIcon = switch (user.role) {
      F01Role.student => Icons.person_outline_rounded,
      F01Role.lecturer => Icons.co_present_outlined,
      F01Role.admin => Icons.admin_panel_settings_outlined,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: assistant ? Colors.white : primary,
        border: assistant
            ? const Border(bottom: BorderSide(color: Color(0xFFE7EBF2)))
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconButton(
                key: const ValueKey('shared-header-menu'),
                tooltip: 'Mở menu điều hướng',
                onPressed: chrome.openDrawer,
                icon: Icon(Icons.menu_rounded, color: foreground),
              ),
              if (back != null)
                IconButton(
                  key: leadingKey,
                  tooltip: 'Quay lại',
                  visualDensity: VisualDensity.compact,
                  onPressed: back,
                  icon: Icon(Icons.arrow_back_rounded, color: foreground),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chrome.screen.title.toUpperCase(),
                      key: const ValueKey('shared-header-title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: secondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'HCMUTE',
                      key: const ValueKey('shared-header-brand'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          user.displayName,
                          key: const ValueKey('shared-header-name'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (code != null && code.isNotEmpty)
                          Text(
                            '$codeLabel: $code',
                            key: const ValueKey('shared-header-code'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: secondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                key: const ValueKey('shared-header-avatar'),
                radius: 19,
                backgroundColor: assistant
                    ? AppColors.blueSoft
                    : Colors.white.withValues(alpha: 0.16),
                child: Icon(
                  avatarIcon,
                  color: assistant ? AppColors.primary : Colors.white,
                  size: 23,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textLine(
    String text, {
    Color color = Colors.white,
    double size = 12,
    FontWeight weight = FontWeight.w500,
  }) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: color, fontSize: size, fontWeight: weight),
    );
  }

  Widget _buildAcademic() {
    return Container(
      width: double.infinity,
      color: primary,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 106,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 5, 15, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _textLine(
                    sectionTitle ?? '',
                    color: subtle,
                    size: 11,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Row(
                    children: [
                      IconButton(
                        key: leadingKey,
                        onPressed: onLeading,
                        tooltip: leadingTooltip,
                        icon: Icon(leadingIcon, color: Colors.white, size: 25),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _textLine(
                              'HCMUTE',
                              size: 18,
                              weight: FontWeight.w700,
                            ),
                            const SizedBox(height: 3),
                            _textLine(
                              identityLine ?? '',
                              size: 12,
                              weight: FontWeight.w600,
                            ),
                            if (detail != null &&
                                detail!.trim().isNotEmpty) ...[
                              const SizedBox(height: 3),
                              _textLine(detail!, color: subtle, size: 10),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      trailing ??
                          const CircleAvatar(
                            radius: 17,
                            backgroundColor: Color(0xFF3B78D1),
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: Colors.white,
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    // DashboardScaffold đã đặt SafeArea bên ngoài nên không tạo SafeArea lồng nhau.
    return Container(
      constraints: const BoxConstraints(minHeight: 130),
      width: double.infinity,
      color: primary,
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 18),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.white.withValues(alpha: 0.16),
            child: Icon(avatarIcon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _textLine(role ?? '', size: 20, weight: FontWeight.w700),
                const SizedBox(height: 4),
                _textLine(
                  identityLine ?? '',
                  color: Colors.white.withValues(alpha: .86),
                  size: 13,
                ),
                const SizedBox(height: 2),
                _textLine(
                  detail ?? '',
                  color: Colors.white.withValues(alpha: .68),
                  size: 11,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Thông báo',
            onPressed: onNotification,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
            ),
          ),
          if (onSignOut != null)
            IconButton(
              key: signOutKey,
              tooltip: 'Đăng xuất',
              onPressed: onSignOut,
              icon: const Icon(Icons.logout_rounded, color: Colors.white),
            ),
        ],
      ),
    );
  }

  Widget _buildAssistant() {
    // Chatbot có palette riêng theo Figma nhưng dùng cùng thành phần Header.
    const dark = Color(0xFF243143);
    const muted = Color(0xFF7B8798);
    return Container(
      height: 110,
      padding: const EdgeInsets.fromLTRB(6, 18, 12, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE7EBF2))),
      ),
      child: Row(
        children: [
          IconButton(
            key: leadingKey,
            tooltip: 'Quay lại',
            onPressed: onLeading,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 21,
              color: dark,
            ),
          ),
          avatar ??
              const Icon(Icons.smart_toy_outlined, color: primary, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _textLine(
                  title ?? 'Trợ lý AI Đăng ký',
                  color: dark,
                  size: 19,
                  weight: FontWeight.w800,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.circle, color: statusColor ?? muted, size: 8),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _textLine(
                        status ?? '',
                        color: statusColor ?? muted,
                        size: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

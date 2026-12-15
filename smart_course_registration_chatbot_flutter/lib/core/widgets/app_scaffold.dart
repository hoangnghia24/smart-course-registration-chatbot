import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/auth/data/f01_auth_gateway.dart';
import '../../features/auth/f01_auth_scope.dart';
import '../navigation/app_navigation.dart';
import '../navigation/app_screen.dart';
import '../theme/app_theme.dart';

class AppScaffold extends StatefulWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.bottomNavigationBar,
    this.drawer,
    this.scaffoldKey,
    this.hasUnsavedChanges,
    this.draftChanges,
    this.confirmDiscard,
    this.onDiscard,
    this.leaveResult,
    this.blockLeaving = false,
  });

  final Widget body;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final bool Function()? hasUnsavedChanges;
  final Listenable? draftChanges;
  final Future<bool> Function()? confirmDiscard;
  final VoidCallback? onDiscard;
  final Object? Function()? leaveResult;
  final bool blockLeaving;

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _draftGuard = _DraftPopEntry();
  ModalRoute<dynamic>? _route;
  bool _drawerOpen = false;
  bool _confirming = false;

  GlobalKey<ScaffoldState> get _key => widget.scaffoldKey ?? _scaffoldKey;

  bool get _guarded =>
      widget.hasUnsavedChanges != null ||
      widget.confirmDiscard != null ||
      widget.leaveResult != null;

  @override
  void initState() {
    super.initState();
    widget.draftChanges?.addListener(_updateDraftGuard);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncDraftGuard();
  }

  @override
  void didUpdateWidget(AppScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.draftChanges != widget.draftChanges) {
      oldWidget.draftChanges?.removeListener(_updateDraftGuard);
      widget.draftChanges?.addListener(_updateDraftGuard);
    }
    _syncDraftGuard();
  }

  void _syncDraftGuard() {
    final next = widget.hasUnsavedChanges == null
        ? null
        : ModalRoute.of(context);
    if (next != _route) {
      _route?.unregisterPopEntry(_draftGuard);
      _route = next;
      _route?.registerPopEntry(_draftGuard);
    }
    _updateDraftGuard();
  }

  void _updateDraftGuard() {
    // Text input can change before the next build. Update the route immediately.
    _draftGuard.canPopNotifier.value =
        _drawerOpen || !(widget.hasUnsavedChanges?.call() ?? false);
  }

  @override
  void dispose() {
    widget.draftChanges?.removeListener(_updateDraftGuard);
    _route?.unregisterPopEntry(_draftGuard);
    _draftGuard.canPopNotifier.dispose();
    super.dispose();
  }

  Future<bool> _leave() async {
    final route = ModalRoute.of(context);
    if (_confirming ||
        widget.blockLeaving ||
        route == null ||
        !route.isCurrent) {
      return false;
    }
    final nav = Navigator.of(context);
    _confirming = true;
    try {
      final dirty = widget.hasUnsavedChanges?.call() ?? false;
      final confirmed = widget.confirmDiscard != null
          ? await widget.confirmDiscard!()
          : !dirty || await _confirmDiscard();
      if (!confirmed ||
          !mounted ||
          !route.isCurrent ||
          route.isFirst ||
          widget.blockLeaving) {
        return false;
      }
      if (dirty) widget.onDiscard?.call();
      // Back and Drawer use this same path after consent.
      nav.pop(widget.leaveResult?.call());
      return true;
    } finally {
      _confirming = false;
    }
  }

  Future<bool> _confirmDiscard() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Thay đổi chưa được lưu'),
            content: const Text('Bạn có muốn rời màn hình và bỏ các thay đổi?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Ở lại'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Rời màn hình'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _signOutFromDrawer(VoidCallback? signOut) async {
    _key.currentState?.closeDrawer();
    if (_guarded && !await _leave()) return;
    signOut?.call();
  }

  @override
  Widget build(BuildContext context) {
    final navigation = AppNavigationScope.maybeOf(context);
    final auth = F01AuthScope.maybeOf(context);
    final role = auth?.currentRole;
    final screen = AppScreen.of(ModalRoute.of(context));
    final useSharedChrome =
        navigation != null && role != null && screen != null;
    final scaffold = Scaffold(
      key: _key,
      backgroundColor: widget.backgroundColor,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      bottomNavigationBar: widget.bottomNavigationBar,
      onDrawerChanged: _guarded
          ? (open) {
              if (!mounted) return;
              setState(() => _drawerOpen = open);
              _updateDraftGuard();
            }
          : null,
      drawer: useSharedChrome
          ? _RoleDrawer(
              role: role,
              user: auth?.authenticatedUser,
              active: screen.parent ?? screen,
              onSignOut: auth?.onSignOut == null
                  ? null
                  : () => unawaited(_signOutFromDrawer(auth!.onSignOut)),
              onSelect: (destination) {
                _key.currentState?.closeDrawer();
                navigation.navigation.select(
                  destination,
                  role: role,
                  leaveCurrent: _guarded ? _leave : null,
                  open: navigation.open,
                );
              },
            )
          : widget.drawer,
      body: useSharedChrome
          ? AppPageChrome(
              screen: screen,
              openDrawer: () => _key.currentState?.openDrawer(),
              back: _guarded ? _leave : null,
              child: widget.body,
            )
          : widget.body,
    );
    if (!_guarded) return scaffold;
    return PopScope<Object?>(
      canPop:
          _drawerOpen || (!widget.blockLeaving && widget.leaveResult == null),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_drawerOpen) _leave();
      },
      child: scaffold,
    );
  }
}

class _DraftPopEntry extends PopEntry<Object?> {
  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier(true);
}

class AppPageChrome extends InheritedWidget {
  const AppPageChrome({
    super.key,
    required this.screen,
    required this.openDrawer,
    required this.back,
    required super.child,
  });

  final AppScreen screen;
  final VoidCallback openDrawer;
  final VoidCallback? back;

  static AppPageChrome? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppPageChrome>();

  @override
  bool updateShouldNotify(AppPageChrome oldWidget) =>
      screen != oldWidget.screen ||
      openDrawer != oldWidget.openDrawer ||
      back != oldWidget.back;
}

class _RoleDrawer extends StatelessWidget {
  const _RoleDrawer({
    required this.role,
    required this.user,
    required this.active,
    required this.onSelect,
    required this.onSignOut,
  });

  final F01Role role;
  final F01User? user;
  final AppScreen active;
  final ValueChanged<AppScreen> onSelect;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final code = switch (role) {
      F01Role.student => user?.studentCode?.trim(),
      F01Role.lecturer => user?.lecturerCode?.trim(),
      F01Role.admin => user?.accountId.toString(),
    };
    final codeLabel = switch (role) {
      F01Role.student => 'MSSV',
      F01Role.lecturer => 'MSGV',
      F01Role.admin => 'Mã tài khoản',
    };
    final roleLabel = switch (role) {
      F01Role.student => 'SINH VIÊN',
      F01Role.lecturer => 'GIẢNG VIÊN',
      F01Role.admin => 'QUẢN TRỊ',
    };
    return Drawer(
      width: (MediaQuery.sizeOf(context).width * 0.88)
          .clamp(0.0, 340.0)
          .toDouble(),
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white.withValues(
                            alpha: 0.16,
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'HCMUTE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                roleLabel,
                                style: const TextStyle(
                                  color: Color(0xFFCFDFFF),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.displayName ?? 'Chưa cập nhật họ tên',
                      key: const ValueKey('drawer-profile-name'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (code != null && code.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '$codeLabel: $code',
                        key: const ValueKey('drawer-profile-code'),
                        style: const TextStyle(
                          color: Color(0xFFCFDFFF),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(22, 0, 22, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'CHỨC NĂNG',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    for (final screen in destinationsByRole[role]!) ...[
                      ListTile(
                        key: ValueKey('drawer-${screen.name}'),
                        leading: Icon(
                          screen.icon,
                          color: screen == active
                              ? AppColors.primary
                              : AppColors.mutedText,
                        ),
                        title: Text(
                          screen.title,
                          style: TextStyle(
                            color: screen == active
                                ? AppColors.primary
                                : AppColors.text,
                            fontSize: 13,
                            fontWeight: screen == active
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        selected: screen == active,
                        selectedTileColor: AppColors.blueSoft,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 2,
                        ),
                        onTap: () => onSelect(screen),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],
                ),
              ),
            ),
            if (onSignOut != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  children: [
                    const Divider(color: AppColors.border),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const ValueKey('dashboard-sign-out'),
                        onPressed: onSignOut,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Đăng xuất'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 13),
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
}

import 'package:flutter/material.dart';

import '../../features/auth/data/f01_auth_gateway.dart';
import '../../features/auth/f01_auth_scope.dart';
import 'app_screen.dart';

const destinationsByRole = {
  F01Role.admin: [
    AppScreen.overview,
    AppScreen.courses,
    AppScreen.terms,
    AppScreen.gradeDeadlines,
    AppScreen.auditLogs,
    AppScreen.sections,
    AppScreen.adminCurricula,
  ],
  F01Role.lecturer: [
    AppScreen.overview,
    AppScreen.teachingSchedule,
    AppScreen.teachingSections,
  ],
  F01Role.student: [
    AppScreen.overview,
    AppScreen.registration,
    AppScreen.curriculum,
    AppScreen.progress,
    AppScreen.recommendation,
    AppScreen.courseLookup,
    AppScreen.studentSchedule,
    AppScreen.chatbot,
  ],
};

/// Tracks page routes for Drawer navigation. Dialogs and sheets are excluded.
class AppNavigation extends NavigatorObserver {
  final _pages = <PageRoute<dynamic>>[];
  bool _selecting = false;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute<dynamic>) _pages.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _pages.remove(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _pages.remove(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = _pages.indexWhere((page) => identical(page, oldRoute));
    if (index < 0) return;
    if (newRoute is PageRoute<dynamic>) {
      _pages[index] = newRoute;
    } else {
      _pages.removeAt(index);
    }
  }

  Future<void> select(
    AppScreen destination, {
    required F01Role role,
    required Future<bool> Function()? leaveCurrent,
    required void Function(BuildContext, AppScreen) open,
  }) async {
    final nav = navigator;
    if (_selecting || nav == null || _pages.isEmpty) return;
    if (!destinationsByRole[role]!.contains(destination)) return;
    if (AppScreen.of(_pages.last) == destination) return;
    _selecting = true;
    try {
      if (leaveCurrent != null && !await leaveCurrent()) return;
      while (nav.mounted && _pages.length > 1) {
        final current = _pages.last;
        if (AppScreen.of(current) == destination) return;
        if (!current.isCurrent || !await nav.maybePop()) return;
        // Some detail pages return a result through PopScope on the next frame.
        if (_pages.contains(current)) {
          await WidgetsBinding.instance.endOfFrame;
          if (_pages.contains(current)) return;
        }
      }
      if (!nav.mounted ||
          destination == AppScreen.overview ||
          F01AuthScope.maybeOf(nav.context)?.currentRole != role) {
        return;
      }
      open(nav.context, destination);
    } finally {
      _selecting = false;
    }
  }
}

class AppNavigationScope extends InheritedWidget {
  const AppNavigationScope({
    super.key,
    required this.navigation,
    required this.open,
    required super.child,
  });

  final AppNavigation navigation;
  final void Function(BuildContext, AppScreen) open;

  static AppNavigationScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppNavigationScope>();

  @override
  bool updateShouldNotify(AppNavigationScope oldWidget) =>
      navigation != oldWidget.navigation;
}

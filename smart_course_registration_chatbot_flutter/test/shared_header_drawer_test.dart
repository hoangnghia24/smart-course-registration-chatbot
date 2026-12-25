import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_client/smart_course_registration_chatbot_client.dart';
import 'package:smart_course_registration_chatbot_flutter/app/smart_course_app.dart';
import 'package:smart_course_registration_chatbot_flutter/core/widgets/shared_app_header.dart';
import 'package:smart_course_registration_chatbot_flutter/features/auth/data/f01_auth_gateway.dart';
import 'package:smart_course_registration_chatbot_flutter/features/chat/chatbot_figma_screen.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/data/lecturer_timetable_repository.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/lecturer_timetable_repository_scope.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer_timetable/presentation/lecturer_timetable_screen.dart';

class _EmptyTeachingSchedule implements LecturerTimetableRepository {
  @override
  Future<List<AcademicTerm>> getTerms() async => [];

  @override
  Future<List<CourseSectionDto>> getMyTeachingSections() async => [];
}

class _SessionGateway implements F01AuthGateway {
  _SessionGateway(this.user);

  final F01User user;
  int profileCalls = 0;

  @override
  Future<F01User> getCurrentUser() async {
    profileCalls++;
    return user;
  }

  @override
  Future<F01User> signIn(String email, String password) async => user;

  @override
  Future<void> signOut() async {}
}

const _menu = ValueKey('shared-header-menu');

Finder _inHeader(Finder matching) => find.descendant(
  of: find.byType(SharedAppHeader),
  matching: matching,
);

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byKey(_menu));
  await tester.pumpAndSettle();
}

void main() {
  const menuItems = {
    F01Role.admin: [
      'Tổng quan',
      'Quản lý môn học',
      'Quản lý học kỳ',
      'Quản lý hạn nhập điểm',
      'Nhật ký quản trị',
      'Quản lý lớp học phần',
      'Quản lý chương trình đào tạo',
    ],
    F01Role.lecturer: [
      'Tổng quan',
      'Lịch giảng dạy',
      'Quản lý lớp học phần / nhập điểm',
    ],
    F01Role.student: [
      'Tổng quan',
      'Đăng ký học phần',
      'Chương trình đào tạo',
      'Kết quả học tập',
      'Lộ trình học tập',
      'Tra cứu học phần',
      'Lịch học của tôi',
      'Trợ lý học vụ AI',
    ],
  };

  for (final role in F01Role.values) {
    testWidgets('${role.name}: account identity and exact Drawer menu', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 850);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const name = 'Nguyễn Thị Hoàng Anh Minh Châu Phương Thảo';
      final gateway = _SessionGateway(
        F01User(
          accountId: 7,
          role: role,
          status: 'active',
          name: name,
          studentCode: role == F01Role.student ? 'MSSV42' : null,
          lecturerCode: role == F01Role.lecturer ? 'GV42' : null,
          adminCode: role == F01Role.admin ? 'QT42' : null,
        ),
      );
      await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
      await tester.pumpAndSettle();

      expect(_inHeader(find.text(name)), findsOneWidget);
      expect(_inHeader(find.text('HCMUTE')), findsOneWidget);
      expect(_inHeader(find.text('TỔNG QUAN')), findsOneWidget);
      expect(
        _inHeader(find.byKey(const ValueKey('shared-header-avatar'))),
        findsOneWidget,
      );
      expect(_inHeader(find.byTooltip('Thông báo')), findsNothing);
      expect(_inHeader(find.byTooltip('Đăng xuất')), findsNothing);
      expect(
        _inHeader(
          find.text(switch (role) {
            F01Role.admin => 'Mã quản trị: QT42',
            F01Role.lecturer => 'MSGV: GV42',
            F01Role.student => 'MSSV: MSSV42',
          }),
        ),
        findsOneWidget,
      );
      await _openDrawer(tester);
      expect(find.byKey(const ValueKey('drawer-profile-name')), findsOneWidget);
      expect(find.byKey(const ValueKey('dashboard-sign-out')), findsOneWidget);
      final tiles = tester
          .widgetList<ListTile>(
            find.descendant(
              of: find.byType(Drawer),
              matching: find.byType(ListTile),
            ),
          )
          .where((tile) => tile.key != null)
          .toList();
      expect(tiles.map((tile) => (tile.title as Text).data), menuItems[role]);
      expect(
        tiles.where((tile) => tile.selected).single.key,
        const ValueKey('drawer-overview'),
      );
      expect(gateway.profileCalls, 1);
      expect(tester.takeException(), isNull);
    });
  }

  for (final name in <String?>[null, '   ']) {
    testWidgets('No synthetic name or student code when name is "$name"', (
      tester,
    ) async {
      await tester.pumpWidget(
        SmartCourseApp(
          f01Gateway: _SessionGateway(
            F01User(
              accountId: 7,
              role: F01Role.student,
              status: 'active',
              name: name,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_inHeader(find.text('Chưa cập nhật họ tên')), findsOneWidget);
      expect(_inHeader(find.textContaining('MSSV')), findsNothing);
      expect(_inHeader(find.textContaining('7')), findsNothing);
    });
  }

  testWidgets('Lecturer opens the teaching schedule from Drawer', (
    tester,
  ) async {
    final gateway = _SessionGateway(
      const F01User(
        accountId: 8,
        role: F01Role.lecturer,
        status: 'active',
        name: 'Nguyễn Ánh',
        lecturerCode: 'GV42',
      ),
    );
    await tester.pumpWidget(
      LecturerTimetableRepositoryScope(
        repository: _EmptyTeachingSchedule(),
        child: SmartCourseApp(f01Gateway: gateway),
      ),
    );
    await tester.pumpAndSettle();
    await _openDrawer(tester);
    await tester.tap(find.byKey(const ValueKey('drawer-teachingSchedule')));
    await tester.pumpAndSettle();
    expect(find.byType(LecturerTimetableScreen), findsOneWidget);
    expect(_inHeader(find.text('LỊCH GIẢNG DẠY')), findsOneWidget);
    expect(_inHeader(find.text('MSGV: GV42')), findsOneWidget);
    expect(_inHeader(find.byIcon(Icons.arrow_back_rounded)), findsNothing);
    expect(_inHeader(find.byTooltip('Quay lại')), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_inHeader(find.text('TỔNG QUAN')), findsOneWidget);
  });

  testWidgets('Student opens white Chatbot from Drawer, returns to overview', (
    tester,
  ) async {
    final gateway = _SessionGateway(
      const F01User(
        accountId: 7,
        role: F01Role.student,
        status: 'active',
        name: 'Nguyễn Ánh',
        studentCode: 'SV42',
      ),
    );
    await tester.pumpWidget(SmartCourseApp(f01Gateway: gateway));
    await tester.pumpAndSettle();
    await _openDrawer(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('drawer-chatbot')));
    await tester.tap(find.byKey(const ValueKey('drawer-chatbot')));
    await tester.pumpAndSettle();
    expect(find.byType(ChatbotFigmaScreen), findsOneWidget);
    expect(_inHeader(find.text('TRỢ LÝ HỌC VỤ AI')), findsOneWidget);
    expect(_inHeader(find.text('Nguyễn Ánh')), findsOneWidget);
    expect(_inHeader(find.byIcon(Icons.arrow_back_rounded)), findsNothing);
    expect(_inHeader(find.byTooltip('Quay lại')), findsNothing);
    expect(
      tester
          .widgetList<DecoratedBox>(_inHeader(find.byType(DecoratedBox)))
          .any(
            (box) => (box.decoration as BoxDecoration).color == Colors.white,
          ),
      isTrue,
    );
    await _openDrawer(tester);
    expect(
      tester
          .widget<ListTile>(find.byKey(const ValueKey('drawer-chatbot')))
          .selected,
      isTrue,
    );
    await tester.tap(find.byKey(const ValueKey('drawer-overview')));
    await tester.pumpAndSettle();
    expect(find.byType(ChatbotFigmaScreen, skipOffstage: false), findsNothing);
    expect(_inHeader(find.text('TỔNG QUAN')), findsOneWidget);
    expect(gateway.profileCalls, 1);
  });
}

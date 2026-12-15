import 'package:flutter_test/flutter_test.dart';
import 'package:smart_course_registration_chatbot_flutter/features/admin/admin_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/lecturer/lecturer_dashboard.dart';
import 'package:smart_course_registration_chatbot_flutter/features/student/student_dashboard.dart';

import 'package:flutter/material.dart';

import 'package:smart_course_registration_chatbot_flutter/dev/week5_dashboard_preview.dart';

void main() {
  testWidgets('Student dashboard renders analytics and missing-data states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: const StudentDashboard()));

    expect(find.text('Nguyễn Minh Anh'), findsNothing);
    expect(find.text('Thông tin sinh viên'), findsOneWidget);
    expect(find.text('GPA tích lũy'), findsNothing);
    expect(find.text('3.42'), findsNothing);
    expect(find.text('Tiến độ tích lũy tín chỉ'), findsOneWidget);
  });

  testWidgets('Student dashboard does not duplicate drawer functions', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: StudentDashboard()));
    expect(find.text('Lộ trình học tập'), findsNothing);
    expect(find.text('Tra cứu học phần'), findsNothing);
    expect(find.text('Trợ lý học vụ AI'), findsNothing);
  });

  testWidgets(
    'Lecturer dashboard renders truthful empty states without a session',
    (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MaterialApp(home: const LecturerDashboard()));

      expect(find.text('Trần Minh Khôi'), findsNothing);
      expect(find.text('Tổng quan giảng dạy'), findsOneWidget);
      expect(find.text('Lịch giảng dạy hôm nay'), findsOneWidget);
      expect(
        find.text('Chưa có phiên giảng viên được xác thực.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Admin dashboard shows analytics and truthful missing data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(home: const AdminDashboard()));

    expect(find.text('Lê Thanh Hùng'), findsNothing);
    expect(find.text('Tổng quan hệ thống'), findsOneWidget);
    expect(find.text('Tình trạng lớp học phần'), findsOneWidget);
    expect(find.text('Quản lý tài khoản'), findsNothing);
  });

  testWidgets('Preview switches between the three roles', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const Week5DashboardPreviewApp());
    expect(find.text('Thông tin sinh viên'), findsOneWidget);

    await tester.tap(find.text('Giảng viên'));
    await tester.pumpAndSettle();
    expect(find.text('Tổng quan giảng dạy'), findsOneWidget);

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Tổng quan hệ thống'), findsOneWidget);
  });
}

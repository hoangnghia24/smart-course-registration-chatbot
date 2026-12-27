import 'package:flutter/material.dart';

enum AppScreen {
  overview('Tổng quan', Icons.dashboard_outlined),
  courses('Quản lý môn học', Icons.library_books_outlined),
  courseDetail.child('Chi tiết môn học', courses),
  courseCreate.child('Thêm môn học', courses),
  courseEdit.child('Chỉnh sửa môn học', courses),
  terms('Quản lý học kỳ', Icons.calendar_month_outlined),
  termDetail.child('Chi tiết học kỳ', terms),
  termCreate.child('Tạo học kỳ', terms),
  termEdit.child('Chỉnh sửa học kỳ', terms),
  gradeDeadlines('Quản lý hạn nhập điểm', Icons.assignment_turned_in_outlined),
  auditLogs('Nhật ký quản trị', Icons.history_rounded),
  gradeDeadlineDetail.child('Chi tiết hạn nhập điểm', gradeDeadlines),
  sections('Quản lý lớp học phần', Icons.bar_chart_rounded),
  sectionDetail.child('Chi tiết lớp học phần', sections),
  sectionCreate.child('Thêm lớp học phần', sections),
  sectionBatchCreate.child('Tạo nhiều lớp học phần', sections),
  sectionLecturerDepartments.child('Bộ môn giảng viên', sections),
  sectionEdit.child('Chỉnh sửa lớp học phần', sections),
  sectionStudents.child('Danh sách sinh viên', sections),
  adminCurricula('Quản lý chương trình đào tạo', Icons.account_tree_outlined),
  adminCurriculumVersion.child('Chi tiết phiên bản đào tạo', adminCurricula),
  teachingSchedule('Lịch giảng dạy', Icons.calendar_today_outlined),
  teachingSections('Quản lý lớp học phần / nhập điểm', Icons.class_outlined),
  teachingRoster.child('Danh sách sinh viên', teachingSections),
  gradeUpload.child('Tải file điểm', teachingSections),
  gradeEdit.child('Nhập và sửa điểm', teachingSections),
  registration('Đăng ký học phần', Icons.app_registration_rounded),
  curriculum('Chương trình đào tạo', Icons.menu_book_outlined),
  progress('Kết quả học tập', Icons.fact_check_outlined),
  recommendation('Lộ trình học tập', Icons.route_outlined),
  courseLookup('Tra cứu học phần', Icons.manage_search_rounded),
  studentSchedule('Lịch học của tôi', Icons.school_outlined),
  chatbot('Trợ lý học vụ AI', Icons.smart_toy_outlined);

  const AppScreen(this.title, [this.icon]) : parent = null;

  const AppScreen.child(this.title, this.parent) : icon = null;

  final String title;
  final IconData? icon;
  final AppScreen? parent;

  RouteSettings get settings => RouteSettings(name: name, arguments: this);

  static AppScreen? of(Route<dynamic>? route) {
    final settings = route?.settings;
    final screen = settings?.arguments;
    if (screen is AppScreen) return screen;
    return settings?.name == Navigator.defaultRouteName ? overview : null;
  }
}

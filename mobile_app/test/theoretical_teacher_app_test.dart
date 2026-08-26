import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/theoretical_teacher/models/deprivation_student_report.dart';
import 'package:mobile_app/theoretical_teacher/models/theoretical_course_model.dart';
import 'package:mobile_app/theoretical_teacher/screens/theoretical_teacher_home_screen.dart';
import 'package:mobile_app/theoretical_teacher/services/theoretical_teacher_service.dart';
import 'package:mobile_app/theoretical_teacher/widgets/attendance_statistics_chart.dart';
import 'package:mobile_app/theoretical_teacher/widgets/deprivation_student_tile.dart';
import 'package:mobile_app/theoretical_teacher/widgets/theoretical_course_card.dart';

void main() {
  group('Task 08: Theoretical Teacher Application UI & Logic Tests', () {
    late TheoreticalTeacherService service;

    setUp(() {
      service = TheoreticalTeacherService();
    });

    test('TheoreticalCourseModel calculations and JSON', () {
      const course = TheoreticalCourseModel(
        courseId: 'c1',
        courseCode: 'SWE-411',
        courseTitle: 'هندسة البرمجيات المتقدمة',
        sectionNumber: '01',
        departmentName: 'هندسة البرمجيات',
        hallName: 'مدرج A',
        totalStudents: 40,
        totalLecturesGiven: 12,
        averageAttendanceRate: 85.0,
        warningCount: 3,
        deprivedCount: 1,
      );

      expect(course.hasDeprivationAlerts, true);

      final json = course.toJson();
      expect(json['course_code'], 'SWE-411');
      expect(json['warning_count'], 3);

      final reconstructed = TheoreticalCourseModel.fromJson(json);
      expect(reconstructed.courseTitle, 'هندسة البرمجيات المتقدمة');
      expect(reconstructed.deprivedCount, 1);
    });

    test('DeprivationStudentReport deprivation levels classification', () {
      // Safe (< 15% absence)
      const safeStudent = DeprivationStudentReport(
        studentId: 's1',
        studentNumber: '44101',
        studentName: 'سعيد علي',
        totalLectures: 10,
        attendedCount: 9,
        absentCount: 1, // 10%
      );
      expect(safeStudent.isSafe, true);
      expect(safeStudent.isWarning, false);
      expect(safeStudent.isDeprived, false);

      // Warning (15% to < 20% absence)
      const warningStudent = DeprivationStudentReport(
        studentId: 's2',
        studentNumber: '44102',
        studentName: 'محمود أحمد',
        totalLectures: 20,
        attendedCount: 17,
        absentCount: 3, // 15%
      );
      expect(warningStudent.isWarning, true);
      expect(warningStudent.isDeprived, false);

      // Deprived (>= 20% absence)
      const deprivedStudent = DeprivationStudentReport(
        studentId: 's3',
        studentNumber: '44103',
        studentName: 'فؤاد صالح',
        totalLectures: 10,
        attendedCount: 7,
        absentCount: 3, // 30%
      );
      expect(deprivedStudent.isDeprived, true);
      expect(deprivedStudent.isSafe, false);
    });

    test('TheoreticalTeacherService assigned courses and reports operations', () async {
      final courses = await service.getAssignedCourses();
      expect(courses.isNotEmpty, true);

      final reports = await service.getCourseDeprivationReport('crs-th-01');
      expect(reports.isNotEmpty, true);
    });

    testWidgets('TheoreticalCourseCard renders course info and deprivation count', (tester) async {
      const course = TheoreticalCourseModel(
        courseId: 'c-test',
        courseCode: 'CS-320',
        courseTitle: 'الذكاء الاصطناعي',
        sectionNumber: '01',
        departmentName: 'علوم الحاسوب',
        hallName: 'مدرج B',
        totalStudents: 50,
        totalLecturesGiven: 10,
        averageAttendanceRate: 90.0,
        warningCount: 2,
        deprivedCount: 2,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TheoreticalCourseCard(course: course),
          ),
        ),
      );

      expect(find.text('الذكاء الاصطناعي'), findsOneWidget);
      expect(find.text('CS-320'), findsOneWidget);
      expect(find.text('2 محرومون'), findsOneWidget);
      expect(find.text('تقرير الحضور والإحصائيات'), findsOneWidget);
    });

    testWidgets('DeprivationStudentTile renders student details and status', (tester) async {
      const student = DeprivationStudentReport(
        studentId: 's-tile',
        studentNumber: '44101001',
        studentName: 'أحمد العولقي',
        totalLectures: 10,
        attendedCount: 7,
        absentCount: 3, // 30% -> Deprived
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DeprivationStudentTile(student: student),
          ),
        ),
      );

      expect(find.text('أحمد العولقي'), findsOneWidget);
      expect(find.text('محروم رسمياً'), findsOneWidget);
      expect(find.text('30% غياب'), findsOneWidget);
    });

    testWidgets('AttendanceStatisticsChart renders segmented chart and metrics', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AttendanceStatisticsChart(
              totalStudents: 50,
              safeCount: 45,
              warningCount: 3,
              deprivedCount: 2,
            ),
          ),
        ),
      );

      expect(find.text('مؤشر توزيع الحرمان الأكاديمي'), findsOneWidget);
      expect(find.text('منتظمون'), findsOneWidget);
      expect(find.text('45 طالب'), findsOneWidget);
      expect(find.text('إنذار'), findsOneWidget);
      expect(find.text('3 طالب'), findsOneWidget);
      expect(find.text('محرومون'), findsOneWidget);
      expect(find.text('2 طالب'), findsOneWidget);
    });

    testWidgets('TheoreticalTeacherHomeScreen renders 3 navigation tabs and navigates', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const TheoreticalTeacherHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Check initial Home tab
      expect(find.text('بوابة أستاذ المقرر النظري'), findsWidgets);
      expect(find.text('المقررات والشعب المسندة'), findsOneWidget);

      // Switch to Reports tab
      await tester.tap(find.text('التقارير'));
      await tester.pumpAndSettle();
      expect(find.text('تقارير الحضور والإحصائيات'), findsOneWidget);

      // Switch to Deprivation List tab
      await tester.tap(find.text('الحرمان'));
      await tester.pumpAndSettle();
      expect(find.text('قوائم الحرمان والإنذارات'), findsOneWidget);
    });
  });
}

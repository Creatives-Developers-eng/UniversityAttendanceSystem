import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/student/models/attendance_history_item.dart';
import 'package:mobile_app/student/models/course_attendance_summary.dart';
import 'package:mobile_app/student/models/student_profile.dart';
import 'package:mobile_app/student/screens/student_home_screen.dart';
import 'package:mobile_app/student/services/student_service.dart';
import 'package:mobile_app/student/widgets/attendance_history_tile.dart';
import 'package:mobile_app/student/widgets/course_card.dart';

void main() {
  group('Task 05: Student Application UI & Logic Tests', () {
    late StudentService studentService;

    setUp(() {
      studentService = StudentService();
    });

    test('CourseAttendanceSummary percentage and deprivation metrics', () {
      // Normal attendance (12/12 = 100%)
      const normalCourse = CourseAttendanceSummary(
        courseId: 'c1',
        courseCode: 'CS101',
        courseTitle: 'مقدمة البرمجة',
        sectionNumber: '01',
        sectionType: 'THEORETICAL',
        teacherName: 'د. علي',
        totalLectures: 12,
        attendedLectures: 12,
        absentLectures: 0,
      );
      expect(normalCourse.attendancePercentage, 100.0);
      expect(normalCourse.absencePercentage, 0.0);
      expect(normalCourse.isWarningActive, false);
      expect(normalCourse.isDeprived, false);

      // Warning threshold (Absence >= 15% but < 20%)
      const warningCourse = CourseAttendanceSummary(
        courseId: 'c2',
        courseCode: 'CS102',
        courseTitle: 'تراكيب البيانات',
        sectionNumber: '01',
        sectionType: 'PRACTICAL',
        teacherName: 'م. سالم',
        totalLectures: 20,
        attendedLectures: 16,
        absentLectures: 3, // 15%
      );
      expect(warningCourse.absencePercentage, 15.0);
      expect(warningCourse.isWarningActive, true);
      expect(warningCourse.isDeprived, false);

      // Deprived threshold (Absence >= 20%)
      const deprivedCourse = CourseAttendanceSummary(
        courseId: 'c3',
        courseCode: 'CS103',
        courseTitle: 'الخوارزميات',
        sectionNumber: '01',
        sectionType: 'THEORETICAL',
        teacherName: 'د. يوسف',
        totalLectures: 10,
        attendedLectures: 7,
        absentLectures: 3, // 30%
      );
      expect(deprivedCourse.absencePercentage, 30.0);
      expect(deprivedCourse.isDeprived, true);
    });

    test('AttendanceHistoryItem getters and status', () {
      final now = DateTime.now();
      final itemPresent = AttendanceHistoryItem(
        recordId: 'r1',
        courseTitle: 'هندسة البرمجيات',
        courseCode: 'SWE-401',
        sectionNumber: '01',
        attendanceState: 'Present',
        attendanceMethod: 'QR',
        lectureDate: now,
      );
      expect(itemPresent.isPresent, true);
      expect(itemPresent.isAbsent, false);

      final itemAbsent = AttendanceHistoryItem(
        recordId: 'r2',
        courseTitle: 'هندسة البرمجيات',
        courseCode: 'SWE-401',
        sectionNumber: '01',
        attendanceState: 'Absent',
        attendanceMethod: 'Manual',
        lectureDate: now,
      );
      expect(itemAbsent.isAbsent, true);
      expect(itemAbsent.isPresent, false);
    });

    test('StudentProfile JSON serialization and deserialization', () {
      const profile = StudentProfile(
        studentId: 'std-101',
        studentNumber: '44101001',
        fullName: 'خالد عبد الله',
        email: 'khaled@univ.edu.ye',
        departmentName: 'تقنية المعلومات',
        facultyName: 'كلية الهندسة',
        academicYear: '2025-2026',
        semesterName: 'الفصل الأول',
        deviceIdentifier: 'PHONE-KEYSTORE-HASH',
        isDeviceBound: true,
      );

      final json = profile.toJson();
      expect(json['student_number'], '44101001');

      final reconstructed = StudentProfile.fromJson(json);
      expect(reconstructed.studentId, 'std-101');
      expect(reconstructed.fullName, 'خالد عبد الله');
      expect(reconstructed.isDeviceBound, true);
    });

    test('StudentService metrics and filtering operations', () async {
      final courses = await studentService.getEnrolledCourses();
      expect(courses.isNotEmpty, true);

      final overall = await studentService.getOverallAttendancePercentage();
      expect(overall > 0, true);

      final allHistory = await studentService.getAttendanceHistory();
      expect(allHistory.isNotEmpty, true);

      final absentOnly = await studentService.getAttendanceHistory(stateFilter: 'Absent');
      for (final item in absentOnly) {
        expect(item.attendanceState, 'Absent');
      }

      final profile = await studentService.getStudentProfile();
      expect(profile.studentNumber.isNotEmpty, true);
    });

    testWidgets('CourseCard renders course details and progress bar', (tester) async {
      const course = CourseAttendanceSummary(
        courseId: 'c1',
        courseCode: 'SWE-411',
        courseTitle: 'هندسة البرمجيات المتقدمة',
        sectionNumber: '01',
        sectionType: 'THEORETICAL',
        teacherName: 'أ.د. عبد الرحمن الحمادي',
        totalLectures: 10,
        attendedLectures: 9,
        absentLectures: 1,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CourseCard(course: course),
          ),
        ),
      );

      expect(find.text('هندسة البرمجيات المتقدمة'), findsOneWidget);
      expect(find.text('SWE-411'), findsOneWidget);
      expect(find.text('90% حضور'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('AttendanceHistoryTile renders status badge correctly', (tester) async {
      final item = AttendanceHistoryItem(
        recordId: 'r1',
        courseTitle: 'الذكاء الاصطناعي',
        courseCode: 'AI-201',
        sectionNumber: '01',
        attendanceState: 'Present',
        attendanceMethod: 'QR',
        lectureDate: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AttendanceHistoryTile(item: item),
          ),
        ),
      );

      expect(find.text('الذكاء الاصطناعي'), findsOneWidget);
      expect(find.text('حاضر'), findsOneWidget);
    });

    testWidgets('StudentHomeScreen renders 4 tabs and switches smoothly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const StudentHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Check initial Home tab
      expect(find.text('بوابة الطالب'), findsOneWidget);
      expect(find.text('تسجيل الحضور (مسح QR + قزحية العين)'), findsOneWidget);

      // Switch to Courses tab
      await tester.tap(find.text('المقررات'));
      await tester.pumpAndSettle();
      expect(find.text('المقررات المسجلة'), findsOneWidget);

      // Switch to History tab
      await tester.tap(find.text('السجل'));
      await tester.pumpAndSettle();
      expect(find.text('سجل الحضور والغياب'), findsOneWidget);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('حاضر'), findsWidgets);

      // Switch to Profile tab
      await tester.tap(find.text('بطاقتي'));
      await tester.pumpAndSettle();
      expect(find.text('البطاقة الجامعية'), findsOneWidget);
      expect(find.text('البطاقة الجامعية الذكية'), findsOneWidget);
      expect(find.text('تسجيل الخروج من الجهاز'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/practical_teacher/models/lab_attendance_record.dart';
import 'package:mobile_app/practical_teacher/models/lab_group_model.dart';
import 'package:mobile_app/practical_teacher/screens/practical_teacher_home_screen.dart';
import 'package:mobile_app/practical_teacher/services/practical_teacher_service.dart';
import 'package:mobile_app/practical_teacher/widgets/lab_attendance_table.dart';
import 'package:mobile_app/practical_teacher/widgets/lab_group_card.dart';

void main() {
  group('Task 07: Practical Teacher Application UI & Logic Tests', () {
    late PracticalTeacherService service;

    setUp(() {
      service = PracticalTeacherService();
    });

    test('LabGroupModel progress calculations and JSON', () {
      const group = LabGroupModel(
        groupId: 'grp-1',
        courseId: 'c1',
        courseCode: 'SWE-412',
        courseTitle: 'مختبر أمن النظم',
        sectionNumber: '01',
        labRoomName: 'معمل الشبكات',
        dayOfWeek: 'الأحد',
        timeSlot: '08:00 - 10:00',
        totalStudents: 30,
        totalExperiments: 10,
        completedExperiments: 5,
      );

      expect(group.progressPercentage, 50.0);

      final json = group.toJson();
      expect(json['group_id'], 'grp-1');
      expect(json['section_number'], '01');

      final reconstructed = LabGroupModel.fromJson(json);
      expect(reconstructed.courseCode, 'SWE-412');
      expect(reconstructed.completedExperiments, 5);
    });

    test('LabAttendanceRecord model copyWith and state checks', () {
      const record = LabAttendanceRecord(
        recordId: 'r1',
        studentId: 's1',
        studentNumber: '44101001',
        studentName: 'أحمد العولقي',
        experimentName: 'التجربة 1: التشفير',
        attendanceState: 'Absent',
      );

      expect(record.isAbsent, true);
      expect(record.isPresent, false);

      final updated = record.copyWith(
        attendanceState: 'Present',
        experimentScore: 9.5,
      );

      expect(updated.isPresent, true);
      expect(updated.experimentScore, 9.5);
    });

    test('PracticalTeacherService groups and evaluation operations', () async {
      final groups = await service.getLabGroups();
      expect(groups.isNotEmpty, true);

      final today = await service.getTodayLabSessions();
      expect(today.isNotEmpty, true);

      final roster = await service.getLabExperimentRoster('grp-lab-01');
      expect(roster.isNotEmpty, true);

      await service.updateStudentLabRecord(
        groupId: 'grp-lab-01',
        studentId: 'std-3',
        newState: 'Present',
        newScore: 10.0,
      );

      final updatedRoster = await service.getLabExperimentRoster('grp-lab-01');
      final updatedStudent = updatedRoster.firstWhere((r) => r.studentId == 'std-3');
      expect(updatedStudent.attendanceState, 'Present');
      expect(updatedStudent.experimentScore, 10.0);
    });

    testWidgets('LabGroupCard renders lab details and progress', (tester) async {
      const group = LabGroupModel(
        groupId: 'g-card',
        courseId: 'c-card',
        courseCode: 'SWE-412',
        courseTitle: 'مختبر أمن النظم والشبكات',
        sectionNumber: '02',
        labRoomName: 'معمل 2',
        dayOfWeek: 'الأحد',
        timeSlot: '10:00 - 12:00',
        totalStudents: 25,
        totalExperiments: 10,
        completedExperiments: 4,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LabGroupCard(group: group),
          ),
        ),
      );

      expect(find.text('مختبر أمن النظم والشبكات'), findsOneWidget);
      expect(find.text('SWE-412'), findsOneWidget);
      expect(find.text('بدء تحضير التجربة'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('LabAttendanceRowTile renders student and score info', (tester) async {
      const student = LabAttendanceRecord(
        recordId: 'r-tile',
        studentId: 's-tile',
        studentNumber: '44101099',
        studentName: 'عمر ياسين',
        experimentName: 'التجربة 1',
        attendanceState: 'Present',
        experimentScore: 8.5,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LabAttendanceRowTile(student: student),
          ),
        ),
      );

      expect(find.text('عمر ياسين'), findsOneWidget);
      expect(find.text('حاضر'), findsOneWidget);
    });

    testWidgets('PracticalTeacherHomeScreen renders 3 navigation tabs', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const PracticalTeacherHomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Check initial Home tab
      expect(find.text('بوابة الأستاذ العملي'), findsOneWidget);
      expect(find.text('جلسات المعامل المجدولة لليوم'), findsOneWidget);

      // Switch to Lab Groups tab
      await tester.tap(find.text('المعامل'));
      await tester.pumpAndSettle();
      expect(find.text('مجموعات المعامل'), findsOneWidget);

      // Switch to Experiment tab
      await tester.tap(find.text('التجربة'));
      await tester.pumpAndSettle();
      expect(find.text('رصد وتقييم التجربة'), findsOneWidget);
    });
  });
}

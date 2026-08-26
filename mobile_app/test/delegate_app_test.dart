import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/delegate/models/delegate_session_model.dart';
import 'package:mobile_app/delegate/models/session_roster_item.dart';
import 'package:mobile_app/delegate/screens/delegate_home_screen.dart';
import 'package:mobile_app/delegate/screens/delegate_attendance_sheet.dart';
import 'package:mobile_app/delegate/services/delegate_service.dart';
import 'package:mobile_app/delegate/widgets/delegate_session_card.dart';
import 'package:mobile_app/delegate/widgets/roster_student_tile.dart';

void main() {
  group('Task 06: Delegate Application UI & Session Shell Tests', () {
    late DelegateService delegateService;

    setUp(() {
      delegateService = DelegateService();
    });

    test('SessionRosterItem model and state mutations', () {
      const student = SessionRosterItem(
        studentId: 'std-100',
        studentNumber: '44101001',
        fullName: 'أحمد العولقي',
        attendanceState: 'Absent',
      );

      expect(student.isAbsent, true);
      expect(student.isPresent, false);

      final updated = student.copyWith(
        attendanceState: 'Present',
        attendanceMethod: 'Manual',
        isManualOverride: true,
      );

      expect(updated.isPresent, true);
      expect(updated.isManualOverride, true);
      expect(updated.attendanceMethod, 'Manual');
    });

    test('DelegateSessionModel state calculations and JSON', () {
      const session = DelegateSessionModel(
        sessionId: 'sess-1',
        courseId: 'c1',
        courseCode: 'SWE-411',
        courseTitle: 'هندسة البرمجيات',
        sectionNumber: '01',
        sectionType: 'THEORETICAL',
        teacherName: 'د. عبد الرحمن',
        hallName: 'قاعة 101',
        sessionState: AcademicSessionState.open,
        totalStudents: 50,
        presentCount: 40,
        absentCount: 10,
      );

      expect(session.isOpen, true);
      expect(session.isLocked, false);
      expect(session.attendanceRate, 80.0);

      final json = session.toJson();
      expect(json['session_state'], 'open');

      final reconstructed = DelegateSessionModel.fromJson(json);
      expect(reconstructed.courseCode, 'SWE-411');
      expect(reconstructed.sessionState, AcademicSessionState.open);
    });

    test('DelegateService session lifecycle operations', () async {
      final sessions = await delegateService.getTodaySessions();
      expect(sessions.isNotEmpty, true);

      final started = await delegateService.startSession('sess-today-02');
      expect(started.isOpen, true);
      expect(started.qrToken != null, true);

      final locked = await delegateService.lockSession('sess-today-02');
      expect(locked.isLocked, true);

      final closed = await delegateService.closeSession('sess-today-02');
      expect(closed.isClosed, true);

      final roster = await delegateService.getSessionRoster('sess-today-01');
      expect(roster.isNotEmpty, true);

      await delegateService.updateStudentAttendance(
        sessionId: 'sess-today-01',
        studentId: 'std-4',
        newState: 'Present',
      );

      final updatedRoster = await delegateService.getSessionRoster('sess-today-01');
      final updatedStudent = updatedRoster.firstWhere((r) => r.studentId == 'std-4');
      expect(updatedStudent.attendanceState, 'Present');
      expect(updatedStudent.isManualOverride, true);
    });

    testWidgets('DelegateSessionCard renders session details and actions', (tester) async {
      const session = DelegateSessionModel(
        sessionId: 's-card',
        courseId: 'c-card',
        courseCode: 'CS-202',
        courseTitle: 'معمارية الحاسوب',
        sectionNumber: '01',
        sectionType: 'THEORETICAL',
        teacherName: 'د. سامي الشرعبي',
        hallName: 'مدرج A',
        sessionState: AcademicSessionState.created,
        totalStudents: 40,
        presentCount: 0,
        absentCount: 40,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DelegateSessionCard(session: session),
          ),
        ),
      );

      expect(find.text('معمارية الحاسوب'), findsOneWidget);
      expect(find.text('CS-202'), findsOneWidget);
      expect(find.text('بدء الجلسة الآن'), findsOneWidget);
    });

    testWidgets('RosterStudentTile renders student info and status badge', (tester) async {
      const student = SessionRosterItem(
        studentId: 's1',
        studentNumber: '44101099',
        fullName: 'عمر ياسين',
        attendanceState: 'Present',
        attendanceMethod: 'QR',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RosterStudentTile(student: student),
          ),
        ),
      );

      expect(find.text('عمر ياسين'), findsOneWidget);
      expect(find.text('حاضر'), findsOneWidget);
    });

    testWidgets('DelegateHomeScreen renders 3 navigation tabs and navigates', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const DelegateHomeScreen(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Check initial Home tab
      expect(find.text('بوابة المندوب'), findsOneWidget);
      expect(find.text('جلسات اليوم الأكاديمية'), findsOneWidget);

      // Switch to Live tab
      await tester.tap(find.text('البث الحي'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('البث الحي للجلسة'), findsOneWidget);

      // Switch to Roster tab
      await tester.tap(find.text('الكشف'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(DelegateAttendanceSheet), findsOneWidget);
    });
  });
}

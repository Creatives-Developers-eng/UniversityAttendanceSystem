import 'dart:async';
import '../models/lab_group_model.dart';
import '../models/lab_attendance_record.dart';

/// Service managing Practical Lab Groups, Experiments, and Student Evaluations
class PracticalTeacherService {
  static final PracticalTeacherService _instance = PracticalTeacherService._internal();
  factory PracticalTeacherService() => _instance;
  PracticalTeacherService._internal();

  final List<LabGroupModel> _groups = [
    const LabGroupModel(
      groupId: 'grp-lab-01',
      courseId: 'crs-2',
      courseCode: 'SWE-412',
      courseTitle: 'مختبر أمن النظم والشبكات',
      sectionNumber: '01',
      labRoomName: 'معمل الشبكات (Lab 2)',
      dayOfWeek: 'الأحد',
      timeSlot: '08:00 - 10:00 ص',
      totalStudents: 28,
      totalExperiments: 10,
      completedExperiments: 4,
    ),
    const LabGroupModel(
      groupId: 'grp-lab-02',
      courseId: 'crs-2',
      courseCode: 'SWE-412',
      courseTitle: 'مختبر أمن النظم والشبكات',
      sectionNumber: '02',
      labRoomName: 'معمل الشبكات (Lab 2)',
      dayOfWeek: 'الأحد',
      timeSlot: '10:00 - 12:00 م',
      totalStudents: 25,
      totalExperiments: 10,
      completedExperiments: 3,
    ),
    const LabGroupModel(
      groupId: 'grp-lab-03',
      courseId: 'crs-5',
      courseCode: 'CS-322',
      courseTitle: 'مختبر معالجة الصور الرقمية',
      sectionNumber: '01',
      labRoomName: 'معمل الحاسوب المتقدم (Lab 5)',
      dayOfWeek: 'الثلاثاء',
      timeSlot: '12:00 - 02:00 م',
      totalStudents: 32,
      totalExperiments: 12,
      completedExperiments: 5,
    ),
  ];

  final Map<String, List<LabAttendanceRecord>> _rosters = {
    'grp-lab-01': [
      const LabAttendanceRecord(
        recordId: 'lr-1',
        studentId: 'std-1',
        studentNumber: '44101001',
        studentName: 'أحمد محمد العولقي',
        experimentName: 'التجربة 4: تكوين الجدار الناري والتشفير',
        attendanceState: 'Present',
        experimentScore: 9.5,
      ),
      const LabAttendanceRecord(
        recordId: 'lr-2',
        studentId: 'std-2',
        studentNumber: '44101002',
        studentName: 'بلال خالد الشامي',
        experimentName: 'التجربة 4: تكوين الجدار الناري والتشفير',
        attendanceState: 'Present',
        experimentScore: 8.0,
      ),
      const LabAttendanceRecord(
        recordId: 'lr-3',
        studentId: 'std-3',
        studentNumber: '44101003',
        studentName: 'جميل عبد الله الحداد',
        experimentName: 'التجربة 4: تكوين الجدار الناري والتشفير',
        attendanceState: 'Absent',
      ),
      const LabAttendanceRecord(
        recordId: 'lr-4',
        studentId: 'std-4',
        studentNumber: '44101004',
        studentName: 'حسان ياسين الصلوي',
        experimentName: 'التجربة 4: تكوين الجدار الناري والتشفير',
        attendanceState: 'Excused',
        isExcusedApproved: true,
        notes: 'عذر مرضي معتمد من شؤون الطلاب',
      ),
    ],
  };

  /// Get all assigned practical lab groups
  Future<List<LabGroupModel>> getLabGroups() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _groups;
  }

  /// Get today's scheduled lab sessions
  Future<List<LabGroupModel>> getTodayLabSessions() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _groups.where((g) => g.dayOfWeek == 'الأحد').toList();
  }

  /// Get student roster for a specific lab group experiment
  Future<List<LabAttendanceRecord>> getLabExperimentRoster(String groupId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _rosters[groupId] ?? [];
  }

  /// Update student evaluation & attendance state
  Future<void> updateStudentLabRecord({
    required String groupId,
    required String studentId,
    String? newState,
    double? newScore,
    bool? excusedApproved,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final roster = _rosters[groupId];
    if (roster != null) {
      final index = roster.indexWhere((r) => r.studentId == studentId);
      if (index != -1) {
        roster[index] = roster[index].copyWith(
          attendanceState: newState,
          experimentScore: newScore,
          isExcusedApproved: excusedApproved,
        );
      }
    }
  }
}

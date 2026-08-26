import 'dart:async';
import '../models/theoretical_course_model.dart';
import '../models/deprivation_student_report.dart';

/// Service managing Theoretical Courses, Deprivation Reports, and Statistics
class TheoreticalTeacherService {
  static final TheoreticalTeacherService _instance = TheoreticalTeacherService._internal();
  factory TheoreticalTeacherService() => _instance;
  TheoreticalTeacherService._internal();

  final List<TheoreticalCourseModel> _courses = [
    const TheoreticalCourseModel(
      courseId: 'crs-th-01',
      courseCode: 'SWE-411',
      courseTitle: 'هندسة البرمجيات المتقدمة',
      sectionNumber: '01',
      departmentName: 'هندسة البرمجيات',
      hallName: 'مدرج ابن الهيثم (A1)',
      totalStudents: 45,
      totalLecturesGiven: 14,
      averageAttendanceRate: 88.5,
      warningCount: 4,
      deprivedCount: 2,
    ),
    const TheoreticalCourseModel(
      courseId: 'crs-th-02',
      courseCode: 'CS-320',
      courseTitle: 'الذكاء الاصطناعي وتعلم الآلة',
      sectionNumber: '01',
      departmentName: 'علوم الحاسوب',
      hallName: 'مدرج الخوارزمي (B2)',
      totalStudents: 50,
      totalLecturesGiven: 12,
      averageAttendanceRate: 92.0,
      warningCount: 2,
      deprivedCount: 0,
    ),
    const TheoreticalCourseModel(
      courseId: 'crs-th-03',
      courseCode: 'DB-302',
      courseTitle: 'قواعد البيانات الموزعة والحوسبة السحابية',
      sectionNumber: '01',
      departmentName: 'هندسة البرمجيات',
      hallName: 'قاعة المحاضرات 204',
      totalStudents: 38,
      totalLecturesGiven: 10,
      averageAttendanceRate: 95.0,
      warningCount: 1,
      deprivedCount: 0,
    ),
  ];

  final Map<String, List<DeprivationStudentReport>> _reports = {
    'crs-th-01': [
      const DeprivationStudentReport(
        studentId: 'std-1',
        studentNumber: '44101001',
        studentName: 'أحمد محمد العولقي',
        totalLectures: 14,
        attendedCount: 13,
        absentCount: 1,
      ),
      const DeprivationStudentReport(
        studentId: 'std-2',
        studentNumber: '44101002',
        studentName: 'بلال خالد الشامي',
        totalLectures: 14,
        attendedCount: 11,
        absentCount: 3, // ~21% -> Deprived
      ),
      const DeprivationStudentReport(
        studentId: 'std-3',
        studentNumber: '44101003',
        studentName: 'جميل عبد الله الحداد',
        totalLectures: 14,
        attendedCount: 12,
        absentCount: 2, // ~14% -> Warning (at boundary)
      ),
      const DeprivationStudentReport(
        studentId: 'std-4',
        studentNumber: '44101004',
        studentName: 'حسان ياسين الصلوي',
        totalLectures: 14,
        attendedCount: 10,
        absentCount: 4, // ~28% -> Deprived
      ),
    ],
  };

  /// Get assigned theoretical courses
  Future<List<TheoreticalCourseModel>> getAssignedCourses() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _courses;
  }

  /// Get student deprivation reports for a course
  Future<List<DeprivationStudentReport>> getCourseDeprivationReport(String courseId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _reports[courseId] ?? [];
  }
}

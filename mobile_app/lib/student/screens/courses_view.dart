import 'package:flutter/material.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/course_attendance_summary.dart';
import '../services/student_service.dart';
import '../widgets/course_card.dart';

/// Enrolled Courses and Attendance Breakdown View
class CoursesView extends StatefulWidget {
  const CoursesView({super.key});

  @override
  State<CoursesView> createState() => _CoursesViewState();
}

class _CoursesViewState extends State<CoursesView> {
  final _studentService = StudentService();
  bool _isLoading = true;
  List<CourseAttendanceSummary> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    final courses = await _studentService.getEnrolledCourses();
    if (mounted) {
      setState(() {
        _courses = courses;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري تحميل المقررات المسجلة...');
    }

    if (_courses.isEmpty) {
      return const AppEmptyWidget(
        title: 'لا توجد مقررات دراسية',
        description: 'لم يتم تسجيل أي مقررات دراسية لهذا الفصل بعد',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacingMD),
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        return CourseCard(
          course: course,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'تفاصيل مقرر ${course.courseTitle}',
                  style: const TextStyle(fontFamily: 'Cairo'),
                ),
                duration: const Duration(seconds: 1),
              ),
            );
          },
        );
      },
    );
  }
}

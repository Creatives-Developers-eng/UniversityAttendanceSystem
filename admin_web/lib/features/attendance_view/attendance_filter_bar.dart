import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../courses/models/course_model.dart';
import '../sections/models/section_model.dart';

/// AttendanceFilterBar: Advanced Filter Toolbar for Auditing Attendance Records
class AttendanceFilterBar extends StatelessWidget {
  final String searchQuery;
  final String? selectedCourseId;
  final String? selectedSectionId;
  final String? selectedStatus;
  final String? selectedMethod;
  final List<CourseModel> courses;
  final List<SectionModel> sections;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onCourseChanged;
  final ValueChanged<String?> onSectionChanged;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String?> onMethodChanged;
  final VoidCallback onReset;

  const AttendanceFilterBar({
    super.key,
    required this.searchQuery,
    this.selectedCourseId,
    this.selectedSectionId,
    this.selectedStatus,
    this.selectedMethod,
    required this.courses,
    required this.sections,
    required this.onSearchChanged,
    required this.onCourseChanged,
    required this.onSectionChanged,
    required this.onStatusChanged,
    required this.onMethodChanged,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
        side: const BorderSide(color: AdminTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AdminTheme.spacingMD),
        child: Wrap(
          spacing: AdminTheme.spacingMD,
          runSpacing: AdminTheme.spacingSM,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Search Input
            SizedBox(
              width: 280,
              child: TextField(
                key: const Key('attendance_search_input'),
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'البحث باسم الطالب، الرقم الأكاديمي، كود الجلسة...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  isDense: true,
                  filled: true,
                  fillColor: AdminTheme.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    borderSide: const BorderSide(color: AdminTheme.border),
                  ),
                ),
              ),
            ),

            // Course Dropdown
            DropdownButton<String?>(
              key: const Key('attendance_course_filter'),
              value: selectedCourseId,
              hint: const Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(value: null, child: Text('جميع المقررات', style: TextStyle(fontFamily: 'Cairo'))),
                ...courses.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(fontFamily: 'Cairo')))),
              ],
              onChanged: onCourseChanged,
            ),

            // Section Dropdown
            DropdownButton<String?>(
              key: const Key('attendance_section_filter'),
              value: selectedSectionId,
              hint: const Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(value: null, child: Text('جميع الشعب', style: TextStyle(fontFamily: 'Cairo'))),
                ...sections.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name, style: const TextStyle(fontFamily: 'Cairo')))),
              ],
              onChanged: onSectionChanged,
            ),

            // Status Dropdown
            DropdownButton<String?>(
              key: const Key('attendance_status_filter'),
              value: selectedStatus,
              hint: const Text('حالة الحضور', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo'))),
                DropdownMenuItem(value: 'PRESENT', child: Text('حاضر', style: TextStyle(fontFamily: 'Cairo'))),
                DropdownMenuItem(value: 'LATE', child: Text('متأخر', style: TextStyle(fontFamily: 'Cairo'))),
                DropdownMenuItem(value: 'ABSENT', child: Text('غائب', style: TextStyle(fontFamily: 'Cairo'))),
                DropdownMenuItem(value: 'EXCUSED', child: Text('معذور', style: TextStyle(fontFamily: 'Cairo'))),
              ],
              onChanged: onStatusChanged,
            ),

            // Method Dropdown
            DropdownButton<String?>(
              key: const Key('attendance_method_filter'),
              value: selectedMethod,
              hint: const Text('طريقة التحقق', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: null, child: Text('جميع الطرق', style: TextStyle(fontFamily: 'Cairo'))),
                DropdownMenuItem(value: 'BLE', child: Text('بث BLE', style: TextStyle(fontFamily: 'Cairo'))),
                DropdownMenuItem(value: 'QR', child: Text('رمز QR', style: TextStyle(fontFamily: 'Cairo'))),
                DropdownMenuItem(value: 'MANUAL', child: Text('يدوي', style: TextStyle(fontFamily: 'Cairo'))),
              ],
              onChanged: onMethodChanged,
            ),

            // Reset Button
            TextButton.icon(
              key: const Key('attendance_reset_filters_btn'),
              onPressed: onReset,
              icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
              label: const Text('إعادة ضبط', style: TextStyle(fontFamily: 'Cairo')),
            ),
          ],
        ),
      ),
    );
  }
}

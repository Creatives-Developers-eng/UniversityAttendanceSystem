import 'dart:async';
import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'course_form_dialog.dart';

class CoursesListView extends StatefulWidget {
  const CoursesListView({super.key});

  @override
  State<CoursesListView> createState() => _CoursesListViewState();
}

class _CoursesListViewState extends State<CoursesListView> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Mock Data
  List<Map<String, dynamic>> _courses = [];
  
  // Search query
  String _searchQuery = '';
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }
  
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _courses = [
          {
            'id': 'c1',
            'course_code': 'CS101',
            'title': 'مقدمة في علوم الحاسوب',
            'department_id': 'dept-2',
            'department_name': 'علوم الحاسوب',
            'credit_hours': 3,
          },
          {
            'id': 'c2',
            'course_code': 'IT201',
            'title': 'أساسيات تقنية المعلومات',
            'department_id': 'dept-1',
            'department_name': 'تقنية المعلومات',
            'credit_hours': 3,
          },
          {
            'id': 'c3',
            'course_code': 'SE305',
            'title': 'هندسة البرمجيات المتقدمة',
            'department_id': 'dept-3',
            'department_name': 'هندسة البرمجيات',
            'credit_hours': 4,
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء تحميل المقررات الدراسية';
        _isLoading = false;
      });
    }
  }

  void _openCourseDialog([Map<String, dynamic>? course]) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CourseFormDialog(
        initialData: course,
        onSaved: (Map<String, dynamic> data) {
          setState(() {
            final deptName = _getDepartmentName(data['department_id']);
            
            if (course == null) {
              // Add
              final newCourse = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'course_code': data['course_code'],
                'title': data['title'],
                'department_id': data['department_id'],
                'department_name': deptName,
                'credit_hours': data['credit_hours'],
              };
              
              _courses.insert(0, newCourse);
            } else {
              // Edit
              final index = _courses.indexWhere((c) => c['id'] == course['id']);
              if (index != -1) {
                _courses[index] = {
                  ..._courses[index],
                  'course_code': data['course_code'],
                  'title': data['title'],
                  'department_id': data['department_id'],
                  'department_name': deptName,
                  'credit_hours': data['credit_hours'],
                };
              }
            }
          });
        },
      ),
    );
  }

  void _deleteCourse(String id) {
    setState(() {
      _courses.removeWhere((c) => c['id'] == id);
    });
  }

  String _getDepartmentName(String id) {
    switch (id) {
      case 'dept-1': return 'تقنية المعلومات';
      case 'dept-2': return 'علوم الحاسوب';
      case 'dept-3': return 'هندسة البرمجيات';
      default: return 'غير محدد';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AdminTheme.primary));
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
            const SizedBox(height: AdminTheme.spacingMD),
            Text(
              _errorMessage!,
              style: const TextStyle(fontSize: 16, color: AdminTheme.textPrimary),
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primary),
            ),
          ],
        ),
      );
    }

    // Filter courses based on search query
    final filteredCourses = _courses.where((course) {
      final query = _searchQuery.toLowerCase();
      final title = course['title'].toString().toLowerCase();
      final code = course['course_code'].toString().toLowerCase();
      return title.contains(query) || code.contains(query);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة المقررات والشعب',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: AdminTheme.spacingXS),
                    Text(
                      'إدارة المواد الدراسية وربطها بالأقسام وتحديد ساعاتها المعتمدة',
                      style: TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openCourseDialog(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة مقرر جديد'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: AdminTheme.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingXL),
          
          // Search Bar
          Container(
            width: 400,
            decoration: BoxDecoration(
              color: AdminTheme.surface,
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              border: Border.all(color: AdminTheme.border),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'البحث عن طريق الرمز أو العنوان...',
                prefixIcon: Icon(Icons.search_rounded, color: AdminTheme.textSecondary),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD, vertical: 14),
              ),
            ),
          ),
          
          const SizedBox(height: AdminTheme.spacingMD),
          
          Expanded(
            child: filteredCourses.isEmpty
                ? _buildEmptyState()
                : Container(
                    decoration: BoxDecoration(
                      color: AdminTheme.surface,
                      borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                      border: Border.all(color: AdminTheme.border),
                      boxShadow: AdminTheme.softShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      child: SizedBox(
                        width: double.infinity,
                        child: PaginatedDataTable(
                          header: null,
                          columns: const [
                            DataColumn(label: Text('رمز المقرر', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('عنوان المقرر', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('القسم الأكاديمي', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('الساعات', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          source: _CourseDataSource(
                            courses: filteredCourses,
                            onEdit: _openCourseDialog,
                            onDelete: _deleteCourse,
                          ),
                          rowsPerPage: filteredCourses.length > 10 ? 10 : (filteredCourses.isEmpty ? 1 : filteredCourses.length),
                          showCheckboxColumn: false,
                          horizontalMargin: AdminTheme.spacingLG,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: AdminTheme.spacingMD),
          const Text(
            'لا توجد مقررات دراسية',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXS),
          Text(
            _searchQuery.isNotEmpty 
                ? 'لم يتم العثور على مقررات تطابق بحثك' 
                : 'قم بإضافة مقرر دراسي جديد للبدء',
            style: const TextStyle(color: AdminTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _CourseDataSource extends DataTableSource {
  final List<Map<String, dynamic>> courses;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;

  _CourseDataSource({
    required this.courses,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= courses.length) return null;
    final course = courses[index];

    return DataRow(
      cells: [
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AdminTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AdminTheme.primary.withValues(alpha: 0.2)),
            ),
            child: Text(
              course['course_code'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace', // Better for codes
                color: AdminTheme.primary,
              ),
            ),
          ),
        ),
        DataCell(
          Text(course['title'], style: const TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary)),
        ),
        DataCell(
          Text(course['department_name'], style: const TextStyle(color: AdminTheme.textSecondary)),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer_rounded, size: 16, color: AdminTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${course['credit_hours']}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: AdminTheme.textSecondary),
              ),
            ],
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: AdminTheme.primary, size: 20),
                onPressed: () => onEdit(course),
                tooltip: 'تعديل',
                splashRadius: 20,
              ),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: AdminTheme.error, size: 20),
                onPressed: () => onDelete(course['id']),
                tooltip: 'حذف',
                splashRadius: 20,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => courses.length;

  @override
  int get selectedRowCount => 0;
}

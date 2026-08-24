import 'dart:async';
import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'student_details_dialog.dart';

class StudentsListView extends StatefulWidget {
  const StudentsListView({super.key});

  @override
  State<StudentsListView> createState() => _StudentsListViewState();
}

class _StudentsListViewState extends State<StudentsListView> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Mock Data
  List<Map<String, dynamic>> _students = [];
  
  // Filters
  String _searchQuery = '';
  String _filterDepartment = 'ALL';
  String _filterLevel = 'ALL';
  String _filterState = 'ALL';
  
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
      // Simulate network delay for Server-side Pagination
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _students = [
          {
            'id': 'u1',
            'full_name': 'أواب النزيلي',
            'student_number': '2023001',
            'email': 'awab@example.com',
            'department_id': 'd1',
            'department_name': 'تقنية المعلومات',
            'academic_year_id': 'y1',
            'academic_year_name': 'المستوى الأول',
            'account_state': 'Active',
          },
          {
            'id': 'u2',
            'full_name': 'مشعل الحاج',
            'student_number': '2023002',
            'email': 'mishal@example.com',
            'department_id': 'd2',
            'department_name': 'هندسة البرمجيات',
            'academic_year_id': 'y2',
            'academic_year_name': 'المستوى الثاني',
            'account_state': 'Suspended',
          },
          {
            'id': 'u3',
            'full_name': 'خالد محمد',
            'student_number': '2023003',
            'email': 'khaled@example.com',
            'department_id': 'd1',
            'department_name': 'تقنية المعلومات',
            'academic_year_id': 'y1',
            'academic_year_name': 'المستوى الأول',
            'account_state': 'PendingActivation',
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء تحميل بيانات الطلاب';
        _isLoading = false;
      });
    }
  }

  void _updateStatus(String id, String newState) {
    setState(() {
      final index = _students.indexWhere((s) => s['id'] == id);
      if (index != -1) {
        _students[index] = {..._students[index], 'account_state': newState};
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تحديث حالة الحساب بنجاح')),
    );
  }

  void _resetDevices(String id) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم إرسال طلب إعادة تعيين الأجهزة بنجاح')),
    );
  }

  void _showStudentDetails(Map<String, dynamic> student) {
    showDialog(
      context: context,
      builder: (context) => StudentDetailsDialog(
        studentData: student,
        onUpdateStatus: _updateStatus,
        onResetDevices: _resetDevices,
      ),
    );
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

    // Apply Filters
    final filteredStudents = _students.where((student) {
      if (_filterDepartment != 'ALL' && student['department_id'] != _filterDepartment) return false;
      if (_filterLevel != 'ALL' && student['academic_year_id'] != _filterLevel) return false;
      if (_filterState != 'ALL' && student['account_state'] != _filterState) return false;
      
      final query = _searchQuery.toLowerCase();
      if (query.isEmpty) return true;
      
      final name = student['full_name'].toString().toLowerCase();
      final number = student['student_number'].toString().toLowerCase();
      return name.contains(query) || number.contains(query);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'إدارة حسابات الطلاب',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXS),
          const Text(
            'استعراض والبحث وتعديل حسابات الطلاب وتفعيلها وإعادة تعيين الأجهزة المرتبطة',
            style: TextStyle(
              fontSize: 14,
              color: AdminTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXL),
          
          // Filters and Search Bar
          Row(
            children: [
              // Search
              Expanded(
                flex: 2,
                child: Container(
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
                      hintText: 'ابحث برقم الطالب أو الاسم...',
                      prefixIcon: Icon(Icons.search_rounded, color: AdminTheme.textSecondary),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD, vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              
              // Department Filter
              Expanded(
                flex: 1,
                child: _buildDropdownFilter(
                  value: _filterDepartment,
                  icon: Icons.domain_rounded,
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('جميع الأقسام')),
                    DropdownMenuItem(value: 'd1', child: Text('تقنية المعلومات')),
                    DropdownMenuItem(value: 'd2', child: Text('هندسة البرمجيات')),
                  ],
                  onChanged: (val) => setState(() => _filterDepartment = val!),
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),

              // Level Filter
              Expanded(
                flex: 1,
                child: _buildDropdownFilter(
                  value: _filterLevel,
                  icon: Icons.timeline_rounded,
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('جميع المستويات')),
                    DropdownMenuItem(value: 'y1', child: Text('المستوى الأول')),
                    DropdownMenuItem(value: 'y2', child: Text('المستوى الثاني')),
                  ],
                  onChanged: (val) => setState(() => _filterLevel = val!),
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),

              // State Filter
              Expanded(
                flex: 1,
                child: _buildDropdownFilter(
                  value: _filterState,
                  icon: Icons.shield_rounded,
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('جميع الحالات')),
                    DropdownMenuItem(value: 'Active', child: Text('نشط')),
                    DropdownMenuItem(value: 'Suspended', child: Text('موقوف')),
                    DropdownMenuItem(value: 'PendingActivation', child: Text('بانتظار التفعيل')),
                    DropdownMenuItem(value: 'Deactivated', child: Text('معطل')),
                  ],
                  onChanged: (val) => setState(() => _filterState = val!),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AdminTheme.spacingMD),
          
          Expanded(
            child: filteredStudents.isEmpty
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
                            DataColumn(label: Text('رقم الطالب', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('اسم الطالب', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('القسم والمستوى', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('حالة الحساب', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('تفاصيل', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          source: _StudentDataSource(
                            students: filteredStudents,
                            onViewDetails: _showStudentDetails,
                          ),
                          rowsPerPage: filteredStudents.length > 10 ? 10 : (filteredStudents.isEmpty ? 1 : filteredStudents.length),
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

  Widget _buildDropdownFilter({
    required String value,
    required IconData icon,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD),
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
        border: Border.all(color: AdminTheme.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(icon, color: AdminTheme.textSecondary, size: 20),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: AdminTheme.spacingMD),
          const Text(
            'لا توجد بيانات مطابقة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXS),
          const Text(
            'لم يتم العثور على طلاب يطابقون عوامل التصفية المحددة.',
            style: TextStyle(color: AdminTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _StudentDataSource extends DataTableSource {
  final List<Map<String, dynamic>> students;
  final Function(Map<String, dynamic>) onViewDetails;

  _StudentDataSource({
    required this.students,
    required this.onViewDetails,
  });

  String _getStateLabel(String state) {
    switch (state) {
      case 'Active': return 'نشط';
      case 'Suspended': return 'موقوف';
      case 'Deactivated': return 'معطل';
      case 'PendingActivation': return 'بانتظار التفعيل';
      default: return 'غير معروف';
    }
  }

  Color _getStateColor(String state) {
    switch (state) {
      case 'Active': return AdminTheme.success;
      case 'Suspended': return Colors.orange;
      case 'Deactivated': return AdminTheme.error;
      case 'PendingActivation': return Colors.blueGrey;
      default: return AdminTheme.textSecondary;
    }
  }

  @override
  DataRow? getRow(int index) {
    if (index >= students.length) return null;
    final student = students[index];
    
    final state = student['account_state'];
    final stateColor = _getStateColor(state);
    final stateLabel = _getStateLabel(state);

    return DataRow(
      cells: [
        DataCell(
          Text(
            student['student_number'],
            style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
          ),
        ),
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                child: const Icon(Icons.person_rounded, size: 16, color: AdminTheme.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  student['full_name'],
                  style: const TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                student['department_name'],
                style: const TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary, fontSize: 13),
              ),
              Text(
                student['academic_year_name'],
                style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: stateColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: stateColor.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_rounded, size: 12, color: stateColor),
                const SizedBox(width: 4),
                Text(
                  stateLabel,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: stateColor),
                ),
              ],
            ),
          ),
        ),
        DataCell(
          IconButton(
            icon: const Icon(Icons.visibility_rounded, color: AdminTheme.primary, size: 20),
            onPressed: () => onViewDetails(student),
            tooltip: 'عرض التفاصيل',
            splashRadius: 20,
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => students.length;

  @override
  int get selectedRowCount => 0;
}

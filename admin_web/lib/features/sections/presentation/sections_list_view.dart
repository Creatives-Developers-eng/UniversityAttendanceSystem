import 'dart:async';
import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'section_form_dialog.dart';

class SectionsListView extends StatefulWidget {
  const SectionsListView({super.key});

  @override
  State<SectionsListView> createState() => _SectionsListViewState();
}

class _SectionsListViewState extends State<SectionsListView> {
  bool _isLoading = true;
  String? _errorMessage;
  
  // Mock Data
  List<Map<String, dynamic>> _sections = [];
  
  // Filter and search
  String _searchQuery = '';
  String _filterType = 'ALL';
  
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
        _sections = [
          {
            'id': 's1',
            'section_number': 'S1',
            'section_type': 'THEORETICAL',
            'course_id': 'c1',
            'course_name': 'مقدمة في علوم الحاسوب',
            'semester_name': 'الفصل الأول 2023-2024',
            'teacher_name': 'د. أحمد عبدالله',
          },
          {
            'id': 's2',
            'section_number': 'LAB-1',
            'section_type': 'PRACTICAL',
            'course_id': 'c1',
            'course_name': 'مقدمة في علوم الحاسوب',
            'semester_name': 'الفصل الأول 2023-2024',
            'teacher_name': 'أ. سارة محمد',
          },
          {
            'id': 's3',
            'section_number': 'S2',
            'section_type': 'THEORETICAL',
            'course_id': 'c2',
            'course_name': 'أساسيات تقنية المعلومات',
            'semester_name': 'الفصل الثاني 2023-2024',
            'teacher_name': 'د. أحمد عبدالله',
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء تحميل الشعب الدراسية';
        _isLoading = false;
      });
    }
  }

  void _openSectionDialog([Map<String, dynamic>? section]) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SectionFormDialog(
        initialData: section,
        onSaved: (Map<String, dynamic> data) {
          setState(() {
            final teacherName = data['teacher_id'] == 't1' ? 'د. أحمد عبدالله' : (data['teacher_id'] == 't2' ? 'أ. سارة محمد' : 'بدون مدرس');
            const courseName = 'مقرر تجريبي';
            const semesterName = 'فصل تجريبي';

            if (section == null) {
              // Add
              final newSection = {
                'id': DateTime.now().millisecondsSinceEpoch.toString(),
                'section_number': data['section_number'],
                'section_type': data['section_type'],
                'course_id': data['course_id'],
                'course_name': courseName,
                'semester_name': semesterName,
                'teacher_name': teacherName,
              };
              _sections.insert(0, newSection);
            } else {
              // Edit
              final index = _sections.indexWhere((s) => s['id'] == section['id']);
              if (index != -1) {
                _sections[index] = {
                  ..._sections[index],
                  'section_number': data['section_number'],
                  'section_type': data['section_type'],
                  'course_id': data['course_id'],
                  'course_name': courseName,
                  'semester_name': semesterName,
                  'teacher_name': teacherName,
                };
              }
            }
          });
        },
      ),
    );
  }

  void _deleteSection(String id) {
    setState(() {
      _sections.removeWhere((s) => s['id'] == id);
    });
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

    // Filter by type and search query
    final filteredSections = _sections.where((section) {
      // Type Match
      if (_filterType != 'ALL' && section['section_type'] != _filterType) return false;
      
      // Query Match
      final query = _searchQuery.toLowerCase();
      if (query.isEmpty) return true;
      
      final number = section['section_number'].toString().toLowerCase();
      final course = section['course_name'].toString().toLowerCase();
      final teacher = section['teacher_name'].toString().toLowerCase();
      
      return number.contains(query) || course.contains(query) || teacher.contains(query);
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
                      'إدارة الشعب الدراسية',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: AdminTheme.spacingXS),
                    Text(
                      'إدارة الشعب النظرية والعملية وربطها بالمواد الدراسية',
                      style: TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _openSectionDialog(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('إضافة شعبة جديدة'),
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
                      hintText: 'ابحث برقم الشعبة، المقرر، أو المدرس...',
                      prefixIcon: Icon(Icons.search_rounded, color: AdminTheme.textSecondary),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD, vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AdminTheme.spacingLG),
              
              // Filter Dropdown
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD),
                  decoration: BoxDecoration(
                    color: AdminTheme.surface,
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    border: Border.all(color: AdminTheme.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filterType,
                      isExpanded: true,
                      icon: const Icon(Icons.filter_list_rounded, color: AdminTheme.textSecondary),
                      items: const [
                        DropdownMenuItem(value: 'ALL', child: Text('الكل')),
                        DropdownMenuItem(value: 'THEORETICAL', child: Text('الشعب النظرية')),
                        DropdownMenuItem(value: 'PRACTICAL', child: Text('الشعب العملية')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _filterType = value;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AdminTheme.spacingMD),
          
          Expanded(
            child: filteredSections.isEmpty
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
                            DataColumn(label: Text('رقم الشعبة', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('النوع', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('المقرر الدراسي', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('الفصل والمدرس', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          source: _SectionDataSource(
                            sections: filteredSections,
                            onEdit: _openSectionDialog,
                            onDelete: _deleteSection,
                          ),
                          rowsPerPage: filteredSections.length > 10 ? 10 : (filteredSections.isEmpty ? 1 : filteredSections.length),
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
          Icon(Icons.meeting_room_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
          const SizedBox(height: AdminTheme.spacingMD),
          const Text(
            'لا توجد شعب دراسية',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXS),
          Text(
            _searchQuery.isNotEmpty || _filterType != 'ALL'
                ? 'لم يتم العثور على نتائج تطابق عوامل التصفية' 
                : 'قم بإضافة شعبة جديدة للبدء',
            style: const TextStyle(color: AdminTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SectionDataSource extends DataTableSource {
  final List<Map<String, dynamic>> sections;
  final Function(Map<String, dynamic>) onEdit;
  final Function(String) onDelete;

  _SectionDataSource({
    required this.sections,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= sections.length) return null;
    final section = sections[index];
    
    final isTheoretical = section['section_type'] == 'THEORETICAL';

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
              section['section_number'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
                color: AdminTheme.primary,
              ),
            ),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isTheoretical ? AdminTheme.success.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isTheoretical ? Icons.menu_book_rounded : Icons.science_rounded,
                  size: 14,
                  color: isTheoretical ? AdminTheme.success : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  isTheoretical ? 'نظري' : 'عملي',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isTheoretical ? AdminTheme.success : Colors.orange,
                  ),
                ),
              ],
            ),
          ),
        ),
        DataCell(
          Text(section['course_name'], style: const TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary)),
        ),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                section['teacher_name'],
                style: const TextStyle(fontWeight: FontWeight.w600, color: AdminTheme.textPrimary, fontSize: 13),
              ),
              Text(
                section['semester_name'],
                style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 11),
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
                onPressed: () => onEdit(section),
                tooltip: 'تعديل',
                splashRadius: 20,
              ),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: AdminTheme.error, size: 20),
                onPressed: () => onDelete(section['id']),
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
  int get rowCount => sections.length;

  @override
  int get selectedRowCount => 0;
}

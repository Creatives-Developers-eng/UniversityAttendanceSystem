import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'widgets/teacher_role_badge.dart';
import 'widgets/teacher_form_dialog.dart';

class TeachersListView extends StatefulWidget {
  const TeachersListView({super.key});

  @override
  State<TeachersListView> createState() => _TeachersListViewState();
}

class _TeachersListViewState extends State<TeachersListView> {
  bool _isLoading = false;
  String _searchQuery = '';

  // Mock Data
  final List<Map<String, dynamic>> _teachers = [
    {
      'id': '1',
      'name': 'د. أحمد محمود',
      'email': 'ahmed@university.edu',
      'department': 'تقنية المعلومات',
      'role': TeacherRole.theoretical,
    },
    {
      'id': '2',
      'name': 'م. سارة علي',
      'email': 'sara@university.edu',
      'department': 'علوم الحاسوب',
      'role': TeacherRole.practical,
    },
    {
      'id': '3',
      'name': 'د. فاطمة سعيد',
      'email': 'fatima@university.edu',
      'department': 'الأمن السيبراني',
      'role': TeacherRole.theoretical,
    },
  ];

  List<Map<String, dynamic>> get _filteredTeachers {
    if (_searchQuery.isEmpty) return _teachers;
    return _teachers.where((t) {
      final name = t['name'].toString().toLowerCase();
      final email = t['email'].toString().toLowerCase();
      final dept = t['department'].toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || email.contains(query) || dept.contains(query);
    }).toList();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  void _openTeacherForm([Map<String, dynamic>? teacher]) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => TeacherFormDialog(teacher: teacher),
    );

    if (result != null) {
      setState(() {
        if (teacher != null) {
          // Update existing
          teacher['name'] = result['name'];
          teacher['email'] = result['email'];
          teacher['department'] = result['department'];
          teacher['role'] = result['role'];
        } else {
          // Add new
          _teachers.add({
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'name': result['name'],
            'email': result['email'],
            'department': result['department'],
            'role': result['role'],
          });
        }
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(teacher != null ? 'تم تحديث بيانات الأستاذ بنجاح' : 'تمت إضافة الأستاذ بنجاح'),
            backgroundColor: AdminTheme.success,
          ),
        );
      }
    }
  }

  void _confirmDelete(Map<String, dynamic> teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من رغبتك في حذف ${teacher['name']}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _teachers.removeWhere((t) => t['id'] == teacher['id']);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم الحذف بنجاح'),
                  backgroundColor: AdminTheme.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                      'إدارة الكادر التدريسي',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: AdminTheme.spacingXS),
                    Text(
                      'إدارة حسابات الأساتذة والمعيدين وتحديد صلاحياتهم.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _refreshData,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('تحديث'),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _openTeacherForm(),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('إضافة أستاذ جديد'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD),
            decoration: BoxDecoration(
              color: AdminTheme.surface,
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              border: Border.all(color: AdminTheme.border),
            ),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث بالاسم أو البريد الإلكتروني أو القسم...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                icon: Icon(Icons.search_rounded, color: AdminTheme.textSecondary),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim();
                });
              },
            ),
          ),
          
          const SizedBox(height: AdminTheme.spacingLG),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AdminTheme.primary))
                : _filteredTeachers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_off_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
                            const SizedBox(height: AdminTheme.spacingMD),
                            const Text(
                              'لا توجد سجلات مطابقة للبحث',
                              style: TextStyle(fontSize: 16, color: AdminTheme.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                          side: const BorderSide(color: AdminTheme.border),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SingleChildScrollView(
                              child: DataTable(
                                headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                                dataRowMaxHeight: 65,
                                dataRowMinHeight: 60,
                                columns: const [
                                  DataColumn(label: Text('الاسم الكامل', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('البريد الإلكتروني', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('القسم الأكاديمي', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('التصنيف', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
                                ],
                                rows: _filteredTeachers.map((teacher) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                                              child: const Icon(Icons.person_rounded, color: AdminTheme.primary),
                                            ),
                                            const SizedBox(width: AdminTheme.spacingMD),
                                            Text(teacher['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(teacher['email'])),
                                      DataCell(Text(teacher['department'])),
                                      DataCell(TeacherRoleBadge(role: teacher['role'])),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_rounded, color: AdminTheme.primary),
                                              onPressed: () => _openTeacherForm(teacher),
                                              tooltip: 'تعديل',
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline_rounded, color: AdminTheme.error),
                                              onPressed: () => _confirmDelete(teacher),
                                              tooltip: 'حذف',
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'widgets/delegate_assign_dialog.dart';

class DelegatesView extends StatefulWidget {
  const DelegatesView({super.key});

  @override
  State<DelegatesView> createState() => _DelegatesViewState();
}

class _DelegatesViewState extends State<DelegatesView> {
  bool _isLoading = false;
  String _searchQuery = '';

  // Mock Data
  final List<Map<String, dynamic>> _delegates = [
    {
      'id': '1',
      'name': 'محمد خالد',
      'student_id': '440101001',
      'section': 'شعبة أ - مستوى أول',
      'is_active': true,
    },
    {
      'id': '2',
      'name': 'عبدالله صالح',
      'student_id': '430102005',
      'section': 'شعبة ب - مستوى ثاني',
      'is_active': false,
    },
  ];

  List<Map<String, dynamic>> get _filteredDelegates {
    if (_searchQuery.isEmpty) return _delegates;
    return _delegates.where((d) {
      final name = d['name'].toString().toLowerCase();
      final sid = d['student_id'].toString().toLowerCase();
      final sec = d['section'].toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return name.contains(query) || sid.contains(query) || sec.contains(query);
    }).toList();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  void _openAssignDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const DelegateAssignDialog(),
    );

    if (result != null) {
      setState(() {
        _delegates.add(result);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تعيين المندوب بنجاح'),
            backgroundColor: AdminTheme.success,
          ),
        );
      }
    }
  }

  void _confirmRevoke(Map<String, dynamic> delegate) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سحب الصلاحية'),
        content: Text('هل أنت متأكد من رغبتك في سحب صلاحية المندوب من الطالب ${delegate['name']}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _delegates.removeWhere((d) => d['id'] == delegate['id']);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم إلغاء تعيين المندوب بنجاح'),
                  backgroundColor: AdminTheme.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('سحب الصلاحية'),
          ),
        ],
      ),
    );
  }

  void _toggleActiveStatus(Map<String, dynamic> delegate, bool newValue) {
    setState(() {
      delegate['is_active'] = newValue;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(newValue ? 'تم تنشيط الصلاحية للمندوب' : 'تم إيقاف الصلاحية مؤقتاً'),
        backgroundColor: newValue ? AdminTheme.success : AdminTheme.warning,
        duration: const Duration(seconds: 2),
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
                      'إدارة المناديب وتعيينهم',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: AdminTheme.spacingXS),
                    Text(
                      'إدارة صلاحيات المناديب لاستضافة الجلسات في القاعات.',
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
                    onPressed: _isLoading ? null : _openAssignDialog,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('تعيين مندوب جديد'),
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
                hintText: 'ابحث بالاسم أو الرقم الجامعي أو الشعبة...',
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
                : _filteredDelegates.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_ind_outlined, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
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
                                  DataColumn(label: Text('اسم المندوب', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('الرقم الجامعي', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('الشعبة المخصصة', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('حالة الصلاحية', style: TextStyle(fontWeight: FontWeight.bold))),
                                  DataColumn(label: Text('الإجراءات', style: TextStyle(fontWeight: FontWeight.bold))),
                                ],
                                rows: _filteredDelegates.map((delegate) {
                                  final isActive = delegate['is_active'] as bool;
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
                                            Text(delegate['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                          ],
                                        ),
                                      ),
                                      DataCell(Text(delegate['student_id'])),
                                      DataCell(Text(delegate['section'])),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Switch(
                                              value: isActive,
                                              onChanged: (val) => _toggleActiveStatus(delegate, val),
                                              activeTrackColor: AdminTheme.success.withValues(alpha: 0.5),
                                              activeThumbColor: AdminTheme.success,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              isActive ? 'نشط' : 'موقوف',
                                              style: TextStyle(
                                                color: isActive ? AdminTheme.success : AdminTheme.textSecondary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      DataCell(
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.person_remove_alt_1_rounded, color: AdminTheme.error),
                                              onPressed: () => _confirmRevoke(delegate),
                                              tooltip: 'سحب الصلاحية',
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

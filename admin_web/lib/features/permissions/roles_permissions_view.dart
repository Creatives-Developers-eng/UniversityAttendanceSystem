import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/role_permission_model.dart';
import 'services/roles_permissions_service.dart';

/// RolesPermissionsView: Interactive Role-Based Access Control (RBAC) Matrix and System Capabilities Governance
class RolesPermissionsView extends StatefulWidget {
  final RolesPermissionsService? service;

  const RolesPermissionsView({
    super.key,
    this.service,
  });

  @override
  State<RolesPermissionsView> createState() => _RolesPermissionsViewState();
}

class _RolesPermissionsViewState extends State<RolesPermissionsView> {
  late final RolesPermissionsService _service;

  List<RolePermissionEntry> _matrix = [];
  String _searchQuery = '';
  PermissionCategory? _selectedCategory;
  String? _selectedRoleFilter;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? RolesPermissionsService();
    _loadMatrix();
  }

  Future<void> _loadMatrix() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getPermissionsMatrix(
        searchQuery: _searchQuery,
        category: _selectedCategory,
        roleFilter: _selectedRoleFilter,
      );
      if (mounted) {
        setState(() {
          _matrix = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل مصفوفة الصلاحيات والأدوار';
          _isLoading = false;
        });
      }
    }
  }

  void _handleExportCsv() {
    _service.exportMatrixCsv(_matrix);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تصدير مصفوفة الصلاحيات والأدوار (${_matrix.length} صلاحية)', style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AdminTheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Export
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إدارة الصلاحيات ومصفوفة الأدوار (RBAC & Permissions Matrix)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'استعراض حدود وصلاحيات كل فئة مستخدم في النظام (العمادة، الأساتذة، المندوبين، الطلاب) ونطاق الـ Endpoints',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              ElevatedButton.icon(
                key: const Key('export_matrix_btn'),
                onPressed: _matrix.isEmpty ? null : _handleExportCsv,
                icon: const Icon(Icons.file_download_outlined, size: 20),
                label: const Text(
                  'تصدير المصفوفة (CSV)',
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Role Overview Cards
          Row(
            children: [
              _buildRoleCard(
                roleTitle: 'مسؤول النظام (ADMIN)',
                subtitle: 'كامل الصلاحيات الإدارية والمركزية',
                icon: Icons.admin_panel_settings_rounded,
                color: AdminTheme.primary,
                capabilitiesCount: _matrix.where((p) => p.adminAllowed).length,
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildRoleCard(
                roleTitle: 'عضو هيئة التدريس (TEACHER)',
                subtitle: 'إدارة الجلسات وتقديم الاستثناءات',
                icon: Icons.school_rounded,
                color: AdminTheme.secondary,
                capabilitiesCount: _matrix.where((p) => p.teacherAllowed).length,
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildRoleCard(
                roleTitle: 'المندوب المعتمد (DELEGATE)',
                subtitle: 'استضافة الجلسات أوفلاين في الطوارئ',
                icon: Icons.badge_rounded,
                color: AdminTheme.warning,
                capabilitiesCount: _matrix.where((p) => p.delegateAllowed).length,
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildRoleCard(
                roleTitle: 'الطالب الجامعي (STUDENT)',
                subtitle: 'تسجيل الحضور الذاتي والبطاقة الرقمية',
                icon: Icons.person_rounded,
                color: Colors.teal,
                capabilitiesCount: _matrix.where((p) => p.studentAllowed).length,
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Search & Filter Toolbar
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
              side: const BorderSide(color: AdminTheme.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AdminTheme.spacingMD),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      key: const Key('search_matrix_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadMatrix();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الصلاحية، الشرح، أو مسار الـ API Scope...',
                        prefixIcon: const Icon(Icons.search_rounded),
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
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Category Filter Dropdown
                  DropdownButton<PermissionCategory?>(
                    key: const Key('matrix_category_filter'),
                    value: _selectedCategory,
                    hint: const Text('جميع التصنيفات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('جميع التصنيفات', style: TextStyle(fontFamily: 'Cairo'))),
                      ...PermissionCategory.values.map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat.titleArabic, style: const TextStyle(fontFamily: 'Cairo'))),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCategory = val);
                      _loadMatrix();
                    },
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),

                  // Role Filter Dropdown
                  DropdownButton<String?>(
                    key: const Key('matrix_role_filter'),
                    value: _selectedRoleFilter,
                    hint: const Text('تصفية حسب الدور', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الأدوار', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'ADMIN', child: Text('متاح لـ ADMIN', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'TEACHER', child: Text('متاح لـ TEACHER', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'DELEGATE', child: Text('متاح لـ DELEGATE', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: 'STUDENT', child: Text('متاح لـ STUDENT', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedRoleFilter = val);
                      _loadMatrix();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Permissions Matrix Grid Table
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: CircularProgressIndicator(color: AdminTheme.primary),
              ),
            )
          else if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
                    const SizedBox(height: AdminTheme.spacingMD),
                    Text(_errorMessage!, style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textSecondary)),
                    const SizedBox(height: AdminTheme.spacingSM),
                    ElevatedButton(
                      onPressed: _loadMatrix,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_matrix.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد صلاحيات مطابقة لمعايير البحث',
                  style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted),
                ),
              ),
            )
          else
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                side: const BorderSide(color: AdminTheme.border),
              ),
              child: SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                                  columns: const [
                                    DataColumn(label: Text('العملية والصلاحية', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('التصنيف ونطاق الـ Endpoints', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Center(child: Text('ADMIN', style: TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700)))),
                                    DataColumn(label: Center(child: Text('TEACHER', style: TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700)))),
                                    DataColumn(label: Center(child: Text('DELEGATE', style: TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700)))),
                                    DataColumn(label: Center(child: Text('STUDENT', style: TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700)))),
                                  ],
                                  rows: List.generate(_matrix.length, (index) {
                                    final p = _matrix[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(p.name, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                                              Text(p.description, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(p.category.titleArabic, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.primary, fontWeight: FontWeight.w600)),
                                              Text(p.endpointScope, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 10, color: AdminTheme.textSecondary)),
                                            ],
                                          ),
                                        ),
                                        DataCell(Center(child: _buildAccessBadge(p.adminAllowed, AdminTheme.primary))),
                                        DataCell(Center(child: _buildAccessBadge(p.teacherAllowed, AdminTheme.secondary))),
                                        DataCell(Center(child: _buildAccessBadge(p.delegateAllowed, AdminTheme.warning))),
                                        DataCell(Center(child: _buildAccessBadge(p.studentAllowed, Colors.teal))),
                                      ],
                                    );
                                  }),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAccessBadge(bool allowed, Color activeColor) {
    if (allowed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: activeColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.check_circle_rounded, size: 18, color: activeColor),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.remove_circle_outline_rounded, size: 18, color: Colors.grey),
      );
    }
  }

  Widget _buildRoleCard({
    required String roleTitle,
    required String subtitle,
    required IconData icon,
    required Color color,
    required int capabilitiesCount,
  }) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          side: const BorderSide(color: AdminTheme.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AdminTheme.spacingMD),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.1),
                foregroundColor: color,
                radius: 20,
                child: Icon(icon, size: 22),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(roleTitle, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                    Text('$capabilitiesCount صلاحية متاحة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

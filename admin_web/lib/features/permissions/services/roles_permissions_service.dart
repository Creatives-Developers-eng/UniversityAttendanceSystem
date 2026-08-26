import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/role_permission_model.dart';

/// RolesPermissionsService: REST API Service for querying and documenting System Roles and RBAC Permission Matrix
class RolesPermissionsService {
  final WebApiClient _apiClient;

  final List<RolePermissionEntry> _mockMatrix = const [
    RolePermissionEntry(
      id: 'perm-01',
      category: PermissionCategory.academicStructure,
      name: 'إدارة الهيكل الأكاديمي للكلية',
      description: 'إنشاء وتعديل الأقسام والسنوات والفصول والمقررات والشعب الدراسية',
      endpointScope: '/api/v1/departments, /api/v1/courses, /api/v1/sections',
      adminAllowed: true,
      teacherAllowed: false,
      delegateAllowed: false,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-02',
      category: PermissionCategory.usersAndSecurity,
      name: 'توليد رموز التفعيل وتوثيق الأجهزة',
      description: 'توليد وتصدير حزم رموز التفعيل وإعادة ضبط التوقيع الرقمي للأجهزة',
      endpointScope: '/api/v1/activation-codes, /api/v1/students/:id/reset-device',
      adminAllowed: true,
      teacherAllowed: false,
      delegateAllowed: false,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-03',
      category: PermissionCategory.usersAndSecurity,
      name: 'تعيين الأساتذة وتفويض المندوبين',
      description: 'ربط أعضاء هيئة التدريس والمندوبين بالشعب الدراسية وتفويض البث',
      endpointScope: '/api/v1/teacher-assignments, /api/v1/delegate-assignments',
      adminAllowed: true,
      teacherAllowed: false,
      delegateAllowed: false,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-04',
      category: PermissionCategory.attendanceSessions,
      name: 'فتح وبث جلسة التحضير (BLE & QR)',
      description: 'استضافة جلسة الحضور عبر شبكة محلية وبث النبضات وتوليد الـ QR',
      endpointScope: '/api/v1/sessions, Local Hotspot BLE Protocol',
      adminAllowed: false,
      teacherAllowed: true,
      delegateAllowed: true,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-05',
      category: PermissionCategory.attendanceSessions,
      name: 'تقديم ومراجعة طلبات التحضير اليدوي',
      description: 'رفع مبررات استثناء الحضور من الأستاذ واعتمادها مركزياً من العمادة',
      endpointScope: '/api/v1/attendance/manual-approvals',
      adminAllowed: true,
      teacherAllowed: true,
      delegateAllowed: false,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-06',
      category: PermissionCategory.attendanceSessions,
      name: 'المراقبة الحية وتعديل السجلات والإنهاء القسري',
      description: 'متابعة عدادات الحضور اللحظية، وتعديل حالات السجلات، والإنهاء الفوري',
      endpointScope: '/api/v1/sessions/monitor, /api/v1/attendance/records',
      adminAllowed: true,
      teacherAllowed: false,
      delegateAllowed: false,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-07',
      category: PermissionCategory.reportsAndAudit,
      name: 'استخراج تقارير وكشوف الحرمان الرسمية',
      description: 'توليد وتصدير كشوف الحرمان والغياب وتقارير الشعب بصيغ PDF و Excel',
      endpointScope: '/api/v1/reports',
      adminAllowed: true,
      teacherAllowed: true,
      delegateAllowed: false,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-08',
      category: PermissionCategory.reportsAndAudit,
      name: 'سجلات التدقيق الأمني ومراقبة العمليات',
      description: 'استعراض سجل الأحداث الحساسة، التعديلات الإدارية، وتسجيلات الدخول',
      endpointScope: '/api/v1/audit/logs',
      adminAllowed: true,
      teacherAllowed: false,
      delegateAllowed: false,
      studentAllowed: false,
    ),
    RolePermissionEntry(
      id: 'perm-09',
      category: PermissionCategory.mobileOperations,
      name: 'تسجيل الحضور الذاتي ومسح الـ QR',
      description: 'تأكيد الحضور عبر الهاتف الموثق بالبصمة الحيوية وبلوتوث BLE',
      endpointScope: '/api/v1/attendance/verify, Mobile BleScanner',
      adminAllowed: false,
      teacherAllowed: false,
      delegateAllowed: true,
      studentAllowed: true,
    ),
    RolePermissionEntry(
      id: 'perm-10',
      category: PermissionCategory.mobileOperations,
      name: 'البطاقة الجامعية الرقمية وسجل الحضور الشخصي',
      description: 'استعراض البطاقة الجامعية، الجدول الدراسي، وإحصائيات الحضور الشخصية',
      endpointScope: '/api/v1/students/me/profile, /api/v1/students/me/attendance',
      adminAllowed: false,
      teacherAllowed: false,
      delegateAllowed: true,
      studentAllowed: true,
    ),
  ];

  RolesPermissionsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves permission matrix entries with search and filter support
  Future<List<RolePermissionEntry>> getPermissionsMatrix({
    String? searchQuery,
    PermissionCategory? category,
    String? roleFilter,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (category != null) queryParams['category'] = category.name;
      if (roleFilter != null && roleFilter.isNotEmpty) queryParams['role'] = roleFilter;

      final response = await _apiClient.get(
        ApiEndpoints.rolesPermissions,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => RolePermissionEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => RolePermissionEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<RolePermissionEntry>.from(_mockMatrix);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.description.toLowerCase().contains(q) ||
              p.endpointScope.toLowerCase().contains(q))
          .toList();
    }
    if (category != null) {
      list = list.where((p) => p.category == category).toList();
    }
    if (roleFilter != null && roleFilter.isNotEmpty) {
      list = list.where((p) => p.isAllowedForRole(roleFilter)).toList();
    }
    return list;
  }

  /// Exports RBAC Matrix to CSV
  String exportMatrixCsv(List<RolePermissionEntry> entries) {
    final buffer = StringBuffer();
    buffer.writeln('Category,Capability / Operation,Description,API Endpoints Scope,ADMIN,TEACHER,DELEGATE,STUDENT');
    for (final p in entries) {
      buffer.writeln(
        '"${p.category.titleArabic}","${p.name}","${p.description}","${p.endpointScope}",${p.adminAllowed ? 'YES' : 'NO'},${p.teacherAllowed ? 'YES' : 'NO'},${p.delegateAllowed ? 'YES' : 'NO'},${p.studentAllowed ? 'YES' : 'NO'}',
      );
    }
    return buffer.toString();
  }
}

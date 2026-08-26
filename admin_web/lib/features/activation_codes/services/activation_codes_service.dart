import 'dart:math';
import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/activation_code_model.dart';

/// ActivationCodesService: REST API Service for Generating and Managing Device Binding Codes
class ActivationCodesService {
  final WebApiClient _apiClient;
  final List<ActivationCodeModel> _mockCodes = [
    ActivationCodeModel(
      id: 'act-1',
      code: 'ACT-9821-4401',
      targetRole: 'DELEGATE',
      targetUserId: 'std-1',
      targetUserName: 'أحمد محمد العولقي',
      targetUserNumber: '44101001',
      departmentName: 'علوم الحاسوب',
      status: CodeStatus.used,
      boundDeviceId: 'SM-A546E-9921',
      boundDeviceModel: 'Samsung Galaxy A54',
      expiresAt: DateTime.now().add(const Duration(days: 5)),
      usedAt: DateTime.now().subtract(const Duration(days: 1)),
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ActivationCodeModel(
      id: 'act-2',
      code: 'ACT-3141-5926',
      targetRole: 'STUDENT',
      targetUserId: 'std-2',
      targetUserName: 'سارة خالد المنصوري',
      targetUserNumber: '44101002',
      departmentName: 'علوم الحاسوب',
      status: CodeStatus.active,
      boundDeviceId: null,
      boundDeviceModel: null,
      expiresAt: DateTime.now().add(const Duration(days: 6)),
      usedAt: null,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    ActivationCodeModel(
      id: 'act-3',
      code: 'ACT-7712-9034',
      targetRole: 'TEACHER',
      targetUserId: 'tch-1',
      targetUserName: 'أ.د. عبد الرحمن الحمادي',
      targetUserNumber: 'EMP-1001',
      departmentName: 'علوم الحاسوب',
      status: CodeStatus.used,
      boundDeviceId: 'iPad13,1-4402',
      boundDeviceModel: 'Apple iPad Air (5th Gen)',
      expiresAt: DateTime.now().add(const Duration(days: 20)),
      usedAt: DateTime.now().subtract(const Duration(days: 2)),
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    ActivationCodeModel(
      id: 'act-4',
      code: 'ACT-1100-2200',
      targetRole: 'STUDENT',
      targetUserId: 'std-3',
      targetUserName: 'عمر ياسين الحكيمي',
      targetUserNumber: '44101003',
      departmentName: 'نظم المعلومات',
      status: CodeStatus.expired,
      boundDeviceId: null,
      boundDeviceModel: null,
      expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      usedAt: null,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
    ActivationCodeModel(
      id: 'act-5',
      code: 'ACT-5544-3322',
      targetRole: 'STUDENT',
      targetUserId: 'std-4',
      targetUserName: 'بلال منير القدسي',
      targetUserNumber: '44101004',
      departmentName: 'هندسة البرمجيات',
      status: CodeStatus.revoked,
      boundDeviceId: null,
      boundDeviceModel: null,
      expiresAt: DateTime.now().add(const Duration(days: 3)),
      usedAt: null,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  ActivationCodesService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of activation codes with search and filter options
  Future<List<ActivationCodeModel>> getActivationCodes({
    String? searchQuery,
    String? roleFilter,
    String? statusFilter,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (roleFilter != null && roleFilter.isNotEmpty) queryParams['target_role'] = roleFilter;
      if (statusFilter != null && statusFilter.isNotEmpty) queryParams['status'] = statusFilter;

      final response = await _apiClient.get(
        ApiEndpoints.activationCodes,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => ActivationCodeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => ActivationCodeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<ActivationCodeModel>.from(_mockCodes);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((c) =>
              c.code.toLowerCase().contains(q) ||
              c.targetUserName.toLowerCase().contains(q) ||
              c.targetUserNumber.toLowerCase().contains(q))
          .toList();
    }
    if (roleFilter != null && roleFilter.isNotEmpty) {
      list = list.where((c) => c.targetRole == roleFilter).toList();
    }
    if (statusFilter != null && statusFilter.isNotEmpty) {
      list = list.where((c) => c.status.name.toUpperCase() == statusFilter.toUpperCase()).toList();
    }
    return list;
  }

  /// Generates a single activation code for a specific user
  Future<ActivationCodeModel> generateSingleCode({
    required String targetRole,
    required String userId,
    required String userName,
    required String userNumber,
    String departmentName = 'علوم الحاسوب',
    int expiryDays = 7,
  }) async {
    final payload = {
      'target_role': targetRole,
      'target_user_id': userId,
      'target_user_name': userName,
      'target_user_number': userNumber,
      'department_name': departmentName,
      'expiry_days': expiryDays,
    };

    try {
      final response = await _apiClient.post(
        ApiEndpoints.activationCodes,
        data: payload,
      );
      if (response is Map<String, dynamic>) {
        final code = ActivationCodeModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockCodes.insert(0, code);
        return code;
      }
    } catch (_) {
      // Fallback
    }

    final randomDigits = 1000 + Random().nextInt(9000);
    final randomDigits2 = 1000 + Random().nextInt(9000);
    final code = ActivationCodeModel(
      id: 'act-${DateTime.now().millisecondsSinceEpoch}',
      code: 'ACT-$randomDigits-$randomDigits2',
      targetRole: targetRole,
      targetUserId: userId,
      targetUserName: userName,
      targetUserNumber: userNumber,
      departmentName: departmentName,
      status: CodeStatus.active,
      expiresAt: DateTime.now().add(Duration(days: expiryDays)),
      createdAt: DateTime.now(),
    );
    _mockCodes.insert(0, code);
    return code;
  }

  /// Generates a batch of activation codes
  Future<List<ActivationCodeModel>> generateBatchCodes({
    required String targetRole,
    required int count,
    int expiryDays = 7,
    String departmentName = 'علوم الحاسوب',
  }) async {
    final payload = {
      'target_role': targetRole,
      'count': count,
      'expiry_days': expiryDays,
      'department_name': departmentName,
    };

    try {
      final response = await _apiClient.post(
        '${ApiEndpoints.activationCodes}/batch',
        data: payload,
      );
      if (response is List) {
        final list = response
            .map((e) => ActivationCodeModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _mockCodes.insertAll(0, list);
        return list;
      }
    } catch (_) {
      // Fallback
    }

    final generated = <ActivationCodeModel>[];
    for (int i = 1; i <= count; i++) {
      final d1 = 1000 + Random().nextInt(9000);
      final d2 = 1000 + Random().nextInt(9000);
      final c = ActivationCodeModel(
        id: 'act-${DateTime.now().millisecondsSinceEpoch}-$i',
        code: 'ACT-$d1-$d2',
        targetRole: targetRole,
        targetUserName: 'مستخدم غير مقيد #$i',
        targetUserNumber: 'TMP-${1000 + i}',
        departmentName: departmentName,
        status: CodeStatus.active,
        expiresAt: DateTime.now().add(Duration(days: expiryDays)),
        createdAt: DateTime.now(),
      );
      generated.add(c);
    }
    _mockCodes.insertAll(0, generated);
    return generated;
  }

  /// Revokes an active or expired code
  Future<bool> revokeCode(String id) async {
    try {
      await _apiClient.post('${ApiEndpoints.activationCodes}/$id/revoke');
    } catch (_) {
      // Fallback
    }

    final index = _mockCodes.indexWhere((c) => c.id == id);
    if (index != -1) {
      _mockCodes[index] = _mockCodes[index].copyWith(status: CodeStatus.revoked);
      return true;
    }
    return false;
  }

  /// Exports activation codes to CSV string
  String exportToCsv(List<ActivationCodeModel> codes) {
    final buffer = StringBuffer();
    buffer.writeln('Code,Role,User Name,User Number,Department,Status,Expires At,Bound Device');
    for (final c in codes) {
      buffer.writeln('${c.code},${c.targetRoleArabic},${c.targetUserName},${c.targetUserNumber},${c.departmentName},${c.statusArabic},${c.expiresAt.toIso8601String()},${c.boundDeviceModel ?? "None"}');
    }
    return buffer.toString();
  }
}

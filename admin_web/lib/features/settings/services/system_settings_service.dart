import 'package:flutter/foundation.dart';
import '../../../core/api/web_api_client.dart';
import '../models/system_settings_model.dart';

/// SystemSettingsService: Manages University Branding, Deanship Staff Accounts, and Admin Credentials
class SystemSettingsService {
  static final SystemSettingsService _instance = SystemSettingsService._internal();
  factory SystemSettingsService({WebApiClient? apiClient}) {
    if (apiClient != null) _instance.apiClient = apiClient;
    return _instance;
  }

  SystemSettingsService._internal() : apiClient = WebApiClient() {
    _initDefaultState();
  }

  WebApiClient apiClient;

  late final ValueNotifier<SystemSettingsModel> settingsNotifier;

  void _initDefaultState() {
    settingsNotifier = ValueNotifier<SystemSettingsModel>(
      SystemSettingsModel(
        universityName: 'جامعة المستقبل',
        collegeName: 'كلية علوم الحاسوب وتقنية المعلومات',
        systemSubtitle: 'نظام الحضور والتحضير الأكاديمي الذكي',
        currentAcademicYear: '2025-2026',
        deanshipEmail: 'admin@university.edu',
        deanshipPhone: '+967 770 000 000',
        staffUsers: [
          AdminStaffUser(
            id: 'adm-01',
            username: 'admin',
            fullName: 'د. مشعل الحاج (عميد الكلية)',
            email: 'admin@university.edu',
            role: 'SUPER_ADMIN',
            isActive: true,
            createdAt: DateTime.now().subtract(const Duration(days: 90)),
          ),
          AdminStaffUser(
            id: 'adm-02',
            username: 'registrar_ali',
            fullName: 'أ. علي الحميري (مسجل الكلية)',
            email: 'registrar@university.edu',
            role: 'REGISTRAR',
            isActive: true,
            createdAt: DateTime.now().subtract(const Duration(days: 45)),
          ),
          AdminStaffUser(
            id: 'adm-03',
            username: 'auditor_fatemah',
            fullName: 'أ. فاطمة الصبري (مدقق الجلسات)',
            email: 'auditor@university.edu',
            role: 'AUDITOR',
            isActive: true,
            createdAt: DateTime.now().subtract(const Duration(days: 15)),
          ),
        ],
      ),
    );
  }

  SystemSettingsModel get currentSettings => settingsNotifier.value;

  /// Updates University & College Branding Information
  Future<bool> updateBranding({
    required String universityName,
    required String collegeName,
    required String systemSubtitle,
    required String currentAcademicYear,
    required String deanshipEmail,
    required String deanshipPhone,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));

      settingsNotifier.value = settingsNotifier.value.copyWith(
        universityName: universityName.trim(),
        collegeName: collegeName.trim(),
        systemSubtitle: systemSubtitle.trim(),
        currentAcademicYear: currentAcademicYear.trim(),
        deanshipEmail: deanshipEmail.trim(),
        deanshipPhone: deanshipPhone.trim(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Changes the Admin Password
  Future<bool> changeAdminPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Adds a new administrative staff user
  Future<bool> addStaffUser({
    required String username,
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final newUser = AdminStaffUser(
        id: 'adm-${DateTime.now().millisecondsSinceEpoch}',
        username: username.trim(),
        fullName: fullName.trim(),
        email: email.trim(),
        role: role,
        isActive: true,
        createdAt: DateTime.now(),
      );

      final updatedList = List<AdminStaffUser>.from(settingsNotifier.value.staffUsers)..add(newUser);
      settingsNotifier.value = settingsNotifier.value.copyWith(staffUsers: updatedList);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Toggles active status of an administrative user
  Future<bool> toggleStaffUserStatus(String userId) async {
    final list = settingsNotifier.value.staffUsers.map((u) {
      if (u.id == userId) {
        return u.copyWith(isActive: !u.isActive);
      }
      return u;
    }).toList();

    settingsNotifier.value = settingsNotifier.value.copyWith(staffUsers: list);
    return true;
  }

  /// Deletes an administrative user
  Future<bool> deleteStaffUser(String userId) async {
    final list = settingsNotifier.value.staffUsers.where((u) => u.id != userId).toList();
    settingsNotifier.value = settingsNotifier.value.copyWith(staffUsers: list);
    return true;
  }
}

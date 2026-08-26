import '../templates/biometric_template.dart';
import 'template_repository.dart';

/// Secure in-memory and local repository implementing ITemplateRepository
class SecureTemplateStore implements ITemplateRepository {
  static final SecureTemplateStore _instance = SecureTemplateStore._internal();
  factory SecureTemplateStore() => _instance;
  SecureTemplateStore._internal();

  /// Map of studentId -> BiometricTemplate
  final Map<String, BiometricTemplate> _store = {};

  /// Map of templateId -> studentId
  final Map<String, String> _idIndex = {};

  @override
  Future<void> saveTemplate(BiometricTemplate template) async {
    if (!template.hasValidHashFormat) {
      throw ArgumentError('Template cryptographic hash is invalid');
    }

    _store[template.studentId] = template;
    _idIndex[template.templateId] = template.studentId;
  }

  @override
  Future<BiometricTemplate?> getTemplateByStudentId(String studentId) async {
    return _store[studentId];
  }

  @override
  Future<BiometricTemplate?> getTemplateById(String templateId) async {
    final studentId = _idIndex[templateId];
    if (studentId == null) return null;
    return _store[studentId];
  }

  @override
  Future<bool> hasEnrolledTemplate(String studentId) async {
    return _store.containsKey(studentId);
  }

  @override
  Future<bool> deleteTemplate(String studentId) async {
    final template = _store.remove(studentId);
    if (template != null) {
      _idIndex.remove(template.templateId);
      return true;
    }
    return false;
  }

  @override
  Future<List<BiometricTemplate>> getAllTemplates() async {
    return List.unmodifiable(_store.values);
  }

  @override
  Future<int> count() async {
    return _store.length;
  }

  @override
  Future<void> clear() async {
    _store.clear;
    _idIndex.clear();
  }
}

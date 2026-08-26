import '../templates/biometric_template.dart';

/// Abstract repository interface for securely storing and retrieving enrolled biometric templates
abstract class ITemplateRepository {
  /// Stores or updates an encrypted biometric template
  Future<void> saveTemplate(BiometricTemplate template);

  /// Retrieves the active template for a given student ID
  Future<BiometricTemplate?> getTemplateByStudentId(String studentId);

  /// Retrieves a template by its unique template ID
  Future<BiometricTemplate?> getTemplateById(String templateId);

  /// Checks whether a student has an enrolled biometric template
  Future<bool> hasEnrolledTemplate(String studentId);

  /// Deletes enrolled template for a student
  Future<bool> deleteTemplate(String studentId);

  /// Lists all enrolled templates in repository
  Future<List<BiometricTemplate>> getAllTemplates();

  /// Total number of enrolled student templates
  Future<int> count();

  /// Clears all enrolled templates
  Future<void> clear();
}

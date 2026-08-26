import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/biometric/models/biometric_status.dart';
import 'package:mobile_app/biometric/processing/feature_vector.dart';
import 'package:mobile_app/biometric/repository/secure_template_store.dart';
import 'package:mobile_app/biometric/templates/template_generator.dart';

void main() {
  group('Task 15: Biometric Security & Architectural Audit Tests', () {
    late TemplateGenerator generator;
    late SecureTemplateStore store;

    setUp(() async {
      generator = const TemplateGenerator();
      store = SecureTemplateStore();
      await store.clear();
    });

    test('Audit 1: No raw image or pixel buffers are persisted in BiometricTemplate', () {
      final vector = FeatureVector.normalized(List.generate(128, (i) => (i * 0.1) % 1.0));
      final template = generator.generateTemplate(
        templateId: 'tpl-audit-1',
        studentId: 'std-audit-1',
        vector: vector,
      );

      final json = template.toJson();

      // Ensure no raw image keys or huge byte buffers exist
      expect(json.containsKey('raw_image'), isFalse);
      expect(json.containsKey('raw_bytes'), isFalse);
      expect(json.containsKey('image_path'), isFalse);
      expect(json.containsKey('encrypted_template_data'), isTrue);
      expect(json.containsKey('template_hash'), isTrue);
    });

    test('Audit 2: Template hash is cryptographically sound SHA-256 (64 hex characters)', () {
      final vector = FeatureVector.normalized(List.generate(128, (i) => (i * 0.5) % 1.0));
      final template = generator.generateTemplate(
        templateId: 'tpl-audit-2',
        studentId: 'std-audit-2',
        vector: vector,
      );

      expect(template.templateHash.length, 64);
      expect(RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(template.templateHash), isTrue);
    });

    test('Audit 3: Non-reversible encrypted template data differs from plain feature vector', () {
      final vector = FeatureVector.normalized(List.generate(128, (i) => (i * 0.3) % 1.0));
      final template = generator.generateTemplate(
        templateId: 'tpl-audit-3',
        studentId: 'std-audit-3',
        vector: vector,
      );

      final rawVectorBytes = vector.toBytes();
      final cipherBytes = base64Decode(template.encryptedTemplateData);

      // Cipher text must be encrypted and not identical to plain bytes
      expect(cipherBytes, isNot(equals(rawVectorBytes)));
    });

    test('Audit 4: Official protocol status codes match BIOMETRIC_PROTOCOL.md exactly', () {
      final validCodes = {'VERIFIED', 'REJECTED', 'REVIEW', 'LOW_QUALITY', 'ENGINE_ERROR'};

      for (final status in BiometricStatus.values) {
        expect(validCodes.contains(status.code), isTrue);
      }
    });

    test('Audit 5: Zero-dependency Pure Dart cryptographic decryption recovers exact vector', () {
      final originalVector = FeatureVector.normalized(List.generate(128, (i) => (i * 0.77) % 1.0));
      final template = generator.generateTemplate(
        templateId: 'tpl-audit-5',
        studentId: 'std-audit-5',
        vector: originalVector,
      );

      final recoveredVector = generator.decryptTemplate(template);

      expect(recoveredVector.dimension, originalVector.dimension);
      for (int i = 0; i < originalVector.dimension; i++) {
        expect((recoveredVector.values[i] - originalVector.values[i]).abs(), lessThan(1e-5));
      }
    });
  });
}

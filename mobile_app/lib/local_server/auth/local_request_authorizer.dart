import '../../qr_session/generator/qr_crypto.dart';
import '../models/local_attendance_request.dart';

/// Result of local authorization check
class AuthResult {
  final bool isAuthorized;
  final String? errorCode;
  final String? errorMessage;

  const AuthResult.authorized()
      : isAuthorized = true,
        errorCode = null,
        errorMessage = null;

  const AuthResult.unauthorized({
    required this.errorCode,
    required this.errorMessage,
  }) : isAuthorized = false;

  @override
  String toString() => isAuthorized
      ? 'AuthResult.authorized()'
      : 'AuthResult.unauthorized($errorCode: $errorMessage)';
}

/// Authorizes and validates incoming local attendance requests on the Delegate server
class LocalRequestAuthorizer {
  final String? expectedSessionToken;
  final Set<String>? enrolledStudentIds;
  final Map<String, String>? studentDeviceBindings; // studentId -> deviceIdentifier
  final String serverSecretKey;

  LocalRequestAuthorizer({
    this.expectedSessionToken,
    this.enrolledStudentIds,
    this.studentDeviceBindings,
    String? serverSecretKey,
  }) : serverSecretKey = serverSecretKey ?? 'uas-local-server-secret-key';

  /// Authorizes an incoming attendance request
  AuthResult authorizeRequest({
    required LocalAttendanceRequest request,
    String? requestSessionToken,
  }) {
    // 1. Verify Session Token if expected
    if (expectedSessionToken != null && expectedSessionToken != requestSessionToken) {
      return const AuthResult.unauthorized(
        errorCode: 'UNAUTHORIZED_SESSION_TOKEN',
        errorMessage: 'Missing or invalid session authentication token',
      );
    }

    // 2. Check Student Enrollment in Section Roster (if provided)
    if (enrolledStudentIds != null && !enrolledStudentIds!.contains(request.studentId)) {
      return AuthResult.unauthorized(
        errorCode: 'STUDENT_NOT_ENROLLED',
        errorMessage: 'Student ${request.studentId} is not enrolled in this section roster',
      );
    }

    // 3. Verify Hardware Device Binding
    if (studentDeviceBindings != null && studentDeviceBindings!.containsKey(request.studentId)) {
      final registeredDevice = studentDeviceBindings![request.studentId];
      if (registeredDevice != request.deviceIdentifier) {
        return const AuthResult.unauthorized(
          errorCode: 'DEVICE_MISMATCH',
          errorMessage: 'Request submitted from an unregistered device for this student',
        );
      }
    }

    // 4. Verify Biometric Payload if Biometric method used
    if (request.attendanceMethod == 'Biometric') {
      if (request.biometricHash == null || request.biometricHash!.trim().isEmpty) {
        return const AuthResult.unauthorized(
          errorCode: 'MISSING_BIOMETRIC_DATA',
          errorMessage: 'Biometric hash is required when method is Biometric',
        );
      }
    }

    return const AuthResult.authorized();
  }

  /// Generates the official cryptographic confirmation signature returned to the student
  String generateConfirmationSignature({
    required String requestId,
    required String studentId,
    required int timestamp,
  }) {
    final message = '$requestId|$studentId|$timestamp';
    return QrCrypto.computeHmacSha256(serverSecretKey, message);
  }

  /// Verifies a confirmation signature
  bool verifyConfirmationSignature({
    required String requestId,
    required String studentId,
    required int timestamp,
    required String signature,
  }) {
    final message = '$requestId|$studentId|$timestamp';
    return QrCrypto.verifyHmacSha256(serverSecretKey, message, signature);
  }
}

import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../client/local_attendance_request.dart';
import 'auth_result.dart';

class LocalRequestAuthorizer {
  final String secretKey;
  
  /// Callback to get the registered device identifier for a given student ID.
  /// If the student is not registered or device is unknown, it should return null.
  final Future<String?> Function(String studentId) getRegisteredDevice;

  LocalRequestAuthorizer({
    required this.secretKey,
    required this.getRegisteredDevice,
  });

  /// Authorizes the request by checking the device ID and the HMAC signature.
  Future<AuthResult> authorize(LocalAttendanceRequest request, String providedSignature) async {
    // 1. Verify Device ID
    final registeredDeviceId = await getRegisteredDevice(request.studentId);
    if (registeredDeviceId == null || registeredDeviceId != request.deviceIdentifier) {
      return const AuthResult(
        AuthStatus.unauthorizedDevice, 
        'Device identifier does not match the registered device for this student.',
      );
    }

    // 2. Verify Cryptographic Signature
    final expectedSignature = _generateSignature(request);
    if (providedSignature != expectedSignature) {
      return const AuthResult(
        AuthStatus.unauthorizedSignature,
        'Invalid request signature.',
      );
    }

    return const AuthResult(AuthStatus.authorized);
  }

  /// Generates the HMAC-SHA256 signature for the given request payload.
  String _generateSignature(LocalAttendanceRequest request) {
    // Deterministic payload structure: requestId:sessionId:studentId:deviceIdentifier:nonce:timestamp
    final payload = '${request.requestId}:${request.sessionId}:${request.studentId}:${request.deviceIdentifier}:${request.nonce}:${request.timestamp}';
    
    final hmac = Hmac(sha256, utf8.encode(secretKey));
    final digest = hmac.convert(utf8.encode(payload));
    
    return digest.toString();
  }
}

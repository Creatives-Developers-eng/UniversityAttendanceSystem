import 'dart:async';
import '../../core/storage/app_storage.dart';
import '../../local_server/client/student_local_http_client.dart';
import '../../local_server/models/local_attendance_request.dart';
import '../../qr_session/scanner/qr_payload_validator.dart';
import 'student_service.dart';

/// Result returned from local student attendance verification
class StudentCheckInResult {
  final bool isSuccess;
  final String message;
  final String? confirmationSignature;
  final String? errorCode;
  final LocalAttendanceResponse? rawResponse;

  const StudentCheckInResult.success({
    required this.message,
    required this.confirmationSignature,
    this.rawResponse,
  })  : isSuccess = true,
        errorCode = null;

  const StudentCheckInResult.failure({
    required this.message,
    required this.errorCode,
    this.rawResponse,
  })  : isSuccess = false,
        confirmationSignature = null;
}

/// Master Coordinator bridging Awab's Student Mobile App with Mohammed Al-Aydarous's Local Client
class StudentLocalSessionCoordinator {
  static final StudentLocalSessionCoordinator _instance =
      StudentLocalSessionCoordinator._internal();
  factory StudentLocalSessionCoordinator() => _instance;
  StudentLocalSessionCoordinator._internal();

  final StudentService _studentService = StudentService();
  final AppStorage _storage = AppStorage();
  final QrPayloadValidator _qrValidator = const QrPayloadValidator();
  final StudentLocalHttpClient _httpClient = StudentLocalHttpClient();

  /// Scans, cryptographically validates dynamic QR payload and submits local attendance
  Future<StudentCheckInResult> submitAttendanceFromScannedQr({
    required String rawQrString,
    String? sessionSecretKey,
    String attendanceMethod = 'QR',
    String? biometricHash,
  }) async {
    // 1. Decode & Validate Scanned Dynamic QR Payload
    final validation = _qrValidator.validateRawQr(
      rawQrString,
      secretKey: sessionSecretKey,
    );

    if (!validation.isValid || validation.payload == null) {
      return StudentCheckInResult.failure(
        message: validation.errorMessage ?? 'رمز الاستجابة السريعة غير صالح أو منتهي الصلاحية',
        errorCode: validation.errorCode ?? 'INVALID_QR',
      );
    }

    final payload = validation.payload!;

    // 2. Load Student Identity & Hardware Device Binding
    final profile = await _studentService.getStudentProfile();
    final deviceId = await _storage.getDeviceIdentifier() ?? profile.deviceIdentifier;

    // 3. Construct Standard Local Attendance Request
    final requestId = 'req-${DateTime.now().millisecondsSinceEpoch}-${profile.studentId}';
    final request = LocalAttendanceRequest(
      requestId: requestId,
      sessionId: payload.sessionId,
      studentId: profile.studentId,
      deviceIdentifier: deviceId,
      nonce: payload.nonce,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      attendanceMethod: attendanceMethod,
      biometricHash: biometricHash,
    );

    // 4. Submit to Embedded Local Server
    final serverBaseUrl = '${payload.serverIp}:${payload.port}';
    final response = await _httpClient.submitAttendance(
      baseUrl: serverBaseUrl,
      request: request,
    );

    // 5. Evaluate Result
    if (response.isSuccess) {
      return StudentCheckInResult.success(
        message: 'تم تسجيل وتأكيد الحضور بنجاح!',
        confirmationSignature: response.confirmationSignature,
        rawResponse: response,
      );
    } else {
      return StudentCheckInResult.failure(
        message: response.message ?? 'فشل تسجيل الحضور: ${response.errorCode}',
        errorCode: response.errorCode ?? 'ATTENDANCE_REJECTED',
        rawResponse: response,
      );
    }
  }
}

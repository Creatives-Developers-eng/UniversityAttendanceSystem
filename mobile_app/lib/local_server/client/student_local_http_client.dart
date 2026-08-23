import 'package:dio/dio.dart';
import 'local_attendance_request.dart';

class LocalAttendanceResult {
  final bool isSuccess;
  final String? errorCode; // e.g., REJECTED, DUPLICATE_ATTENDANCE, STALE_TIMESTAMP, INVALID_NONCE
  final String? message;

  LocalAttendanceResult({required this.isSuccess, this.errorCode, this.message});
}

class StudentLocalHttpClient {
  final Dio _dio;

  StudentLocalHttpClient({Dio? dio}) 
      : _dio = dio ?? Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 3),
            receiveTimeout: const Duration(seconds: 3),
            sendTimeout: const Duration(seconds: 3),
          ),
        );

  /// Submits the attendance request to the local server running on the delegate's phone.
  Future<LocalAttendanceResult> submitAttendance({
    required String host,
    required int port,
    required String sessionToken,
    required LocalAttendanceRequest request,
  }) async {
    final url = 'http://$host:$port/local/v1/attendance';

    try {
      final response = await _dio.post(
        url,
        data: request.toMap(),
        options: Options(
          headers: {
            'X-Session-Token': sessionToken,
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return LocalAttendanceResult(isSuccess: true);
      }
      
      // Handle unexpected success statuses
      return LocalAttendanceResult(isSuccess: false, message: 'Unexpected status code: ${response.statusCode}');
      
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.receiveTimeout || 
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        return LocalAttendanceResult(
          isSuccess: false,
          errorCode: 'CONNECTION_FAILED',
          message: 'Unable to reach the local server. Are you on the same Wi-Fi?',
        );
      }
      
      if (e.response != null) {
        // e.g. 400 or 409 from server rejection
        final data = e.response?.data;
        if (data is Map<String, dynamic> && data.containsKey('error_code')) {
          return LocalAttendanceResult(
            isSuccess: false,
            errorCode: data['error_code'].toString(),
            message: 'Server rejected the request.',
          );
        }
      }

      return LocalAttendanceResult(
        isSuccess: false,
        errorCode: 'UNKNOWN_ERROR',
        message: e.message,
      );
    } catch (e) {
      return LocalAttendanceResult(
        isSuccess: false,
        errorCode: 'INTERNAL_ERROR',
        message: e.toString(),
      );
    }
  }
}

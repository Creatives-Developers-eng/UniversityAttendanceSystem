import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_server/client/local_attendance_request.dart';
import '../../../lib/local_server/client/student_local_http_client.dart';

class _MockAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) handler;

  _MockAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('StudentLocalHttpClient Tests', () {
    late StudentLocalHttpClient client;
    late Dio dio;

    setUp(() {
      dio = Dio();
      client = StudentLocalHttpClient(dio: dio);
    });

    test('submitAttendance returns success on HTTP 200', () async {
      dio.httpClientAdapter = _MockAdapter(
        (options, requestStream, cancelFuture) async {
          expect(options.headers['X-Session-Token'], 'secret123');
          expect(options.path, 'http://192.168.1.10:8080/local/v1/attendance');
          
          return ResponseBody.fromString(
            '{"status":"SUCCESS"}',
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        },
      );

      final req = LocalAttendanceRequest(
        requestId: 'req-1',
        sessionId: 'ses-1',
        studentId: 'stu-1',
        deviceIdentifier: 'dev-1',
        nonce: 'nonce-abc',
        timestamp: 1000,
      );

      final result = await client.submitAttendance(
        host: '192.168.1.10',
        port: 8080,
        sessionToken: 'secret123',
        request: req,
      );

      expect(result.isSuccess, isTrue);
      expect(result.errorCode, isNull);
    });

    test('submitAttendance handles 400 rejection properly', () async {
      dio.httpClientAdapter = _MockAdapter(
        (options, requestStream, cancelFuture) async {
          return ResponseBody.fromString(
            '{"status":"REJECTED", "error_code":"INVALID_NONCE"}',
            400,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        },
      );

      final req = LocalAttendanceRequest(
        requestId: 'req-1',
        sessionId: 'ses-1',
        studentId: 'stu-1',
        deviceIdentifier: 'dev-1',
        nonce: 'old-nonce',
        timestamp: 1000,
      );

      final result = await client.submitAttendance(
        host: '192.168.1.10',
        port: 8080,
        sessionToken: 'secret123',
        request: req,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, 'INVALID_NONCE');
    });

    test('submitAttendance handles timeouts gracefully', () async {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(DioException(
            requestOptions: options,
            type: DioExceptionType.connectionTimeout,
          ));
        },
      ));

      final req = LocalAttendanceRequest(
        requestId: 'req-1',
        sessionId: 'ses-1',
        studentId: 'stu-1',
        deviceIdentifier: 'dev-1',
        nonce: 'nonce',
        timestamp: 1000,
      );

      final result = await client.submitAttendance(
        host: '10.0.0.1',
        port: 8080,
        sessionToken: 'token',
        request: req,
      );

      expect(result.isSuccess, isFalse);
      expect(result.errorCode, 'CONNECTION_FAILED');
    });
  });
}

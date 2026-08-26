import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/local_attendance_request.dart';

/// HTTP Client running on Student device to interact with the Delegate's Local Server
class StudentLocalHttpClient {
  final HttpClient _client;
  final Duration timeout;

  StudentLocalHttpClient({
    HttpClient? client,
    this.timeout = const Duration(seconds: 4),
  }) : _client = client ?? HttpClient() {
    _client.connectionTimeout = const Duration(seconds: 3);
  }

  /// Normalizes base URL to ensure proper http scheme without trailing slash
  String _normalizeUrl(String baseUrl) {
    String url = baseUrl.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    if (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  /// Verifies health of the delegate local server
  Future<bool> checkServerHealth(String baseUrl) async {
    try {
      final normalized = _normalizeUrl(baseUrl);
      final uri = Uri.parse('$normalized/local/v1/health');
      final request = await _client.getUrl(uri).timeout(timeout);
      final response = await request.close().timeout(timeout);

      if (response.statusCode == HttpStatus.ok) {
        final bodyString = await utf8.decoder.bind(response).join();
        final json = jsonDecode(bodyString);
        return json['status'] == 'ONLINE';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Fetches status info from delegate server
  Future<Map<String, dynamic>?> getServerStatus(String baseUrl) async {
    try {
      final normalized = _normalizeUrl(baseUrl);
      final uri = Uri.parse('$normalized/local/v1/status');
      final request = await _client.getUrl(uri).timeout(timeout);
      final response = await request.close().timeout(timeout);

      if (response.statusCode == HttpStatus.ok) {
        final bodyString = await utf8.decoder.bind(response).join();
        final json = jsonDecode(bodyString);
        if (json is Map<String, dynamic>) {
          return json;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Submits attendance record directly to the Delegate's Local Server
  Future<LocalAttendanceResponse> submitAttendance({
    required String baseUrl,
    required LocalAttendanceRequest request,
    String? sessionToken,
  }) async {
    try {
      final normalized = _normalizeUrl(baseUrl);
      final uri = Uri.parse('$normalized/local/v1/attendance');
      final httpRequest = await _client.postUrl(uri).timeout(timeout);

      httpRequest.headers.contentType = ContentType.json;
      httpRequest.headers.set('X-Request-ID', request.requestId);
      if (sessionToken != null) {
        httpRequest.headers.set('X-Session-Token', sessionToken);
      }

      final payloadJson = jsonEncode(request.toJson());
      httpRequest.write(payloadJson);

      final httpResponse = await httpRequest.close().timeout(timeout);
      final responseBody = await utf8.decoder.bind(httpResponse).join();

      try {
        final json = jsonDecode(responseBody) as Map<String, dynamic>;
        return LocalAttendanceResponse.fromJson(json);
      } catch (_) {
        return LocalAttendanceResponse(
          status: 'REJECTED',
          requestId: request.requestId,
          requestState: 'Rejected',
          timestamp: DateTime.now().millisecondsSinceEpoch,
          errorCode: 'INVALID_SERVER_RESPONSE',
          message: 'Server returned non-JSON response (HTTP ${httpResponse.statusCode})',
        );
      }
    } on TimeoutException {
      return LocalAttendanceResponse(
        status: 'REJECTED',
        requestId: request.requestId,
        requestState: 'Rejected',
        timestamp: DateTime.now().millisecondsSinceEpoch,
        errorCode: 'REQUEST_TIMEOUT',
        message: 'Connection to local server timed out',
      );
    } on SocketException catch (e) {
      return LocalAttendanceResponse(
        status: 'REJECTED',
        requestId: request.requestId,
        requestState: 'Rejected',
        timestamp: DateTime.now().millisecondsSinceEpoch,
        errorCode: 'SOCKET_ERROR',
        message: 'Could not connect to local server: ${e.message}',
      );
    } catch (e) {
      return LocalAttendanceResponse(
        status: 'REJECTED',
        requestId: request.requestId,
        requestState: 'Rejected',
        timestamp: DateTime.now().millisecondsSinceEpoch,
        errorCode: 'CLIENT_ERROR',
        message: e.toString(),
      );
    }
  }

  void close({bool force = false}) {
    _client.close(force: force);
  }
}

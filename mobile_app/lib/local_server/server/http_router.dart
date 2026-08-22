import 'dart:io';

/// Handles routing for incoming HTTP requests to the LocalServer.
class HttpRouter {
  /// Routes the incoming [request] to the appropriate handler.
  Future<void> handleRequest(HttpRequest request) async {
    final method = request.method;
    final path = request.uri.path;

    try {
      if (method == 'GET' && path == '/local/v1/health') {
        await _handleHealthCheck(request);
      } else if (method == 'POST' && path == '/local/v1/attendance') {
        await _handleAttendance(request);
      } else {
        await _handleNotFound(request);
      }
    } catch (e) {
      // In case of unhandled exceptions during processing
      await _handleInternalError(request);
    }
  }

  Future<void> _handleHealthCheck(HttpRequest request) async {
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.json
      ..write('{"status": "OK", "message": "Local server is running."}');
    await request.response.close();
  }

  Future<void> _handleAttendance(HttpRequest request) async {
    // Stub implementation for now. The actual Queue and processing 
    // will be integrated in subsequent tasks.
    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.json
      ..write('{"status": "RECEIVED", "message": "Attendance request received."}');
    await request.response.close();
  }

  Future<void> _handleNotFound(HttpRequest request) async {
    request.response
      ..statusCode = HttpStatus.notFound
      ..headers.contentType = ContentType.json
      ..write('{"status": "NOT_FOUND", "message": "Endpoint not found."}');
    await request.response.close();
  }

  Future<void> _handleInternalError(HttpRequest request) async {
    request.response
      ..statusCode = HttpStatus.internalServerError
      ..headers.contentType = ContentType.json
      ..write('{"status": "ERROR", "message": "Internal server error."}');
    await request.response.close();
  }
}

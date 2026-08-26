import 'dart:async';
import 'dart:convert';
import 'dart:io';

typedef RouteHandler = FutureOr<void> Function(HttpRequest request, Map<String, dynamic>? body);

/// Lightweight, zero-dependency HTTP Router designed for the embedded local attendance server
class HttpRouter {
  final Map<String, RouteHandler> _getRoutes = {};
  final Map<String, RouteHandler> _postRoutes = {};
  final Map<String, RouteHandler> _putRoutes = {};
  final Map<String, RouteHandler> _deleteRoutes = {};

  /// Maximum allowed payload size in bytes (1 MB to prevent memory exhaustion)
  static const int maxPayloadBytes = 1024 * 1024;

  void get(String path, RouteHandler handler) {
    _getRoutes[_normalizePath(path)] = handler;
  }

  void post(String path, RouteHandler handler) {
    _postRoutes[_normalizePath(path)] = handler;
  }

  void put(String path, RouteHandler handler) {
    _putRoutes[_normalizePath(path)] = handler;
  }

  void delete(String path, RouteHandler handler) {
    _deleteRoutes[_normalizePath(path)] = handler;
  }

  String _normalizePath(String path) {
    if (!path.startsWith('/')) path = '/$path';
    if (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return path;
  }

  /// Dispatches an incoming HttpRequest to the appropriate registered handler
  Future<void> handle(HttpRequest request) async {
    _applyCorsHeaders(request.response);

    // Handle CORS preflight OPTIONS request
    if (request.method == 'OPTIONS') {
      request.response.statusCode = HttpStatus.ok;
      await request.response.close();
      return;
    }

    final path = _normalizePath(request.uri.path);
    final method = request.method.toUpperCase();

    RouteHandler? handler;
    if (method == 'GET') {
      handler = _getRoutes[path];
    } else if (method == 'POST') {
      handler = _postRoutes[path];
    } else if (method == 'PUT') {
      handler = _putRoutes[path];
    } else if (method == 'DELETE') {
      handler = _deleteRoutes[path];
    }

    if (handler == null) {
      // Check if route exists under other methods (405 Method Not Allowed)
      if (_hasRouteOnOtherMethod(path)) {
        await sendJson(
          request,
          HttpStatus.methodNotAllowed,
          {
            'status': 'ERROR',
            'error_code': 'METHOD_NOT_ALLOWED',
            'message': 'HTTP method $method not allowed for path $path',
          },
        );
      } else {
        await sendJson(
          request,
          HttpStatus.notFound,
          {
            'status': 'ERROR',
            'error_code': 'NOT_FOUND',
            'message': 'Endpoint $path not found',
          },
        );
      }
      return;
    }

    // Parse Body if present
    Map<String, dynamic>? body;
    if (method == 'POST' || method == 'PUT') {
      try {
        body = await _parseJsonBody(request);
      } catch (e) {
        await sendJson(
          request,
          HttpStatus.badRequest,
          {
            'status': 'ERROR',
            'error_code': 'INVALID_JSON_BODY',
            'message': 'Failed to parse JSON body: ${e.toString()}',
          },
        );
        return;
      }
    }

    try {
      await handler(request, body);
    } catch (e) {
      try {
        await sendJson(
          request,
          HttpStatus.internalServerError,
          {
            'status': 'ERROR',
            'error_code': 'INTERNAL_SERVER_ERROR',
            'message': 'An internal error occurred while processing the request',
          },
        );
      } catch (_) {
        // Socket was already closed by client or handler
      }
    }
  }

  bool _hasRouteOnOtherMethod(String path) {
    return _getRoutes.containsKey(path) ||
        _postRoutes.containsKey(path) ||
        _putRoutes.containsKey(path) ||
        _deleteRoutes.containsKey(path);
  }

  Future<Map<String, dynamic>?> _parseJsonBody(HttpRequest request) async {
    final contentLength = request.contentLength;
    if (contentLength > maxPayloadBytes) {
      throw Exception('Payload exceeds maximum allowed size ($maxPayloadBytes bytes)');
    }

    final content = await utf8.decoder.bind(request).join();
    if (content.trim().isEmpty) return null;

    final decoded = jsonDecode(content);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return {'data': decoded};
  }

  static void _applyCorsHeaders(HttpResponse response) {
    response.headers.set('Access-Control-Allow-Origin', '*');
    response.headers.set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
    response.headers.set('Access-Control-Allow-Headers', 'Origin, Content-Type, Accept, Authorization, X-Session-Token, X-Request-ID');
  }

  /// Sends a structured JSON response with UTF-8 encoding
  static Future<void> sendJson(
    HttpRequest request,
    int statusCode,
    Map<String, dynamic> jsonPayload,
  ) async {
    final response = request.response;
    _applyCorsHeaders(response);
    response.headers.contentType = ContentType.json;
    response.statusCode = statusCode;
    response.write(jsonEncode(jsonPayload));
    await response.close();
  }
}

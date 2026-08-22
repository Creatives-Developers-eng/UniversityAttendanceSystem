import 'dart:io';
import 'dart:async';
import 'http_router.dart';

/// The embedded HTTP server running locally on the Delegate's device.
class LocalHttpServer {
  final HttpRouter _router;
  HttpServer? _server;
  StreamSubscription<HttpRequest>? _subscription;

  LocalHttpServer({HttpRouter? router}) : _router = router ?? HttpRouter();

  /// Starts the HTTP server bound to the given [address] and [port].
  Future<void> start({required dynamic address, required int port}) async {
    if (_server != null) {
      throw StateError('Server is already running.');
    }
    
    _server = await HttpServer.bind(address, port);
    
    _subscription = _server!.listen((HttpRequest request) {
      _router.handleRequest(request);
    });
  }

  /// Gracefully stops the HTTP server.
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    
    await _server?.close(force: true);
    _server = null;
  }
  
  /// Returns whether the server is currently running.
  bool get isRunning => _server != null;
  
  /// Returns the port the server is listening on, or null if not running.
  int? get port => _server?.port;
}

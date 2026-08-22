import 'dart:io';

/// Exception thrown when no ports are available for allocation within the allowed range.
class PortAllocationException implements Exception {
  final String message;
  const PortAllocationException(this.message);

  @override
  String toString() => 'PortAllocationException: $message';
}

/// Manages port allocation for the LocalServer.
class PortManager {
  /// Probes for a vacant port starting from [preferredPort] up to [maxFallback].
  /// By default, it will probe from 8080 to 8090.
  /// If a port is successfully bound, it is immediately unbound and the port number is returned.
  Future<int> allocatePort({
    dynamic address,
    int preferredPort = 8080,
    int maxFallback = 8090,
  }) async {
    final bindAddress = address ?? InternetAddress.anyIPv4;
    
    if (preferredPort > maxFallback) {
      throw const PortAllocationException('Preferred port cannot be greater than maximum fallback port.');
    }

    for (int port = preferredPort; port <= maxFallback; port++) {
      try {
        // Attempt to bind to the port. If successful, it's vacant.
        final serverSocket = await ServerSocket.bind(bindAddress, port);
        
        // Immediately close the socket since we just want to check availability
        // and avoid holding it so the actual HttpServer can bind to it later.
        await serverSocket.close();
        
        return port;
      } on SocketException {
        // Port is likely already in use. Continue to the next one.
        continue;
      } catch (e) {
        // Any other exception, we log and continue if possible.
        continue;
      }
    }

    // Exhausted all options
    throw PortAllocationException('Could not allocate a port in the range $preferredPort-$maxFallback.');
  }
}

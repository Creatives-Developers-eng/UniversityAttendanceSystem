import 'dart:async';
import 'dart:io';

/// Custom typed exception thrown when no valid port can be allocated
class PortAllocationException implements Exception {
  final String message;
  final int? requestedPort;
  final int? minPort;
  final int? maxPort;

  const PortAllocationException(
    this.message, {
    this.requestedPort,
    this.minPort,
    this.maxPort,
  });

  @override
  String toString() =>
      'PortAllocationException: $message (Requested: $requestedPort, Range: $minPort-$maxPort)';
}

typedef PortProbeFunction = Future<bool> Function(int port, String address);

/// Manages local network port allocation, probing for availability,
/// and fallback port resolution (8080 -> 8081..8090) according to LOCAL_SERVER_PROTOCOL.md
class PortManager {
  static const int defaultPort = 8080;
  static const int defaultMinPort = 8080;
  static const int defaultMaxPort = 8090;
  static const String defaultAddress = '0.0.0.0';

  static final PortManager _instance = PortManager._internal();
  factory PortManager() => _instance;

  final PortProbeFunction _probeFunction;

  PortManager._internal({PortProbeFunction? probeFunction})
      : _probeFunction = probeFunction ?? _defaultProbe;

  /// Factory constructor for testing with custom mock probe
  factory PortManager.custom({required PortProbeFunction probeFunction}) {
    return PortManager._internal(probeFunction: probeFunction);
  }

  /// Default probe using temporary ServerSocket binding
  static Future<bool> _defaultProbe(int port, String address) async {
    try {
      final socket = await ServerSocket.bind(
        address,
        port,
        shared: false,
      );
      await socket.close();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Checks if a specific port is currently open and available for binding
  Future<bool> isPortAvailable(
    int port, [
    String address = defaultAddress,
  ]) async {
    if (port < 1024 || port > 65535) {
      return false;
    }
    return _probeFunction(port, address);
  }

  /// Finds and returns the first available port in the academic session port range.
  /// Tries [preferredPort] (default: 8080) first, then scans sequentially from [minPort] to [maxPort].
  /// Throws [PortAllocationException] if all ports in range are occupied.
  Future<int> findAvailablePort({
    int preferredPort = defaultPort,
    int minPort = defaultMinPort,
    int maxPort = defaultMaxPort,
    String address = defaultAddress,
  }) async {
    // 1. Try preferred port first
    if (await isPortAvailable(preferredPort, address)) {
      return preferredPort;
    }

    // 2. Scan fallback range sequentially
    for (int port = minPort; port <= maxPort; port++) {
      if (port == preferredPort) continue; // Already tried
      if (await isPortAvailable(port, address)) {
        return port;
      }
    }

    // 3. No available port found in the designated range
    throw PortAllocationException(
      'No available ports found in the configured local server range',
      requestedPort: preferredPort,
      minPort: minPort,
      maxPort: maxPort,
    );
  }

  /// Scans and returns a list of all currently available ports within the given range
  Future<List<int>> scanAvailablePorts({
    int startPort = defaultMinPort,
    int endPort = defaultMaxPort,
    String address = defaultAddress,
  }) async {
    final List<int> available = [];
    for (int port = startPort; port <= endPort; port++) {
      if (await isPortAvailable(port, address)) {
        available.add(port);
      }
    }
    return available;
  }
}

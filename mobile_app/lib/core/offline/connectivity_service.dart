import 'dart:async';

/// Network Connectivity Status
enum NetworkStatus {
  online,
  offline,
}

/// Service monitoring network connectivity state and broadcasting changes
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  bool _isOnline = true;
  final StreamController<NetworkStatus> _controller = StreamController<NetworkStatus>.broadcast();

  /// Check current online/offline status
  bool get isOnline => _isOnline;

  /// Stream of network status transitions
  Stream<NetworkStatus> get onStatusChanged => _controller.stream;

  /// Update and broadcast connection status
  void setConnectionStatus(bool online) {
    if (_isOnline != online) {
      _isOnline = online;
      _controller.add(_isOnline ? NetworkStatus.online : NetworkStatus.offline);
    }
  }

  /// Dispose service streams
  void dispose() {
    _controller.close();
  }
}

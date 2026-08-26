import 'dart:async';

/// WebSecurityManager: Governs Administrator Session Security, Inactivity Timeouts, In-Memory Tokens, and Input Sanitization
class WebSecurityManager {
  static const Duration defaultSessionTimeout = Duration(minutes: 15);

  final Duration sessionTimeout;
  final void Function()? onSessionExpired;

  String? _inMemoryToken;
  DateTime? _lastActivityTime;
  Timer? _inactivityTimer;

  WebSecurityManager({
    this.sessionTimeout = defaultSessionTimeout,
    this.onSessionExpired,
  });

  /// Initializes session with secure in-memory token
  void startSession(String token) {
    _inMemoryToken = token;
    recordActivity();
  }

  /// Records user activity (clicks, navigation, keypresses) and resets timer
  void recordActivity() {
    _lastActivityTime = DateTime.now();
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(sessionTimeout, () {
      terminateSession(reason: 'SESSION_INACTIVITY_TIMEOUT');
      onSessionExpired?.call();
    });
  }

  /// Terminates and clears sensitive session credentials from memory
  void terminateSession({String reason = 'USER_LOGOUT'}) {
    _inMemoryToken = null;
    _lastActivityTime = null;
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
  }

  /// Checks if the current session is valid and active
  bool get isSessionActive {
    if (_inMemoryToken == null || _lastActivityTime == null) return false;
    final elapsed = DateTime.now().difference(_lastActivityTime!);
    return elapsed < sessionTimeout;
  }

  /// Safe accessor to the in-memory bearer token
  String? get activeToken => isSessionActive ? _inMemoryToken : null;

  /// Sanitizes input strings against HTML/Script injection attacks
  static String sanitizeInput(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#x27;')
        .replaceAll('/', '&#x2F;');
  }

  /// Disposes timers on shutdown
  void dispose() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
  }
}

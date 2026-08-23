/// Represents the official states of the local attendance session.
enum LocalSessionState {
  /// Session is created locally but no resources are allocated yet.
  created,
  
  /// The local server is being started and network is being verified.
  starting,
  
  /// The session is fully active, QR is broadcasting, and attendance requests are accepted.
  running,
  
  /// The session is closing, no more attendance requests are accepted, preparing for sync.
  closing,
  
  /// The session is completely stopped. This is a terminal state.
  stopped,
}

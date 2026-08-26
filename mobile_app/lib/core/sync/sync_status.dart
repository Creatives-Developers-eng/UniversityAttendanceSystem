/// Synchronization Lifecycle Status
enum SyncStatus {
  /// Record is stored locally and waiting to be sent to backend
  pending,

  /// Currently being transmitted in an active batch
  syncing,

  /// Successfully acknowledged and committed by backend server
  synced,

  /// Failed to sync (e.g. network timeout or server 500 error)
  failed,

  /// Conflict detected on server (e.g. manual override vs biometric timestamp)
  conflict,
}

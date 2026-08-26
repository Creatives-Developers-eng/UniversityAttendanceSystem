/// Official states of the local attendance session state machine
/// according to SYSTEM_STATES.md and LOCAL_SERVER_PROTOCOL.md
enum LocalSessionState {
  created,
  starting,
  running,
  paused,
  closing,
  stopped,
  failed;

  /// Whether the session is in an active state that can accept incoming attendance requests
  bool get canAcceptAttendance => this == LocalSessionState.running;

  /// Whether the session has reached a final immutable termination state
  bool get isTerminal => this == LocalSessionState.stopped || this == LocalSessionState.failed;

  /// Whether the session is live (running or paused)
  bool get isLive => this == LocalSessionState.running || this == LocalSessionState.paused;
}

/// Contextual metadata for the local attendance session
class LocalSessionContext {
  final String sessionId;
  final String subjectId;
  final String sectionId;
  final String delegateId;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? closedAt;
  final String mode; // 'dynamic_qr' | 'direct_biometric'
  final int totalAccepted;
  final int totalRejected;

  const LocalSessionContext({
    required this.sessionId,
    required this.subjectId,
    required this.sectionId,
    required this.delegateId,
    required this.createdAt,
    this.startedAt,
    this.closedAt,
    this.mode = 'dynamic_qr',
    this.totalAccepted = 0,
    this.totalRejected = 0,
  });

  LocalSessionContext copyWith({
    String? sessionId,
    String? subjectId,
    String? sectionId,
    String? delegateId,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? closedAt,
    String? mode,
    int? totalAccepted,
    int? totalRejected,
  }) {
    return LocalSessionContext(
      sessionId: sessionId ?? this.sessionId,
      subjectId: subjectId ?? this.subjectId,
      sectionId: sectionId ?? this.sectionId,
      delegateId: delegateId ?? this.delegateId,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      closedAt: closedAt ?? this.closedAt,
      mode: mode ?? this.mode,
      totalAccepted: totalAccepted ?? this.totalAccepted,
      totalRejected: totalRejected ?? this.totalRejected,
    );
  }

  Map<String, dynamic> toJson() => {
        'session_id': sessionId,
        'subject_id': subjectId,
        'section_id': sectionId,
        'delegate_id': delegateId,
        'created_at': createdAt.toIso8601String(),
        'started_at': startedAt?.toIso8601String(),
        'closed_at': closedAt?.toIso8601String(),
        'mode': mode,
        'total_accepted': totalAccepted,
        'total_rejected': totalRejected,
      };

  factory LocalSessionContext.fromJson(Map<String, dynamic> json) {
    return LocalSessionContext(
      sessionId: json['session_id'] as String,
      subjectId: json['subject_id'] as String,
      sectionId: json['section_id'] as String,
      delegateId: json['delegate_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      closedAt: json['closed_at'] != null
          ? DateTime.parse(json['closed_at'] as String)
          : null,
      mode: json['mode'] as String? ?? 'dynamic_qr',
      totalAccepted: json['total_accepted'] as int? ?? 0,
      totalRejected: json['total_rejected'] as int? ?? 0,
    );
  }
}

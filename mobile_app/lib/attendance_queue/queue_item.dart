import '../local_server/models/local_attendance_request.dart';

/// Official processing states of an attendance item in the local queue
/// according to LOCAL_SERVER_PROTOCOL.md section 1.11
enum QueueItemState {
  received,
  validating,
  accepted,
  rejected,
  failed,
}

/// Represents an attendance request unit queued for processing
class QueueItem {
  final String id;
  final LocalAttendanceRequest request;
  final QueueItemState state;
  final DateTime enqueuedAt;
  final DateTime? processedAt;
  final LocalAttendanceResponse? response;
  final String? rejectionReason;

  const QueueItem({
    required this.id,
    required this.request,
    this.state = QueueItemState.received,
    required this.enqueuedAt,
    this.processedAt,
    this.response,
    this.rejectionReason,
  });

  QueueItem copyWith({
    String? id,
    LocalAttendanceRequest? request,
    QueueItemState? state,
    DateTime? enqueuedAt,
    DateTime? processedAt,
    LocalAttendanceResponse? response,
    String? rejectionReason,
  }) {
    return QueueItem(
      id: id ?? this.id,
      request: request ?? this.request,
      state: state ?? this.state,
      enqueuedAt: enqueuedAt ?? this.enqueuedAt,
      processedAt: processedAt ?? this.processedAt,
      response: response ?? this.response,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'request': request.toJson(),
        'state': state.name,
        'enqueued_at': enqueuedAt.toIso8601String(),
        'processed_at': processedAt?.toIso8601String(),
        'response': response?.toJson(),
        'rejection_reason': rejectionReason,
      };
}

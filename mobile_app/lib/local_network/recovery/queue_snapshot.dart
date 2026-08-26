import 'dart:convert';
import '../../../attendance_queue/queue_item.dart';
import '../../../local_server/models/local_attendance_request.dart';

/// Immutable snapshot representing the preserved state of an attendance session and its queue
class QueueSnapshot {
  final String sessionId;
  final DateTime capturedAt;
  final List<QueueItem> pendingItems;
  final int totalAccepted;
  final int totalRejected;

  const QueueSnapshot({
    required this.sessionId,
    required this.capturedAt,
    required this.pendingItems,
    this.totalAccepted = 0,
    this.totalRejected = 0,
  });

  Map<String, dynamic> toJson() => {
        'session_id': sessionId,
        'captured_at': capturedAt.toIso8601String(),
        'pending_items': pendingItems.map((item) => item.toJson()).toList(),
        'total_accepted': totalAccepted,
        'total_rejected': totalRejected,
      };

  factory QueueSnapshot.fromJson(Map<String, dynamic> json) {
    final rawItems = json['pending_items'] as List<dynamic>? ?? [];
    final items = rawItems.map((raw) {
      final itemMap = raw as Map<String, dynamic>;
      return QueueItem(
        id: itemMap['id'] as String,
        request: LocalAttendanceRequest.fromJson(
          itemMap['request'] as Map<String, dynamic>,
        ),
        state: QueueItemState.values.firstWhere(
          (s) => s.name == itemMap['state'],
          orElse: () => QueueItemState.received,
        ),
        enqueuedAt: DateTime.parse(itemMap['enqueued_at'] as String),
        processedAt: itemMap['processed_at'] != null
            ? DateTime.parse(itemMap['processed_at'] as String)
            : null,
        response: itemMap['response'] != null
            ? LocalAttendanceResponse.fromJson(
                itemMap['response'] as Map<String, dynamic>,
              )
            : null,
        rejectionReason: itemMap['rejection_reason'] as String?,
      );
    }).toList();

    return QueueSnapshot(
      sessionId: json['session_id'] as String,
      capturedAt: DateTime.parse(json['captured_at'] as String),
      pendingItems: items,
      totalAccepted: json['total_accepted'] as int? ?? 0,
      totalRejected: json['total_rejected'] as int? ?? 0,
    );
  }

  String serialize() => jsonEncode(toJson());

  static QueueSnapshot? deserialize(String serialized) {
    try {
      final json = jsonDecode(serialized) as Map<String, dynamic>;
      return QueueSnapshot.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}

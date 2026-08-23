import '../../local_server/client/local_attendance_request.dart';

class QueueSnapshot {
  final List<LocalAttendanceRequest> pendingRequests;
  final int timestamp;

  QueueSnapshot({
    required this.pendingRequests,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'pending_requests': pendingRequests.map((req) => req.toMap()).toList(),
      'timestamp': timestamp,
    };
  }

  factory QueueSnapshot.fromJson(Map<String, dynamic> json) {
    final requestsData = json['pending_requests'] as List<dynamic>? ?? [];
    
    return QueueSnapshot(
      pendingRequests: requestsData.map(
        (data) => LocalAttendanceRequest.fromMap(data as Map<String, dynamic>)
      ).toList(),
      timestamp: json['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}

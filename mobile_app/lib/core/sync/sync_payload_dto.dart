/// Individual Attendance Record within a Sync Batch
class AttendanceSyncItem {
  final String recordId;
  final String sessionId;
  final String studentId;
  final String studentNumber;
  final String attendanceState; // Present | Absent | Late | Excused
  final String attendanceMethod; // QR | Biometric | Manual
  final String deviceFingerprint;
  final DateTime timestamp;
  final bool isManualOverride;

  const AttendanceSyncItem({
    required this.recordId,
    required this.sessionId,
    required this.studentId,
    required this.studentNumber,
    required this.attendanceState,
    required this.attendanceMethod,
    required this.deviceFingerprint,
    required this.timestamp,
    this.isManualOverride = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'record_id': recordId,
      'session_id': sessionId,
      'student_id': studentId,
      'student_number': studentNumber,
      'attendance_state': attendanceState,
      'attendance_method': attendanceMethod,
      'device_fingerprint': deviceFingerprint,
      'timestamp': timestamp.toIso8601String(),
      'is_manual_override': isManualOverride,
    };
  }

  factory AttendanceSyncItem.fromJson(Map<String, dynamic> json) {
    return AttendanceSyncItem(
      recordId: json['record_id'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      studentNumber: json['student_number'] as String? ?? '',
      attendanceState: json['attendance_state'] as String? ?? 'Present',
      attendanceMethod: json['attendance_method'] as String? ?? 'QR',
      deviceFingerprint: json['device_fingerprint'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      isManualOverride: json['is_manual_override'] as bool? ?? false,
    );
  }
}

/// Batch Synchronization Payload sent to POST /api/v1/sync
class SyncBatchPayloadDto {
  final String batchId;
  final String deviceId;
  final DateTime generatedAt;
  final List<AttendanceSyncItem> items;
  final String checksum;

  const SyncBatchPayloadDto({
    required this.batchId,
    required this.deviceId,
    required this.generatedAt,
    required this.items,
    required this.checksum,
  });

  Map<String, dynamic> toJson() {
    return {
      'batch_id': batchId,
      'device_id': deviceId,
      'generated_at': generatedAt.toIso8601String(),
      'items': items.map((i) => i.toJson()).toList(),
      'checksum': checksum,
    };
  }

  factory SyncBatchPayloadDto.fromJson(Map<String, dynamic> json) {
    return SyncBatchPayloadDto(
      batchId: json['batch_id'] as String? ?? '',
      deviceId: json['device_id'] as String? ?? '',
      generatedAt: json['generated_at'] != null
          ? DateTime.parse(json['generated_at'] as String)
          : DateTime.now(),
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => AttendanceSyncItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      checksum: json['checksum'] as String? ?? '',
    );
  }
}

/// Result returned from Backend for Batch Sync Acknowledgement
class SyncBatchResultDto {
  final String batchId;
  final int syncedCount;
  final int failedCount;
  final bool isSuccess;
  final List<Map<String, dynamic>> conflicts;
  final DateTime? serverTimestamp;

  const SyncBatchResultDto({
    required this.batchId,
    required this.syncedCount,
    required this.failedCount,
    required this.isSuccess,
    this.conflicts = const [],
    this.serverTimestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'batch_id': batchId,
      'synced_count': syncedCount,
      'failed_count': failedCount,
      'is_success': isSuccess,
      'conflicts': conflicts,
      'server_timestamp': serverTimestamp?.toIso8601String(),
    };
  }

  factory SyncBatchResultDto.fromJson(Map<String, dynamic> json) {
    return SyncBatchResultDto(
      batchId: json['batch_id'] as String? ?? '',
      syncedCount: json['synced_count'] as int? ?? 0,
      failedCount: json['failed_count'] as int? ?? 0,
      isSuccess: json['is_success'] as bool? ?? false,
      conflicts: (json['conflicts'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      serverTimestamp: json['server_timestamp'] != null
          ? DateTime.parse(json['server_timestamp'] as String)
          : null,
    );
  }
}

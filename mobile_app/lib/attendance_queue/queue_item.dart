import 'dart:async';
import '../local_server/client/local_attendance_request.dart';

class QueueItem {
  final LocalAttendanceRequest request;
  final Completer<bool> completer;

  QueueItem({
    required this.request,
    required this.completer,
  });
}

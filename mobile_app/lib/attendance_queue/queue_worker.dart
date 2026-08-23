import '../local_server/client/local_attendance_request.dart';

/// A function type defining how to validate the request.
typedef RequestValidator = Future<bool> Function(LocalAttendanceRequest request);

class QueueWorker {
  final RequestValidator validator;

  QueueWorker({required this.validator});

  /// Process the request using the injected validator
  Future<bool> process(LocalAttendanceRequest request) async {
    // In a real application, this could run heavy validations (e.g. signature checks)
    // and DB queries. Yielding with `await` ensures the main thread isn't blocked.
    return await validator(request);
  }
}

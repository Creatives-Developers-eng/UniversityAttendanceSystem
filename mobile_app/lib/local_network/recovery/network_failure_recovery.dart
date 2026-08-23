import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'queue_snapshot.dart';

class NetworkFailureRecovery {
  final SharedPreferences _prefs;
  static const String _snapshotKey = 'com.university_attendance.queue_snapshot';

  NetworkFailureRecovery(this._prefs);

  /// Saves a snapshot of the current queue state persistently.
  Future<void> saveSnapshot(QueueSnapshot snapshot) async {
    final jsonStr = jsonEncode(snapshot.toJson());
    await _prefs.setString(_snapshotKey, jsonStr);
  }

  /// Loads the saved queue snapshot from persistent storage.
  /// Returns null if no snapshot exists.
  Future<QueueSnapshot?> loadSnapshot() async {
    final jsonStr = _prefs.getString(_snapshotKey);
    if (jsonStr == null) {
      return null;
    }

    try {
      final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;
      return QueueSnapshot.fromJson(jsonMap);
    } catch (e) {
      // In case of corrupted data, return null
      return null;
    }
  }

  /// Clears the saved snapshot from persistent storage.
  Future<void> clearSnapshot() async {
    await _prefs.remove(_snapshotKey);
  }
}

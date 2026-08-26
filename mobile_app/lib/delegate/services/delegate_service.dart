import 'dart:async';
import '../models/delegate_session_model.dart';
import '../models/session_roster_item.dart';

/// Service managing Delegate Live Sessions, Rosters, and Manual Overrides
class DelegateService {
  static final DelegateService _instance = DelegateService._internal();
  factory DelegateService() => _instance;
  DelegateService._internal();

  List<DelegateSessionModel> _sessions = [
    DelegateSessionModel(
      sessionId: 'sess-today-01',
      courseId: 'crs-1',
      courseCode: 'SWE-411',
      courseTitle: 'هندسة البرمجيات المتقدمة',
      sectionNumber: '01',
      sectionType: 'THEORETICAL',
      teacherName: 'أ.د. عبد الرحمن الحمادي',
      hallName: 'مدرج ابن الهيثم (A1)',
      sessionState: AcademicSessionState.open,
      totalStudents: 45,
      presentCount: 38,
      absentCount: 7,
      startTime: DateTime.now().subtract(const Duration(minutes: 25)),
      qrToken: 'DYN-QR-JWT-ENC-KEY-882194',
    ),
    const DelegateSessionModel(
      sessionId: 'sess-today-02',
      courseId: 'crs-2',
      courseCode: 'SWE-412',
      courseTitle: 'مختبر أمن النظم والشبكات',
      sectionNumber: '02',
      sectionType: 'PRACTICAL',
      teacherName: 'م. مروان القدسي',
      hallName: 'معمل الحاسوب (Lab 4)',
      sessionState: AcademicSessionState.created,
      totalStudents: 30,
      presentCount: 0,
      absentCount: 30,
    ),
  ];

  final Map<String, List<SessionRosterItem>> _rosters = {
    'sess-today-01': [
      SessionRosterItem(
        studentId: 'std-1',
        studentNumber: '44101001',
        fullName: 'أحمد محمد العولقي',
        attendanceState: 'Present',
        attendanceMethod: 'QR',
        checkInTime: DateTime.now().subtract(const Duration(minutes: 20)),
      ),
      SessionRosterItem(
        studentId: 'std-2',
        studentNumber: '44101002',
        fullName: 'بلال خالد الشامي',
        attendanceState: 'Present',
        attendanceMethod: 'QR',
        checkInTime: DateTime.now().subtract(const Duration(minutes: 18)),
      ),
      SessionRosterItem(
        studentId: 'std-3',
        studentNumber: '44101003',
        fullName: 'جميل عبد الله الحداد',
        attendanceState: 'Present',
        attendanceMethod: 'Biometric',
        checkInTime: DateTime.now().subtract(const Duration(minutes: 12)),
      ),
      const SessionRosterItem(
        studentId: 'std-4',
        studentNumber: '44101004',
        fullName: 'حسان ياسين الصلوي',
        attendanceState: 'Absent',
      ),
      const SessionRosterItem(
        studentId: 'std-5',
        studentNumber: '44101005',
        fullName: 'رياض طه العديني',
        attendanceState: 'Excused',
        isManualOverride: true,
      ),
    ],
  };

  /// Get today's academic sessions assigned to this delegate
  Future<List<DelegateSessionModel>> getTodaySessions() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _sessions;
  }

  /// Get the active in-progress session if any
  Future<DelegateSessionModel?> getActiveLiveSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    try {
      return _sessions.firstWhere((s) => s.isOpen || s.isLocked);
    } catch (_) {
      return null;
    }
  }

  /// Start an academic attendance session
  Future<DelegateSessionModel> startSession(String sessionId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final index = _sessions.indexWhere((s) => s.sessionId == sessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        sessionState: AcademicSessionState.open,
        startTime: DateTime.now(),
        qrToken: 'DYN-QR-${DateTime.now().millisecondsSinceEpoch}',
      );
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('الجلسة غير موجودة');
  }

  /// Lock session to prevent further student check-ins
  Future<DelegateSessionModel> lockSession(String sessionId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final index = _sessions.indexWhere((s) => s.sessionId == sessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        sessionState: AcademicSessionState.locked,
      );
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('الجلسة غير موجودة');
  }

  /// Close session, finalize numbers, and prepare for sync
  Future<DelegateSessionModel> closeSession(String sessionId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final index = _sessions.indexWhere((s) => s.sessionId == sessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        sessionState: AcademicSessionState.closed,
        endTime: DateTime.now(),
      );
      _sessions[index] = updated;
      return updated;
    }
    throw Exception('الجلسة غير موجودة');
  }

  /// Fetch full student roster for the session
  Future<List<SessionRosterItem>> getSessionRoster(String sessionId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _rosters[sessionId] ?? [];
  }

  /// Manual override student attendance state
  Future<void> updateStudentAttendance({
    required String sessionId,
    required String studentId,
    required String newState,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final roster = _rosters[sessionId];
    if (roster != null) {
      final index = roster.indexWhere((r) => r.studentId == studentId);
      if (index != -1) {
        roster[index] = roster[index].copyWith(
          attendanceState: newState,
          attendanceMethod: 'Manual',
          isManualOverride: true,
          checkInTime: newState.toLowerCase() == 'present' ? DateTime.now() : null,
        );
      }
    }
  }
}

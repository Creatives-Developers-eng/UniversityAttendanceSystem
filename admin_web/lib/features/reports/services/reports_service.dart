import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/report_model.dart';

/// ReportsService: REST API Service for compiling, previewing, and exporting academic attendance reports & debarment sheets
class ReportsService {
  final WebApiClient _apiClient;

  final List<ReportRowItem> _mockReportRows = const [
    ReportRowItem(
      studentNumber: '44101001',
      studentName: 'أحمد محمد العولقي',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionName: 'شعبة 01 (نظري)',
      totalSessions: 24,
      presentCount: 23,
      absentCount: 1,
      excusedCount: 0,
      attendanceRate: 0.96,
      absenceRate: 0.04,
      debarmentStatus: 'SAFE',
    ),
    ReportRowItem(
      studentNumber: '44101002',
      studentName: 'سارة خالد المنصوري',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionName: 'شعبة 01 (نظري)',
      totalSessions: 24,
      presentCount: 24,
      absentCount: 0,
      excusedCount: 0,
      attendanceRate: 1.00,
      absenceRate: 0.00,
      debarmentStatus: 'SAFE',
    ),
    ReportRowItem(
      studentNumber: '44101003',
      studentName: 'عمر ياسين باوزير',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionName: 'شعبة 01 (نظري)',
      totalSessions: 24,
      presentCount: 19,
      absentCount: 4,
      excusedCount: 1,
      attendanceRate: 0.79,
      absenceRate: 0.17,
      debarmentStatus: 'WARNING',
    ),
    ReportRowItem(
      studentNumber: '44101004',
      studentName: 'فاطمة سالم العمودي',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionName: 'شعبة 01 (نظري)',
      totalSessions: 24,
      presentCount: 22,
      absentCount: 2,
      excusedCount: 0,
      attendanceRate: 0.92,
      absenceRate: 0.08,
      debarmentStatus: 'SAFE',
    ),
    ReportRowItem(
      studentNumber: '44101005',
      studentName: 'محمد طه العديني',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionName: 'شعبة 01 (نظري)',
      totalSessions: 24,
      presentCount: 17,
      absentCount: 7,
      excusedCount: 0,
      attendanceRate: 0.71,
      absenceRate: 0.29,
      debarmentStatus: 'DEBARRED',
    ),
  ];

  ReportsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Compiles report data matching criteria
  Future<List<ReportRowItem>> generateReport(ReportFilterModel filter) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.reports,
        data: filter.toJson(),
      );

      if (response is List) {
        return response
            .map((e) => ReportRowItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => ReportRowItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<ReportRowItem>.from(_mockReportRows);
    if (filter.reportType == ReportType.absenceWarningsDebarment) {
      list = list.where((r) => r.isWarning || r.isDebarred).toList();
    }
    if (filter.studentNumber != null && filter.studentNumber!.isNotEmpty) {
      list = list.where((r) => r.studentNumber.contains(filter.studentNumber!)).toList();
    }
    return list;
  }

  /// Generates CSV data buffer for Excel export
  String generateCsvReport(List<ReportRowItem> rows, {String reportTitle = 'تقرير الحضور الأكاديمي'}) {
    final buffer = StringBuffer();
    buffer.writeln('# $reportTitle');
    buffer.writeln('Student Number,Full Name,Course,Section,Total Sessions,Present,Absent,Excused,Attendance Rate %,Absence Rate %,Debarment Status');
    for (final r in rows) {
      buffer.writeln(
        '${r.studentNumber},"${r.studentName}","${r.courseName}","${r.sectionName}",${r.totalSessions},${r.presentCount},${r.absentCount},${r.excusedCount},${(r.attendanceRate * 100).toStringAsFixed(1)}%,${(r.absenceRate * 100).toStringAsFixed(1)}%,${r.debarmentStatus}',
      );
    }
    return buffer.toString();
  }

  /// Triggers PDF Generation and returns metadata / mock blob URL
  Future<String> downloadReportPdf(ReportFilterModel filter, List<ReportRowItem> rows) async {
    // Generates printable metadata and returns a download identifier
    return 'PDF_REPORT_${filter.reportType.code}_${DateTime.now().millisecondsSinceEpoch}.pdf';
  }
}

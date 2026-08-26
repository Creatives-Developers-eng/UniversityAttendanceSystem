import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/utils/file_download_helper.dart';
import '../../core/utils/pdf_document_generator.dart';
import '../../shared/widgets/pdf_preview_modal.dart';
import '../courses/models/course_model.dart';
import '../courses/services/courses_service.dart';
import '../sections/models/section_model.dart';
import '../sections/services/sections_service.dart';
import 'attendance_filter_bar.dart';
import 'models/attendance_record_model.dart';
import 'services/attendance_records_service.dart';

/// AttendanceRecordsView: Comprehensive Attendance Audit, Filtering, Override, and CSV Export
class AttendanceRecordsView extends StatefulWidget {
  final AttendanceRecordsService? service;
  final CoursesService? coursesService;
  final SectionsService? sectionsService;

  const AttendanceRecordsView({
    super.key,
    this.service,
    this.coursesService,
    this.sectionsService,
  });

  @override
  State<AttendanceRecordsView> createState() => _AttendanceRecordsViewState();
}

class _AttendanceRecordsViewState extends State<AttendanceRecordsView> {
  late final AttendanceRecordsService _service;
  late final CoursesService _coursesService;
  late final SectionsService _sectionsService;

  List<AttendanceRecordModel> _records = [];
  List<CourseModel> _courses = [];
  List<SectionModel> _sections = [];

  String _searchQuery = '';
  String? _selectedCourseId;
  String? _selectedSectionId;
  String? _selectedStatus;
  String? _selectedMethod;

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? AttendanceRecordsService();
    _coursesService = widget.coursesService ?? CoursesService();
    _sectionsService = widget.sectionsService ?? SectionsService();
    _initData();
  }

  Future<void> _initData() async {
    final courses = await _coursesService.getCourses();
    final sections = await _sectionsService.getSections();
    if (mounted) {
      setState(() {
        _courses = courses;
        _sections = sections;
      });
    }
    await _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getAttendanceRecords(
        searchQuery: _searchQuery,
        courseId: _selectedCourseId,
        sectionId: _selectedSectionId,
        status: _selectedStatus,
        verificationMethod: _selectedMethod,
      );
      if (mounted) {
        setState(() {
          _records = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل سجلات الحضور';
          _isLoading = false;
        });
      }
    }
  }

  void _handleResetFilters() {
    setState(() {
      _searchQuery = '';
      _selectedCourseId = null;
      _selectedSectionId = null;
      _selectedStatus = null;
      _selectedMethod = null;
    });
    _loadRecords();
  }

  Future<void> _openEditStatusDialog(AttendanceRecordModel record) async {
    String selectedNewStatus = record.status;
    final reasonController = TextEditingController(text: record.excuseReason ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
          title: const Text('تعديل حالة الحضور للطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الطالب: ${record.studentName} (${record.studentNumber})', style: const TextStyle(fontFamily: 'Cairo')),
                Text('المقرر: ${record.courseName} - ${record.sectionName}', style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted)),
                const SizedBox(height: AdminTheme.spacingMD),
                const Text('الحالة الجديدة:', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                DropdownButtonFormField<String>(
                  key: const Key('edit_status_dropdown'),
                  initialValue: selectedNewStatus,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'PRESENT', child: Text('حاضر', style: TextStyle(fontFamily: 'Cairo'))),
                    DropdownMenuItem(value: 'LATE', child: Text('متأخر', style: TextStyle(fontFamily: 'Cairo'))),
                    DropdownMenuItem(value: 'ABSENT', child: Text('غائب', style: TextStyle(fontFamily: 'Cairo'))),
                    DropdownMenuItem(value: 'EXCUSED', child: Text('معذور', style: TextStyle(fontFamily: 'Cairo'))),
                  ],
                  onChanged: (val) => setStateDialog(() => selectedNewStatus = val ?? selectedNewStatus),
                ),
                const SizedBox(height: AdminTheme.spacingMD),
                const Text('مبرر التعديل / تفاصيل العذر:', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                TextField(
                  key: const Key('edit_status_reason_input'),
                  controller: reasonController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'أدخل سبب التعديل أو رقم التقرير الطبي...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
            ),
            ElevatedButton(
              key: const Key('confirm_edit_status_btn'),
              style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.primary, foregroundColor: Colors.white),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('حفظ التعديل', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await _service.overrideAttendanceStatus(
        recordId: record.id,
        newStatus: selectedNewStatus,
        reason: reasonController.text.trim(),
      );
      await _loadRecords();
    }
  }


  void _handleExportCsv() {
    final csv = _service.exportAttendanceCsv(_records);
    final fileName = 'سجلات_الحضور_${DateTime.now().millisecondsSinceEpoch}.csv';
    FileDownloadHelper.downloadCsv(content: csv, fileName: fileName);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تنزيل ${_records.length} سجل حضور في مجلد التنزيلات (CSV)', style: const TextStyle(fontFamily: 'Cairo')),
        backgroundColor: AdminTheme.success,
      ),
    );
  }

  void _handlePreviewPdf() {
    final fileName = 'كشف_حضور_${DateTime.now().millisecondsSinceEpoch}.pdf';
    PdfPreviewModal.show(
      context: context,
      title: 'كشف الحضور والغياب التفصيلي',
      fileName: fileName,
      buildPdf: () => PdfDocumentGenerator.generateAttendanceReportPdf(
        title: 'كشف الحضور والغياب الأكاديمي',
        subtitle: 'سجلات الحضور التفصيلية وتدقيق البصمة الحيوية',
        headers: const [
          'اسم الطالب',
          'الرقم الأكاديمي',
          'المقرر الدراسي',
          'الشعبة',
          'التاريخ',
          'وقت التحضير',
          'طريقة التحقق',
          'الحالة',
        ],
        dataRows: _records.map((r) => [
          r.studentName,
          r.studentNumber,
          r.courseName,
          r.sectionName,
          r.dateFormatted,
          r.timeFormatted,
          r.verificationMethodArabic,
          r.statusArabic,
        ]).toList(),
        metadata: {
          'إجمالي السجلات': '${_records.length}',
          'تاريخ الإصدار': DateTime.now().toString().split(' ')[0],
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PRESENT': return AdminTheme.success;
      case 'LATE': return AdminTheme.warning;
      case 'ABSENT': return AdminTheme.error;
      case 'EXCUSED': return AdminTheme.secondary;
      default: return AdminTheme.textMuted;
    }
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD), side: const BorderSide(color: AdminTheme.border)),
        child: Padding(
          padding: const EdgeInsets.all(AdminTheme.spacingMD),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: AdminTheme.spacingSM),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary)),
                  Text(value, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _records.length;
    final present = _records.where((r) => r.isPresent).length;
    final lateCount = _records.where((r) => r.isLate).length;
    final absent = _records.where((r) => r.isAbsent).length;
    final excused = _records.where((r) => r.isExcused).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'استعراض وتدقيق سجلات الحضور (Attendance Records)',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: AdminTheme.textPrimary),
                    ),
                    Text(
                      'البحث في سجلات التحقق من الحضور وتدقيق طوابع الوقت وطرق التحضير وإدارة الأعذار',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AdminTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              Row(
                children: [
                  OutlinedButton.icon(
                    key: const Key('preview_pdf_btn'),
                    onPressed: _records.isEmpty ? null : _handlePreviewPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text(
                      'معاينة وتصدير PDF',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminTheme.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  ElevatedButton.icon(
                    key: const Key('export_attendance_btn'),
                    onPressed: _records.isEmpty ? null : _handleExportCsv,
                    icon: const Icon(Icons.file_download_outlined, size: 20),
                    label: const Text(
                      'تصدير السجلات (CSV)',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusMD)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Summary Metric Cards
          Row(
            children: [
              _buildMetricCard('إجمالي السجلات', '$total', Icons.receipt_long_rounded, AdminTheme.textPrimary),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildMetricCard('حاضر', '$present', Icons.check_circle_rounded, AdminTheme.success),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildMetricCard('متأخر', '$lateCount', Icons.alarm_rounded, AdminTheme.warning),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildMetricCard('غائب', '$absent', Icons.cancel_rounded, AdminTheme.error),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildMetricCard('معذور', '$excused', Icons.medical_services_rounded, AdminTheme.secondary),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Filter Bar
          AttendanceFilterBar(
            searchQuery: _searchQuery,
            selectedCourseId: _selectedCourseId,
            selectedSectionId: _selectedSectionId,
            selectedStatus: _selectedStatus,
            selectedMethod: _selectedMethod,
            courses: _courses,
            sections: _sections,
            onSearchChanged: (val) {
              setState(() => _searchQuery = val);
              _loadRecords();
            },
            onCourseChanged: (val) {
              setState(() => _selectedCourseId = val);
              _loadRecords();
            },
            onSectionChanged: (val) {
              setState(() => _selectedSectionId = val);
              _loadRecords();
            },
            onStatusChanged: (val) {
              setState(() => _selectedStatus = val);
              _loadRecords();
            },
            onMethodChanged: (val) {
              setState(() => _selectedMethod = val);
              _loadRecords();
            },
            onReset: _handleResetFilters,
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Data Table / States
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: CircularProgressIndicator(color: AdminTheme.primary),
              ),
            )
          else if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
                    const SizedBox(height: AdminTheme.spacingMD),
                    Text(_errorMessage!, style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textSecondary)),
                    const SizedBox(height: AdminTheme.spacingSM),
                    ElevatedButton(
                      onPressed: _loadRecords,
                      child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                    ),
                  ],
                ),
              ),
            )
          else if (_records.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Text(
                  'لا توجد سجلات حضور مطابقة لمعايير البحث والفلترة',
                  style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted),
                ),
              ),
            )
          else
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                side: const BorderSide(color: AdminTheme.border),
              ),
              child: SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(AdminTheme.background),
                                  columns: const [
                                    DataColumn(label: Text('الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('المقرر الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الجلسة والتاريخ', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('وقت التحضير', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('طريقة التحقق', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('حالة الحضور', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الإجراءات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(_records.length, (index) {
                                    final r = _records[index];
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(r.studentName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                                              Text(r.studentNumber, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(r.courseName, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                              Text(r.courseCode, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.primary)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Text(r.sectionName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                                        ),
                                        DataCell(
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(r.sessionCode, style: const TextStyle(fontFamily: 'RobotoMono', fontWeight: FontWeight.w700, fontSize: 11)),
                                              Text(r.date.toIso8601String().substring(0, 10), style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: AdminTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            r.checkInTime != null ? r.checkInTime!.toIso8601String().substring(11, 19) : '—',
                                            style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 12),
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AdminTheme.primaryLight.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              r.methodArabic,
                                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 10, color: AdminTheme.primaryDark, fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(r.status).withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              r.statusArabic,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: _getStatusColor(r.status),
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          IconButton(
                                            key: Key('edit_record_btn_${r.id}'),
                                            icon: const Icon(Icons.edit_note_rounded, size: 20, color: AdminTheme.primary),
                                            tooltip: 'تعديل حالة الحضور / العذر',
                                            onPressed: () => _openEditStatusDialog(r),
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ),
        ],
      ),
    );
  }
}

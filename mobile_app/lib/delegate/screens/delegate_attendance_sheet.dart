import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../models/delegate_session_model.dart';
import '../models/session_roster_item.dart';
import '../services/delegate_service.dart';
import '../widgets/roster_student_tile.dart';

/// Delegate Session Attendance Sheet & Student Roster
class DelegateAttendanceSheet extends StatefulWidget {
  final DelegateSessionModel? session;

  const DelegateAttendanceSheet({
    super.key,
    this.session,
  });

  @override
  State<DelegateAttendanceSheet> createState() => _DelegateAttendanceSheetState();
}

class _DelegateAttendanceSheetState extends State<DelegateAttendanceSheet> {
  final DelegateService _delegateService = DelegateService();
  List<SessionRosterItem> _roster = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _filterState = 'ALL';
  bool _isTableView = false;

  @override
  void initState() {
    super.initState();
    _loadRoster();
  }

  Future<void> _loadRoster() async {
    setState(() => _isLoading = true);
    final sessionId = widget.session?.sessionId ?? 'sess-today-01';
    final data = await _delegateService.getSessionRoster(sessionId);
    if (mounted) {
      setState(() {
        _roster = data;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleStatusChange(SessionRosterItem student, String newStatus) async {
    final sessionId = widget.session?.sessionId ?? 'sess-today-01';
    await _delegateService.updateStudentAttendance(
      sessionId: sessionId,
      studentId: student.studentId,
      newState: newStatus,
    );
    await _loadRoster();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _roster.where((s) {
      final matchesSearch = _searchQuery.isEmpty ||
          s.fullName.contains(_searchQuery) ||
          s.studentNumber.contains(_searchQuery);
      final matchesFilter = _filterState == 'ALL' ||
          s.attendanceState.toUpperCase() == _filterState;
      return matchesSearch && matchesFilter;
    }).toList();

    return Column(
      children: [
        // Header & Controls
        Padding(
          padding: const EdgeInsets.all(AppSpacing.spacingMD),
          child: Column(
            children: [
              // Search & View Toggle
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (val) => setState(() => _searchQuery = val.trim()),
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الطالب أو رقمه...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacingSM),
                  IconButton(
                    icon: Icon(_isTableView ? Icons.view_list_rounded : Icons.table_chart_rounded),
                    tooltip: _isTableView ? 'عرض القائمة' : 'عرض الجدول',
                    onPressed: () => setState(() => _isTableView = !_isTableView),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingSM),

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('الكل (${_roster.length})', style: const TextStyle(fontFamily: 'Cairo')),
                      selected: _filterState == 'ALL',
                      onSelected: (_) => setState(() => _filterState = 'ALL'),
                    ),
                    const SizedBox(width: AppSpacing.spacingXS),
                    ChoiceChip(
                      label: Text('حاضر (${_roster.where((r) => r.isPresent).length})', style: const TextStyle(fontFamily: 'Cairo')),
                      selected: _filterState == 'PRESENT',
                      selectedColor: AppColors.success.withValues(alpha: 0.15),
                      onSelected: (_) => setState(() => _filterState = 'PRESENT'),
                    ),
                    const SizedBox(width: AppSpacing.spacingXS),
                    ChoiceChip(
                      label: Text('غائب (${_roster.where((r) => r.isAbsent).length})', style: const TextStyle(fontFamily: 'Cairo')),
                      selected: _filterState == 'ABSENT',
                      selectedColor: AppColors.error.withValues(alpha: 0.15),
                      onSelected: (_) => setState(() => _filterState = 'ABSENT'),
                    ),
                    const SizedBox(width: AppSpacing.spacingXS),
                    ChoiceChip(
                      label: Text('معذور (${_roster.where((r) => r.attendanceState.toLowerCase() == 'excused').length})', style: const TextStyle(fontFamily: 'Cairo')),
                      selected: _filterState == 'EXCUSED',
                      selectedColor: AppColors.warning.withValues(alpha: 0.15),
                      onSelected: (_) => setState(() => _filterState = 'EXCUSED'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Content
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'لا توجد سجلات مطابقة للبحث',
                        style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary),
                      ),
                    )
                  : _isTableView
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacingMD),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: SingleChildScrollView(
                              primary: false,
                              scrollDirection: Axis.vertical,
                              child: SingleChildScrollView(
                                primary: false,
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                                  columns: const [
                                    DataColumn(label: Text('م', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الرقم الجامعي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('اسم الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('طريقة التحضير', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('الوقت', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                    DataColumn(label: Text('تعديل يدوي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                                  ],
                                  rows: List.generate(filtered.length, (index) {
                                    final student = filtered[index];
                                    final isPresent = student.isPresent;
                                    return DataRow(
                                      cells: [
                                        DataCell(Text('${index + 1}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                                        DataCell(Text(student.studentNumber, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                                        DataCell(Text(student.fullName, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600))),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: isPresent
                                                  ? AppColors.success.withValues(alpha: 0.1)
                                                  : student.attendanceState.toLowerCase() == 'excused'
                                                      ? AppColors.warning.withValues(alpha: 0.1)
                                                      : AppColors.error.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              student.attendanceState == 'Present' ? 'حاضر' : student.attendanceState == 'Absent' ? 'غائب' : 'معذور',
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: isPresent
                                                    ? AppColors.success
                                                    : student.attendanceState.toLowerCase() == 'excused'
                                                        ? AppColors.warning
                                                        : AppColors.error,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(Text(student.attendanceMethod ?? '—', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                                        DataCell(Text(student.checkInTime != null ? '${student.checkInTime!.hour.toString().padLeft(2, '0')}:${student.checkInTime!.minute.toString().padLeft(2, '0')}' : '—', style: const TextStyle(fontFamily: 'Cairo', fontSize: 12))),
                                        DataCell(
                                          PopupMenuButton<String>(
                                            icon: const Icon(Icons.more_vert_rounded, size: 18),
                                            onSelected: (newStatus) => _handleStatusChange(student, newStatus),
                                            itemBuilder: (context) => const [
                                              PopupMenuItem(value: 'Present', child: Text('حاضر', style: TextStyle(fontFamily: 'Cairo'))),
                                              PopupMenuItem(value: 'Absent', child: Text('غائب', style: TextStyle(fontFamily: 'Cairo'))),
                                              PopupMenuItem(value: 'Excused', child: Text('معذور', style: TextStyle(fontFamily: 'Cairo'))),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final student = filtered[index];
                            return RosterStudentTile(
                              student: student,
                              onStatusChanged: (newStatus) => _handleStatusChange(student, newStatus),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}

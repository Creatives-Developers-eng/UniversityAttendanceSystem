import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/attendance_history_item.dart';
import '../services/student_service.dart';
import '../widgets/attendance_history_tile.dart';

/// Chronological Attendance History Screen with Filter Chips
class AttendanceHistoryView extends StatefulWidget {
  const AttendanceHistoryView({super.key});

  @override
  State<AttendanceHistoryView> createState() => _AttendanceHistoryViewState();
}

class _AttendanceHistoryViewState extends State<AttendanceHistoryView> {
  final _studentService = StudentService();
  String _selectedFilter = 'all';
  bool _isLoading = true;
  List<AttendanceHistoryItem> _records = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final list = await _studentService.getAttendanceHistory(stateFilter: _selectedFilter);
    if (mounted) {
      setState(() {
        _records = list;
        _isLoading = false;
      });
    }
  }

  void _onFilterChanged(String filter) {
    if (_selectedFilter != filter) {
      _selectedFilter = filter;
      _loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filter Chips Row
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacingMD,
            vertical: AppSpacing.spacingSM,
          ),
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('الكل', 'all'),
                const SizedBox(width: AppSpacing.spacingSM),
                _buildFilterChip('حاضر', 'present'),
                const SizedBox(width: AppSpacing.spacingSM),
                _buildFilterChip('غائب', 'absent'),
                const SizedBox(width: AppSpacing.spacingSM),
                _buildFilterChip('متأخر', 'late'),
                const SizedBox(width: AppSpacing.spacingSM),
                _buildFilterChip('عذر مقبول', 'excused'),
              ],
            ),
          ),
        ),

        // Records List
        Expanded(
          child: _isLoading
              ? const AppLoadingWidget(message: 'جاري تحميل سجل الحضور...')
              : _records.isEmpty
                  ? const AppEmptyWidget(
                      title: 'لا توجد سجلات حضور',
                      description: 'لا توجد سجلات مطابقة لهذا الفلتر',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacingSM),
                      itemCount: _records.length,
                      itemBuilder: (context, index) {
                        return AttendanceHistoryTile(item: _records[index]);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.roundedMD,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
      onSelected: (_) => _onFilterChanged(value),
    );
  }
}

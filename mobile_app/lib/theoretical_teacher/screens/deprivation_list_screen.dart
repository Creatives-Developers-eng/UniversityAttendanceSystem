import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/deprivation_student_report.dart';
import '../models/theoretical_course_model.dart';
import '../services/theoretical_teacher_service.dart';
import '../widgets/deprivation_student_tile.dart';

/// Screen listing students under academic deprivation warning / deprived status
class DeprivationListScreen extends StatefulWidget {
  final TheoreticalCourseModel? course;

  const DeprivationListScreen({super.key, this.course});

  @override
  State<DeprivationListScreen> createState() => _DeprivationListScreenState();
}

class _DeprivationListScreenState extends State<DeprivationListScreen> {
  final _service = TheoreticalTeacherService();
  String _selectedFilter = 'all';
  String _searchQuery = '';
  bool _isLoading = true;
  List<DeprivationStudentReport> _reports = [];
  String _courseId = 'crs-th-01';

  @override
  void initState() {
    super.initState();
    _courseId = widget.course?.courseId ?? 'crs-th-01';
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    final list = await _service.getCourseDeprivationReport(_courseId);
    if (mounted) {
      setState(() {
        _reports = list;
        _isLoading = false;
      });
    }
  }

  List<DeprivationStudentReport> get _filteredReports {
    return _reports.where((item) {
      bool matchesFilter = true;
      if (_selectedFilter == 'deprived') matchesFilter = item.isDeprived;
      if (_selectedFilter == 'warning') matchesFilter = item.isWarning;

      final matchesSearch = _searchQuery.isEmpty ||
          item.studentName.contains(_searchQuery) ||
          item.studentNumber.contains(_searchQuery);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredReports;
    final deprivedCount = _reports.where((r) => r.isDeprived).length;
    final warningCount = _reports.where((r) => r.isWarning).length;

    return Column(
      children: [
        // Search & Filter Bar
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacingMD),
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            children: [
              TextField(
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: const InputDecoration(
                  hintText: 'البحث باسم الطالب أو رقمه الجامعي...',
                  prefixIcon: Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.spacingMD),
                  border: OutlineInputBorder(
                    borderRadius: AppSpacing.roundedMD,
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.spacingSM),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('الكل (${_reports.length})', 'all'),
                    const SizedBox(width: AppSpacing.spacingSM),
                    _buildFilterChip('المحرومون ($deprivedCount)', 'deprived'),
                    const SizedBox(width: AppSpacing.spacingSM),
                    _buildFilterChip('الإنذارات ($warningCount)', 'warning'),
                  ],
                ),
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: _isLoading
              ? const AppLoadingWidget(message: 'جاري تحميل قائمة الطلاب...')
              : filtered.isEmpty
                  ? const AppEmptyWidget(
                      title: 'لا يوجد طلاب مطابقين',
                      description: 'لا توجد حالات حرمان أو إنذارات مطابقة للفلتر المحدد',
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        return DeprivationStudentTile(student: filtered[index]);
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
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
      selected: isSelected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppSpacing.roundedMD,
        side: BorderSide(color: AppColors.border),
      ),
      onSelected: (_) => setState(() => _selectedFilter = value),
    );
  }
}

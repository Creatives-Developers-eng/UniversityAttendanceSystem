import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/lab_group_model.dart';
import '../services/practical_teacher_service.dart';
import '../widgets/lab_group_card.dart';

/// All Assigned Practical Lab Groups View
class LabGroupsView extends StatefulWidget {
  final ValueChanged<LabGroupModel>? onStartExperiment;
  final ValueChanged<LabGroupModel>? onViewDetails;

  const LabGroupsView({
    super.key,
    this.onStartExperiment,
    this.onViewDetails,
  });

  @override
  State<LabGroupsView> createState() => _LabGroupsViewState();
}

class _LabGroupsViewState extends State<LabGroupsView> {
  final _service = PracticalTeacherService();
  bool _isLoading = true;
  List<LabGroupModel> _allGroups = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    setState(() => _isLoading = true);
    final groups = await _service.getLabGroups();
    if (mounted) {
      setState(() {
        _allGroups = groups;
        _isLoading = false;
      });
    }
  }

  List<LabGroupModel> get _filteredGroups {
    if (_searchQuery.isEmpty) return _allGroups;
    return _allGroups.where((g) {
      return g.courseTitle.contains(_searchQuery) ||
          g.courseCode.contains(_searchQuery) ||
          g.labRoomName.contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredGroups;

    return Column(
      children: [
        // Search Box
        Padding(
          padding: const EdgeInsets.all(AppSpacing.spacingMD),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
            decoration: const InputDecoration(
              hintText: 'البحث باسم المادة أو المعمل...',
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
        ),

        // List
        Expanded(
          child: _isLoading
              ? const AppLoadingWidget(message: 'جاري تحميل مجموعات المعامل...')
              : filtered.isEmpty
                  ? const AppEmptyWidget(
                      title: 'لا توجد مجموعات مطابقة',
                      description: 'تأكد من كتابة اسم المقرر أو المعمل بشكل صحيح',
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final group = filtered[index];
                        return LabGroupCard(
                          group: group,
                          onStartExperiment: () => widget.onStartExperiment?.call(group),
                          onViewDetails: () => widget.onViewDetails?.call(group),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

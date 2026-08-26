import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/lab_attendance_record.dart';
import '../models/lab_group_model.dart';
import '../services/practical_teacher_service.dart';
import '../widgets/lab_attendance_table.dart';

/// Interactive Lab Experiment Evaluation & Attendance Screen
class LabSessionAttendanceScreen extends StatefulWidget {
  final LabGroupModel? group;

  const LabSessionAttendanceScreen({super.key, this.group});

  @override
  State<LabSessionAttendanceScreen> createState() => _LabSessionAttendanceScreenState();
}

class _LabSessionAttendanceScreenState extends State<LabSessionAttendanceScreen> {
  final _service = PracticalTeacherService();
  bool _isLoading = true;
  List<LabAttendanceRecord> _roster = [];
  String _groupId = 'grp-lab-01';

  @override
  void initState() {
    super.initState();
    _groupId = widget.group?.groupId ?? 'grp-lab-01';
    _loadRoster();
  }

  Future<void> _loadRoster() async {
    setState(() => _isLoading = true);
    final list = await _service.getLabExperimentRoster(_groupId);
    if (mounted) {
      setState(() {
        _roster = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleStatusChange(LabAttendanceRecord student, String newStatus) async {
    await _service.updateStudentLabRecord(
      groupId: _groupId,
      studentId: student.studentId,
      newState: newStatus,
    );
    await _loadRoster();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.group?.courseTitle ?? 'مختبر أمن النظم والشبكات';
    final section = widget.group?.sectionNumber ?? '01';

    return Column(
      children: [
        // Lab Session Header
        AppCard(
          backgroundColor: AppColors.secondary,
          margin: const EdgeInsets.all(AppSpacing.spacingMD),
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'التجربة 4: تكوين الجدار الناري والتشفير • شعبة $section',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        // List
        Expanded(
          child: _isLoading
              ? const AppLoadingWidget(message: 'جاري تحميل كشف تقييم وحضور التجربة...')
              : _roster.isEmpty
                  ? const AppEmptyWidget(
                      title: 'لا يوجد طلاب مسجلين',
                      description: 'لم يتم إضافة طلاب لهذه المجموعة المعملية بعد',
                    )
                  : ListView.builder(
                      itemCount: _roster.length,
                      itemBuilder: (context, index) {
                        final student = _roster[index];
                        return LabAttendanceRowTile(
                          student: student,
                          onStatusChanged: (status) => _handleStatusChange(student, status),
                        );
                      },
                    ),
        ),

        // Bottom Submission Bar
        Container(
          padding: const EdgeInsets.all(AppSpacing.spacingMD),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            border: const Border(top: BorderSide(color: AppColors.border)),
          ),
          child: AppButton(
            text: 'حفظ واعتماد كشف التجربة',
            icon: Icons.check_circle_outline_rounded,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم حفظ تقييم وحضور التجربة العملية بنجاح',
                    style: TextStyle(fontFamily: 'Cairo'),
                  ),
                  backgroundColor: AppColors.success,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/delegate_session_model.dart';
import '../services/delegate_service.dart';
import '../widgets/delegate_session_card.dart';

/// Delegate Dashboard Screen showing today's schedule and active session actions
class DelegateDashboardView extends StatefulWidget {
  final ValueChanged<DelegateSessionModel>? onOpenLiveSession;
  final ValueChanged<DelegateSessionModel>? onOpenRosterSheet;

  const DelegateDashboardView({
    super.key,
    this.onOpenLiveSession,
    this.onOpenRosterSheet,
  });

  @override
  State<DelegateDashboardView> createState() => _DelegateDashboardViewState();
}

class _DelegateDashboardViewState extends State<DelegateDashboardView> {
  final _delegateService = DelegateService();
  bool _isLoading = true;
  List<DelegateSessionModel> _sessions = [];

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);
    final list = await _delegateService.getTodaySessions();
    if (mounted) {
      setState(() {
        _sessions = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري تحميل جدول جلسات اليوم...');
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacingMD),
      children: [
        // Delegate Academic Header Card
        AppCard(
          backgroundColor: AppColors.primary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.badge_rounded, color: Colors.white, size: 24),
                        SizedBox(width: AppSpacing.spacingSM),
                        Expanded(
                          child: Text(
                            'بوابة مندوب الشعبة المعتمد',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacingSM),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacingSM, vertical: 2),
                    decoration: const BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: AppSpacing.roundedSM,
                    ),
                    child: const Text(
                      'Local Host',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingMD),
              const Text(
                'يمكنك إدارة وبدء جلسات الحضور وتوليد رموز الـ QR الديناميكية للطلاب داخل القاعة الأكاديمية.',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingMD),

        // Section Title
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacingMD),
          child: Text(
            'جلسات اليوم الأكاديمية',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.spacingSM),

        if (_sessions.isEmpty)
          const AppEmptyWidget(
            title: 'لا توجد جلسات مجدولة',
            description: 'لا توجد جلسات حضور مسندة لك لهذا اليوم',
          )
        else
          ..._sessions.map(
            (session) => DelegateSessionCard(
              session: session,
              onStartSession: () => widget.onOpenLiveSession?.call(session),
              onViewRoster: () => widget.onOpenRosterSheet?.call(session),
            ),
          ),
      ],
    );
  }
}

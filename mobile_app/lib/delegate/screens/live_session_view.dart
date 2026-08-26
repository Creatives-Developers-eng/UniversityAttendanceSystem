import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../qr_session/generator/qr_payload.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/delegate_session_model.dart';
import '../services/delegate_local_session_coordinator.dart';
import '../services/delegate_service.dart';

/// In-Progress Live Attendance Session Broadcast and Control Screen
class LiveSessionView extends StatefulWidget {
  final DelegateSessionModel? initialSession;
  final VoidCallback? onSessionClosed;

  const LiveSessionView({
    super.key,
    this.initialSession,
    this.onSessionClosed,
  });

  @override
  State<LiveSessionView> createState() => _LiveSessionViewState();
}

class _LiveSessionViewState extends State<LiveSessionView> {
  final _delegateService = DelegateService();
  final _coordinator = DelegateLocalSessionCoordinator();

  DelegateSessionModel? _activeSession;
  bool _isLoading = true;
  int _attendanceModeIndex = 0; // 0: Dynamic QR Broadcast, 1: Direct Biometric Camera
  QrPayload? _latestQrPayload;
  StreamSubscription<QrPayload>? _qrSub;
  StreamSubscription<int>? _countSub;

  @override
  void initState() {
    super.initState();
    _loadLiveSession();

    _qrSub = _coordinator.onQrPayloadRotated.listen((payload) {
      if (mounted) setState(() => _latestQrPayload = payload);
    });

    _countSub = _coordinator.onAttendanceCountChanged.listen((count) {
      if (mounted && _activeSession != null) {
        setState(() {
          _activeSession = _activeSession!.copyWith(
            presentCount: count,
            absentCount: (_activeSession!.totalStudents - count).clamp(0, 999),
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _qrSub?.cancel();
    _countSub?.cancel();
    super.dispose();
  }

  Future<void> _loadLiveSession() async {
    setState(() => _isLoading = true);
    if (widget.initialSession != null) {
      _activeSession = widget.initialSession;
      _isLoading = false;
    } else {
      _activeSession = await _delegateService.getActiveLiveSession();
      _isLoading = false;
    }

    if (_activeSession != null && _activeSession!.isOpen) {
      // Start Local HTTP Server and Dynamic QR Broadcast
      await _coordinator.startLocalSession(session: _activeSession!);
    }

    if (mounted) setState(() {});
  }

  Future<void> _handleToggleLock() async {
    if (_activeSession == null) return;
    if (_activeSession!.isOpen) {
      final updated = await _delegateService.lockSession(_activeSession!.sessionId);
      if (mounted) setState(() => _activeSession = updated);
    } else if (_activeSession!.isLocked) {
      final updated = await _delegateService.startSession(_activeSession!.sessionId);
      await _coordinator.startLocalSession(session: updated);
      if (mounted) setState(() => _activeSession = updated);
    }
  }

  Future<void> _handleCloseSession() async {
    if (_activeSession == null) return;
    await _coordinator.closeLocalSession();
    final updated = await _delegateService.closeSession(_activeSession!.sessionId);
    if (mounted) {
      setState(() => _activeSession = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم إغلاق الجلسة وتفريغ الطابور وتجهيز الكشف للمزامنة بنجاح',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: AppColors.success,
        ),
      );
      widget.onSessionClosed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري تحميل البث الحي للجلسة...');
    }

    if (_activeSession == null || _activeSession!.isClosed) {
      return const AppEmptyWidget(
        title: 'لا توجد جلسة نشطة حالياً',
        description: 'يمكنك بدء جلسة حضور جديدة من لوحة التحكم',
      );
    }

    final s = _activeSession!;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacingMD,
        vertical: AppSpacing.spacingMD,
      ),
      children: [
        // Course Title Header
        AppCard(
          backgroundColor: AppColors.primary,
          child: Column(
            children: [
              Text(
                s.courseTitle,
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
                '${s.courseCode} • ${s.hallName} • ${s.teacherName}',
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

        const SizedBox(height: AppSpacing.spacingMD),

        // Attendance Mode Switcher (QR vs Biometric Camera)
        Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.spacingMD),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _attendanceModeIndex = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _attendanceModeIndex == 0 ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.qr_code_2_rounded,
                          size: 18,
                          color: _attendanceModeIndex == 0 ? Colors.white : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'بث الـ QR الديناميكي',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _attendanceModeIndex == 0 ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _attendanceModeIndex = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _attendanceModeIndex == 1 ? AppColors.secondary : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSM),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_enhance_rounded,
                          size: 18,
                          color: _attendanceModeIndex == 1 ? Colors.white : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'التحضير المباشر بالكاميرا',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _attendanceModeIndex == 1 ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Live Session Box (QR Frame or Biometric Camera Frame)
        AppCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    s.isOpen ? Icons.sensors_rounded : Icons.lock_outline_rounded,
                    color: s.isOpen ? AppColors.success : AppColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.spacingSM),
                  Text(
                    _attendanceModeIndex == 0
                        ? (s.isOpen ? 'البث الحي لرمز الحضور نشط الآن' : 'تم تجميد التحضير مؤقتاً')
                        : (s.isOpen ? 'جلسة التحضير المباشر بالكاميرا نشطة' : 'تم إيقاف فحص الكاميرا مؤقتاً'),
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: s.isOpen ? AppColors.success : AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingLG),

              if (_attendanceModeIndex == 0)
                // Mode 1: Dynamic QR Broadcast Frame
                Container(
                  width: 240,
                  padding: const EdgeInsets.all(AppSpacing.spacingMD),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppSpacing.roundedMD,
                    border: Border.all(
                      color: s.isOpen ? AppColors.primary : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (s.isOpen)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: QrImageView(
                            data: _latestQrPayload?.toEncodedString() ??
                                '{"sessionId":"${s.sessionId}","token":"${s.qrToken ?? "ACTIVE"}"}',
                            version: QrVersions.auto,
                            size: 150.0,
                            backgroundColor: Colors.white,
                          ),
                        )
                      else
                        const Icon(
                          Icons.qr_code_2_rounded,
                          size: 130,
                          color: AppColors.textSecondary,
                        ),
                      const SizedBox(height: AppSpacing.spacingSM),
                      Text(
                        s.isOpen
                            ? 'الخادم: ${_coordinator.serverIp ?? "192.168.43.1"}:${_coordinator.serverPort ?? 8080}'
                            : 'البث متوقف مؤقتاً',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        s.isOpen && _latestQrPayload != null
                            ? 'الرمز الحي: ${_latestQrPayload!.nonce.substring(0, 8)}... (HMAC نشط)'
                            : (s.isOpen ? 'يتجدد الرمز تلقائياً كل 10 ثوانٍ (مشفر HMAC)' : 'تم إيقاف التدوير'),
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Mode 2: Direct Biometric Camera Attendance Mode
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.spacingMD),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
                    border: Border.all(color: AppColors.secondary, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_tethering_rounded, color: AppColors.secondary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'السيرفر المحلي يستقبل صور الطلاب للمطابقة الفورية',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.spacingMD),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Text(
                              'نقطة الاتصال: Active Hotspot',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white70),
                            ),
                            Text(
                              'IP: 192.168.43.1:8080',
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: Colors.greenAccent),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spacingSM),
                      const Text(
                        'يقوم الطلاب بالتقاط صورهم عبر التطبيق وتتم المطابقة مع قاعدة بيانات المندوب تلقائياً',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white70),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: AppSpacing.spacingLG),

              // Live Attendance Stats Counter
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text(
                        'الحاضرون',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        '${s.presentCount}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  Container(height: 36, width: 1, color: AppColors.border),
                  Column(
                    children: [
                      const Text(
                        'الغائبون',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        '${s.absentCount}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  Container(height: 36, width: 1, color: AppColors.border),
                  Column(
                    children: [
                      const Text(
                        'إجمالي الشعبة',
                        style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        '${s.totalStudents}',
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.spacingMD),
              const Divider(color: AppColors.border),
              const SizedBox(height: AppSpacing.spacingXS),

              // Live Checked-in Students Table Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.table_chart_rounded, size: 18, color: AppColors.primary),
                      SizedBox(width: 6),
                      Text(
                        'كشف الحضور المباشر أثناء البث',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'المسجلون: ${s.presentCount}',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingSM),

              // Horizontal & Vertical Scrollable DataTable
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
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
                        headingRowHeight: 36,
                        dataRowMinHeight: 36,
                        dataRowMaxHeight: 44,
                        headingRowColor: WidgetStateProperty.all(Colors.grey.shade200),
                        columns: const [
                          DataColumn(label: Text('م', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 11))),
                          DataColumn(label: Text('الرقم الجامعي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 11))),
                          DataColumn(label: Text('اسم الطالب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 11))),
                          DataColumn(label: Text('الوقت', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 11))),
                          DataColumn(label: Text('طريقة الإثبات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 11))),
                          DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 11))),
                        ],
                        rows: [
                          // Host Delegate Auto Attendance
                          DataRow(
                            color: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.05)),
                            cells: const [
                              DataCell(Text('1', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700))),
                              DataCell(Text('44101000', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('مندوب الشعبة (المضيف)', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary))),
                              DataCell(Text('الافتتاح', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('استضافة الجلسة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('حاضر', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.success))),
                            ],
                          ),
                          const DataRow(
                            cells: [
                              DataCell(Text('2', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('44101001', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('أحمد محمد العولقي', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('08:05', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('Dynamic QR', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('حاضر', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.success))),
                            ],
                          ),
                          const DataRow(
                            cells: [
                              DataCell(Text('3', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('44101002', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('بلال خالد الشامي', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('08:07', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('Dynamic QR', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('حاضر', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.success))),
                            ],
                          ),
                          const DataRow(
                            cells: [
                              DataCell(Text('4', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('44101003', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('جميل عبد الله الحداد', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('08:12', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('بصمة حيوية', style: TextStyle(fontFamily: 'Cairo', fontSize: 11))),
                              DataCell(Text('حاضر', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.success))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingLG),

        // Session Actions
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: s.isOpen ? 'قفل التحضير مؤقتاً' : 'استئناف التحضير',
                icon: s.isOpen ? Icons.lock_outline_rounded : Icons.play_arrow_rounded,
                type: AppButtonType.outlined,
                onPressed: _handleToggleLock,
              ),
            ),
            const SizedBox(width: AppSpacing.spacingMD),
            Expanded(
              child: AppButton(
                text: 'إنهاء الجلسة وحفظ',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _handleCloseSession,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

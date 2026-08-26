import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'connectivity_service.dart';

/// Reusable Offline Notification Banner
class OfflineBanner extends StatefulWidget {
  final Widget? child;

  const OfflineBanner({super.key, this.child});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  final _connectivity = ConnectivityService();
  late bool _isOnline;
  StreamSubscription<NetworkStatus>? _subscription;

  @override
  void initState() {
    super.initState();
    _isOnline = _connectivity.isOnline;
    _subscription = _connectivity.onStatusChanged.listen((status) {
      if (mounted) {
        setState(() {
          _isOnline = (status == NetworkStatus.online);
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!_isOnline)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacingMD,
              vertical: AppSpacing.spacingSM,
            ),
            color: AppColors.warning,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off_rounded, color: Colors.white, size: 18),
                 SizedBox(width: AppSpacing.spacingSM),
                  Flexible(
                  child: Text(
                    'أنت تعمل الآن في وضع عدم الاتصال (Offline Mode) • البيانات محفوظة محلياً',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (widget.child != null) Expanded(child: widget.child!),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import 'models/student_image_model.dart';

/// ImageCropperDialog: Reference Face Image Upload, Cropping & AI Quality Assessment Modal
class ImageCropperDialog extends StatefulWidget {
  final StudentImageModel studentImage;
  final Future<void> Function(String imageBase64OrUrl, double qualityScore) onSave;

  const ImageCropperDialog({
    super.key,
    required this.studentImage,
    required this.onSave,
  });

  @override
  State<ImageCropperDialog> createState() => _ImageCropperDialogState();
}

class _ImageCropperDialogState extends State<ImageCropperDialog> {
  String? _previewUrl;
  bool _isAssessing = false;
  bool _isSaving = false;
  String? _errorMessage;

  // AI Quality Criteria
  bool _hasFaceDetected = true;
  bool _hasSingleFace = true;
  bool _isLightingGood = true;
  bool _isCentered = true;
  double _assessedQualityScore = 0.92;

  @override
  void initState() {
    super.initState();
    _previewUrl = widget.studentImage.imageUrl ??
        'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200';
  }

  void _simulateNewUpload({required bool makeInvalid}) {
    setState(() {
      _isAssessing = true;
      _errorMessage = null;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          if (makeInvalid) {
            _previewUrl = 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200';
            _hasFaceDetected = true;
            _hasSingleFace = false; // multiple faces
            _isLightingGood = false;
            _isCentered = false;
            _assessedQualityScore = 0.45;
          } else {
            _previewUrl = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200';
            _hasFaceDetected = true;
            _hasSingleFace = true;
            _isLightingGood = true;
            _isCentered = true;
            _assessedQualityScore = 0.95;
          }
          _isAssessing = false;
        });
      }
    });
  }

  bool get _isCompliant =>
      _hasFaceDetected && _hasSingleFace && _isLightingGood && _isCentered && _assessedQualityScore >= 0.75;

  Future<void> _handleSave() async {
    if (!_isCompliant) {
      setState(() {
        _errorMessage = 'لا يمكن اعتماد الصورة لأنها لا تستوفي الشروط والمعايير الحيوية';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await widget.onSave(_previewUrl!, _assessedQualityScore);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      backgroundColor: AdminTheme.surface,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 620),
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تحديث الصورة المرجعية وفحص الجودة الحيوية',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${widget.studentImage.fullName} (${widget.studentImage.studentNumber})',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            color: AdminTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: AdminTheme.spacingMD),

              // Error Banner
              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: AdminTheme.spacingMD),
                  padding: const EdgeInsets.all(AdminTheme.spacingSM),
                  decoration: BoxDecoration(
                    color: AdminTheme.errorLight,
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: AdminTheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),

              // Preview & Assessment Area
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Frame
                  Column(
                    children: [
                      Container(
                        width: 140,
                        height: 170,
                        decoration: BoxDecoration(
                          color: AdminTheme.background,
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                          border: Border.all(
                            color: _isCompliant ? AdminTheme.success : AdminTheme.error,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD - 2),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(
                                _previewUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Icon(Icons.person_rounded, size: 50, color: AdminTheme.neutral),
                                ),
                              ),
                              if (_isAssessing)
                                Container(
                                  color: Colors.black45,
                                  child: const Center(
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingSM),
                      OutlinedButton.icon(
                        key: const Key('change_photo_btn'),
                        onPressed: () => _simulateNewUpload(makeInvalid: false),
                        icon: const Icon(Icons.photo_camera_rounded, size: 14),
                        label: const Text('تغيير الصورة', style: TextStyle(fontFamily: 'Cairo', fontSize: 11)),
                      ),
                    ],
                  ),
                  const SizedBox(width: AdminTheme.spacingLG),

                  // Automated Quality Checklist
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'معايير التحقق والاعتماد الحيوي (AI Quality):',
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AdminTheme.spacingSM),
                        _buildQualityCheckItem('اكتشاف ملامح الوجه بوضوح', _hasFaceDetected),
                        _buildQualityCheckItem('وجه واحد فقط في الصورة (عدم التعدد)', _hasSingleFace),
                        _buildQualityCheckItem('إضاءة كافية وخلو من الظلال الشديدة', _isLightingGood),
                        _buildQualityCheckItem('تمركز الوجه رأسياً وأفقياً', _isCentered),
                        const SizedBox(height: AdminTheme.spacingMD),

                        // Quality Score Meter
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('مؤشر دقة المطابقة:', style: TextStyle(fontFamily: 'Cairo', fontSize: 12)),
                            Text(
                              '${(_assessedQualityScore * 100).round()}%',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _isCompliant ? AdminTheme.success : AdminTheme.error,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: _assessedQualityScore,
                          backgroundColor: AdminTheme.border,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _isCompliant ? AdminTheme.success : AdminTheme.error,
                          ),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingLG),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  Flexible(
                    child: ElevatedButton.icon(
                      key: const Key('confirm_enroll_btn'),
                      onPressed: _isSaving ? null : _handleSave,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.verified_rounded, size: 18),
                      label: const Text(
                        'اعتماد الصورة وتوليد البصمة',
                        style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isCompliant ? AdminTheme.primary : AdminTheme.neutral,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQualityCheckItem(String label, bool passed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 16,
            color: passed ? AdminTheme.success : AdminTheme.error,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: passed ? AdminTheme.textPrimary : AdminTheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

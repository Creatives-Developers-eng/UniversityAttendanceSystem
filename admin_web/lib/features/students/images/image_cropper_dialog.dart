import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:admin_web/app/theme.dart';

class ImageCropperDialog extends StatefulWidget {
  final String studentName;
  
  const ImageCropperDialog({super.key, required this.studentName});

  @override
  State<ImageCropperDialog> createState() => _ImageCropperDialogState();
}

class _ImageCropperDialogState extends State<ImageCropperDialog> {
  Uint8List? _selectedImageBytes;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _pickAndCropImage() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final PlatformFile? pickedFile = await FilePicker.pickFile(
        type: FileType.image,
      );

      if (!mounted) return;

      if (pickedFile != null && pickedFile.path != null) {
        // We use the file path for image_cropper since it requires a file path on most platforms
        // Note: For Flutter Web, image_cropper web uses the path as a blob URL.
        CroppedFile? croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedFile.path!,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1), // 1:1 ratio for face
          uiSettings: [
            WebUiSettings(
              context: context,
              presentStyle: WebPresentStyle.dialog,
            ),
          ],
        );

        if (croppedFile != null) {
          final bytes = await croppedFile.readAsBytes();
          setState(() {
            _selectedImageBytes = bytes;
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء رفع وقص الصورة: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _saveImage() {
    // In a real app, upload _selectedImageBytes to the API
    Navigator.of(context).pop(_selectedImageBytes);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'تحديث صورة الطالب: ${widget.studentName}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'إغلاق',
                ),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(AdminTheme.spacingMD),
                margin: const EdgeInsets.only(bottom: AdminTheme.spacingMD),
                decoration: BoxDecoration(
                  color: AdminTheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AdminTheme.error, size: 20),
                    const SizedBox(width: AdminTheme.spacingSM),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: AdminTheme.error, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            Center(
              child: _selectedImageBytes != null
                  ? Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        border: Border.all(color: AdminTheme.border),
                        image: DecorationImage(
                          image: MemoryImage(_selectedImageBytes!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  : Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: AdminTheme.background,
                        borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        border: Border.all(color: AdminTheme.border, style: BorderStyle.solid),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.face_retouching_natural_rounded, size: 48, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
                          const SizedBox(height: AdminTheme.spacingSM),
                          const Text(
                            'لم يتم تحديد صورة بعد',
                            style: TextStyle(color: AdminTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: AdminTheme.spacingLG),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _isLoading ? null : _pickAndCropImage,
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: const Text('اختيار واقتصاص صورة'),
                ),
              ],
            ),
            
            const SizedBox(height: AdminTheme.spacingLG),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                const SizedBox(width: AdminTheme.spacingSM),
                ElevatedButton(
                  onPressed: _selectedImageBytes == null || _isLoading ? null : _saveImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminTheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('اعتماد وحفظ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

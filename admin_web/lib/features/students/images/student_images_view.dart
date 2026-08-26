import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import 'models/student_image_model.dart';
import 'services/student_images_service.dart';
import 'widgets/image_quality_badge.dart';
import 'image_cropper_dialog.dart';

/// StudentImagesView: Biometric Reference Image Gallery & Compliance Management
class StudentImagesView extends StatefulWidget {
  final StudentImagesService? service;

  const StudentImagesView({
    super.key,
    this.service,
  });

  @override
  State<StudentImagesView> createState() => _StudentImagesViewState();
}

class _StudentImagesViewState extends State<StudentImagesView> {
  late final StudentImagesService _service;
  List<StudentImageModel> _images = [];
  String _searchQuery = '';
  ImageStatus? _selectedStatus;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? StudentImagesService();
    _loadImages();
  }

  Future<void> _loadImages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _service.getStudentImages(
        searchQuery: _searchQuery,
        statusFilter: _selectedStatus,
      );
      if (mounted) {
        setState(() {
          _images = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'تعذر تحميل معرض صور الطلاب';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openUploadDialog(StudentImageModel studentImage) async {
    showDialog(
      context: context,
      builder: (context) => ImageCropperDialog(
        studentImage: studentImage,
        onSave: (imgUrl, score) async {
          await _service.uploadReferenceImage(
            studentId: studentImage.studentId,
            imageBase64OrUrl: imgUrl,
            qualityScore: score,
          );
          await _loadImages();
        },
      ),
    );
  }

  Future<void> _handleDeleteImage(StudentImageModel studentImage) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AdminTheme.radiusLG)),
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        content: Text(
          'هل ترغب في حذف الصورة المرجعية وإلغاء تفعيل البصمة الحيوية للطالب "${studentImage.fullName}"؟',
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف الصورة', style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _service.deleteReferenceImage(studentImage.studentId);
      await _loadImages();
    }
  }

  @override
  Widget build(BuildContext context) {
    final enrolledCount = _images.where((i) => i.status == ImageStatus.enrolled).length;
    final highQualityCount = _images.where((i) => i.qualityScore >= 0.85).length;
    final missingCount = _images.where((i) => i.status == ImageStatus.missing).length;

    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معرض الصور المرجعية والبصمة الحيوية للطلاب',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'إدارة وفحص جودة الصور المعتمدة لمطابقتها في محرك التعرف على الوجه أثناء تحضير المحاضرات',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              ElevatedButton.icon(
                key: const Key('refresh_images_btn'),
                onPressed: _loadImages,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('تحديث المعرض', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),

          // Overview Stats Row
          Row(
            children: [
              _buildStatCard(
                title: 'إجمالي الطلاب بالمعرض',
                value: '${_images.length}',
                color: AdminTheme.primary,
                icon: Icons.people_alt_rounded,
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard(
                title: 'صور معتمدة ومطابقة',
                value: '$enrolledCount',
                color: AdminTheme.success,
                icon: Icons.verified_user_rounded,
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard(
                title: 'جودة فائقة (+85%)',
                value: '$highQualityCount',
                color: AdminTheme.secondary,
                icon: Icons.star_rounded,
              ),
              const SizedBox(width: AdminTheme.spacingMD),
              _buildStatCard(
                title: 'بانتظار التسجيل',
                value: '$missingCount',
                color: AdminTheme.warning,
                icon: Icons.pending_actions_rounded,
              ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Search & Filter Toolbar
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
              side: const BorderSide(color: AdminTheme.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AdminTheme.spacingMD),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      key: const Key('search_images_input'),
                      onChanged: (val) {
                        setState(() => _searchQuery = val);
                        _loadImages();
                      },
                      decoration: InputDecoration(
                        hintText: 'البحث باسم الطالب أو رقمه الأكاديمي...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        filled: true,
                        fillColor: AdminTheme.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                          borderSide: const BorderSide(color: AdminTheme.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  DropdownButton<ImageStatus?>(
                    key: const Key('image_status_filter'),
                    value: _selectedStatus,
                    hint: const Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo', fontSize: 13)),
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('جميع الحالات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: ImageStatus.enrolled, child: Text('معتمدة فقط', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: ImageStatus.rejected, child: Text('غير مطابقة للمواصفات', style: TextStyle(fontFamily: 'Cairo'))),
                      DropdownMenuItem(value: ImageStatus.missing, child: Text('غير مسجلة', style: TextStyle(fontFamily: 'Cairo'))),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedStatus = val);
                      _loadImages();
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Gallery Grid / 5 States
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AdminTheme.primary))
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
                            const SizedBox(height: AdminTheme.spacingMD),
                            Text(_errorMessage!, style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.textSecondary)),
                            const SizedBox(height: AdminTheme.spacingSM),
                            ElevatedButton(
                              onPressed: _loadImages,
                              child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
                            ),
                          ],
                        ),
                      )
                    : _images.isEmpty
                        ? const Center(
                            child: Text(
                              'لا توجد صور مطابقة لمعايير البحث',
                              style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textMuted),
                            ),
                          )
                        : GridView.builder(
                            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 280,
                              mainAxisExtent: 310,
                              crossAxisSpacing: AdminTheme.spacingMD,
                              mainAxisSpacing: AdminTheme.spacingMD,
                            ),
                            itemCount: _images.length,
                            itemBuilder: (context, index) {
                              final item = _images[index];
                              return _buildStudentImageCard(item);
                            },
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentImageCard(StudentImageModel item) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
        side: const BorderSide(color: AdminTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AdminTheme.spacingMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar / Image
            Stack(
              children: [
                Container(
                  width: 96,
                  height: 110,
                  decoration: BoxDecoration(
                    color: AdminTheme.background,
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    border: Border.all(
                      color: item.status == ImageStatus.enrolled ? AdminTheme.success : AdminTheme.border,
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD - 1.5),
                    child: item.hasImage
                        ? Image.network(
                            item.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Icon(Icons.person_rounded, size: 40, color: AdminTheme.neutral),
                            ),
                          )
                        : const Center(
                            child: Icon(Icons.person_outline_rounded, size: 40, color: AdminTheme.neutral),
                          ),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: CircleAvatar(
                    radius: 11,
                    backgroundColor: AdminTheme.surface,
                    child: Icon(
                      item.status == ImageStatus.enrolled ? Icons.check_circle_rounded : Icons.pending_rounded,
                      size: 16,
                      color: item.status == ImageStatus.enrolled ? AdminTheme.success : AdminTheme.warning,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingSM),

            // Student Name & ID
            Text(
              item.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 13),
            ),
            Text(
              '${item.studentNumber} • ${item.departmentName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textMuted),
            ),
            const SizedBox(height: AdminTheme.spacingXS),

            // Quality Badge
            ImageQualityBadge(image: item),
            const Spacer(),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _openUploadDialog(item),
                  icon: const Icon(Icons.photo_camera_rounded, size: 14),
                  label: Text(
                    item.hasImage ? 'تحديث' : 'رفع صورة',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 11),
                  ),
                ),
                if (item.hasImage) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AdminTheme.error),
                    tooltip: 'حذف الصورة',
                    onPressed: () => _handleDeleteImage(item),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD, vertical: AdminTheme.spacingSM),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.15),
              radius: 16,
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: AdminTheme.spacingSM),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AdminTheme.textSecondary)),
                Text(
                  value,
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

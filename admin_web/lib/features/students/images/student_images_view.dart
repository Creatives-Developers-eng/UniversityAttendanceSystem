import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';
import 'widgets/image_quality_badge.dart';
import 'image_cropper_dialog.dart';

class StudentImagesView extends StatefulWidget {
  const StudentImagesView({super.key});

  @override
  State<StudentImagesView> createState() => _StudentImagesViewState();
}

class _StudentImagesViewState extends State<StudentImagesView> {
  bool _isLoading = false;
  String _searchQuery = '';

  // Mock Data
  final List<Map<String, dynamic>> _students = [
    {
      'id': '1',
      'number': '2024001',
      'name': 'أحمد محمد',
      'quality': ImageQuality.excellent,
      'hasImage': true,
    },
    {
      'id': '2',
      'number': '2024002',
      'name': 'سارة خالد',
      'quality': ImageQuality.acceptable,
      'hasImage': true,
    },
    {
      'id': '3',
      'number': '2024003',
      'name': 'عمر عبدالله',
      'quality': ImageQuality.missing,
      'hasImage': false,
    },
    {
      'id': '4',
      'number': '2024004',
      'name': 'فاطمة علي',
      'quality': ImageQuality.poor,
      'hasImage': true,
    },
  ];

  List<Map<String, dynamic>> get _filteredStudents {
    if (_searchQuery.isEmpty) return _students;
    return _students.where((s) => s['name'].toString().contains(_searchQuery) || s['number'].toString().contains(_searchQuery)).toList();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  void _openCropperDialog(Map<String, dynamic> student) async {
    final Uint8List? result = await showDialog<Uint8List?>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ImageCropperDialog(studentName: student['name']),
    );

    if (result != null) {
      // Mock updating the UI after successful upload
      setState(() {
        student['hasImage'] = true;
        student['quality'] = ImageQuality.excellent;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث الصورة المرجعية بنجاح'),
            backgroundColor: AdminTheme.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الصور المرجعية للطلاب',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: AdminTheme.spacingXS),
                    Text(
                      'إدارة وتحديث صور البصمة الحيوية للطلاب للتأكد من جودتها.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _refreshData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('تحديث القائمة'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                ),
              )
            ],
          ),
          const SizedBox(height: AdminTheme.spacingLG),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD),
            decoration: BoxDecoration(
              color: AdminTheme.surface,
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              border: Border.all(color: AdminTheme.border),
            ),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث برقم الطالب أو الاسم...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                icon: Icon(Icons.search_rounded, color: AdminTheme.textSecondary),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim();
                });
              },
            ),
          ),
          
          const SizedBox(height: AdminTheme.spacingLG),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AdminTheme.primary))
                : _filteredStudents.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
                            const SizedBox(height: AdminTheme.spacingMD),
                            const Text(
                              'لم يتم العثور على طلاب مطابقين للبحث',
                              style: TextStyle(fontSize: 16, color: AdminTheme.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 350,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: AdminTheme.spacingLG,
                          mainAxisSpacing: AdminTheme.spacingLG,
                        ),
                        itemCount: _filteredStudents.length,
                        itemBuilder: (context, index) {
                          final student = _filteredStudents[index];
                          return _buildStudentCard(student);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
        side: const BorderSide(color: AdminTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AdminTheme.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(AdminTheme.radiusMD)),
              ),
              child: student['hasImage']
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        // Mock an image using a generic icon since we don't have actual URLs
                        Center(
                          child: Icon(
                            Icons.account_circle_rounded,
                            size: 100,
                            color: AdminTheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        Positioned(
                          top: AdminTheme.spacingSM,
                          right: AdminTheme.spacingSM,
                          child: ImageQualityBadge(quality: student['quality']),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_off_rounded, size: 64, color: AdminTheme.textSecondary.withValues(alpha: 0.5)),
                        const SizedBox(height: AdminTheme.spacingSM),
                        const Text('لا توجد صورة', style: TextStyle(color: AdminTheme.textSecondary)),
                        const SizedBox(height: AdminTheme.spacingXS),
                        ImageQualityBadge(quality: student['quality']),
                      ],
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AdminTheme.spacingMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AdminTheme.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  student['number'],
                  style: const TextStyle(color: AdminTheme.textSecondary),
                ),
                const SizedBox(height: AdminTheme.spacingMD),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _openCropperDialog(student),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: Text(student['hasImage'] ? 'تحديث الصورة' : 'رفع صورة'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

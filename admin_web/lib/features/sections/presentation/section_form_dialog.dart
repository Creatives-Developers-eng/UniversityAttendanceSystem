import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';

class SectionFormDialog extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onSaved;

  const SectionFormDialog({
    super.key,
    this.initialData,
    required this.onSaved,
  });

  @override
  State<SectionFormDialog> createState() => _SectionFormDialogState();
}

class _SectionFormDialogState extends State<SectionFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _numberController;
  
  String? _selectedType;
  String? _selectedCourseId;
  String? _selectedSemesterId;
  String? _selectedTeacherId;
  
  // Mock Data
  final List<Map<String, String>> _types = [
    {'id': 'THEORETICAL', 'name': 'نظري'},
    {'id': 'PRACTICAL', 'name': 'عملي'},
  ];
  
  final List<Map<String, String>> _courses = [
    {'id': 'c1', 'name': 'مقدمة في علوم الحاسوب'},
    {'id': 'c2', 'name': 'أساسيات تقنية المعلومات'},
    {'id': 'c3', 'name': 'هندسة البرمجيات المتقدمة'},
  ];

  final List<Map<String, String>> _semesters = [
    {'id': 'sem1', 'name': 'الفصل الأول 2023-2024'},
    {'id': 'sem2', 'name': 'الفصل الثاني 2023-2024'},
  ];

  final List<Map<String, String>> _teachers = [
    {'id': 't1', 'name': 'د. أحمد عبدالله'},
    {'id': 't2', 'name': 'أ. سارة محمد'},
  ];

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(text: widget.initialData?['section_number'] ?? '');
    
    _selectedType = widget.initialData?['section_type'];
    _selectedCourseId = widget.initialData?['course_id'];
    _selectedSemesterId = widget.initialData?['semester_id'];
    _selectedTeacherId = widget.initialData?['teacher_id'];
    
    // Auto-select if new
    if (widget.initialData == null) {
      if (_types.isNotEmpty) _selectedType = _types.first['id'];
      if (_courses.isNotEmpty) _selectedCourseId = _courses.first['id'];
      if (_semesters.isNotEmpty) _selectedSemesterId = _semesters.first['id'];
      if (_teachers.isNotEmpty) _selectedTeacherId = _teachers.first['id'];
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onSaved({
        'section_number': _numberController.text.trim().toUpperCase(),
        'section_type': _selectedType,
        'course_id': _selectedCourseId,
        'semester_id': _selectedSemesterId,
        'teacher_id': _selectedTeacherId,
      });
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialData != null;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(AdminTheme.spacingXL),
        decoration: BoxDecoration(
          color: AdminTheme.surface,
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          boxShadow: AdminTheme.softShadow,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'تعديل بيانات الشعبة' : 'إضافة شعبة جديدة',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AdminTheme.textSecondary),
                    splashRadius: 24,
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),
              const Divider(color: AdminTheme.border),
              const SizedBox(height: AdminTheme.spacingMD),

              // Row 1: Section Number and Type
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section Number
                  Expanded(
                    child: TextFormField(
                      controller: _numberController,
                      decoration: InputDecoration(
                        labelText: 'رقم الشعبة',
                        hintText: 'مثال: S1 أو LAB-2',
                        prefixIcon: const Icon(Icons.meeting_room_rounded, color: AdminTheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'يرجى إدخال رقم الشعبة';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  
                  // Section Type
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedType,
                      decoration: InputDecoration(
                        labelText: 'نوع الشعبة',
                        prefixIcon: const Icon(Icons.category_rounded, color: AdminTheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                      ),
                      items: _types.map((type) {
                        return DropdownMenuItem<String>(
                          value: type['id'],
                          child: Text(type['name']!),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'مطلوب';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Row 2: Course and Semester
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Course
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedCourseId,
                      decoration: InputDecoration(
                        labelText: 'المقرر الدراسي',
                        prefixIcon: const Icon(Icons.menu_book_rounded, color: AdminTheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                      ),
                      items: _courses.map((c) {
                        return DropdownMenuItem<String>(
                          value: c['id'],
                          child: Text(c['name']!),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCourseId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'يرجى اختيار المقرر';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  
                  // Semester
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedSemesterId,
                      decoration: InputDecoration(
                        labelText: 'الفصل الدراسي',
                        prefixIcon: const Icon(Icons.date_range_rounded, color: AdminTheme.primary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                      ),
                      items: _semesters.map((s) {
                        return DropdownMenuItem<String>(
                          value: s['id'],
                          child: Text(s['name']!),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedSemesterId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'مطلوب';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingMD),

              // Teacher
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedTeacherId,
                decoration: InputDecoration(
                  labelText: 'المدرس (اختياري)',
                  hintText: 'إسناد مدرس لهذه الشعبة',
                  prefixIcon: const Icon(Icons.person_outline_rounded, color: AdminTheme.primary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                  ),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('بدون مدرس حالياً', style: TextStyle(color: AdminTheme.textSecondary)),
                  ),
                  ..._teachers.map((t) {
                    return DropdownMenuItem<String>(
                      value: t['id'],
                      child: Text(t['name']!),
                    );
                  })
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedTeacherId = value;
                  });
                },
              ),
              
              const SizedBox(height: AdminTheme.spacingXL),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      foregroundColor: AdminTheme.textSecondary,
                    ),
                    child: const Text('إلغاء'),
                  ),
                  const SizedBox(width: AdminTheme.spacingSM),
                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_rounded),
                    label: Text(isEditing ? 'حفظ التعديلات' : 'إضافة الشعبة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      foregroundColor: AdminTheme.surface,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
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
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../../app/theme.dart';
import 'models/import_row_model.dart';
import 'services/batch_import_service.dart';
import 'import_preview_table.dart';

/// StudentImportView: Stepper-based Batch CSV/Excel Ingestion & Validation View
class StudentImportView extends StatefulWidget {
  final BatchImportService? service;
  final VoidCallback? onImportCompleted;

  const StudentImportView({
    super.key,
    this.service,
    this.onImportCompleted,
  });

  @override
  State<StudentImportView> createState() => _StudentImportViewState();
}

class _StudentImportViewState extends State<StudentImportView> {
  late final BatchImportService _service;
  int _currentStep = 0; // 0: Upload, 1: Preview & Validate, 2: Result

  String? _fileName;
  List<ImportStudentRow> _parsedRows = [];
  ImportValidationSummary _summary = const ImportValidationSummary(totalRows: 0, validRows: 0, invalidRows: 0);

  bool _isProcessing = false;
  String? _errorMessage;
  int _importedSuccessCount = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? BatchImportService();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        _fileName = file.name;

        if (file.bytes != null) {
          final content = utf8.decode(file.bytes!);
          _processCsvText(content);
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر قراءة الملف: $e';
      });
    }
  }

  void _loadSampleData() {
    _fileName = 'sample_students.csv';
    final sample = _service.getSampleCsvTemplate();
    _processCsvText(sample);
  }

  void _processCsvText(String content) {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final rows = _service.parseCsvContent(content);
      final summary = _service.generateSummary(rows);

      setState(() {
        _parsedRows = rows;
        _summary = summary;
        _currentStep = 1; // Move to preview step
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء معالجة الملف: $e';
        _isProcessing = false;
      });
    }
  }

  Future<void> _executeImport() async {
    final validRows = _parsedRows.where((r) => r.isValid).toList();
    if (validRows.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.executeBatchImport(validRows);
      final count = (result['imported_count'] as num?)?.toInt() ?? validRows.length;

      setState(() {
        _importedSuccessCount = count;
        _currentStep = 2; // Move to complete step
        _isProcessing = false;
      });

      widget.onImportCompleted?.call();
    } catch (e) {
      setState(() {
        _errorMessage = 'تعذر تنفيذ الاستيراد: $e';
        _isProcessing = false;
      });
    }
  }

  void _resetImport() {
    setState(() {
      _currentStep = 0;
      _fileName = null;
      _parsedRows = [];
      _summary = const ImportValidationSummary(totalRows: 0, validRows: 0, invalidRows: 0);
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'استيراد كشوفات الطلاب بالدفعات (Batch CSV Import)',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'رفع كشوفات الطلاب بصيغة CSV/Excel والتحقق الآلي من الأخطاء والتكرار قبل الاستيراد',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      color: AdminTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              if (_currentStep > 0)
                OutlinedButton.icon(
                  onPressed: _resetImport,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('رفع ملف جديد', style: TextStyle(fontFamily: 'Cairo')),
                ),
            ],
          ),
          const SizedBox(height: AdminTheme.spacingMD),

          // Stepper Indicators
          _buildStepIndicators(),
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
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: AdminTheme.error, size: 20),
                  const SizedBox(width: AdminTheme.spacingSM),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(fontFamily: 'Cairo', color: AdminTheme.error, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          // Step Body
          Expanded(
            child: _isProcessing
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AdminTheme.primary),
                        SizedBox(height: AdminTheme.spacingMD),
                        Text('جاري فحص ومطابقة بيانات الكشف...', style: TextStyle(fontFamily: 'Cairo', color: AdminTheme.textSecondary)),
                      ],
                    ),
                  )
                : _currentStep == 0
                    ? _buildUploadStep()
                    : _currentStep == 1
                        ? _buildPreviewStep()
                        : _buildSuccessStep(),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicators() {
    return Row(
      children: [
        _buildStepBadge(stepNum: 1, title: 'اختيار ورفع الملف', isActive: _currentStep == 0, isDone: _currentStep > 0),
        Expanded(child: Container(height: 2, color: _currentStep > 0 ? AdminTheme.primary : AdminTheme.border)),
        _buildStepBadge(stepNum: 2, title: 'المعاينة والتحقق من الأخطاء', isActive: _currentStep == 1, isDone: _currentStep > 1),
        Expanded(child: Container(height: 2, color: _currentStep > 1 ? AdminTheme.primary : AdminTheme.border)),
        _buildStepBadge(stepNum: 3, title: 'اكتمال الاستيراد والتسجيل', isActive: _currentStep == 2, isDone: _currentStep == 2),
      ],
    );
  }

  Widget _buildStepBadge({
    required int stepNum,
    required String title,
    required bool isActive,
    required bool isDone,
  }) {
    final color = isActive ? AdminTheme.primary : (isDone ? AdminTheme.success : AdminTheme.neutral);
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: color.withValues(alpha: isActive ? 0.2 : 0.1),
          child: isDone
              ? const Icon(Icons.check_rounded, size: 14, color: AdminTheme.success)
              : Text('$stepNum', style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ),
        const SizedBox(width: AdminTheme.spacingSM),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? AdminTheme.textPrimary : AdminTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildUploadStep() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
        side: const BorderSide(color: AdminTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AdminTheme.spacingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Upload Box Area
            InkWell(
              onTap: _pickFile,
              borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                decoration: BoxDecoration(
                  color: AdminTheme.primary.withValues(alpha: 0.03),
                  borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                  border: Border.all(color: AdminTheme.primary.withValues(alpha: 0.3), width: 1.5),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: AdminTheme.primary.withValues(alpha: 0.1),
                      child: const Icon(Icons.cloud_upload_rounded, size: 36, color: AdminTheme.primary),
                    ),
                    const SizedBox(height: AdminTheme.spacingMD),
                    const Text(
                      'اسحب وأفلت ملف كشف الطلاب هنا، أو انقر للاختيار',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AdminTheme.spacingXS),
                    const Text(
                      'الملفات المدعومة: CSV (Comma Separated Values)',
                      style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AdminTheme.textSecondary),
                    ),
                    const SizedBox(height: AdminTheme.spacingLG),
                    ElevatedButton.icon(
                      key: const Key('pick_file_btn'),
                      onPressed: _pickFile,
                      icon: const Icon(Icons.folder_open_rounded, size: 18),
                      label: const Text('اختيار ملف من الجهاز', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AdminTheme.spacingLG),

            // Download Sample & Quick Test Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const Key('load_sample_csv_btn'),
                  onPressed: _loadSampleData,
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                  label: const Text('تجربة كشف عينة توضيحي (Demo CSV)', style: TextStyle(fontFamily: 'Cairo')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // File Info Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD, vertical: AdminTheme.spacingSM),
          decoration: BoxDecoration(
            color: AdminTheme.surface,
            borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
            border: Border.all(color: AdminTheme.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.description_rounded, color: AdminTheme.primary, size: 20),
                  const SizedBox(width: AdminTheme.spacingSM),
                  Text(
                    'الملف المرفوع: ${_fileName ?? "كشف الطلاب"}',
                    style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ],
              ),
              Row(
                children: [
                  OutlinedButton(
                    onPressed: _resetImport,
                    child: const Text('إلغاء ورفع ملف آخر', style: TextStyle(fontFamily: 'Cairo')),
                  ),
                  const SizedBox(width: AdminTheme.spacingMD),
                  ElevatedButton.icon(
                    key: const Key('confirm_import_btn'),
                    onPressed: _summary.canProceedToImport ? _executeImport : null,
                    icon: const Icon(Icons.save_alt_rounded, size: 18),
                    label: Text(
                      'تأكيد استيراد ${_summary.validRows} طالب',
                      style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AdminTheme.spacingMD),

        // Preview Table Component
        Expanded(
          child: ImportPreviewTable(
            rows: _parsedRows,
            summary: _summary,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessStep() {
    return Center(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
          side: const BorderSide(color: AdminTheme.border),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.all(AdminTheme.spacingXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: AdminTheme.successLight,
                child: Icon(Icons.check_circle_rounded, size: 48, color: AdminTheme.success),
              ),
              const SizedBox(height: AdminTheme.spacingMD),
              const Text(
                'تم استيراد كشف الطلاب بنجاح!',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: AdminTheme.spacingSM),
              Text(
                'تم إنشاء وتحديث $_importedSuccessCount حساب طالب في قاعدة بيانات النظام الجامعي بنجاح.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AdminTheme.textSecondary),
              ),
              const SizedBox(height: AdminTheme.spacingLG),
              ElevatedButton.icon(
                key: const Key('import_another_file_btn'),
                onPressed: _resetImport,
                icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                label: const Text('استيراد كشف آخر', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

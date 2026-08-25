import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:admin_web/app/theme.dart';
import 'import_preview_table.dart';

class StudentImportView extends StatefulWidget {
  const StudentImportView({super.key});

  @override
  State<StudentImportView> createState() => _StudentImportViewState();
}

class _StudentImportViewState extends State<StudentImportView> {
  int _currentStep = 0;
  
  bool _isLoading = false;
  String? _errorMessage;
  
  String? _fileName;
  List<List<dynamic>> _parsedData = [];
  
  int _successCount = 0;
  int _errorCount = 0;

  Future<void> _pickFile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (file != null) {
        final Uint8List fileBytes = await file.readAsBytes();
        final String fileName = file.name;
        
        // Decode bytes to string
        final String csvString = utf8.decode(fileBytes);
        
        // Parse CSV
        final List<List<dynamic>> csvTable = const CsvToListConverter().convert(csvString);
        
        if (csvTable.isEmpty || csvTable.length < 2) {
          throw Exception('الملف فارغ أو لا يحتوي على بيانات صحيحة');
        }

        setState(() {
          _fileName = fileName;
          _parsedData = csvTable;
          _currentStep = 1; // Move to preview step
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء قراءة الملف: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _uploadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulate network request to backend
      await Future.delayed(const Duration(seconds: 2));
      
      // Calculate errors (Mock validation)
      int errors = 0;
      for (int i = 1; i < _parsedData.length; i++) {
        final row = _parsedData[i];
        if (row.isEmpty || row.length < 2) {
          errors++;
        } else {
          final number = row[0].toString().trim();
          final name = row[1].toString().trim();
          if (number.isEmpty || name.isEmpty) {
            errors++;
          }
        }
      }

      setState(() {
        _errorCount = errors;
        _successCount = (_parsedData.length - 1) - errors;
        _currentStep = 2; // Move to results step
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ أثناء الاتصال بالخادم';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _reset() {
    setState(() {
      _currentStep = 0;
      _fileName = null;
      _parsedData = [];
      _successCount = 0;
      _errorCount = 0;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'استيراد الطلاب بالدفعات',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXS),
          const Text(
            'رفع ملفات CSV واستيراد كشوفات الطلاب والتأكد من صحتها.',
            style: TextStyle(
              fontSize: 14,
              color: AdminTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AdminTheme.spacingXL),
          
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(AdminTheme.spacingMD),
              margin: const EdgeInsets.only(bottom: AdminTheme.spacingLG),
              decoration: BoxDecoration(
                color: AdminTheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                border: Border.all(color: AdminTheme.error.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: AdminTheme.error),
                  const SizedBox(width: AdminTheme.spacingMD),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AdminTheme.error, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AdminTheme.surface,
                borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                border: Border.all(color: AdminTheme.border),
                boxShadow: AdminTheme.softShadow,
              ),
              child: Stepper(
                type: StepperType.horizontal,
                currentStep: _currentStep,
                controlsBuilder: (context, details) => const SizedBox.shrink(), // Custom controls in steps
                steps: [
                  Step(
                    title: const Text('رفع الملف'),
                    isActive: _currentStep >= 0,
                    state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                    content: _buildUploadStep(),
                  ),
                  Step(
                    title: const Text('المعاينة والتحقق'),
                    isActive: _currentStep >= 1,
                    state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                    content: _buildPreviewStep(),
                  ),
                  Step(
                    title: const Text('النتائج'),
                    isActive: _currentStep >= 2,
                    state: _currentStep == 2 ? StepState.complete : StepState.indexed,
                    content: _buildResultsStep(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadStep() {
    return Column(
      children: [
        const SizedBox(height: AdminTheme.spacingLG),
        InkWell(
          onTap: _isLoading ? null : _pickFile,
          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AdminTheme.spacingXL * 2),
            decoration: BoxDecoration(
              color: AdminTheme.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              border: Border.all(
                color: AdminTheme.primary.withValues(alpha: 0.3),
                width: 2,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                if (_isLoading)
                  const CircularProgressIndicator(color: AdminTheme.primary)
                else ...[
                  const Icon(Icons.upload_file_rounded, size: 64, color: AdminTheme.primary),
                  const SizedBox(height: AdminTheme.spacingMD),
                  const Text(
                    'اختر ملف CSV لرفعه',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AdminTheme.spacingXS),
                  const Text(
                    'يجب أن يحتوي الملف على رأس (Header) يتضمن الأعمدة المطلوبة.',
                    style: TextStyle(color: AdminTheme.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewStep() {
    if (_parsedData.isEmpty) return const SizedBox.shrink();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.insert_drive_file_rounded, color: AdminTheme.textSecondary),
            const SizedBox(width: AdminTheme.spacingSM),
            Text(
              'الملف: $_fileName (${_parsedData.length - 1} سجل)',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        const SizedBox(height: AdminTheme.spacingMD),
        
        SizedBox(
          height: 300,
          child: ImportPreviewTable(csvData: _parsedData),
        ),
        
        const SizedBox(height: AdminTheme.spacingLG),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              onPressed: _isLoading ? null : _reset,
              child: const Text('إلغاء وإعادة الرفع'),
            ),
            const SizedBox(width: AdminTheme.spacingMD),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _uploadData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.primary,
                foregroundColor: Colors.white,
              ),
              icon: _isLoading 
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.cloud_upload_rounded),
              label: Text(_isLoading ? 'جاري المعالجة...' : 'تأكيد واستيراد البيانات'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultsStep() {
    return Column(
      children: [
        const SizedBox(height: AdminTheme.spacingLG),
        const Icon(Icons.check_circle_outline_rounded, size: 80, color: AdminTheme.success),
        const SizedBox(height: AdminTheme.spacingMD),
        const Text(
          'تم الانتهاء من عملية الاستيراد',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AdminTheme.textPrimary),
        ),
        const SizedBox(height: AdminTheme.spacingXL),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildResultCard('الناجحة', _successCount, AdminTheme.success, Icons.check_circle_rounded),
            const SizedBox(width: AdminTheme.spacingLG),
            _buildResultCard('بها أخطاء', _errorCount, AdminTheme.error, Icons.error_rounded),
          ],
        ),
        
        const SizedBox(height: AdminTheme.spacingXL),
        ElevatedButton(
          onPressed: _reset,
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminTheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingXL, vertical: AdminTheme.spacingMD),
          ),
          child: const Text('استيراد ملف جديد'),
        ),
      ],
    );
  }
  
  Widget _buildResultCard(String title, int count, Color color, IconData icon) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: AdminTheme.spacingSM),
          Text(
            count.toString(),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

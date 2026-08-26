/// Status of a parsed student import row
enum ImportRowStatus {
  valid,
  invalid,
  imported,
  failed,
}

/// Represents a single student row parsed from CSV / Excel file
class ImportStudentRow {
  final int rowNumber;
  final String studentNumber;
  final String fullName;
  final String email;
  final String phone;
  final String departmentCode;
  final int level;
  final List<String> validationErrors;
  final ImportRowStatus status;

  const ImportStudentRow({
    required this.rowNumber,
    required this.studentNumber,
    required this.fullName,
    required this.email,
    this.phone = '',
    required this.departmentCode,
    this.level = 1,
    this.validationErrors = const [],
    this.status = ImportRowStatus.valid,
  });

  bool get isValid => validationErrors.isEmpty && status != ImportRowStatus.invalid;

  ImportStudentRow copyWith({
    int? rowNumber,
    String? studentNumber,
    String? fullName,
    String? email,
    String? phone,
    String? departmentCode,
    int? level,
    List<String>? validationErrors,
    ImportRowStatus? status,
  }) {
    return ImportStudentRow(
      rowNumber: rowNumber ?? this.rowNumber,
      studentNumber: studentNumber ?? this.studentNumber,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      departmentCode: departmentCode ?? this.departmentCode,
      level: level ?? this.level,
      validationErrors: validationErrors ?? this.validationErrors,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toStudentData() {
    return {
      'student_number': studentNumber,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'department_code': departmentCode,
      'level': level,
      'is_active': true,
    };
  }
}

/// Summary metrics of a batch validation process
class ImportValidationSummary {
  final int totalRows;
  final int validRows;
  final int invalidRows;
  final int duplicateCount;
  final List<String> globalErrors;

  const ImportValidationSummary({
    required this.totalRows,
    required this.validRows,
    required this.invalidRows,
    this.duplicateCount = 0,
    this.globalErrors = const [],
  });

  bool get canProceedToImport => totalRows > 0 && validRows > 0;
  double get validityRate => totalRows > 0 ? (validRows / totalRows) : 0.0;
}

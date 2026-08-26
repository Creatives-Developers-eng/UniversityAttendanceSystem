import 'dart:typed_data';

/// Stub implementation for non-web environments (tests, VM)
void downloadCsvImpl(String content, String fileName) {
  // No-op in test/VM environment
}

void downloadPdfImpl(Uint8List bytes, String fileName) {
  // No-op in test/VM environment
}

import 'dart:typed_data';
import 'file_download_stub.dart'
    if (dart.library.html) 'file_download_web.dart';

/// Universal File Download Helper for Admin Web
class FileDownloadHelper {
  /// Downloads a CSV string as a real file to the user's browser/device
  static void downloadCsv({
    required String content,
    required String fileName,
  }) {
    downloadCsvImpl(content, fileName);
  }

  /// Downloads PDF bytes as a real file to the user's browser/device
  static void downloadPdf({
    required Uint8List bytes,
    required String fileName,
  }) {
    downloadPdfImpl(bytes, fileName);
  }
}

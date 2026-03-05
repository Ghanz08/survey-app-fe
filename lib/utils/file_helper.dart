import '../config/api_config.dart';

class FileHelper {
  /// Convert backend file path to accessible URL
  static String getFileUrl(String? filePath) {
    if (filePath == null || filePath.isEmpty) {
      return '';
    }

    // Already full URL
    if (filePath.startsWith('http://') || filePath.startsWith('https://')) {
      return filePath;
    }

    // Remove absolute server path if exists
    String cleanPath = filePath;

    // Handle absolute path: /Users/.../src/uploads/... -> /uploads/...
    if (filePath.contains('/src/uploads/')) {
      cleanPath = '/uploads/${filePath.split('/src/uploads/').last}';
    }
    // Handle relative path: src/uploads/... -> /uploads/...
    else if (filePath.startsWith('src/uploads/')) {
      cleanPath = '/${filePath.substring(4)}'; // Remove 'src/' prefix
    }
    // Already starts with /uploads/
    else if (filePath.startsWith('/uploads/')) {
      cleanPath = filePath;
    }
    // Default: add /uploads/ prefix
    else {
      cleanPath = '/uploads/$filePath';
    }

    return '${ApiConfig.baseUrl}$cleanPath';
  }

  /// Get file name from path
  static String getFileName(String? filePath) {
    if (filePath == null || filePath.isEmpty) {
      return 'Unknown';
    }
    return filePath.split('/').last;
  }
}

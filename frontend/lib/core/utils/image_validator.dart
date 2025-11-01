import 'package:ai_image_editor/core/config/app_config.dart';

/// Image validation utility
class ImageValidator {
  ImageValidator._();

  /// Validate image file
  static String? validateImage({
    required String fileName,
    required int fileSizeBytes,
  }) {
    // Check file extension
    final extension = fileName.split('.').last.toLowerCase();
    if (!AppConfig.allowedImageExtensions.contains(extension)) {
      return 'Invalid file type. Allowed types: ${AppConfig.allowedImageExtensions.join(", ")}';
    }

    // Check file size
    if (fileSizeBytes > AppConfig.maxImageSizeBytes) {
      const maxSizeMB = AppConfig.maxImageSizeBytes / (1024 * 1024);
      return 'File size exceeds ${maxSizeMB.toStringAsFixed(0)} MB limit';
    }

    return null;
  }

  /// Get human-readable file size
  static String getFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}


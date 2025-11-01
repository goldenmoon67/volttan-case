import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  static String get baseUrl {
    // Try to get BASE_URL from dotenv (from .env file)
    String? baseUrlFromEnv;
    try {
      if (dotenv.isInitialized) {
        baseUrlFromEnv = dotenv.env['BASE_URL'];
      }
    } catch (e) {
      // dotenv not initialized or error, continue to next option
    }

    // If not found, try to get from dart-define (build-time environment variable)
    if (baseUrlFromEnv == null || baseUrlFromEnv.isEmpty) {
      final baseUrlFromDefine = const String.fromEnvironment('BASE_URL');
      if (baseUrlFromDefine.isNotEmpty) {
        baseUrlFromEnv = baseUrlFromDefine;
      }
    }

    // If still not found, throw error
    if (baseUrlFromEnv == null || baseUrlFromEnv.isEmpty) {
      throw StateError(
        'BASE_URL is not set. '
        'Please set BASE_URL either in .env file or as a build-time environment variable (--dart-define=BASE_URL=...).',
      );
    }

    return baseUrlFromEnv;
  }

  static const String apiPrefix = '/api';
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 300);

  static const int maxImageSizeBytes = 10 * 1024 * 1024;
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
  ];

  static const Duration pollingInterval = Duration(seconds: 5);
  static const Duration maxPollingDuration = Duration(minutes: 5);

  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  static const String appName = 'AI Image Editor';
  static const String version = '1.0.0';
}

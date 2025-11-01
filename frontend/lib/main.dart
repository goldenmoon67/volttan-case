import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:ai_image_editor/core/di/injection.dart';
import 'package:ai_image_editor/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env file (optional - will use dart-define as fallback)
  // Note: In Flutter web, .env must be in assets folder to be accessible
  // For local development, use: flutter run -d chrome --dart-define=BASE_URL=http://localhost:8000
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    // .env file not found or not accessible, will use dart-define instead
    debugPrint('⚠️ .env file not found or not accessible, using --dart-define=BASE_URL=...');
  }

  await EasyLocalization.ensureInitialized();

  await Injection.init();

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('tr', 'TR'),
      ],
      path: 'assets/translations',
      useOnlyLangCode: true,
      fallbackLocale: const Locale('en', 'US'),
      startLocale: const Locale('en', 'US'),
      child: const App(),
    ),
  );
}

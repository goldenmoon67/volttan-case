import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ai_image_editor/core/localization/app_localizations.dart';

/// State for locale management
class LocaleState {
  const LocaleState({required this.locale});

  final Locale locale;

  LocaleState copyWith({Locale? locale}) {
    return LocaleState(locale: locale ?? this.locale);
  }
}

/// Cubit for managing application locale
class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleState(locale: Locale('en', 'US'))) {
    _loadLocale();
  }

  static const String _localeKey = 'selected_locale';

  /// Load saved locale from storage
  Future<void> _loadLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localeCode = prefs.getString(_localeKey);
      if (localeCode != null) {
        final locale = Locale(localeCode);
        emit(LocaleState(locale: locale));
        // Sync will be handled in app.dart via BlocBuilder
      }
    } catch (e) {
      // Use default locale if loading fails
    }
  }

  /// Change locale
  Future<void> changeLocale(AppLocale appLocale, BuildContext? context) async {
    // Save to preferences first
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, appLocale.locale.languageCode);
    } catch (e) {
      // Continue even if saving fails
    }
    
    // Update easy_localization FIRST and wait for it to complete
    // This ensures context.localizationDelegates are updated before MaterialApp rebuild
    if (context != null && context.mounted) {
      await context.setLocale(appLocale.locale);
    }
    
    // Emit state change AFTER easy_localization is updated
    // This triggers MaterialApp rebuild with the new locale
    emit(LocaleState(locale: appLocale.locale));
  }

  /// Get current app locale
  AppLocale get currentAppLocale {
    return AppLocale.fromLocale(state.locale);
  }
}


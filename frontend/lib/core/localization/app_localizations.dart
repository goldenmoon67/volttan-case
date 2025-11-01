// DO NOT EDIT. This is code generated via package:easy_localization/generate.dart

import 'package:flutter/material.dart';
import 'locale_keys.g.dart';

/// Supported locales
enum AppLocale {
  turkish(Locale('tr', 'TR'), LocaleKeys.languages_tr),
  english(Locale('en', 'US'), LocaleKeys.languages_en);

  const AppLocale(this.locale, this.displayNameKey);

  final Locale locale;
  final String displayNameKey;

  static AppLocale fromLocale(Locale locale) {
    return AppLocale.values.firstWhere(
      (appLocale) => appLocale.locale.languageCode == locale.languageCode,
      orElse: () => AppLocale.english,
    );
  }
}

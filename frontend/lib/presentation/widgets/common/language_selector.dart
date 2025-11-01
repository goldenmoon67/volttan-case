import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/app_localizations.dart';
import 'package:ai_image_editor/presentation/bloc/locale/locale_cubit.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, LocaleState>(
      builder: (context, state) {
        final currentLocale = AppLocale.fromLocale(state.locale);

        return PopupMenuButton<AppLocale>(
          icon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language, size: 20),
              const SizedBox(width: AppTheme.spacingXs),
              Text(
                currentLocale.displayNameKey.tr(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          itemBuilder: (context) => AppLocale.values.map((locale) {
            return PopupMenuItem<AppLocale>(
              value: locale,
              child: Row(
                children: [
                  if (currentLocale == locale)
                    const Icon(
                      Icons.check,
                      size: 18,
                      color: AppTheme.primaryColor,
                    )
                  else
                    const SizedBox(width: 18),
                  const SizedBox(width: AppTheme.spacingSm),
                  Text(locale.displayNameKey.tr()),
                ],
              ),
            );
          }).toList(),
          onSelected: (locale) async {
            await context.read<LocaleCubit>().changeLocale(locale, context);
          },
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/presentation/bloc/job_creation/job_creation_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';

class HomeProcessingCard extends StatelessWidget {
  const HomeProcessingCard({
    super.key,
    required this.state,
  });

  final JobCreationState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppTheme.spacingMd),
            Text(
              LocaleKeys.homeScreen_processingMessage.tr(),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppTheme.spacingSm),
            Text(
              LocaleKeys.homeScreen_processingDescription.tr(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (state.currentJob != null) ...[
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                'Job ID: ${state.currentJob!.id}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}


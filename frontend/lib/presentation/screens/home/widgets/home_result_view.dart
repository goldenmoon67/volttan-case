import 'package:flutter/material.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/core/config/app_config.dart';
import 'package:ai_image_editor/presentation/bloc/job_creation/job_creation_state.dart';
import 'package:ai_image_editor/presentation/widgets/image/before_after_slider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';

class HomeResultView extends StatelessWidget {
  const HomeResultView({
    super.key,
    required this.state,
    required this.onDownloadImage,
    required this.onResetForm,
    required this.onViewHistory,
  });

  final JobCreationState state;
  final Function(String url) onDownloadImage;
  final VoidCallback onResetForm;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final job = state.currentJob!;

    final originalImageUrl = job.originalImagePath.startsWith('http')
        ? job.originalImagePath
        : job.originalImagePath.startsWith('/')
            ? '${AppConfig.baseUrl}${job.originalImagePath}'
            : '${AppConfig.baseUrl}/${job.originalImagePath}';

    final resultImageUrl = job.resultImageUrl != null
        ? (job.resultImageUrl!.startsWith('http')
            ? job.resultImageUrl!
            : '${AppConfig.baseUrl}/${job.resultImageUrl!}')
        : originalImageUrl;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: AppTheme.successColor,
                        size: 32,
                      ),
                      const SizedBox(width: AppTheme.spacingMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocaleKeys.homeScreen_imageEditedSuccessfully
                                  .tr(),
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppTheme.spacingXs),
                            Text(
                              job.prompt,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingXl),
                  BeforeAfterSlider(
                    beforeImageUrl: originalImageUrl,
                    afterImageUrl: resultImageUrl,
                    height: 500,
                  ),
                  const SizedBox(height: AppTheme.spacingLg),
                  Wrap(
                    spacing: AppTheme.spacingMd,
                    runSpacing: AppTheme.spacingMd,
                    children: [
                      ElevatedButton.icon(
                        onPressed: job.resultImageUrl != null
                            ? () => onDownloadImage(resultImageUrl)
                            : null,
                        icon: const Icon(Icons.download),
                        label: Text(
                          LocaleKeys.homeScreen_downloadEditedImage.tr(),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onResetForm,
                        icon: const Icon(Icons.add),
                        label:
                            Text(LocaleKeys.homeScreen_editAnotherImage.tr()),
                      ),
                      OutlinedButton.icon(
                        onPressed: onViewHistory,
                        icon: const Icon(Icons.history),
                        label: Text(LocaleKeys.homeScreen_viewHistory.tr()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

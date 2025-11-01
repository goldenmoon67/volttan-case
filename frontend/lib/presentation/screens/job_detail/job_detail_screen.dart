import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/core/config/app_config.dart';
import 'package:ai_image_editor/core/utils/date_formatter.dart';
import 'package:ai_image_editor/core/utils/url_launcher_helper.dart';
import 'package:ai_image_editor/presentation/widgets/job/job_status_badge.dart';
import 'package:ai_image_editor/presentation/widgets/image/before_after_slider.dart';
import 'package:ai_image_editor/presentation/screens/job_detail/widgets/job_detail_info_row.dart';

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({
    super.key,
    required this.job,
  });

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    final originalImageUrl = job.originalImagePath.startsWith('http')
        ? job.originalImagePath
        : job.originalImagePath.startsWith('/')
            ? '${AppConfig.baseUrl}${job.originalImagePath}'
            : '${AppConfig.baseUrl}/${job.originalImagePath}';

    final resultImageUrl = job.resultImageUrl != null
        ? (job.resultImageUrl!.startsWith('http')
            ? job.resultImageUrl!
            : job.resultImageUrl!.startsWith('/')
                ? '${AppConfig.baseUrl}${job.resultImageUrl!}'
                : '${AppConfig.baseUrl}/${job.resultImageUrl!}')
        : originalImageUrl;

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.jobDetail_jobDetails.tr()),
        actions: [
          if (job.isCompleted && job.resultImageUrl != null)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () => _downloadImage(resultImageUrl),
              tooltip: LocaleKeys.common_download.tr(),
            ),
          const SizedBox(width: AppTheme.spacingMd),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                LocaleKeys.jobDetail_prompt.tr(),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            JobStatusBadge(status: job.status),
                          ],
                        ),
                        const SizedBox(height: AppTheme.spacingSm),
                        Text(
                          job.prompt,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: AppTheme.spacingMd),
                        const Divider(),
                        const SizedBox(height: AppTheme.spacingMd),
                        JobDetailInfoRow(
                          label: LocaleKeys.jobDetail_createdAt.tr(),
                          value: DateFormatter.formatDateTime(job.createdAt),
                        ),
                        if (job.updatedAt != null) ...[
                          const SizedBox(height: AppTheme.spacingSm),
                          JobDetailInfoRow(
                            label: LocaleKeys.jobDetail_updatedAt.tr(),
                            value: DateFormatter.formatDateTime(job.updatedAt!),
                          ),
                        ],
                        const SizedBox(height: AppTheme.spacingSm),
                        JobDetailInfoRow(
                          label: LocaleKeys.jobDetail_jobId.tr(),
                          value: job.id,
                        ),
                        if (job.falRequestId != null) ...[
                          const SizedBox(height: AppTheme.spacingSm),
                          JobDetailInfoRow(
                            label: LocaleKeys.jobDetail_falRequestId.tr(),
                            value: job.falRequestId!,
                          ),
                        ],
                        if (job.isFailed && job.errorMessage != null) ...[
                          const SizedBox(height: AppTheme.spacingMd),
                          const Divider(),
                          const SizedBox(height: AppTheme.spacingMd),
                          Container(
                            padding: const EdgeInsets.all(AppTheme.spacingMd),
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor.withValues(alpha: 0.1),
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusMd),
                              border: Border.all(
                                color:
                                    AppTheme.errorColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: AppTheme.errorColor,
                                      size: 20,
                                    ),
                                    const SizedBox(width: AppTheme.spacingSm),
                                    Text(
                                      LocaleKeys.jobDetail_errorMessage.tr(),
                                      style: const TextStyle(
                                        color: AppTheme.errorColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppTheme.spacingSm),
                                Text(
                                  job.errorMessage!,
                                  style: const TextStyle(
                                    color: AppTheme.errorColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLg),
                if (job.isCompleted) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocaleKeys.jobDetail_beforeAndAfter.tr(),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppTheme.spacingMd),
                          BeforeAfterSlider(
                            beforeImageUrl: originalImageUrl,
                            afterImageUrl: resultImageUrl,
                            height: 500,
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (job.isInProgress) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingXl),
                      child: Column(
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: AppTheme.spacingMd),
                          Text(
                            LocaleKeys.homeScreen_processing.tr(),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppTheme.spacingSm),
                          Text(
                            LocaleKeys.homeScreen_processingDescription.tr(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            LocaleKeys.jobDetail_originalImage.tr(),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppTheme.spacingMd),
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusLg),
                            child: Image.network(
                              originalImageUrl,
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _downloadImage(String url) {
    final fileName = 'edited_${DateTime.now().millisecondsSinceEpoch}.jpg';
    UrlLauncherHelper.downloadImage(url, fileName);
  }
}

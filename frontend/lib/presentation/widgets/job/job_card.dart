import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/core/config/app_config.dart';
import 'package:ai_image_editor/core/utils/date_formatter.dart';
import 'package:ai_image_editor/presentation/widgets/job/job_status_badge.dart';

class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.job,
    this.onTap,
    this.onDelete,
  });

  final JobModel job;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final imageUrl = job.isCompleted
        ? job.resultImageUrl!
        : '${AppConfig.baseUrl}/${job.originalImagePath}';

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppTheme.borderColor,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppTheme.borderColor,
                      child: const Icon(
                        Icons.image_not_supported,
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            job.prompt,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingSm),
                        JobStatusBadge(status: job.status),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingSm),
                    Text(
                      DateFormatter.getRelativeTime(job.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (job.isFailed && job.errorMessage != null) ...[
                      const SizedBox(height: AppTheme.spacingSm),
                      Text(
                        job.errorMessage!,
                        style: const TextStyle(
                          color: AppTheme.errorColor,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (job.isInProgress) ...[
                      const SizedBox(height: AppTheme.spacingSm),
                      const LinearProgressIndicator(),
                    ],
                  ],
                ),
              ),
              if (onDelete != null) ...[
                const SizedBox(width: AppTheme.spacingSm),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                  color: AppTheme.errorColor,
                  iconSize: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

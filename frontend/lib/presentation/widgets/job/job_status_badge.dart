import 'package:flutter/material.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';

class JobStatusBadge extends StatelessWidget {
  const JobStatusBadge({
    super.key,
    required this.status,
    this.showIcon = true,
  });

  final JobStatus status;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    final config = _getStatusConfig(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingSm,
        vertical: AppTheme.spacingXs,
      ),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(
          color: config.color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              config.icon,
              size: 14,
              color: config.color,
            ),
            const SizedBox(width: AppTheme.spacingXs),
          ],
          Text(
            config.label,
            style: TextStyle(
              color: config.color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _getStatusConfig(JobStatus status) {
    switch (status) {
      case JobStatus.pending:
        return const _StatusConfig(
          label: 'Pending',
          color: AppTheme.warningColor,
          icon: Icons.schedule,
        );
      case JobStatus.processing:
        return const _StatusConfig(
          label: 'Processing',
          color: AppTheme.primaryColor,
          icon: Icons.autorenew,
        );
      case JobStatus.completed:
        return const _StatusConfig(
          label: 'Completed',
          color: AppTheme.successColor,
          icon: Icons.check_circle,
        );
      case JobStatus.failed:
        return const _StatusConfig(
          label: 'Failed',
          color: AppTheme.errorColor,
          icon: Icons.error,
        );
    }
  }
}

class _StatusConfig {
  const _StatusConfig({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

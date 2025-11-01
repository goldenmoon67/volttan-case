import 'package:flutter/material.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/data/models/job_stats_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';
import 'package:ai_image_editor/presentation/screens/history/widgets/history_stat_card.dart';

class HistoryStats extends StatelessWidget {
  const HistoryStats({
    super.key,
    required this.stats,
  });

  final JobStatsModel stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: HistoryStatCard(
            label: LocaleKeys.historyScreen_total.tr(),
            value: stats.total.toString(),
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(width: AppTheme.spacingMd),
        Expanded(
          child: HistoryStatCard(
            label: LocaleKeys.historyScreen_completed.tr(),
            value: stats.completed.toString(),
            color: AppTheme.successColor,
          ),
        ),
        const SizedBox(width: AppTheme.spacingMd),
        Expanded(
          child: HistoryStatCard(
            label: LocaleKeys.homeScreen_processing.tr(),
            value: stats.inProgress.toString(),
            color: AppTheme.warningColor,
          ),
        ),
        const SizedBox(width: AppTheme.spacingMd),
        Expanded(
          child: HistoryStatCard(
            label: LocaleKeys.common_failed.tr(),
            value: stats.failed.toString(),
            color: AppTheme.errorColor,
          ),
        ),
      ],
    );
  }
}


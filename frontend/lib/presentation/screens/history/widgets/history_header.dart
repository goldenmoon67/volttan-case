import 'package:flutter/material.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/presentation/bloc/job_list/job_list_state.dart';
import 'package:ai_image_editor/presentation/screens/history/widgets/history_stats.dart';
import 'package:ai_image_editor/presentation/screens/history/widgets/history_filter.dart';

class HistoryHeader extends StatelessWidget {
  const HistoryHeader({
    super.key,
    required this.state,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final JobListState state;
  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceColor,
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.stats != null)
            HistoryStats(stats: state.stats!),
          const SizedBox(height: AppTheme.spacingMd),
          HistoryFilter(
            selectedFilter: selectedFilter,
            onFilterChanged: onFilterChanged,
          ),
        ],
      ),
    );
  }
}


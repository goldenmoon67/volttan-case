import 'package:flutter/material.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';
import 'package:ai_image_editor/presentation/screens/history/widgets/history_filter_chip.dart';

class HistoryFilter extends StatelessWidget {
  const HistoryFilter({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final String? selectedFilter;
  final Function(String?) onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          HistoryFilterChip(
            label: LocaleKeys.historyScreen_all.tr(),
            filter: null,
            isSelected: selectedFilter == null,
            onSelected: onFilterChanged,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          HistoryFilterChip(
            label: LocaleKeys.historyScreen_pending.tr(),
            filter: 'pending',
            isSelected: selectedFilter == 'pending',
            onSelected: onFilterChanged,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          HistoryFilterChip(
            label: LocaleKeys.homeScreen_processing.tr(),
            filter: 'processing',
            isSelected: selectedFilter == 'processing',
            onSelected: onFilterChanged,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          HistoryFilterChip(
            label: LocaleKeys.historyScreen_completed.tr(),
            filter: 'completed',
            isSelected: selectedFilter == 'completed',
            onSelected: onFilterChanged,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          HistoryFilterChip(
            label: LocaleKeys.common_failed.tr(),
            filter: 'failed',
            isSelected: selectedFilter == 'failed',
            onSelected: onFilterChanged,
          ),
        ],
      ),
    );
  }
}


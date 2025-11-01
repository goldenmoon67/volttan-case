import 'package:flutter/material.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';

class HistoryFilterChip extends StatelessWidget {
  const HistoryFilterChip({
    super.key,
    required this.label,
    required this.filter,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final String? filter;
  final bool isSelected;
  final Function(String?) onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(filter),
      backgroundColor: AppTheme.surfaceColor,
      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      checkmarkColor: AppTheme.primaryColor,
    );
  }
}


import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:before_after/before_after.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';

class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.beforeImageUrl,
    required this.afterImageUrl,
    this.height = 400,
  });

  final String beforeImageUrl;
  final String afterImageUrl;
  final double height;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  late final ValueNotifier<double> _valueNotifier;

  @override
  void initState() {
    super.initState();
    _valueNotifier = ValueNotifier<double>(0.5);
  }

  @override
  void dispose() {
    _valueNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        child: ValueListenableBuilder<double>(
          valueListenable: _valueNotifier,
          builder: (context, value, child) {
            return BeforeAfter(
              value: value,
              before: _buildImage(widget.beforeImageUrl),
              after: _buildImage(widget.afterImageUrl),
              onValueChanged: (newValue) {
                _valueNotifier.value = newValue;
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildImage(String url) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: AppTheme.borderColor,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: AppTheme.borderColor,
        child: const Center(
          child: Icon(
            Icons.error_outline,
            color: AppTheme.errorColor,
            size: 48,
          ),
        ),
      ),
    );
  }
}

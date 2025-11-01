import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';

class BeforeAfterSideBySide extends StatelessWidget {
  const BeforeAfterSideBySide({
    super.key,
    required this.beforeImageUrl,
    required this.afterImageUrl,
    this.height = 400,
  });

  final String beforeImageUrl;
  final String afterImageUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;

        if (isMobile) {
          return Column(
            children: [
              _buildImageSection(
                context,
                LocaleKeys.jobDetail_before.tr(),
                beforeImageUrl,
                height,
              ),
              const SizedBox(height: AppTheme.spacingMd),
              _buildImageSection(
                context,
                LocaleKeys.jobDetail_after.tr(),
                afterImageUrl,
                height,
              ),
            ],
          );
        } else {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildImageSection(
                  context,
                  LocaleKeys.jobDetail_before.tr(),
                  beforeImageUrl,
                  height,
                ),
              ),
              const SizedBox(width: AppTheme.spacingMd),
              Expanded(
                child: _buildImageSection(
                  context,
                  LocaleKeys.jobDetail_after.tr(),
                  afterImageUrl,
                  height,
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildImageSection(
    BuildContext context,
    String label,
    String imageUrl,
    double height,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingSm,
                    vertical: AppTheme.spacingXs,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: height,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(AppTheme.radiusLg),
                bottomRight: Radius.circular(AppTheme.radiusLg),
              ),
              child: _buildImage(imageUrl),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String url) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.contain,
      placeholder: (context, url) => Container(
        color: AppTheme.borderColor,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      errorWidget: (context, url, error) {
        return Container(
          color: AppTheme.borderColor,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppTheme.errorColor,
                  size: 48,
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Text(
                  LocaleKeys.errors_failedToLoadImage.tr(),
                  style: const TextStyle(
                    color: AppTheme.errorColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

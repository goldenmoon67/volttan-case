import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/core/utils/image_validator.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';

class ImageUploadArea extends StatefulWidget {
  const ImageUploadArea({
    super.key,
    required this.onImageSelected,
    this.initialImageBytes,
  });

  final Function(Uint8List bytes, String fileName) onImageSelected;
  final Uint8List? initialImageBytes;

  @override
  State<ImageUploadArea> createState() => _ImageUploadAreaState();
}

class _ImageUploadAreaState extends State<ImageUploadArea> {
  late final ValueNotifier<Uint8List?> _imageBytesNotifier;
  late final ValueNotifier<String?> _fileNameNotifier;
  late final ValueNotifier<String?> _errorMessageNotifier;
  final _isDraggingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _imageBytesNotifier = ValueNotifier<Uint8List?>(widget.initialImageBytes);
    _fileNameNotifier = ValueNotifier<String?>(null);
    _errorMessageNotifier = ValueNotifier<String?>(null);
  }

  @override
  void dispose() {
    _imageBytesNotifier.dispose();
    _fileNameNotifier.dispose();
    _errorMessageNotifier.dispose();
    _isDraggingNotifier.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final bytes = file.bytes;
        final fileName = file.name;

        if (bytes == null) {
          _errorMessageNotifier.value = LocaleKeys.errors_failedToReadFile.tr();
          return;
        }

        // Validate image
        final validationError = ImageValidator.validateImage(
          fileName: fileName,
          fileSizeBytes: bytes.length,
        );

        if (validationError != null) {
          _errorMessageNotifier.value = validationError;
          return;
        }

        _imageBytesNotifier.value = bytes;
        _fileNameNotifier.value = fileName;
        _errorMessageNotifier.value = null;

        widget.onImageSelected(bytes, fileName);
      }
    } catch (e) {
      _errorMessageNotifier.value = '${LocaleKeys.errors_failedToPickImage.tr()}: $e';
    }
  }

  void _clearImage() {
    _imageBytesNotifier.value = null;
    _fileNameNotifier.value = null;
    _errorMessageNotifier.value = null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: MouseRegion(
            onEnter: (_) => _isDraggingNotifier.value = true,
            onExit: (_) => _isDraggingNotifier.value = false,
            child: ValueListenableBuilder<bool>(
              valueListenable: _isDraggingNotifier,
              builder: (context, isDragging, _) {
                return ValueListenableBuilder<Uint8List?>(
                  valueListenable: _imageBytesNotifier,
                  builder: (context, imageBytes, _) {
                    return Container(
                      height: 300,
                      decoration: BoxDecoration(
                        color: isDragging
                            ? AppTheme.primaryColor.withValues(alpha: 0.05)
                            : AppTheme.surfaceColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        border: Border.all(
                          color: isDragging
                              ? AppTheme.primaryColor
                              : AppTheme.borderColor,
                          width: 2,
                          strokeAlign: BorderSide.strokeAlignInside,
                        ),
                      ),
                      child: imageBytes != null
                          ? _buildImagePreview(imageBytes)
                          : _buildUploadPrompt(isDragging),
                    );
                  },
                );
              },
            ),
          ),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: _errorMessageNotifier,
          builder: (context, errorMessage, _) {
            if (errorMessage != null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppTheme.spacingSm),
                  Text(
                    errorMessage,
                    style: const TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
        ValueListenableBuilder<Uint8List?>(
          valueListenable: _imageBytesNotifier,
          builder: (context, imageBytes, _) {
            return ValueListenableBuilder<String?>(
              valueListenable: _fileNameNotifier,
              builder: (context, fileName, _) {
                if (fileName != null && imageBytes != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppTheme.spacingSm),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              fileName,
                              style: Theme.of(context).textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacingSm),
                          Text(
                            ImageValidator.getFileSize(imageBytes.length),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(width: AppTheme.spacingSm),
                          IconButton(
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: _clearImage,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildImagePreview(Uint8List imageBytes) {
    return Stack(
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            child: Image.memory(
              imageBytes,
              fit: BoxFit.contain,
            ),
          ),
        ),
        Positioned(
          top: AppTheme.spacingSm,
          right: AppTheme.spacingSm,
          child: IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _pickImage,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadPrompt(bool isDragging) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.cloud_upload_outlined,
          size: 64,
          color:
              isDragging ? AppTheme.primaryColor : AppTheme.textSecondaryColor,
        ),
        const SizedBox(height: AppTheme.spacingMd),
        Text(
          LocaleKeys.homeScreen_clickToUpload.tr(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: isDragging
                    ? AppTheme.primaryColor
                    : AppTheme.textPrimaryColor,
              ),
        ),
        const SizedBox(height: AppTheme.spacingSm),
        Text(
          LocaleKeys.homeScreen_supportedFormats.tr(),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

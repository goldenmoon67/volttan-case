import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/presentation/bloc/job_creation/job_creation_state.dart';
import 'package:ai_image_editor/presentation/widgets/image/image_upload_area.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';

class HomeCreationForm extends StatelessWidget {
  const HomeCreationForm({
    super.key,
    required this.state,
    required this.formKey,
    required this.promptController,
    required this.selectedImageBytes,
    required this.onImageSelected,
    required this.onSubmit,
  });

  final JobCreationState state;
  final GlobalKey<FormState> formKey;
  final TextEditingController promptController;
  final Uint8List? selectedImageBytes;
  final Function(Uint8List bytes, String fileName) onImageSelected;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    LocaleKeys.homeScreen_imageEditor.tr(),
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppTheme.spacingSm),
                  Text(
                    LocaleKeys.homeScreen_uploadImageDescription.tr(),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTheme.spacingXl),
                  Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ImageUploadArea(
                          onImageSelected: onImageSelected,
                          initialImageBytes: selectedImageBytes,
                        ),
                        const SizedBox(height: AppTheme.spacingLg),
                        TextFormField(
                          controller: promptController,
                          maxLines: 3,
                          maxLength: 5000,
                          enabled: !state.isLoading,
                          decoration: InputDecoration(
                            labelText: LocaleKeys.homeScreen_editingInstructions.tr(),
                            hintText: LocaleKeys.homeScreen_editingInstructionsHint.tr(),
                            helperText: LocaleKeys.homeScreen_editingInstructionsHelper.tr(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return LocaleKeys.homeScreen_pleaseEnterPrompt.tr();
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppTheme.spacingLg),
                        ElevatedButton.icon(
                          onPressed: state.isLoading ? null : onSubmit,
                          icon: const Icon(Icons.auto_fix_high),
                          label: Text(
                            state.isProcessing
                                ? LocaleKeys.homeScreen_processingMessage.tr()
                                : LocaleKeys.homeScreen_generateEditedImage.tr(),
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppTheme.spacingMd,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


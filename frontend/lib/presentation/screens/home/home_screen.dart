import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:ai_image_editor/presentation/bloc/job_creation/job_creation_cubit.dart';
import 'package:ai_image_editor/presentation/bloc/job_creation/job_creation_state.dart';
import 'package:ai_image_editor/presentation/screens/home/widgets/home_creation_form.dart';
import 'package:ai_image_editor/presentation/screens/home/widgets/home_result_view.dart';
import 'package:ai_image_editor/presentation/widgets/common/loading_overlay.dart';
import 'package:ai_image_editor/presentation/widgets/common/language_selector.dart';
import 'package:ai_image_editor/core/utils/url_launcher_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _promptController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _selectedImageBytesNotifier = ValueNotifier<Uint8List?>(null);
  final _selectedFileNameNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _promptController.dispose();
    _selectedImageBytesNotifier.dispose();
    _selectedFileNameNotifier.dispose();
    super.dispose();
  }

  void _onImageSelected(Uint8List bytes, String fileName) {
    _selectedImageBytesNotifier.value = bytes;
    _selectedFileNameNotifier.value = fileName;
  }

  void _submitJob() {
    if (!_formKey.currentState!.validate()) return;
    final imageBytes = _selectedImageBytesNotifier.value;
    final fileName = _selectedFileNameNotifier.value;
    if (imageBytes == null || fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(LocaleKeys.homeScreen_pleaseSelectImage.tr()),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    context.read<JobCreationCubit>().createJob(
          imageBytes: imageBytes,
          fileName: fileName,
          prompt: _promptController.text.trim(),
        );
  }

  void _resetForm() {
    context.read<JobCreationCubit>().reset();
    _promptController.clear();
    _selectedImageBytesNotifier.value = null;
    _selectedFileNameNotifier.value = null;
  }

  void _downloadImage(String url) {
    final fileName = 'edited_${DateTime.now().millisecondsSinceEpoch}.jpg';
    UrlLauncherHelper.downloadImage(url, fileName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.common_appName.tr()),
        actions: [
          const LanguageSelector(),
          const SizedBox(width: AppTheme.spacingSm),
          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/history');
            },
            icon: const Icon(Icons.history),
            label: Text(LocaleKeys.navigation_history.tr()),
          ),
          const SizedBox(width: AppTheme.spacingMd),
        ],
      ),
      body: BlocConsumer<JobCreationCubit, JobCreationState>(
        listener: (context, state) {
          if (state.isError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? LocaleKeys.common_error.tr()),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        builder: (context, state) {
          return LoadingOverlay(
            isLoading: state.isUploading,
            message: state.isUploading
                ? '${LocaleKeys.common_loading.tr()}... ${(state.uploadProgress * 100).toInt()}%'
                : null,
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 1200),
                padding: const EdgeInsets.all(AppTheme.spacingLg),
                child: state.isCompleted
                    ? HomeResultView(
                        state: state,
                        onDownloadImage: _downloadImage,
                        onResetForm: _resetForm,
                        onViewHistory: () {
                          Navigator.pushNamed(context, '/history');
                        },
                      )
                    : ValueListenableBuilder<Uint8List?>(
                        valueListenable: _selectedImageBytesNotifier,
                        builder: (context, selectedImageBytes, _) {
                          return HomeCreationForm(
                            state: state,
                            formKey: _formKey,
                            promptController: _promptController,
                            selectedImageBytes: selectedImageBytes,
                            onImageSelected: _onImageSelected,
                            onSubmit: _submitJob,
                          );
                        },
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

}

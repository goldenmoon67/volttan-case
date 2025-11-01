import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_image_editor/domain/repositories/job_repository.dart';
import 'package:ai_image_editor/presentation/bloc/job_creation/job_creation_state.dart';
import 'package:ai_image_editor/core/config/app_config.dart';

class JobCreationCubit extends Cubit<JobCreationState> {
  JobCreationCubit({
    required JobRepository jobRepository,
  })  : _jobRepository = jobRepository,
        super(const JobCreationState.initial());

  final JobRepository _jobRepository;
  Timer? _pollingTimer;

  Future<void> createJob({
    required Uint8List imageBytes,
    required String fileName,
    required String prompt,
  }) async {
    emit(state.copyWith(
      status: JobCreationStatus.uploading,
      uploadProgress: 0,
      errorMessage: null,
    ),);

    final result = await _jobRepository.createJob(
      imageBytes: imageBytes,
      fileName: fileName,
      prompt: prompt,
      onUploadProgress: (count, total) {
        final progress = count / total;
        emit(state.copyWith(
          uploadProgress: progress,
        ),);
      },
    );

    result.fold(
      (failure) {
        emit(state.copyWith(
          status: JobCreationStatus.error,
          errorMessage: failure.message,
        ),);
      },
      (job) {
        emit(state.copyWith(
          status: JobCreationStatus.processing,
          currentJob: job,
          uploadProgress: 1.0,
        ),);
        _startPolling(job.id);
      },
    );
  }

  void _startPolling(String jobId) {
    _pollingTimer?.cancel();

    final startTime = DateTime.now();

    _pollingTimer = Timer.periodic(
      AppConfig.pollingInterval,
      (timer) async {
        if (DateTime.now().difference(startTime) >
            AppConfig.maxPollingDuration) {
          timer.cancel();
          emit(state.copyWith(
            status: JobCreationStatus.error,
            errorMessage: 'Job processing timeout. Please check job history.',
          ),);
          return;
        }

        await _pollJobStatus(jobId);

        if (state.currentJob?.isFinished ?? false) {
          timer.cancel();
        }
      },
    );
  }

  Future<void> _pollJobStatus(String jobId) async {
    final result = await _jobRepository.getJob(jobId);

    result.fold(
      (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
        ),);
      },
      (job) {
        if (job.isCompleted) {
          emit(state.copyWith(
            status: JobCreationStatus.completed,
            currentJob: job,
            errorMessage: null,
          ),);
        } else if (job.isFailed) {
          emit(state.copyWith(
            status: JobCreationStatus.error,
            currentJob: job,
            errorMessage: job.errorMessage ?? 'Job failed',
          ),);
        } else {
          emit(state.copyWith(
            status: JobCreationStatus.processing,
            currentJob: job,
          ),);
        }
      },
    );
  }

  Future<void> refreshJobStatus(String jobId) async {
    await _pollJobStatus(jobId);
  }

  void reset() {
    _pollingTimer?.cancel();
    emit(const JobCreationState.initial());
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}

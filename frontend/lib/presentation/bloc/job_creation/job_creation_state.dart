import 'package:equatable/equatable.dart';
import 'package:ai_image_editor/data/models/job_model.dart';

enum JobCreationStatus {
  initial,
  uploading,
  processing,
  completed,
  error,
}

class JobCreationState extends Equatable {
  const JobCreationState({
    required this.status,
    this.currentJob,
    this.uploadProgress = 0,
    this.errorMessage,
  });

  const JobCreationState.initial()
      : status = JobCreationStatus.initial,
        currentJob = null,
        uploadProgress = 0,
        errorMessage = null;

  final JobCreationStatus status;
  final JobModel? currentJob;
  final double uploadProgress;
  final String? errorMessage;

  JobCreationState copyWith({
    JobCreationStatus? status,
    JobModel? currentJob,
    double? uploadProgress,
    String? errorMessage,
  }) {
    return JobCreationState(
      status: status ?? this.status,
      currentJob: currentJob ?? this.currentJob,
      uploadProgress: uploadProgress ?? this.uploadProgress,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isInitial => status == JobCreationStatus.initial;
  bool get isUploading => status == JobCreationStatus.uploading;
  bool get isProcessing => status == JobCreationStatus.processing;
  bool get isCompleted => status == JobCreationStatus.completed;
  bool get isError => status == JobCreationStatus.error;
  bool get isLoading => isUploading || isProcessing;

  @override
  List<Object?> get props => [status, currentJob, uploadProgress, errorMessage];
}

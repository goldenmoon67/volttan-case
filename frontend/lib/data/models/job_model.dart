import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'job_model.g.dart';

enum JobStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('processing')
  processing,
  @JsonValue('completed')
  completed,
  @JsonValue('failed')
  failed,
}

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class JobModel extends Equatable {
  const JobModel({
    required this.id,
    required this.status,
    required this.prompt,
    required this.originalImagePath,
    this.resultImageUrl,
    this.errorMessage,
    this.falRequestId,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final JobStatus status;
  final String prompt;
  final String originalImagePath;
  final String? resultImageUrl;
  final String? errorMessage;
  final String? falRequestId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  factory JobModel.fromJson(Map<String, dynamic> json) =>
      _$JobModelFromJson(json);

  Map<String, dynamic> toJson() => _$JobModelToJson(this);

  JobModel copyWith({
    String? id,
    JobStatus? status,
    String? prompt,
    String? originalImagePath,
    String? resultImageUrl,
    String? errorMessage,
    String? falRequestId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JobModel(
      id: id ?? this.id,
      status: status ?? this.status,
      prompt: prompt ?? this.prompt,
      originalImagePath: originalImagePath ?? this.originalImagePath,
      resultImageUrl: resultImageUrl ?? this.resultImageUrl,
      errorMessage: errorMessage ?? this.errorMessage,
      falRequestId: falRequestId ?? this.falRequestId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isInProgress =>
      status == JobStatus.pending || status == JobStatus.processing;

  bool get isCompleted => status == JobStatus.completed;

  bool get isFailed => status == JobStatus.failed;

  bool get isFinished => isCompleted || isFailed;

  @override
  List<Object?> get props => [
        id,
        status,
        prompt,
        originalImagePath,
        resultImageUrl,
        errorMessage,
        falRequestId,
        createdAt,
        updatedAt,
      ];
}

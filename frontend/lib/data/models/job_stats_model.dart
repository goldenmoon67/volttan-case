import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';

part 'job_stats_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class JobStatsModel extends Equatable {
  const JobStatsModel({
    required this.total,
    required this.pending,
    required this.processing,
    required this.completed,
    required this.failed,
  });

  final int total;
  final int pending;
  final int processing;
  final int completed;
  final int failed;

  factory JobStatsModel.fromJson(Map<String, dynamic> json) =>
      _$JobStatsModelFromJson(json);

  Map<String, dynamic> toJson() => _$JobStatsModelToJson(this);

  JobStatsModel copyWith({
    int? total,
    int? pending,
    int? processing,
    int? completed,
    int? failed,
  }) {
    return JobStatsModel(
      total: total ?? this.total,
      pending: pending ?? this.pending,
      processing: processing ?? this.processing,
      completed: completed ?? this.completed,
      failed: failed ?? this.failed,
    );
  }

  double get successRate {
    final finished = completed + failed;
    return finished > 0 ? completed / finished : 0.0;
  }

  int get inProgress => pending + processing;

  @override
  List<Object?> get props => [total, pending, processing, completed, failed];
}

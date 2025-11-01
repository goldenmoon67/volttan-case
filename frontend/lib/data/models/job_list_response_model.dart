import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:ai_image_editor/data/models/job_model.dart';

part 'job_list_response_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class JobListResponseModel extends Equatable {
  const JobListResponseModel({
    required this.jobs,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<JobModel> jobs;
  final int total;
  final int page;
  final int pageSize;

  factory JobListResponseModel.fromJson(Map<String, dynamic> json) =>
      _$JobListResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$JobListResponseModelToJson(this);

  JobListResponseModel copyWith({
    List<JobModel>? jobs,
    int? total,
    int? page,
    int? pageSize,
  }) {
    return JobListResponseModel(
      jobs: jobs ?? this.jobs,
      total: total ?? this.total,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  bool get hasNextPage => page * pageSize < total;

  bool get hasPreviousPage => page > 1;

  int get totalPages => (total / pageSize).ceil();

  @override
  List<Object?> get props => [jobs, total, page, pageSize];
}

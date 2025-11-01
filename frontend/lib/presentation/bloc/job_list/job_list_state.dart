import 'package:equatable/equatable.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/data/models/job_stats_model.dart';

enum JobListStatus {
  initial,
  loading,
  refreshing,
  success,
  error,
}

class JobListState extends Equatable {
  const JobListState({
    required this.status,
    this.jobs = const [],
    this.currentPage = 1,
    this.totalPages = 1,
    this.total = 0,
    this.hasNextPage = false,
    this.currentFilter,
    this.stats,
    this.errorMessage,
  });

  const JobListState.initial()
      : status = JobListStatus.initial,
        jobs = const [],
        currentPage = 1,
        totalPages = 1,
        total = 0,
        hasNextPage = false,
        currentFilter = null,
        stats = null,
        errorMessage = null;

  final JobListStatus status;
  final List<JobModel> jobs;
  final int currentPage;
  final int totalPages;
  final int total;
  final bool hasNextPage;
  final String? currentFilter;
  final JobStatsModel? stats;
  final String? errorMessage;

  JobListState copyWith({
    JobListStatus? status,
    List<JobModel>? jobs,
    int? currentPage,
    int? totalPages,
    int? total,
    bool? hasNextPage,
    String? currentFilter,
    JobStatsModel? stats,
    String? errorMessage,
  }) {
    return JobListState(
      status: status ?? this.status,
      jobs: jobs ?? this.jobs,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      total: total ?? this.total,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      currentFilter: currentFilter ?? this.currentFilter,
      stats: stats ?? this.stats,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isInitial => status == JobListStatus.initial;
  bool get isLoading => status == JobListStatus.loading;
  bool get isRefreshing => status == JobListStatus.refreshing;
  bool get isSuccess => status == JobListStatus.success;
  bool get isError => status == JobListStatus.error;
  bool get isEmpty => jobs.isEmpty && isSuccess;

  @override
  List<Object?> get props => [
        status,
        jobs,
        currentPage,
        totalPages,
        total,
        hasNextPage,
        currentFilter,
        stats,
        errorMessage,
      ];
}

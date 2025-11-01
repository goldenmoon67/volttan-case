import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_image_editor/domain/repositories/job_repository.dart';
import 'package:ai_image_editor/presentation/bloc/job_list/job_list_state.dart';
import 'package:ai_image_editor/core/config/app_config.dart';

class JobListCubit extends Cubit<JobListState> {
  JobListCubit({
    required JobRepository jobRepository,
  })  : _jobRepository = jobRepository,
        super(const JobListState.initial());

  final JobRepository _jobRepository;

  Future<void> loadJobs({
    int page = 1,
    String? status,
    bool isRefresh = false,
  }) async {
    if (state.isLoading && !isRefresh) return;

    emit(state.copyWith(
      status: isRefresh ? JobListStatus.refreshing : JobListStatus.loading,
      errorMessage: null,
    ),);

    final result = await _jobRepository.getJobs(
      page: page,
      pageSize: AppConfig.defaultPageSize,
      status: status,
    );

    result.fold(
      (failure) {
        emit(state.copyWith(
          status: JobListStatus.error,
          errorMessage: failure.message,
        ),);
      },
      (response) {
        final jobs = (isRefresh || page == 1)
            ? response.jobs
            : [...state.jobs, ...response.jobs];

        emit(state.copyWith(
          status: JobListStatus.success,
          jobs: jobs,
          currentPage: response.page,
          totalPages: response.totalPages,
          total: response.total,
          hasNextPage: response.hasNextPage,
          currentFilter: status,
        ),);
      },
    );
  }

  Future<void> loadMoreJobs() async {
    if (!state.hasNextPage || state.isLoading) return;

    await loadJobs(
      page: state.currentPage + 1,
      status: state.currentFilter,
      isRefresh: false,
    );
  }

  Future<void> refreshJobs() async {
    await loadJobs(
      page: 1,
      status: state.currentFilter,
      isRefresh: true,
    );
  }

  Future<void> filterByStatus(String? status) async {
    await loadJobs(
      page: 1,
      status: status,
      isRefresh: true,
    );
  }

  Future<void> deleteJob(String jobId) async {
    final result = await _jobRepository.deleteJob(jobId);

    result.fold(
      (failure) {
        emit(state.copyWith(
          errorMessage: failure.message,
        ),);
      },
      (_) {
        final updatedJobs = state.jobs.where((job) => job.id != jobId).toList();
        emit(state.copyWith(
          jobs: updatedJobs,
          total: state.total - 1,
        ),);
      },
    );
  }

  Future<void> loadStats() async {
    final result = await _jobRepository.getJobStats();

    result.fold(
      (failure) {},
      (stats) {
        emit(state.copyWith(stats: stats));
      },
    );
  }
}

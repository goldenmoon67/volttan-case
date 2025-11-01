import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_image_editor/core/theme/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ai_image_editor/core/localization/locale_keys.g.dart';
import 'package:ai_image_editor/presentation/bloc/job_list/job_list_cubit.dart';
import 'package:ai_image_editor/presentation/bloc/job_list/job_list_state.dart';
import 'package:ai_image_editor/presentation/widgets/common/error_view.dart';
import 'package:ai_image_editor/presentation/widgets/common/empty_state.dart';
import 'package:ai_image_editor/presentation/widgets/job/job_card.dart';
import 'package:ai_image_editor/presentation/screens/history/widgets/history_header.dart';
import 'package:ai_image_editor/data/models/job_model.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _scrollController = ScrollController();
  final _selectedFilterNotifier = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _loadJobs();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _selectedFilterNotifier.dispose();
    super.dispose();
  }

  void _loadJobs() {
    context.read<JobListCubit>().loadJobs();
    context.read<JobListCubit>().loadStats();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<JobListCubit>().loadMoreJobs();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _onFilterChanged(String? filter) {
    _selectedFilterNotifier.value = filter;
    context.read<JobListCubit>().filterByStatus(filter);
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.historyScreen_jobHistory.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<JobListCubit>().refreshJobs();
            },
          ),
          const SizedBox(width: AppTheme.spacingMd),
        ],
      ),
      body: BlocBuilder<JobListCubit, JobListState>(
        builder: (context, state) {
          if (state.isInitial || state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.isError) {
            return ErrorView(
              message: state.errorMessage ?? LocaleKeys.errors_failedToLoadJobs.tr(),
              onRetry: _loadJobs,
            );
          }

          if (state.isEmpty) {
            return EmptyState(
              message: LocaleKeys.historyScreen_noJobsFound.tr(),
              icon: Icons.image_not_supported_outlined,
              action: () => Navigator.pop(context),
              actionLabel: LocaleKeys.historyScreen_startCreating.tr(),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await context.read<JobListCubit>().refreshJobs();
            },
            child: ValueListenableBuilder<String?>(
              valueListenable: _selectedFilterNotifier,
              builder: (context, selectedFilter, _) {
                return Column(
                  children: [
                    HistoryHeader(
                      state: state,
                      selectedFilter: selectedFilter,
                      onFilterChanged: _onFilterChanged,
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(AppTheme.spacingLg),
                        itemCount: state.jobs.length + (state.hasNextPage ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= state.jobs.length) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(AppTheme.spacingMd),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final job = state.jobs[index];
                          return JobCard(
                            key: ValueKey(job.id),
                            job: job,
                            onTap: () => _navigateToDetail(job),
                            onDelete: () => _deleteJob(job.id),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }


  void _navigateToDetail(JobModel job) {
    Navigator.pushNamed(
      context,
      '/job-detail',
      arguments: job,
    );
  }

  Future<void> _deleteJob(String jobId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.historyScreen_deleteJob.tr()),
        content: Text(LocaleKeys.historyScreen_deleteJobConfirmation.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(LocaleKeys.common_cancel.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: Text(LocaleKeys.common_delete.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<JobListCubit>().deleteJob(jobId);
    }
  }
}

import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:ai_image_editor/core/error/failures.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/data/models/job_list_response_model.dart';
import 'package:ai_image_editor/data/models/job_stats_model.dart';
import 'package:ai_image_editor/data/models/health_response_model.dart';

abstract class JobRepository {
  Future<Either<Failure, HealthResponseModel>> checkHealth();

  Future<Either<Failure, HealthResponseModel>> checkDatabaseHealth();

  Future<Either<Failure, JobModel>> createJob({
    required Uint8List imageBytes,
    required String fileName,
    required String prompt,
    ProgressCallback? onUploadProgress,
  });

  Future<Either<Failure, JobModel>> getJob(String jobId);

  Future<Either<Failure, JobListResponseModel>> getJobs({
    int page = 1,
    int pageSize = 20,
    String? status,
  });

  Future<Either<Failure, void>> deleteJob(String jobId);

  Future<Either<Failure, JobStatsModel>> getJobStats();
}

import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:ai_image_editor/core/error/exceptions.dart';
import 'package:ai_image_editor/core/error/failures.dart';
import 'package:ai_image_editor/data/datasources/job_remote_datasource.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/data/models/job_list_response_model.dart';
import 'package:ai_image_editor/data/models/job_stats_model.dart';
import 'package:ai_image_editor/data/models/health_response_model.dart';
import 'package:ai_image_editor/domain/repositories/job_repository.dart';

class JobRepositoryImpl implements JobRepository {
  JobRepositoryImpl({
    required JobRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final JobRemoteDataSource _remoteDataSource;

  @override
  Future<Either<Failure, HealthResponseModel>> checkHealth() async {
    try {
      final result = await _remoteDataSource.checkHealth();
      return Right(result);
    } on AppException catch (e) {
      return Left(_handleException(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, HealthResponseModel>> checkDatabaseHealth() async {
    try {
      final result = await _remoteDataSource.checkDatabaseHealth();
      return Right(result);
    } on AppException catch (e) {
      return Left(_handleException(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JobModel>> createJob({
    required Uint8List imageBytes,
    required String fileName,
    required String prompt,
    ProgressCallback? onUploadProgress,
  }) async {
    try {
      final result = await _remoteDataSource.createJob(
        imageBytes: imageBytes,
        fileName: fileName,
        prompt: prompt,
        onUploadProgress: onUploadProgress,
      );
      return Right(result);
    } on AppException catch (e) {
      return Left(_handleException(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JobModel>> getJob(String jobId) async {
    try {
      final result = await _remoteDataSource.getJob(jobId);
      return Right(result);
    } on AppException catch (e) {
      return Left(_handleException(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JobListResponseModel>> getJobs({
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      final result = await _remoteDataSource.getJobs(
        page: page,
        pageSize: pageSize,
        status: status,
      );
      return Right(result);
    } on AppException catch (e) {
      return Left(_handleException(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteJob(String jobId) async {
    try {
      await _remoteDataSource.deleteJob(jobId);
      return const Right(null);
    } on AppException catch (e) {
      return Left(_handleException(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, JobStatsModel>> getJobStats() async {
    try {
      final result = await _remoteDataSource.getJobStats();
      return Right(result);
    } on AppException catch (e) {
      return Left(_handleException(e));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  Failure _handleException(AppException exception) {
    if (exception is NetworkException) {
      return NetworkFailure(
        message: exception.message,
        details: exception.details,
      );
    } else if (exception is ServerException) {
      return ServerFailure(
        message: exception.message,
        details: exception.details,
      );
    } else if (exception is ValidationException) {
      return ValidationFailure(
        message: exception.message,
        details: exception.details,
      );
    } else if (exception is NotFoundException) {
      return NotFoundFailure(
        message: exception.message,
        details: exception.details,
      );
    } else {
      return UnknownFailure(
        message: exception.message,
        details: exception.details,
      );
    }
  }
}

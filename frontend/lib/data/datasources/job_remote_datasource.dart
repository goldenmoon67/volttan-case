import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:ai_image_editor/core/network/dio_client.dart';
import 'package:ai_image_editor/core/constants/api_constants.dart';
import 'package:ai_image_editor/data/models/job_model.dart';
import 'package:ai_image_editor/data/models/job_list_response_model.dart';
import 'package:ai_image_editor/data/models/job_stats_model.dart';
import 'package:ai_image_editor/data/models/health_response_model.dart';

abstract class JobRemoteDataSource {
  Future<HealthResponseModel> checkHealth();

  Future<HealthResponseModel> checkDatabaseHealth();

  Future<JobModel> createJob({
    required Uint8List imageBytes,
    required String fileName,
    required String prompt,
    ProgressCallback? onUploadProgress,
  });

  Future<JobModel> getJob(String jobId);

  Future<JobListResponseModel> getJobs({
    int page = 1,
    int pageSize = 20,
    String? status,
  });

  Future<void> deleteJob(String jobId);

  Future<JobStatsModel> getJobStats();
}

class JobRemoteDataSourceImpl implements JobRemoteDataSource {
  JobRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  final DioClient _dioClient;

  @override
  Future<HealthResponseModel> checkHealth() async {
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiConstants.health,
    );

    return HealthResponseModel.fromJson(response.data!);
  }

  @override
  Future<HealthResponseModel> checkDatabaseHealth() async {
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiConstants.healthDb,
    );

    return HealthResponseModel.fromJson(response.data!);
  }

  @override
  Future<JobModel> createJob({
    required Uint8List imageBytes,
    required String fileName,
    required String prompt,
    ProgressCallback? onUploadProgress,
  }) async {
    final extension = fileName.split('.').last.toLowerCase();
    final mimeType = _getMimeType(extension);

    final multipartFile = MultipartFile.fromBytes(
      imageBytes,
      filename: fileName,
      contentType: MediaType.parse(mimeType),
    );

    final formData = FormData.fromMap({
      'image': multipartFile,
      'prompt': prompt,
    });

    final response = await _dioClient.post<Map<String, dynamic>>(
      ApiConstants.jobs,
      data: formData,
      onSendProgress: onUploadProgress,
    );

    return JobModel.fromJson(response.data!);
  }

  @override
  Future<JobModel> getJob(String jobId) async {
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiConstants.jobById(jobId),
    );

    return JobModel.fromJson(response.data!);
  }

  @override
  Future<JobListResponseModel> getJobs({
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    final queryParameters = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
    };

    if (status != null) {
      queryParameters['status'] = status;
    }

    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiConstants.jobs,
      queryParameters: queryParameters,
    );

    return JobListResponseModel.fromJson(response.data!);
  }

  @override
  Future<void> deleteJob(String jobId) async {
    await _dioClient.delete(
      ApiConstants.jobById(jobId),
    );
  }

  @override
  Future<JobStatsModel> getJobStats() async {
    final response = await _dioClient.get<Map<String, dynamic>>(
      ApiConstants.jobStats,
    );

    return JobStatsModel.fromJson(response.data!);
  }

  String _getMimeType(String extension) {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}

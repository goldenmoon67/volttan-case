import 'package:dio/dio.dart';
import 'package:ai_image_editor/core/error/exceptions.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = _handleError(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: exception,
        message: exception.message,
      ),
    );
  }

  AppException _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          message: 'Connection timeout. Please check your internet connection.',
        );

      case DioExceptionType.badResponse:
        return _handleResponseError(error.response);

      case DioExceptionType.cancel:
        return CancelException(message: 'Request cancelled');

      case DioExceptionType.connectionError:
        return NetworkException(
          message: 'No internet connection. Please check your network.',
        );

      case DioExceptionType.badCertificate:
        return NetworkException(
          message: 'Certificate verification failed',
        );

      case DioExceptionType.unknown:
        return UnknownException(
          message: error.message ?? 'An unexpected error occurred',
        );
    }
  }

  AppException _handleResponseError(Response? response) {
    if (response == null) {
      return ServerException(message: 'No response from server');
    }

    final statusCode = response.statusCode ?? 0;
    final data = response.data;

    // Extract error message from response
    String errorMessage = 'An error occurred';
    Map<String, dynamic>? details;

    if (data is Map<String, dynamic>) {
      errorMessage = data['error'] as String? ?? errorMessage;
      details = data['details'] as Map<String, dynamic>?;
    }

    switch (statusCode) {
      case 400:
        return BadRequestException(
          message: errorMessage,
          details: details,
        );

      case 404:
        return NotFoundException(
          message: errorMessage,
          details: details,
        );

      case 422:
        return ValidationException(
          message: errorMessage,
          details: details,
        );

      case 500:
        return ServerException(
          message: errorMessage,
          details: details,
        );

      case 502:
        return ServerException(
          message: 'Bad Gateway - Service unavailable',
          details: details,
        );

      default:
        return ServerException(
          message: errorMessage,
          details: details,
        );
    }
  }
}

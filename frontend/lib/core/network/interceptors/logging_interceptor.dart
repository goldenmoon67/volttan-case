import 'dart:developer' as developer;
import 'package:dio/dio.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      'REQUEST[${options.method}] => PATH: ${options.path}',
      name: 'DioClient',
    );
    developer.log(
      'Headers: ${options.headers}',
      name: 'DioClient',
    );
    if (options.queryParameters.isNotEmpty) {
      developer.log(
        'Query Parameters: ${options.queryParameters}',
        name: 'DioClient',
      );
    }
    if (options.data != null && options.data is! FormData) {
      developer.log(
        'Body: ${options.data}',
        name: 'DioClient',
      );
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    developer.log(
      'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
      name: 'DioClient',
    );
    developer.log(
      'Data: ${response.data}',
      name: 'DioClient',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      'ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}',
      name: 'DioClient',
      error: err.message,
    );
    if (err.response != null) {
      developer.log(
        'Error Data: ${err.response?.data}',
        name: 'DioClient',
        error: err.message,
      );
    }
    super.onError(err, handler);
  }
}

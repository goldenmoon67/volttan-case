import 'package:get_it/get_it.dart';
import 'package:ai_image_editor/core/network/dio_client.dart';
import 'package:ai_image_editor/data/datasources/job_remote_datasource.dart';
import 'package:ai_image_editor/data/repositories/job_repository_impl.dart';
import 'package:ai_image_editor/domain/repositories/job_repository.dart';

/// GetIt service locator instance
final getIt = GetIt.instance;

/// Dependency Injection setup using GetIt
class Injection {
  Injection._();

  /// Initialize all dependencies
  static Future<void> init() async {
    // Core services
    _registerCore();

    // Data sources
    _registerDataSources();

    // Repositories
    _registerRepositories();
  }

  /// Register core services (singletons)
  static void _registerCore() {
    // DioClient is already a singleton, register it
    if (!getIt.isRegistered<DioClient>()) {
      getIt.registerLazySingleton<DioClient>(
        () => DioClient.instance,
      );
    }
  }

  /// Register data sources
  static void _registerDataSources() {
    getIt.registerLazySingleton<JobRemoteDataSource>(
      () => JobRemoteDataSourceImpl(
        dioClient: getIt<DioClient>(),
      ),
    );
  }

  /// Register repositories
  static void _registerRepositories() {
    getIt.registerLazySingleton<JobRepository>(
      () => JobRepositoryImpl(
        remoteDataSource: getIt<JobRemoteDataSource>(),
      ),
    );
  }

  /// Reset all dependencies (useful for testing)
  static void reset() {
    getIt.reset();
  }
}

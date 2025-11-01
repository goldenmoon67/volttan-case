class ApiConstants {
  ApiConstants._();

  static const String health = '/api/health';
  static const String healthDb = '/api/health/db';

  static const String jobs = '/api/jobs';
  static String jobById(String id) => '/api/jobs/$id';
  static const String jobStats = '/api/jobs/stats/summary';
}

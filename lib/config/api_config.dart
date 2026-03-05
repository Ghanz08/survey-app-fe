class ApiConfig {
  // Base URL - Production Server
  // Server: VPS Production at 31.97.107.110
  // OLD Local: http://192.168.100.108:3000
  static const String baseUrl = 'http://31.97.107.110:3000';

  // API Endpoints

  // Authentication
  static const String login = '/api/auth/login';
  static const String profile = '/api/auth/me';

  // Survey
  static const String surveys = '/api/survey';
  static String surveyDetail(int id) => '/api/survey/$id';
  static String surveySubmit(int id) => '/api/survey/$id/submit';
  static String surveyVerify(int id) => '/api/survey/$id/verify';
  static String surveyDelete(int id) => '/api/survey/$id';

  // Users
  static const String users = '/api/users';
  static String userDetail(int id) => '/api/users/$id';
  static String userDelete(int id) => '/api/users/$id';

  // Dashboard
  static const String dashboardStats = '/api/dashboard/stats';
  static const String dashboardMonthlyTrends = '/api/dashboard/monthly-trends';
  static const String dashboardStatusDistribution =
      '/api/dashboard/status-distribution';
  static const String dashboardTopSurveyors = '/api/dashboard/top-surveyors';
  static const String dashboardRecentSurveys = '/api/dashboard/recent-surveys';
  static const String dashboardSurveysByDate = '/api/dashboard/surveys-by-date';

  // API Documentation
  static const String apiDocs = '$baseUrl/api-docs';

  // Request timeout duration
  static const Duration timeout = Duration(seconds: 30);
}

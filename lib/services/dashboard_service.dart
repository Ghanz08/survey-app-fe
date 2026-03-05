import '../config/api_config.dart';
import 'api_service.dart';

class DashboardService {
  final ApiService _api = ApiService();

  // Get dashboard stats
  Future<Map<String, dynamic>> getStats() async {
    final response = await _api.get(ApiConfig.dashboardStats);

    if (response['success'] == true) {
      return response['data'];
    }

    return {};
  }

  // Get monthly trends
  Future<List<dynamic>> getMonthlyTrends() async {
    final response = await _api.get(ApiConfig.dashboardMonthlyTrends);

    if (response['success'] == true) {
      return response['data'] as List<dynamic>;
    }

    return [];
  }

  // Get status distribution
  Future<Map<String, dynamic>> getStatusDistribution() async {
    final response = await _api.get(ApiConfig.dashboardStatusDistribution);

    if (response['success'] == true) {
      return response['data'];
    }

    return {};
  }

  // Get top surveyors
  Future<List<dynamic>> getTopSurveyors({int limit = 5}) async {
    final endpoint = '${ApiConfig.dashboardTopSurveyors}?limit=$limit';
    final response = await _api.get(endpoint);

    if (response['success'] == true) {
      return response['data'] as List<dynamic>;
    }

    return [];
  }

  // Get recent surveys
  Future<List<dynamic>> getRecentSurveys({int limit = 5}) async {
    final endpoint = '${ApiConfig.dashboardRecentSurveys}?limit=$limit';
    final response = await _api.get(endpoint);

    if (response['success'] == true) {
      return response['data'] as List<dynamic>;
    }

    return [];
  }
}

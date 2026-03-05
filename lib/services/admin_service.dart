import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/dashboard_stats_model.dart';
import '../models/survey_model.dart';
import 'api_service.dart';

class AdminService {
  final ApiService _api = ApiService();

  // Get dashboard statistics
  Future<DashboardStats> getDashboardStats() async {
    try {
      final response = await _api.get(ApiConfig.dashboardStats);

      if (response is! Map<String, dynamic>) {
        throw Exception('Response tidak valid: ${response.runtimeType}');
      }

      // Backend returns: { success: true, message: { users: {...}, surveys: {...} } }
      if (response['success'] == true && response['message'] != null) {
        if (response['message'] is! Map<String, dynamic>) {
          throw Exception(
            'Format message tidak valid: ${response['message'].runtimeType}',
          );
        }
        return DashboardStats.fromJson(response['message']);
      }

      throw Exception(
        response['message']?.toString() ?? 'Gagal mengambil statistik',
      );
    } catch (e) {
      debugPrint('getDashboardStats error: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('${e.toString()}');
    }
  }

  // Get recent surveys
  Future<List<SurveyModel>> getRecentSurveys({int limit = 10}) async {
    try {
      final response = await _api.get(
        '${ApiConfig.dashboardRecentSurveys}?limit=$limit',
      );

      if (response['success'] == true) {
        final surveysData = response['data']['surveys'] as List;
        return surveysData.map((e) => SurveyModel.fromJson(e)).toList();
      }

      throw Exception(response['message'] ?? 'Gagal mengambil survey terbaru');
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Gagal mengambil survey terbaru: ${e.toString()}');
    }
  }

  // Get top surveyors
  Future<List<TopSurveyor>> getTopSurveyors({int limit = 10}) async {
    try {
      final response = await _api.get(
        '${ApiConfig.dashboardTopSurveyors}?limit=$limit',
      );

      if (response is! Map<String, dynamic>) {
        throw Exception('Response tidak valid: ${response.runtimeType}');
      }

      // Backend returns: { success: true, message: { surveyors: [...] } }
      if (response['success'] == true && response['message'] != null) {
        if (response['message'] is! Map<String, dynamic>) {
          throw Exception(
            'Format message tidak valid: ${response['message'].runtimeType}',
          );
        }
        final surveyorsData = response['message']['surveyors'];
        if (surveyorsData is! List) {
          throw Exception(
            'Format surveyors tidak valid: ${surveyorsData.runtimeType}',
          );
        }
        return surveyorsData.map((e) => TopSurveyor.fromJson(e)).toList();
      }

      throw Exception(
        response['message']?.toString() ?? 'Gagal mengambil top surveyor',
      );
    } catch (e) {
      debugPrint('getTopSurveyors error: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('${e.toString()}');
    }
  }

  // Get status distribution
  Future<List<StatusDistribution>> getStatusDistribution() async {
    try {
      final response = await _api.get(ApiConfig.dashboardStatusDistribution);

      if (response is! Map<String, dynamic>) {
        throw Exception('Response tidak valid: ${response.runtimeType}');
      }

      // Backend returns: { message: { distribution: [...] } } (no success field!)
      if (response['message'] != null) {
        if (response['message'] is! Map<String, dynamic>) {
          throw Exception(
            'Format message tidak valid: ${response['message'].runtimeType}',
          );
        }
        final distributionData = response['message']['distribution'];
        if (distributionData is! List) {
          throw Exception(
            'Format distribution tidak valid: ${distributionData.runtimeType}',
          );
        }
        return distributionData
            .map((e) => StatusDistribution.fromJson(e))
            .toList();
      }

      throw Exception('Gagal mengambil distribusi status');
    } catch (e) {
      debugPrint('getStatusDistribution error: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('${e.toString()}');
    }
  }

  // Get monthly trends
  Future<List<MonthlyTrend>> getMonthlyTrends({int months = 6}) async {
    try {
      final response = await _api.get(
        '${ApiConfig.dashboardMonthlyTrends}?months=$months',
      );

      if (kDebugMode) {
        print('📊 Monthly trends response: $response');
      }

      if (response['success'] == true) {
        // Priority 1: Check response['message'] first (current backend format)
        List trendsData = [];

        if (response['message'] != null) {
          final messageData = response['message'];

          if (messageData is Map<String, dynamic> &&
              messageData['trends'] is List) {
            trendsData = messageData['trends'] as List;
          } else if (messageData is List) {
            trendsData = messageData;
          }
        }

        // Priority 2: Check response['data'] if message is empty
        if (trendsData.isEmpty && response['data'] != null) {
          final data = response['data'];

          if (data is Map<String, dynamic> && data['trends'] is List) {
            trendsData = data['trends'] as List;
          } else if (data is List) {
            trendsData = data;
          }
        }

        if (kDebugMode) {
          print('📊 Parsed ${trendsData.length} trends');
        }

        return trendsData.map((e) {
          if (e is Map<String, dynamic>) {
            return MonthlyTrend.fromJson(e);
          }
          throw Exception('Invalid trend data format');
        }).toList();
      }

      throw Exception(response['message'] ?? 'Gagal mengambil trend bulanan');
    } catch (e) {
      debugPrint('❌ Monthly trends error: $e');
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Gagal mengambil trend bulanan: ${e.toString()}');
    }
  }

  // Get surveys by date range
  Future<List<SurveyModel>> getSurveysByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await _api.get(
        '${ApiConfig.dashboardSurveysByDate}?start_date=${startDate.toIso8601String()}&end_date=${endDate.toIso8601String()}',
      );

      if (response['success'] == true) {
        final surveysData = response['data']['surveys'] as List;
        return surveysData.map((e) => SurveyModel.fromJson(e)).toList();
      }

      throw Exception(response['message'] ?? 'Gagal mengambil survey by date');
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Gagal mengambil survey by date: ${e.toString()}');
    }
  }
}

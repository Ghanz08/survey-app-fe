import 'package:flutter/material.dart';
import '../models/dashboard_stats_model.dart';
import '../services/admin_service.dart';

class AdminProvider with ChangeNotifier {
  final AdminService _adminService = AdminService();

  // Dashboard stats
  DashboardStats? _dashboardStats;
  DashboardStats? get dashboardStats => _dashboardStats;

  // Status distribution
  List<StatusDistribution> _statusDistribution = [];
  List<StatusDistribution> get statusDistribution => _statusDistribution;

  // Monthly trends
  List<MonthlyTrend> _monthlyTrends = [];
  List<MonthlyTrend> get monthlyTrends => _monthlyTrends;

  // Top surveyors
  List<TopSurveyor> _topSurveyors = [];
  List<TopSurveyor> get topSurveyors => _topSurveyors;

  // Loading states
  bool _isLoadingStats = false;
  bool get isLoadingStats => _isLoadingStats;

  bool _isLoadingDistribution = false;
  bool get isLoadingDistribution => _isLoadingDistribution;

  bool _isLoadingTrends = false;
  bool get isLoadingTrends => _isLoadingTrends;

  bool _isLoadingSurveyors = false;
  bool get isLoadingSurveyors => _isLoadingSurveyors;

  // Error messages
  String? _statsError;
  String? get statsError => _statsError;

  String? _distributionError;
  String? get distributionError => _distributionError;

  String? _trendsError;
  String? get trendsError => _trendsError;

  String? _surveyorsError;
  String? get surveyorsError => _surveyorsError;

  // Get dashboard stats
  Future<void> getDashboardStats() async {
    _isLoadingStats = true;
    _statsError = null;
    notifyListeners();

    try {
      _dashboardStats = await _adminService.getDashboardStats();
      _isLoadingStats = false;
      _statsError = null;
      notifyListeners();
    } catch (e) {
      _isLoadingStats = false;
      _statsError = e.toString().replaceAll('Exception: ', '');
      _dashboardStats = null;
      notifyListeners();
      debugPrint('Error loading dashboard stats: $e');
    }
  }

  // Get status distribution
  Future<void> getStatusDistribution() async {
    _isLoadingDistribution = true;
    _distributionError = null;
    notifyListeners();

    try {
      _statusDistribution = await _adminService.getStatusDistribution();
      _isLoadingDistribution = false;
      _distributionError = null;
      notifyListeners();
    } catch (e) {
      _statusDistribution = [];
      _isLoadingDistribution = false;
      _distributionError = e.toString();
      notifyListeners();
      debugPrint('Error loading status distribution: $e');
    }
  }

  // Get monthly trends
  Future<void> getMonthlyTrends() async {
    _isLoadingTrends = true;
    _trendsError = null;
    notifyListeners();

    try {
      _monthlyTrends = await _adminService.getMonthlyTrends();
      _isLoadingTrends = false;
      _trendsError = null;
      notifyListeners();
    } catch (e) {
      _isLoadingTrends = false;
      _trendsError = e.toString();
      notifyListeners();
      debugPrint('Error loading monthly trends: $e');
    }
  }

  // Get top surveyors
  Future<void> getTopSurveyors({int limit = 10}) async {
    _isLoadingSurveyors = true;
    _surveyorsError = null;
    notifyListeners();

    try {
      _topSurveyors = await _adminService.getTopSurveyors(limit: limit);
      _isLoadingSurveyors = false;
      _surveyorsError = null;
      notifyListeners();
    } catch (e) {
      _isLoadingSurveyors = false;
      _surveyorsError = e.toString();
      notifyListeners();
      debugPrint('Error loading top surveyors: $e');
    }
  }

  // Load all dashboard data
  Future<void> loadAllDashboardData() async {
    await Future.wait([
      getDashboardStats(),
      getStatusDistribution(),
      getMonthlyTrends(),
      getTopSurveyors(),
    ]);
  }

  // Refresh dashboard
  Future<void> refreshDashboard() async {
    await loadAllDashboardData();
  }
}

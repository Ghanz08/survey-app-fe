import 'package:flutter/foundation.dart';
import '../models/survey_model.dart';
import '../services/survey_service.dart';

class SurveyProvider with ChangeNotifier {
  final SurveyService _surveyService = SurveyService();

  List<SurveyModel> _surveys = [];
  SurveyModel? _selectedSurvey;
  bool _isLoading = false;
  String? _error;

  // Stats
  int _totalSurveys = 0;
  int _draftCount = 0;
  int _submittedCount = 0;
  int _verifiedCount = 0;

  // Getters
  List<SurveyModel> get surveys => _surveys;
  SurveyModel? get selectedSurvey => _selectedSurvey;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalSurveys => _totalSurveys;
  int get draftCount => _draftCount;
  int get submittedCount => _submittedCount;
  int get verifiedCount => _verifiedCount;

  // Get surveys (with filters)
  Future<void> fetchSurveys({
    String? status,
    String? search,
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _surveyService.getSurveys(
        status: status,
        search: search,
        page: page,
        limit: limit,
      );

      if (response['success'] == true) {
        final surveysData = response['message']['surveys'] as List;
        _surveys = surveysData.map((e) => SurveyModel.fromJson(e)).toList();

        // Debug: Print status distribution
        if (kDebugMode) {
          print('=== Survey Fetch Debug ===');
          print('Filter status: $status');
          print('Total surveys: ${_surveys.length}');
          final tersimpan = _surveys.where((s) => s.isDraft).length;
          final terkirim = _surveys.where((s) => s.isSubmitted).length;
          final terverifikasi = _surveys.where((s) => s.isVerified).length;
          print(
            'TERSIMPAN: $tersimpan, TERKIRIM: $terkirim, TERVERIFIKASI: $terverifikasi',
          );
          print('========================');
        }
      }
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      if (kDebugMode) {
        print('Error fetching surveys: $_error');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // Get survey detail
  Future<void> fetchSurveyDetail(int id) async {
    _isLoading = true;
    _error = null;
    _selectedSurvey = null;
    notifyListeners();

    try {
      _selectedSurvey = await _surveyService.getSurveyDetail(id);
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _selectedSurvey = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Create survey
  Future<bool> createSurvey({
    required double longitudeX,
    required double latitudeY,
    required String alamatKeterangan,
    String? alamatGoogle,
    String? dokumenKeterangan,
    String? fotoPath,
    String? dokumenPath,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _surveyService.createSurvey(
        longitudeX: longitudeX,
        latitudeY: latitudeY,
        alamatKeterangan: alamatKeterangan,
        alamatGoogle: alamatGoogle,
        dokumenKeterangan: dokumenKeterangan,
        fotoPath: fotoPath,
        dokumenPath: dokumenPath,
      );

      _isLoading = false;
      notifyListeners();

      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update survey
  Future<bool> updateSurvey({
    required int id,
    required double longitudeX,
    required double latitudeY,
    required String alamatKeterangan,
    String? alamatGoogle,
    String? dokumenKeterangan,
    String? fotoPath,
    String? dokumenPath,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _surveyService.updateSurvey(
        id: id,
        longitudeX: longitudeX,
        latitudeY: latitudeY,
        alamatKeterangan: alamatKeterangan,
        alamatGoogle: alamatGoogle,
        dokumenKeterangan: dokumenKeterangan,
        fotoPath: fotoPath,
        dokumenPath: dokumenPath,
      );

      _isLoading = false;
      notifyListeners();

      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Submit survey
  Future<bool> submitSurvey(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _surveyService.submitSurvey(id);
      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Verify survey (Admin only)
  Future<bool> verifySurvey(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _surveyService.verifySurvey(id);
      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete survey
  Future<bool> deleteSurvey(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _surveyService.deleteSurvey(id);

      if (response['success'] == true) {
        // Remove from local list
        _surveys.removeWhere((s) => s.id == id);
      }

      _isLoading = false;
      notifyListeners();
      return response['success'] == true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Fetch survey stats
  Future<void> fetchStats() async {
    try {
      final stats = await _surveyService.getSurveyStats();
      _totalSurveys = stats['total'] ?? 0;
      _draftCount = stats['draft'] ?? 0;
      _submittedCount = stats['submitted'] ?? 0;
      _verifiedCount = stats['verified'] ?? 0;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear selected survey
  void clearSelectedSurvey() {
    _selectedSurvey = null;
    notifyListeners();
  }
}

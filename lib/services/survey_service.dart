import '../config/api_config.dart';
import '../models/survey_model.dart';
import 'api_service.dart';
import 'package:flutter/foundation.dart';

class SurveyService {
  final ApiService _api = ApiService();

  // Get surveys list
  Future<Map<String, dynamic>> getSurveys({
    String? status,
    String? search,
    int page = 1,
    int limit = 10,
  }) async {
    String endpoint = '${ApiConfig.surveys}?page=$page&limit=$limit';

    if (status != null && status.isNotEmpty) {
      endpoint += '&status=$status';
    }

    if (search != null && search.isNotEmpty) {
      endpoint += '&search=$search';
    }

    if (kDebugMode) {
      print('🔍 Fetching surveys from: $endpoint');
    }

    final response = await _api.get(endpoint);

    if (kDebugMode) {
      print('📦 Backend response success: ${response['success']}');
      if (response['success'] == true && response['message'] != null) {
        final surveys = response['message']['surveys'] as List?;
        print('📊 Total surveys from backend: ${surveys?.length ?? 0}');
      }
    }

    return response;
  }

  // Get survey detail
  Future<SurveyModel> getSurveyDetail(int id) async {
    try {
      final response = await _api.get(ApiConfig.surveyDetail(id));

      if (response['success'] == true) {
        // Backend return data di 'message' sebagai Map, 'data' sebagai String
        final data = response['message'];

        if (data == null || data is! Map) {
          throw Exception('Data survey tidak ditemukan');
        }

        return SurveyModel.fromJson(data as Map<String, dynamic>);
      }

      throw Exception(response['message'] ?? 'Gagal mengambil detail survey');
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Gagal mengambil detail survey: ${e.toString()}');
    }
  }

  // Create survey
  Future<Map<String, dynamic>> createSurvey({
    required double longitudeX,
    required double latitudeY,
    required String alamatKeterangan,
    String? alamatGoogle,
    String? dokumenKeterangan,
    String? fotoPath,
    String? dokumenPath,
  }) async {
    final fields = {
      'longitude_x': longitudeX.toString(),
      'latitude_y': latitudeY.toString(),
      'alamat_keterangan': alamatKeterangan,
      if (alamatGoogle != null && alamatGoogle.isNotEmpty)
        'alamat_google': alamatGoogle,
      if (dokumenKeterangan != null && dokumenKeterangan.isNotEmpty)
        'dokumen_keterangan': dokumenKeterangan,
    };

    final files = <String, String>{};

    if (fotoPath != null && fotoPath.isNotEmpty) {
      files['foto'] = fotoPath;
    }

    if (dokumenPath != null && dokumenPath.isNotEmpty) {
      files['dokumen'] = dokumenPath;
    }

    return await _api.postMultipart(ApiConfig.surveys, fields, files);
  }

  // Update survey
  Future<Map<String, dynamic>> updateSurvey({
    required int id,
    required double longitudeX,
    required double latitudeY,
    required String alamatKeterangan,
    String? alamatGoogle,
    String? dokumenKeterangan,
    String? fotoPath,
    String? dokumenPath,
  }) async {
    final fields = {
      'longitude_x': longitudeX.toString(),
      'latitude_y': latitudeY.toString(),
      'alamat_keterangan': alamatKeterangan,
      if (alamatGoogle != null && alamatGoogle.isNotEmpty)
        'alamat_google': alamatGoogle,
      if (dokumenKeterangan != null && dokumenKeterangan.isNotEmpty)
        'dokumen_keterangan': dokumenKeterangan,
    };

    final files = <String, String>{};

    if (fotoPath != null && fotoPath.isNotEmpty) {
      files['foto'] = fotoPath;
    }

    if (dokumenPath != null && dokumenPath.isNotEmpty) {
      files['dokumen'] = dokumenPath;
    }

    return await _api.putMultipart(ApiConfig.surveyDetail(id), fields, files);
  }

  // Submit survey (change status to TERKIRIM)
  Future<Map<String, dynamic>> submitSurvey(int surveyId) async {
    return await _api.post(ApiConfig.surveySubmit(surveyId), {});
  }

  // Verify survey (change status to TERVERIFIKASI) - Admin only
  Future<Map<String, dynamic>> verifySurvey(int surveyId) async {
    return await _api.post(ApiConfig.surveyVerify(surveyId), {});
  }

  // Delete survey
  Future<Map<String, dynamic>> deleteSurvey(int surveyId) async {
    return await _api.delete(ApiConfig.surveyDelete(surveyId));
  }

  // Get survey statistics (for dashboard)
  Future<Map<String, dynamic>> getSurveyStats() async {
    // This will get surveys and calculate stats locally
    // Or if backend provides stats endpoint, use that
    final response = await getSurveys(limit: 100);

    if (response['success'] == true) {
      final surveys = (response['message']['surveys'] as List)
          .map((e) => SurveyModel.fromJson(e))
          .toList();

      final total = surveys.length;
      final draft = surveys.where((s) => s.isDraft).length;
      final submitted = surveys.where((s) => s.isSubmitted).length;
      final verified = surveys.where((s) => s.isVerified).length;

      return {
        'total': total,
        'draft': draft,
        'submitted': submitted,
        'verified': verified,
      };
    }

    return {'total': 0, 'draft': 0, 'submitted': 0, 'verified': 0};
  }
}

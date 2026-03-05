import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class UserService {
  final ApiService _api = ApiService();

  // Get users list
  Future<Map<String, dynamic>> getUsers({
    String? search,
    int? roleUser,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      // Try with pagination first
      String endpoint = ApiConfig.users;
      List<String> queryParams = [];

      // Add pagination parameters
      queryParams.add('page=$page');
      queryParams.add('limit=$limit');

      if (search != null && search.isNotEmpty) {
        queryParams.add('search=$search');
      }

      if (roleUser != null) {
        queryParams.add('role_user=$roleUser');
      }

      if (queryParams.isNotEmpty) {
        endpoint += '?${queryParams.join('&')}';
      }

      if (kDebugMode) {
        print('🔍 Fetching users from: $endpoint');
      }

      final response = await _api.get(endpoint);

      if (response is! Map<String, dynamic>) {
        throw Exception('Response tidak valid: ${response.runtimeType}');
      }

      if (kDebugMode) {
        print('📦 Users response: ${response['success']}');
        print('📦 Users response data type: ${response['data'].runtimeType}');
        print('📦 Users response full: $response');
      }

      // Parse response with pagination support
      List<UserModel> users = [];
      Map<String, dynamic>? pagination;

      // Priority 1: Check response['data'] (NEW correct backend format)
      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];

        if (data is Map<String, dynamic>) {
          // Response with pagination: {users: [], pagination: {}}
          if (data['users'] is List) {
            if (kDebugMode) {
              print('📋 Raw user data from backend:');
              for (var userData in data['users']) {
                print('  User: $userData');
              }
            }
            users = (data['users'] as List)
                .map((e) => UserModel.fromJson(e))
                .toList();
          }

          if (data['pagination'] != null) {
            pagination = data['pagination'] as Map<String, dynamic>;
          }
        } else if (data is List) {
          // Response without pagination: []
          users = data.map((e) => UserModel.fromJson(e)).toList();
        }
      }

      // Priority 2: Fallback to response['message'] (OLD backend format)
      if (users.isEmpty && response['message'] != null) {
        final messageData = response['message'];

        if (messageData is Map<String, dynamic>) {
          if (messageData['users'] is List) {
            users = (messageData['users'] as List)
                .map((e) => UserModel.fromJson(e))
                .toList();
          }

          if (messageData['pagination'] != null) {
            pagination = messageData['pagination'] as Map<String, dynamic>;
          }
        } else if (messageData is List) {
          users = messageData.map((e) => UserModel.fromJson(e)).toList();
        }
      }

      if (kDebugMode) {
        print('✅ Parsed ${users.length} users');
      }

      return {'users': users, 'pagination': pagination};
    } catch (e) {
      debugPrint('getUsers error: $e');

      // Fallback: Try without pagination if it fails
      if (e.toString().contains('Data tidak ditemukan')) {
        if (kDebugMode) {
          print('⚠️ Pagination not supported, trying without pagination...');
        }

        try {
          String fallbackEndpoint = ApiConfig.users;

          if (search != null && search.isNotEmpty) {
            fallbackEndpoint += '?search=$search';
          }

          final fallbackResponse = await _api.get(fallbackEndpoint);

          if (kDebugMode) {
            print('📦 Fallback response: $fallbackResponse');
          }

          List<UserModel> users = [];

          if (fallbackResponse['message'] != null) {
            final messageData = fallbackResponse['message'];

            if (messageData is Map<String, dynamic> &&
                messageData['users'] is List) {
              users = (messageData['users'] as List)
                  .map((e) => UserModel.fromJson(e))
                  .toList();
            } else if (messageData is List) {
              users = messageData.map((e) => UserModel.fromJson(e)).toList();
            }
          } else if (fallbackResponse['data'] is List) {
            users = (fallbackResponse['data'] as List)
                .map((e) => UserModel.fromJson(e))
                .toList();
          }

          if (kDebugMode) {
            print('✅ Fallback parsed ${users.length} users');
          }

          return {'users': users, 'pagination': null};
        } catch (fallbackError) {
          debugPrint('Fallback also failed: $fallbackError');
          rethrow;
        }
      }

      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('${e.toString()}');
    }
  }

  // Get user detail
  Future<UserModel> getUserDetail(int id) async {
    final response = await _api.get(ApiConfig.userDetail(id));

    if (response['success'] == true) {
      return UserModel.fromJson(response['data']);
    }

    throw Exception('Failed to get user detail');
  }

  // Create user
  Future<Map<String, dynamic>> createUser({
    required String username,
    required String password,
    required String noHp,
    required String ktp,
    required int roleUser,
    String? alamat,
    String? keterangan,
  }) async {
    final data = {
      'username': username,
      'password': password,
      'no_hp': noHp,
      'ktp': ktp,
      'role_user': roleUser,
      if (alamat != null && alamat.isNotEmpty) 'alamat': alamat,
      if (keterangan != null && keterangan.isNotEmpty) 'keterangan': keterangan,
    };

    if (kDebugMode) {
      print('➕ Creating user');
      print('➕ Endpoint: ${ApiConfig.users}');
      print('➕ Data: $data');
    }

    final response = await _api.post(ApiConfig.users, data);

    if (kDebugMode) {
      print('✅ Create response: $response');
    }

    return response;
  }

  // Update user
  Future<Map<String, dynamic>> updateUser({
    required int id,
    required String username,
    String? password,
    required String noHp,
    required String ktp,
    required int roleUser,
    String? alamat,
    String? keterangan,
  }) async {
    final data = {
      'username': username,
      'no_hp': noHp,
      'ktp': ktp,
      'role_user': roleUser,
      if (alamat != null && alamat.isNotEmpty) 'alamat': alamat,
      if (keterangan != null && keterangan.isNotEmpty) 'keterangan': keterangan,
    };

    // Only include password if it's being changed
    if (password != null && password.isNotEmpty) {
      data['password'] = password;
    }

    if (kDebugMode) {
      print('🔄 Updating user $id');
      print('🔄 Endpoint: ${ApiConfig.userDetail(id)}');
      print('🔄 Data: $data');
    }

    final response = await _api.put(ApiConfig.userDetail(id), data);

    if (kDebugMode) {
      print('✅ Update response: $response');
    }

    return response;
  }

  // Delete user
  Future<Map<String, dynamic>> deleteUser(int id) async {
    return await _api.delete(ApiConfig.userDelete(id));
  }

  // Get user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    final response = await getUsers(limit: 1000);
    final users = response['users'] as List<UserModel>;

    final admins = users.where((u) => u.isAdmin).length;
    final surveyors = users.where((u) => u.isSurveyor).length;

    return {'total': users.length, 'admins': admins, 'surveyors': surveyors};
  }
}

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../config/constants.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  // Login
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _api.post(ApiConfig.login, {
      'username': username,
      'password': password,
    });

    // Save token & user data if login successful
    if (response['success'] == true) {
      final token = response['data']['token'];
      final userData = response['data']['user'];

      await _saveToken(token);
      await _saveUserData(userData);
    }

    return response;
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyJwtToken);
    await prefs.remove(AppConstants.keyUserData);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyJwtToken);
    return token != null && token.isNotEmpty;
  }

  // Get current user data from local storage
  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(AppConstants.keyUserData);

    if (userData != null) {
      final userJson = json.decode(userData);
      return UserModel.fromJson(userJson);
    }

    return null;
  }

  // Get profile from API
  Future<UserModel> getProfile() async {
    final response = await _api.get(ApiConfig.profile);

    if (response['success'] == true) {
      final userData = response['data'];
      await _saveUserData(userData);
      return UserModel.fromJson(userData);
    }

    throw Exception('Failed to get profile');
  }

  // Save JWT token to local storage
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyJwtToken, token);
  }

  // Save user data to local storage
  Future<void> _saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserData, json.encode(userData));
  }

  // Get JWT token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyJwtToken);
  }
}

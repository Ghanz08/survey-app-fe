import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../config/constants.dart';

class ApiService {
  // Get JWT Token from storage
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyJwtToken);
  }

  // GET Request
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final token = await getToken();
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      if (kDebugMode) {
        print('🌐 GET Request: $uri');
        print('🔑 Has token: ${token != null}');
      }

      final response = await http
          .get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(ApiConfig.timeout);

      if (kDebugMode) {
        print('📡 Status code: ${response.statusCode}');
        print('📡 Response body: ${response.body}');
      }

      return _handleResponse(response);
    } on SocketException {
      throw Exception(AppConstants.errorNetwork);
    } on http.ClientException {
      throw Exception(AppConstants.errorServer);
    } catch (e) {
      if (kDebugMode) {
        print('❌ GET Error: $e');
      }
      throw Exception('Error: ${e.toString()}');
    }
  }

  // POST Request
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await getToken();
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      if (kDebugMode) {
        print('🌐 POST Request: $uri');
        print('🔑 Has token: ${token != null}');
        print('📤 Body: ${json.encode(data)}');
      }

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: json.encode(data),
          )
          .timeout(ApiConfig.timeout);

      if (kDebugMode) {
        print('📡 Status code: ${response.statusCode}');
        print('📡 Response body: ${response.body}');
      }

      return _handleResponse(response);
    } on SocketException {
      throw Exception(AppConstants.errorNetwork);
    } on http.ClientException {
      throw Exception(AppConstants.errorServer);
    } catch (e) {
      if (kDebugMode) {
        print('❌ POST Error: $e');
      }
      throw Exception('Error: ${e.toString()}');
    }
  }

  // PUT Request
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await getToken();
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      if (kDebugMode) {
        print('🌐 PUT Request: $uri');
        print('🔑 Has token: ${token != null}');
        print('📤 Body: ${json.encode(data)}');
      }

      final response = await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: json.encode(data),
          )
          .timeout(ApiConfig.timeout);

      if (kDebugMode) {
        print('📡 Status code: ${response.statusCode}');
        print('📡 Response body: ${response.body}');
      }

      return _handleResponse(response);
    } on SocketException {
      throw Exception(AppConstants.errorNetwork);
    } on http.ClientException {
      throw Exception(AppConstants.errorServer);
    } catch (e) {
      if (kDebugMode) {
        print('❌ PUT Error: $e');
      }
      throw Exception('Error: ${e.toString()}');
    }
  }

  // DELETE Request
  Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final token = await getToken();
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      if (kDebugMode) {
        print('🌐 DELETE Request: $uri');
        print('🔑 Has token: ${token != null}');
      }

      final response = await http
          .delete(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(ApiConfig.timeout);

      if (kDebugMode) {
        print('📡 Status code: ${response.statusCode}');
        print('📡 Response body: ${response.body}');
      }

      return _handleResponse(response);
    } on SocketException {
      throw Exception(AppConstants.errorNetwork);
    } on http.ClientException {
      throw Exception(AppConstants.errorServer);
    } catch (e) {
      if (kDebugMode) {
        print('❌ DELETE Error: $e');
      }
      throw Exception('Error: ${e.toString()}');
    }
  }

  // POST Multipart (untuk upload foto/dokumen)
  Future<Map<String, dynamic>> postMultipart(
    String endpoint,
    Map<String, String> fields,
    Map<String, String> files, // {fieldName: filePath}
  ) async {
    try {
      final token = await getToken();
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final request = http.MultipartRequest('POST', uri);

      // Add headers
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Add fields
      request.fields.addAll(fields);

      // Add files
      for (var entry in files.entries) {
        if (entry.value.isNotEmpty) {
          final file = File(entry.value);
          if (await file.exists()) {
            final extension = entry.value.split('.').last.toLowerCase();

            // Determine content type based on extension
            MediaType? contentType;
            if (entry.key == 'foto') {
              if (extension == 'jpg' || extension == 'jpeg') {
                contentType = MediaType('image', 'jpeg');
              } else if (extension == 'png') {
                contentType = MediaType('image', 'png');
              }
            } else if (entry.key == 'dokumen') {
              if (extension == 'pdf') {
                contentType = MediaType('application', 'pdf');
              } else if (extension == 'jpg' || extension == 'jpeg') {
                contentType = MediaType('image', 'jpeg');
              } else if (extension == 'png') {
                contentType = MediaType('image', 'png');
              }
            }

            request.files.add(
              await http.MultipartFile.fromPath(
                entry.key,
                entry.value,
                contentType: contentType,
              ),
            );
          }
        }
      }

      final streamedResponse = await request.send().timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } on SocketException {
      throw Exception(AppConstants.errorNetwork);
    } on http.ClientException {
      throw Exception(AppConstants.errorServer);
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // PUT Multipart (untuk update dengan upload)
  Future<Map<String, dynamic>> putMultipart(
    String endpoint,
    Map<String, String> fields,
    Map<String, String> files,
  ) async {
    try {
      final token = await getToken();
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');

      final request = http.MultipartRequest('PUT', uri);

      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.fields.addAll(fields);

      // Add files with proper content type
      for (var entry in files.entries) {
        if (entry.value.isNotEmpty) {
          final file = File(entry.value);
          if (await file.exists()) {
            final extension = entry.value.split('.').last.toLowerCase();

            MediaType? contentType;
            if (entry.key == 'foto') {
              if (extension == 'jpg' || extension == 'jpeg') {
                contentType = MediaType('image', 'jpeg');
              } else if (extension == 'png') {
                contentType = MediaType('image', 'png');
              }
            } else if (entry.key == 'dokumen') {
              if (extension == 'pdf') {
                contentType = MediaType('application', 'pdf');
              } else if (extension == 'jpg' || extension == 'jpeg') {
                contentType = MediaType('image', 'jpeg');
              } else if (extension == 'png') {
                contentType = MediaType('image', 'png');
              }
            }

            request.files.add(
              await http.MultipartFile.fromPath(
                entry.key,
                entry.value,
                contentType: contentType,
              ),
            );
          }
        }
      }

      final streamedResponse = await request.send().timeout(ApiConfig.timeout);
      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } on SocketException {
      throw Exception(AppConstants.errorNetwork);
    } on http.ClientException {
      throw Exception(AppConstants.errorServer);
    } catch (e) {
      throw Exception('Error: ${e.toString()}');
    }
  }

  // Handle Response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = json.decode(response.body);
      return data as Map<String, dynamic>;
    } else if (response.statusCode == 401) {
      throw Exception(AppConstants.errorUnauthorized);
    } else if (response.statusCode == 404) {
      throw Exception(AppConstants.errorNotFound);
    } else {
      final error = json.decode(response.body);
      throw Exception(error['message'] ?? AppConstants.errorServer);
    }
  }
}

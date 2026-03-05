import 'dart:convert';
import 'package:http/http.dart' as http;

class GeocodingService {
  // Nominatim API endpoint (OpenStreetMap)
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  // User-Agent header (required by Nominatim usage policy)
  static const String _userAgent = 'SurveyApp/1.0';

  /// Reverse geocoding: Convert coordinates to address
  /// Returns formatted address string or null if failed
  Future<String?> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/reverse?format=json&lat=$latitude&lon=$longitude&zoom=18&addressdetails=1',
      );

      final response = await http
          .get(
            url,
            headers: {
              'User-Agent': _userAgent,
              'Accept-Language': 'id', // Indonesian language
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timeout');
            },
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Extract address components
        final address = data['address'] as Map<String, dynamic>?;

        if (address == null) {
          return data['display_name'] as String?;
        }

        // Build formatted address (Indonesian style)
        List<String> addressParts = [];

        // Road/street
        if (address['road'] != null) {
          addressParts.add(address['road']);
        } else if (address['pedestrian'] != null) {
          addressParts.add(address['pedestrian']);
        }

        // House number
        if (address['house_number'] != null) {
          if (addressParts.isNotEmpty) {
            addressParts[0] = '${address['house_number']} ${addressParts[0]}';
          } else {
            addressParts.add(address['house_number']);
          }
        }

        // Neighbourhood/suburb/village
        if (address['neighbourhood'] != null) {
          addressParts.add(address['neighbourhood']);
        } else if (address['suburb'] != null) {
          addressParts.add(address['suburb']);
        } else if (address['village'] != null) {
          addressParts.add(address['village']);
        }

        // City/town
        if (address['city'] != null) {
          addressParts.add(address['city']);
        } else if (address['town'] != null) {
          addressParts.add(address['town']);
        } else if (address['municipality'] != null) {
          addressParts.add(address['municipality']);
        }

        // State/province
        if (address['state'] != null) {
          addressParts.add(address['state']);
        }

        // Postcode
        if (address['postcode'] != null) {
          addressParts.add(address['postcode']);
        }

        // Country
        if (address['country'] != null) {
          addressParts.add(address['country']);
        }

        if (addressParts.isEmpty) {
          return data['display_name'] as String?;
        }

        return addressParts.join(', ');
      } else {
        print('Geocoding error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Geocoding exception: $e');
      return null;
    }
  }

  /// Get address details with retry mechanism
  Future<String?> getAddressWithRetry({
    required double latitude,
    required double longitude,
    int maxRetries = 2,
  }) async {
    for (int i = 0; i < maxRetries; i++) {
      final address = await getAddressFromCoordinates(
        latitude: latitude,
        longitude: longitude,
      );

      if (address != null) {
        return address;
      }

      // Wait before retry (respect Nominatim rate limit: 1 request per second)
      if (i < maxRetries - 1) {
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    return null;
  }
}

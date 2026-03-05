import 'package:geolocator/geolocator.dart';
import '../config/constants.dart';

class LocationService {
  // Check & Request GPS Permission
  Future<bool> checkPermission() async {
    // Check if location services are enabled
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(AppConstants.errorGpsDisabled);
    }

    // Check permission status
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception(AppConstants.errorGpsPermission);
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        '${AppConstants.errorGpsPermission} Silakan aktifkan dari Settings.',
      );
    }

    return true;
  }

  // Get Current Position (GPS Coordinates)
  Future<Position> getCurrentPosition() async {
    try {
      // Check permission first
      await checkPermission();

      // Get current position with high accuracy and timeout
      Position position =
          await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 30),
          ).timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception(
                'Timeout: Gagal mendapatkan lokasi dalam 30 detik. Pastikan GPS aktif dan berada di area terbuka.',
              );
            },
          );

      return position;
    } catch (e) {
      if (e.toString().contains('Timeout')) {
        rethrow;
      }
      throw Exception('Gagal mendapatkan lokasi: ${e.toString()}');
    }
  }

  // Validate GPS Accuracy
  bool isAccuracyGood(Position position) {
    // Accuracy dalam meter, < 20m dianggap bagus
    return position.accuracy < AppConstants.gpsAccuracyThreshold;
  }

  // Get accuracy status text
  String getAccuracyStatus(Position position) {
    final accuracy = position.accuracy;

    if (accuracy < 10) {
      return 'Excellent (${accuracy.toStringAsFixed(1)}m)';
    } else if (accuracy < 20) {
      return 'Good (${accuracy.toStringAsFixed(1)}m)';
    } else if (accuracy < 50) {
      return 'Fair (${accuracy.toStringAsFixed(1)}m)';
    } else {
      return 'Poor (${accuracy.toStringAsFixed(1)}m)';
    }
  }

  // Calculate distance between two coordinates (in meters)
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  // Open device location settings
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  // Get last known position (faster but may be outdated)
  Future<Position?> getLastKnownPosition() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      return null;
    }
  }

  // Listen to position updates (for real-time tracking)
  Stream<Position> getPositionStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}

import 'package:geolocator/geolocator.dart';
import '../constants/app_constants.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final bool isFallback;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.isFallback,
  });
}

class LocationService {
  Future<LocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          latitude: AppConstants.campusLat,
          longitude: AppConstants.campusLng,
          isFallback: true,
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            latitude: AppConstants.campusLat,
            longitude: AppConstants.campusLng,
            isFallback: true,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          latitude: AppConstants.campusLat,
          longitude: AppConstants.campusLng,
          isFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        isFallback: false,
      );
    } catch (_) {
      return const LocationResult(
        latitude: AppConstants.campusLat,
        longitude: AppConstants.campusLng,
        isFallback: true,
      );
    }
  }
}
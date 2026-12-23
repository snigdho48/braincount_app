import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Result class to hold location data (GPS or IP-based)
class LocationResult {
  final double latitude;
  final double longitude;
  final double accuracy; // in meters
  final bool isFromIP; // true if location is from IP, false if from GPS

  LocationResult({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.isFromIP = false,
  });

  /// Create from GPS Position
  factory LocationResult.fromPosition(Position position) {
    return LocationResult(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      isFromIP: false,
    );
  }

  /// Create from IP location
  factory LocationResult.fromIP(double latitude, double longitude) {
    return LocationResult(
      latitude: latitude,
      longitude: longitude,
      accuracy: 50.0, // IP-based location has lower accuracy (~1000m)
      isFromIP: true,
    );
  }
}

class LocationService {
  /// Get the current location of the device
  /// Tries GPS first, falls back to IP-based location if permission is denied
  /// Returns LocationResult if successful, null if failed
  static Future<LocationResult?> getCurrentLocation() async {
    try {
      // Check current permission status first
      PermissionStatus currentStatus = await Permission.location.status;
      
      PermissionStatus permissionStatus = currentStatus;
      
      // Request permission if not already granted
      // This will show the permission dialog
      if (!currentStatus.isGranted && !currentStatus.isLimited) {
        // Request permission using permission_handler - this shows the system dialog
        permissionStatus = await Permission.location.request();
      }
      
      // If permanently denied, we can't request again - use IP fallback
      if (permissionStatus.isPermanentlyDenied) {
        return await _getLocationFromIP();
      }
      
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Location services disabled, use IP fallback
        return await _getLocationFromIP();
      }

      // If permission is granted, try to get GPS location
      if (permissionStatus.isGranted || permissionStatus.isLimited) {
        try {
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 10),
          );
          return LocationResult.fromPosition(position);
        } catch (e) {
          // GPS failed, fallback to IP-based location
          return await _getLocationFromIP();
        }
      }
      
      // Permission denied, use IP fallback
      return await _getLocationFromIP();
    } catch (e) {
      // If all else fails, try IP fallback
      return await _getLocationFromIP();
    }
  }

  /// Get the device's GPS position only (no IP fallback).
  /// Use this for anything that proves the user is physically somewhere
  /// (IP location is city-level and must never pass a geofence).
  /// Returns null if permission is denied, location is off, or GPS times out.
  static Future<LocationResult?> getGpsLocation() async {
    try {
      PermissionStatus permissionStatus = await Permission.location.status;
      if (!permissionStatus.isGranted && !permissionStatus.isLimited) {
        permissionStatus = await Permission.location.request();
      }
      if (!permissionStatus.isGranted && !permissionStatus.isLimited) {
        return null;
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        return null;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult.fromPosition(position);
    } catch (e) {
      return null;
    }
  }

  /// Get approximate location from IP address using GeoJS API
  /// Returns LocationResult with approximate coordinates, or null if failed
  /// Reference: https://get.geojs.io/v1/ip/geo.json
  static Future<LocationResult?> _getLocationFromIP() async {
    try {
      final response = await http.get(
        Uri.parse('https://get.geojs.io/v1/ip/geo.json'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        
        final latitudeStr = data['latitude'] as String?;
        final longitudeStr = data['longitude'] as String?;
        
        if (latitudeStr != null && longitudeStr != null) {
          final latitude = double.tryParse(latitudeStr);
          final longitude = double.tryParse(longitudeStr);
          
          if (latitude != null && longitude != null) {
            return LocationResult.fromIP(latitude, longitude);
          }
        }
      }
      return null;
    } catch (e) {
      // IP location fallback also failed
      return null;
    }
  }

  /// Calculate the distance between two coordinates in meters
  /// Uses Haversine formula for accurate distance calculation
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  /// Check if user's current location is within the specified radius (in meters) of the target location
  /// Returns true if within radius, false otherwise
  static Future<bool> isWithinRadius({
    required double targetLatitude,
    required double targetLongitude,
    required double radiusInMeters,
  }) async {
    try {
      // Get current location (GPS or IP fallback)
      LocationResult? currentLocation = await getCurrentLocation();
      
      if (currentLocation == null) {
        return false;
      }

      // Calculate distance
      double distance = calculateDistance(
        currentLocation.latitude,
        currentLocation.longitude,
        targetLatitude,
        targetLongitude,
      );

      // Check if within radius
      return distance <= radiusInMeters;
    } catch (e) {
      return false;
    }
  }

  /// Get distance in meters between user's current location and target location
  /// Returns distance in meters, or null if location cannot be obtained
  static Future<double?> getDistanceToLocation({
    required double targetLatitude,
    required double targetLongitude,
  }) async {
    try {
      LocationResult? currentLocation = await getCurrentLocation();
      
      if (currentLocation == null) {
        return null;
      }

      return calculateDistance(
        currentLocation.latitude,
        currentLocation.longitude,
        targetLatitude,
        targetLongitude,
      );
    } catch (e) {
      return null;
    }
  }
}

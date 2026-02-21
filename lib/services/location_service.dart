import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static Future<bool> enableLocationSharing() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Request to enable location services
        await Geolocator.openLocationSettings();
        return false;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Open app settings for user to manually enable
        await openAppSettings();
        return false;
      }

      return true;
    } catch (e) {
      print('Error enabling location: $e');
      return false;
    }
  }

  static Future<Position?> getCurrentLocation() async {
    try {
      // Check permissions first
      bool hasPermission = await isLocationEnabled();
      if (!hasPermission) {
        print('Location permission not granted');
        return null;
      }
      
      print('Getting current location...');
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      print('Error getting location: $e');
      
      // Try with lower accuracy as fallback
      try {
        print('Trying with lower accuracy...');
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 5),
        );
      } catch (e2) {
        print('Fallback location also failed: $e2');
        return null;
      }
    }
  }

  static Future<bool> isLocationEnabled() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();
      
      return serviceEnabled && 
             (permission == LocationPermission.always || 
              permission == LocationPermission.whileInUse);
    } catch (e) {
      return false;
    }
  }
}
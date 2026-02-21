import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_service.dart';

class RealtimeLocationService {
  static StreamSubscription<Position>? _locationSubscription;
  static bool _isTracking = false;
  static Timer? _locationTimer;

  static bool get isTracking => _isTracking;

  static Future<bool> startLocationSharing() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return false;
      }

      if (permission == LocationPermission.deniedForever) return false;

      _isTracking = true;
      print('🌍 Starting real-time location sharing...');

      // Start location stream with high accuracy
      _locationSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10, // Update every 10 meters
        ),
      ).listen((Position position) {
        _updateLocationToFirebase(position);
      });

      // Also update every 30 seconds regardless of movement
      _locationTimer = Timer.periodic(const Duration(seconds: 30), (timer) async {
        try {
          Position position = await Geolocator.getCurrentPosition();
          _updateLocationToFirebase(position);
        } catch (e) {
          print('Timer location update error: $e');
        }
      });

      return true;
    } catch (e) {
      print('Error starting location sharing: $e');
      return false;
    }
  }

  static void _updateLocationToFirebase(Position position) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      Map<String, dynamic> locationData = {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'speed': position.speed,
        'heading': position.heading,
        'isLive': true,
      };

      await FirebaseService.updateUserLocation(user.uid, locationData);
      print('📍 Location updated: ${position.latitude}, ${position.longitude}');
    } catch (e) {
      print('Error updating location to Firebase: $e');
    }
  }

  static Future<void> stopLocationSharing() async {
    try {
      _isTracking = false;
      _locationSubscription?.cancel();
      _locationTimer?.cancel();
      
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Mark location as not live
        await FirebaseService.updateUserLocation(user.uid, {'isLive': false});
      }
      
      print('🛑 Location sharing stopped');
    } catch (e) {
      print('Error stopping location sharing: $e');
    }
  }

  static Future<Map<String, dynamic>?> getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();
      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };
    } catch (e) {
      print('Error getting current location: $e');
      return null;
    }
  }

  static String generateLiveLocationLink(double latitude, double longitude) {
    return 'https://maps.google.com/?q=$latitude,$longitude';
  }
}
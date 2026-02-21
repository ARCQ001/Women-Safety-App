import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart';
import 'realtime_location_service.dart';

class SMSSOSService {
  static Future<bool> sendToAllGuardians(List<Map<String, dynamic>> guardians) async {
    try {
      if (guardians.isEmpty) return false;

      // Get location
      Position? position;
      try {
        position = await LocationService.getCurrentLocation().timeout(
          const Duration(seconds: 5),
          onTimeout: () => null,
        );
      } catch (e) {
        print('Location error: $e');
      }

      String locationText = '';
      String googleMapsLink = '';

      if (position != null) {
        locationText = 'Location: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
        googleMapsLink = 'https://maps.google.com/?q=${position.latitude},${position.longitude}';
      } else {
        locationText = 'Location: Unable to get current location';
      }

      String liveTrackingText = '';
      if (RealtimeLocationService.isTracking) {
        liveTrackingText = '\n🔴 LIVE TRACKING ACTIVE - I can be tracked in real-time';
      }

      String emergencyMessage = '''🚨 EMERGENCY ALERT 🚨

I am in DANGER and need immediate help!

$locationText

${googleMapsLink.isNotEmpty ? 'Location Link: $googleMapsLink' : ''}$liveTrackingText

Please contact me immediately or call emergency services.

- Sent from Zyguard Safety App''';

      print('=== SMS SOS TO ALL ${guardians.length} GUARDIANS ===');
      
      // Send SMS to ALL guardians simultaneously
      List<Future<bool>> sendTasks = [];
      
      for (int i = 0; i < guardians.length; i++) {
        var guardian = guardians[i];
        print('Preparing SMS send to: ${guardian['name']} - ${guardian['phone']}');
        
        // Add each SMS send task to the list
        sendTasks.add(_sendSMSToGuardian(guardian, emergencyMessage));
      }
      
      // Execute ALL SMS sends simultaneously
      print('📱 Sending SMS to ALL guardians INSTANTLY...');
      List<bool> results = await Future.wait(sendTasks);
      
      // Count successes
      int successCount = results.where((result) => result).length;
      
      print('✅ SMS SOS Results: $successCount/${guardians.length} guardians');
      
      // Print individual results
      for (int i = 0; i < guardians.length; i++) {
        String status = results[i] ? '✅ SUCCESS' : '❌ FAILED';
        print('$status: ${guardians[i]['name']} - ${guardians[i]['phone']}');
      }
      
      return successCount > 0;
    } catch (e) {
      print('Error in SMSSOSService: $e');
      return false;
    }
  }

  static Future<bool> _sendSMSToGuardian(Map<String, dynamic> guardian, String message) async {
    try {
      String phone = guardian['phone'].toString().trim();
      phone = phone.replaceAll(RegExp(r'[^\d]'), '');
      
      if (phone.isEmpty) return false;
      
      if (!phone.startsWith('91') && phone.length == 10) {
        phone = '91$phone';
      }

      String encodedMessage = Uri.encodeComponent(message);
      String smsUrl = 'sms:$phone?body=$encodedMessage';
      
      print('📱 Opening SMS for ${guardian['name']}: $smsUrl');
      
      final Uri uri = Uri.parse(smsUrl);
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return false;
    } catch (e) {
      print('Error sending SMS to ${guardian['name']}: $e');
      return false;
    }
  }
}
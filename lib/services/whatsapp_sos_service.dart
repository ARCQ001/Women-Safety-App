import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart';
import 'realtime_location_service.dart';

class WhatsAppSOSService {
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

      // Create emergency message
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

      print('=== WHATSAPP SOS TO ALL ${guardians.length} GUARDIANS ===');
      
      // Send WhatsApp message to ALL guardians one by one
      bool overallSuccess = false;
      int successCount = 0;
      
      for (int i = 0; i < guardians.length; i++) {
        var guardian = guardians[i];
        String phone = guardian['phone'].toString().trim();
        String name = guardian['name'].toString();
        
        print('Sending WhatsApp to guardian ${i + 1}: $name - $phone');
        
        // Clean phone number
        phone = phone.replaceAll(RegExp(r'[^\d]'), '');
        
        if (phone.isEmpty) {
          print('Empty phone number for $name');
          continue;
        }
        
        // Add country code if not present
        if (!phone.startsWith('91') && phone.length == 10) {
          phone = '91$phone';
        }
        
        // Send WhatsApp message
        bool success = await _sendWhatsAppMessage(phone, emergencyMessage);
        
        if (success) {
          print('Successfully opened WhatsApp for $name');
          successCount++;
          overallSuccess = true;
        } else {
          print('Failed to open WhatsApp for $name');
        }
        
        // Add delay between messages to avoid spam detection
        if (i < guardians.length - 1) {
          await Future.delayed(const Duration(seconds: 2));
        }
      }
      
      print('WhatsApp SOS opened for $successCount out of ${guardians.length} guardians');
      return overallSuccess;
    } catch (e) {
      print('Error in WhatsAppSOSService: $e');
      return false;
    }
  }
  
  static Future<bool> _sendWhatsAppMessage(String phone, String message) async {
    try {
      String encodedMessage = Uri.encodeComponent(message);
      String whatsappUrl = 'https://wa.me/$phone?text=$encodedMessage';
      
      print('WhatsApp URL: $whatsappUrl');
      
      final Uri uri = Uri.parse(whatsappUrl);
      if (await canLaunchUrl(uri)) {
        bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        print('Launch result: $launched');
        return launched;
      } else {
        // Try alternative format
        String altUrl = 'whatsapp://send?phone=$phone&text=$encodedMessage';
        final Uri altUri = Uri.parse(altUrl);
        if (await canLaunchUrl(altUri)) {
          return await launchUrl(altUri, mode: LaunchMode.externalApplication);
        }
      }
      return false;
    } catch (e) {
      print('WhatsApp error: $e');
      return false;
    }
  }
}
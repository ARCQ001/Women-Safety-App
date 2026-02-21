import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'whatsapp_sos_service.dart';
import 'sms_sos_service.dart';
import 'realtime_location_service.dart';

class DualSOSService {
  static Future<bool> showSOSOptions(BuildContext context, List<Map<String, dynamic>> guardians) async {
    if (guardians.isEmpty) return false;

    bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning, color: Color(0xFFE53E3E), size: 28),
            const SizedBox(width: 8),
            Text(
              'Emergency SOS',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFE53E3E),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose how to send emergency alert to your guardians:',
              style: GoogleFonts.poppins(fontSize: 16),
            ),
            const SizedBox(height: 20),
            
            // WhatsApp Option
            Container(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context, true), // WhatsApp
                icon: const Icon(Icons.chat, color: Colors.white),
                label: Column(
                  children: [
                    Text(
                      'WhatsApp Message',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Send via WhatsApp app',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366), // WhatsApp green
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // SMS Option
            Container(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context, false), // SMS
                icon: const Icon(Icons.sms, color: Colors.white),
                label: Column(
                  children: [
                    Text(
                      'SMS Message',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Send via SMS app',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3), // Blue for SMS
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );

    if (result == null) return false; // User cancelled

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Color(0xFFE53E3E)),
            const SizedBox(height: 16),
            Text(
              result! 
                ? 'Sending WhatsApp SOS...' 
                : 'Sending SMS SOS...',
              style: GoogleFonts.poppins(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );

    bool success;
    if (result) {
      // Send WhatsApp SOS
      success = await WhatsAppSOSService.sendToAllGuardians(guardians);
    } else {
      // Send SMS SOS
      success = await SMSSOSService.sendToAllGuardians(guardians);
    }

    // Hide loading dialog
    Navigator.pop(context);

    // Show result
    _showResultDialog(context, success, result, guardians.length);
    
    // If SOS was successful and location sharing is not active, suggest enabling it
    if (success && !RealtimeLocationService.isTracking) {
      _showLocationSharingDialog(context);
    }
    
    return success;
  }

  static void _showResultDialog(BuildContext context, bool success, bool isWhatsApp, int guardianCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              color: success ? Colors.green : Colors.red,
              size: 28,
            ),
            const SizedBox(width: 8),
            Text(
              success ? 'SOS Sent!' : 'SOS Failed',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: success ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (success) ...[
              Text(
                isWhatsApp 
                  ? 'WhatsApp opened for $guardianCount guardians.'
                  : 'SMS app opened for $guardianCount guardians.',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                isWhatsApp
                  ? 'Press send button in WhatsApp for each guardian.'
                  : 'Press send button in SMS app for each guardian.',
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
              ),
            ] else ...[
              Text(
                isWhatsApp
                  ? 'WhatsApp SOS could not be sent. This might be because:'
                  : 'SMS SOS could not be sent. This might be because:',
                style: GoogleFonts.poppins(),
              ),
              const SizedBox(height: 12),
              Text(
                isWhatsApp
                  ? '• WhatsApp is not installed\n• No internet connection\n• Phone numbers are incorrect'
                  : '• SMS app is not available\n• Phone numbers are incorrect\n• No SMS permission',
                style: GoogleFonts.poppins(fontSize: 14),
              ),
            ],
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: success ? Colors.green : Colors.red,
            ),
            child: Text(
              'OK',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  static void _showLocationSharingDialog(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.live_tv, color: Colors.blue, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Enable Live Tracking?',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            content: Text(
              'For better safety, enable live location sharing so your guardians can track you in real-time.',
              style: GoogleFonts.poppins(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Later', style: GoogleFonts.poppins()),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await RealtimeLocationService.startLocationSharing();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: Text('Enable Now', style: GoogleFonts.poppins(color: Colors.white)),
              ),
            ],
          ),
        );
      }
    });
  }
}
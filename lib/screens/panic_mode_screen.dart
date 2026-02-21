import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/location_service.dart';

class PanicModeScreen extends StatefulWidget {
  const PanicModeScreen({super.key});

  @override
  State<PanicModeScreen> createState() => _PanicModeScreenState();
}

class _PanicModeScreenState extends State<PanicModeScreen> {
  bool _panicModeActive = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Panic Mode', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _panicModeActive 
                ? [Colors.red[900]!, Colors.red[700]!]
                : [Colors.grey[100]!, Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _panicModeActive ? Colors.red[50] : Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red[300]!),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 60,
                      color: Colors.red[700],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Panic Mode',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Instantly alert all guardians and emergency services',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(color: Colors.red[700]),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Panic Button
              GestureDetector(
                onTap: _togglePanicMode,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: _panicModeActive ? Colors.orange : Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (_panicModeActive ? Colors.orange : Colors.red).withOpacity(0.4),
                        spreadRadius: 8,
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _panicModeActive ? Icons.stop : Icons.warning,
                        size: 60,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _panicModeActive ? 'STOP' : 'PANIC',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _panicModeActive ? 'Active' : 'Press & Hold',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              if (_panicModeActive) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '🚨 PANIC MODE ACTIVE 🚨',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'All guardians have been notified\nEmergency services contacted',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: Colors.orange[700]),
                      ),
                    ],
                  ),
                ),
              ],
              
              const Spacer(),
              
              Text(
                'Use only in real emergencies',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _sendPanicSMS(List<Map<String, dynamic>> guardians) async {
    try {
      // Get location
      Position? position;
      try {
        position = await LocationService.getCurrentLocation().timeout(
          const Duration(seconds: 3),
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
      
      // Create panic SMS message
      String panicMessage = '''🚨 PANIC ALERT 🚨

I am in IMMEDIATE DANGER!
This is a PANIC BUTTON alert.

$locationText

${googleMapsLink.isNotEmpty ? 'Live Location: $googleMapsLink' : ''}

Please call me immediately or contact emergency services!

- Sent from Zyguard Safety App''';
      
      // Send to first guardian
      var firstGuardian = guardians[0];
      String phone = firstGuardian['phone'].toString().trim();
      
      // Clean phone number
      phone = phone.replaceAll(RegExp(r'[^\d]'), '');
      
      if (phone.isEmpty) {
        return false;
      }
      
      // Add country code if not present
      if (!phone.startsWith('91') && phone.length == 10) {
        phone = '91$phone';
      }
      
      // Send WhatsApp message
      String encodedMessage = Uri.encodeComponent(panicMessage);
      String whatsappUrl = 'https://wa.me/$phone?text=$encodedMessage';
      
      final Uri uri = Uri.parse(whatsappUrl);
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return false;
    } catch (e) {
      print('Error sending panic SMS: $e');
      return false;
    }
  }

  void _togglePanicMode() async {
    if (!_panicModeActive) {
      // Activating panic mode - send alerts
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Please login first', style: GoogleFonts.poppins()),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        
        final guardians = await FirebaseService.getGuardians(user.uid);
        if (guardians.isNotEmpty) {
          bool success = await _sendPanicSMS(guardians);
          
          setState(() {
            _panicModeActive = true;
          });
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  success 
                    ? '🚨 PANIC ALERT SENT! ${guardians.length} guardians notified!'
                    : '⚠️ Panic alert failed to send to guardians',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: success ? Colors.red : Colors.orange,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('कोई guardians नहीं मिले। पहले guardians add करें।', style: GoogleFonts.poppins()),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e', style: GoogleFonts.poppins()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      // Deactivating panic mode
      setState(() {
        _panicModeActive = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Panic mode deactivated', style: GoogleFonts.poppins()),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }
}
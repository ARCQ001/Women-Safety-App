import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/realtime_location_service.dart';
import '../services/firebase_service.dart';

class LiveLocationScreen extends StatefulWidget {
  const LiveLocationScreen({super.key});

  @override
  State<LiveLocationScreen> createState() => _LiveLocationScreenState();
}

class _LiveLocationScreenState extends State<LiveLocationScreen> {
  bool _isSharing = false;
  Map<String, dynamic>? _currentLocation;
  String _shareableLink = '';

  @override
  void initState() {
    super.initState();
    _checkSharingStatus();
  }

  void _checkSharingStatus() {
    setState(() {
      _isSharing = RealtimeLocationService.isTracking;
    });
    if (_isSharing) {
      _getCurrentLocation();
    }
  }

  void _getCurrentLocation() async {
    final location = await RealtimeLocationService.getCurrentLocation();
    if (location != null && mounted) {
      setState(() {
        _currentLocation = location;
        _shareableLink = RealtimeLocationService.generateLiveLocationLink(
          location['latitude'], 
          location['longitude']
        );
      });
    }
  }

  void _toggleLocationSharing() async {
    if (_isSharing) {
      await RealtimeLocationService.stopLocationSharing();
      setState(() {
        _isSharing = false;
        _currentLocation = null;
        _shareableLink = '';
      });
      _showSnackBar('Location sharing stopped', Colors.orange);
    } else {
      bool success = await RealtimeLocationService.startLocationSharing();
      if (success) {
        setState(() {
          _isSharing = true;
        });
        _getCurrentLocation();
        _showSnackBar('Location sharing started', Colors.green);
      } else {
        _showSnackBar('Failed to start location sharing', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Live Location Sharing',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFFE53E3E),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _isSharing ? Colors.green[50] : Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isSharing ? Colors.green : Colors.grey[300]!,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _isSharing ? Icons.location_on : Icons.location_off,
                    size: 48,
                    color: _isSharing ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isSharing ? 'Location Sharing Active' : 'Location Sharing Inactive',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _isSharing ? Colors.green[800] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isSharing 
                      ? 'Your guardians can track your real-time location'
                      : 'Enable to share your live location with guardians',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Current Location Info
            if (_currentLocation != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.my_location, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          'Current Location',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Latitude: ${_currentLocation!['latitude'].toStringAsFixed(6)}',
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                    Text(
                      'Longitude: ${_currentLocation!['longitude'].toStringAsFixed(6)}',
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Accuracy: ${_currentLocation!['accuracy'].toStringAsFixed(1)}m',
                      style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Control Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _toggleLocationSharing,
                icon: Icon(_isSharing ? Icons.stop : Icons.play_arrow),
                label: Text(
                  _isSharing ? 'Stop Sharing Location' : 'Start Sharing Location',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isSharing ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Info Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info, color: Colors.amber),
                      const SizedBox(width: 8),
                      Text(
                        'How it works',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.amber[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• Location updates every 10 meters or 30 seconds\n'
                    '• Guardians can see your live location in real-time\n'
                    '• Automatically stops when you close the app\n'
                    '• Uses high accuracy GPS for precise tracking',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Privacy Note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.security, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your location is only shared with your trusted guardians',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
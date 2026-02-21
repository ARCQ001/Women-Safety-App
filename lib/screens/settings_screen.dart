import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _locationSharing = true;
  bool _notifications = true;
  bool _emergencyAlerts = true;
  bool _autoSOS = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFE53E3E),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          // Privacy & Security
          _buildSectionHeader('Privacy & Security'),
          _buildSwitchTile(
            'Location Sharing',
            'Share your location with guardians',
            Icons.location_on,
            _locationSharing,
            (value) => setState(() => _locationSharing = value),
          ),
          _buildSwitchTile(
            'Emergency Alerts',
            'Receive emergency notifications',
            Icons.warning,
            _emergencyAlerts,
            (value) => setState(() => _emergencyAlerts = value),
          ),
          _buildSwitchTile(
            'Auto SOS',
            'Automatically trigger SOS in emergencies',
            Icons.emergency,
            _autoSOS,
            (value) => setState(() => _autoSOS = value),
          ),
          
          const Divider(),
          
          // Notifications
          _buildSectionHeader('Notifications'),
          _buildSwitchTile(
            'Push Notifications',
            'Receive app notifications',
            Icons.notifications,
            _notifications,
            (value) => setState(() => _notifications = value),
          ),
          
          const Divider(),
          
          // Account
          _buildSectionHeader('Account'),
          _buildListTile(
            'Profile Information',
            'Update your personal details',
            Icons.person,
            () => _showComingSoon('Profile Information'),
          ),
          _buildListTile(
            'Emergency Contacts',
            'Manage your emergency contacts',
            Icons.contact_phone,
            () => _showComingSoon('Emergency Contacts'),
          ),
          
          const Divider(),
          
          // App
          _buildSectionHeader('App'),
          _buildListTile(
            'About ZyGuard',
            'App version and information',
            Icons.info,
            () => _showAboutDialog(),
          ),
          _buildListTile(
            'Privacy Policy',
            'Read our privacy policy',
            Icons.privacy_tip,
            () => _showComingSoon('Privacy Policy'),
          ),
          _buildListTile(
            'Terms of Service',
            'Read terms and conditions',
            Icons.description,
            () => _showComingSoon('Terms of Service'),
          ),
          
          const SizedBox(height: 20),
          
          // Danger Zone
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Danger Zone',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _showDeleteAccountDialog,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red[400]!),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      'Delete Account',
                      style: GoogleFonts.poppins(color: Colors.red[700]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFFE53E3E),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFE53E3E)),
      title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: GoogleFonts.poppins()),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFFE53E3E),
      ),
    );
  }

  Widget _buildListTile(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFE53E3E)),
      title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: GoogleFonts.poppins()),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFFE53E3E),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('About Secura', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0', style: GoogleFonts.poppins()),
            const SizedBox(height: 8),
            Text('Your personal safety companion', style: GoogleFonts.poppins()),
            const SizedBox(height: 8),
            Text('© 2024 Secura App', style: GoogleFonts.poppins()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Account', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.red)),
        content: Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Account deletion cancelled', style: GoogleFonts.poppins()),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
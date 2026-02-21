import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/location_service.dart';
import '../services/whatsapp_sos_service.dart';
import '../services/dual_sos_service.dart';
import '../services/realtime_location_service.dart';
import 'live_location_screen.dart';
import '../services/recording_service.dart';

import 'guardians_screen.dart';
import 'safety_timer_screen.dart';
import 'location_history_screen.dart';
import 'guardian_dashboard_screen.dart';
import 'settings_screen.dart';
import 'panic_mode_screen.dart';
import 'fake_call_screen.dart';
import 'safe_routes_screen.dart';
import 'emergency_contacts_screen.dart';
import 'emergency_recordings_screen.dart';
import 'export_recordings_screen.dart';
import 'user_profile_screen.dart';
import '../services/firebase_service.dart';

import '../file_manager_screen.dart';

class EmergencyHomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const EmergencyHomeScreen({super.key, required this.toggleTheme});

  @override
  State<EmergencyHomeScreen> createState() => _EmergencyHomeScreenState();
}

class _EmergencyHomeScreenState extends State<EmergencyHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  int _guardianCount = 0;
  bool _isLocationEnabled = false;

  @override
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _pulseController.repeat(reverse: true);
    _checkLocationStatus();
    _loadGuardianCount();
    _initializeCamera();
  }
  
  void _initializeCamera() async {
    await RecordingService.initializeCamera();
  }

  void _loadGuardianCount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final guardians = await FirebaseService.getGuardians(user.uid);
      if (mounted) {
        setState(() {
          _guardianCount = guardians.length;
        });
      }
    }
  }

  void _checkLocationStatus() async {
    final isEnabled = await LocationService.isLocationEnabled();
    if (mounted) {
      setState(() {
        _isLocationEnabled = isEnabled;
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    RecordingService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(context),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: Theme.of(context).brightness == Brightness.dark
                ? [const Color(0xFF1E1E1E), const Color(0xFF2D2D2D)]
                : [const Color(0xFFE53E3E), const Color(0xFFFF6B6B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.shield, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'Zyguard',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: widget.toggleTheme,
                      icon: Icon(
                        Theme.of(context).brightness == Brightness.dark
                            ? Icons.light_mode
                            : Icons.dark_mode,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Main Content
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        
                        // Emergency Hotlines
                        Row(
                          children: [
                            Expanded(child: _buildHotlineButton('Police', '100', Colors.blue, Icons.shield)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildHotlineButton('Ambulance', '108', Colors.red, Icons.favorite)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildHotlineButton('Fire', '101', Colors.orange, Icons.flash_on)),
                          ],
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Location Status
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.location_on, color: Colors.amber, size: 24),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _isLocationEnabled ? 'Location permissions enabled' : 'Location permissions disabled',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: const Color(0xFF2D3748),
                                      ),
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: _isLocationEnabled ? null : _enableLocationSharing,
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: Colors.grey[400]!),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: Text(
                                      _isLocationEnabled ? 'Enabled' : 'Enable',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: _isLocationEnabled ? Colors.green : const Color(0xFF2D3748),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_isLocationEnabled) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.live_tv, color: Colors.blue, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        RealtimeLocationService.isTracking 
                                          ? 'Live location sharing active' 
                                          : 'Live location sharing inactive',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: RealtimeLocationService.isTracking ? Colors.green[700] : Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => const LiveLocationScreen()),
                                        ).then((_) => setState(() {}));
                                      },
                                      child: Text(
                                        'Manage',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: const Color(0xFFE53E3E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Emergency Details
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 1,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Emergency Details',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D3748),
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  hintText: 'Emergency type (Optional)',
                                  hintStyle: GoogleFonts.poppins(fontSize: 14),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: Colors.grey[300]!),
                                  ),
                                ),
                                isExpanded: true,
                                items: ['Medical', 'Fire', 'Crime', 'Accident', 'Other']
                                    .map((e) => DropdownMenuItem(
                                      value: e, 
                                      child: Text(
                                        e,
                                        style: GoogleFonts.poppins(fontSize: 14),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                    .toList(),
                                onChanged: (value) {},
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Guardians Section
                        GestureDetector(
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const GuardiansScreen()),
                            );
                            if (result != null) {
                              setState(() {
                                _guardianCount = result;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  spreadRadius: 1,
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.person,
                                  color: _guardianCount > 0 ? Colors.green : const Color(0xFF718096),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _guardianCount > 0
                                        ? '$_guardianCount Guardians Ready – Tap to manage'
                                        : '0 Guardians Ready – No guardians set up, add some in the Guardians section',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: _guardianCount > 0 ? Colors.green[700] : const Color(0xFF718096),
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF718096)),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                        
                        // SOS Button
                        Center(
                          child: AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _pulseAnimation.value,
                                child: GestureDetector(
                                  onLongPress: _handleSOSPress,
                                  onTap: () {
                                    if (_guardianCount == 0) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Add guardians first, then long press SOS button',
                                            style: GoogleFonts.poppins(),
                                          ),
                                          backgroundColor: Colors.orange,
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Long press SOS button to choose WhatsApp or SMS emergency alert',
                                            style: GoogleFonts.poppins(),
                                          ),
                                          backgroundColor: Colors.blue,
                                        ),
                                      );
                                    }
                                  },
                                  child: Container(
                                    width: 200,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: _guardianCount > 0
                                            ? [const Color(0xFFE53E3E), const Color(0xFFFF6B6B)]
                                            : [Colors.grey[400]!, Colors.grey[500]!],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: (_guardianCount > 0
                                                  ? const Color(0xFFE53E3E)
                                                  : Colors.grey[400]!)
                                              .withOpacity(0.3),
                                          spreadRadius: 4,
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'SOS',
                                          style: GoogleFonts.poppins(
                                            fontSize: 36,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          'EMERGENCY',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          _guardianCount > 0 ? 'Long Press for SOS Options' : 'Add guardians first',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: Colors.white.withOpacity(0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHotlineButton(String title, String number, Color color, IconData icon) {
    return GestureDetector(
      onTap: () => _makeCall(number),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE53E3E), Color(0xFFFF6B6B)],
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Text(
                  'Zyguard',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildMenuItem(Icons.warning, 'SOS Emergency', 'EMERGENCY', Colors.red),
                _buildMenuItem(Icons.crisis_alert, 'Panic Mode', 'Instant emergency alert', Colors.red),
                _buildMenuItem(Icons.person, 'My Guardians', 'Trusted contacts', null),
                _buildMenuItem(Icons.phone_callback, 'Fake Call', 'Escape uncomfortable situations', null),
                _buildMenuItem(Icons.contact_phone, 'Emergency Contacts', 'Quick access to help', null),
                _buildMenuItem(Icons.route, 'Safe Routes', 'Well-lit navigation paths', null),
                _buildMenuItem(Icons.access_time, 'Safety Timer', 'Check-in timers', null),
                _buildMenuItem(Icons.location_on, 'Location History', 'Track your locations', null),
                _buildMenuItem(Icons.live_tv, 'Live Location Sharing', 'Real-time location tracking', Colors.blue),
                _buildMenuItem(Icons.videocam, 'Emergency Recordings', 'View emergency audio/video', null),
                _buildMenuItem(Icons.file_download, 'Export Recordings', 'Copy files to Downloads folder', Colors.blue),
                _buildMenuItem(Icons.shield, 'Guardian Dashboard', 'Monitor others', null),
                _buildMenuItem(Icons.settings, 'Settings', 'Privacy & preferences', null),
                _buildMenuItem(Icons.bug_report, 'Debug SOS', 'Test SOS functionality', Colors.orange),
                _buildMenuItem(Icons.mic, 'Test Recording', 'Test audio/video recording', Colors.purple),
                _buildMenuItem(Icons.folder, 'File Manager', 'View recorded files', Colors.teal),
                
                const SizedBox(height: 20),
                
                // Safety Status
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'All Safe',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.green[800],
                              ),
                            ),
                            Text(
                              'No active emergencies. Stay prepared and stay safe!',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // User Profile
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Column(
              children: [
                FutureBuilder<Map<String, dynamic>?>(
                  future: _getUserData(),
                  builder: (context, snapshot) {
                    final userData = snapshot.data;
                    final userName = userData?['name'] ?? 'User';
                    final userEmail = userData?['email'] ?? FirebaseAuth.instance.currentUser?.email ?? 'No email';
                    final firstLetter = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';
                    
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const UserProfileScreen()),
                        );
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFE53E3E),
                            child: Text(
                              firstLetter,
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2D3748),
                                  ),
                                ),
                                Text(
                                  userEmail,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFF718096),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Protected',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF718096)),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      if (mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey[400]!),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Sign Out Safely',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF718096),
                      ),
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

  Widget _buildMenuItem(IconData icon, String title, String subtitle, Color? labelColor) {
    return ListTile(
      leading: Icon(icon, color: labelColor ?? const Color(0xFF718096)),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: labelColor ?? const Color(0xFF2D3748),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: const Color(0xFF718096),
        ),
      ),
      onTap: () => _handleMenuTap(title),
    );
  }

  void _handleMenuTap(String title) {
    Navigator.pop(context); // Close drawer
    
    switch (title) {
      case 'SOS Emergency':
        _handleSOSPress();
        break;
      case 'Panic Mode':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PanicModeScreen()),
        );
        break;
      case 'My Guardians':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GuardiansScreen()),
        ).then((result) {
          if (result != null) {
            setState(() {
              _guardianCount = result;
            });
          }
        });
        break;
      case 'Fake Call':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FakeCallScreen()),
        );
        break;
      case 'Emergency Contacts':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const EmergencyContactsScreen()),
        );
        break;
      case 'Safe Routes':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SafeRoutesScreen()),
        );
        break;
      case 'Safety Timer':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SafetyTimerScreen()),
        );
        break;
      case 'Location History':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LocationHistoryScreen()),
        );
        break;
      case 'Live Location Sharing':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LiveLocationScreen()),
        ).then((_) => setState(() {}));
        break;
      case 'Emergency Recordings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => EmergencyRecordingsScreen(
            toggleTheme: widget.toggleTheme,
            guardianPhone: FirebaseAuth.instance.currentUser?.phoneNumber ?? '',
          )),
        );
        break;
      case 'Export Recordings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ExportRecordingsScreen(
            toggleTheme: widget.toggleTheme,
          )),
        );
        break;
      case 'Guardian Dashboard':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GuardianDashboardScreen()),
        );
        break;
      case 'Settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingsScreen()),
        );
        break;
      case 'Debug SOS':
        _showComingSoon('Debug SOS');
        break;
      case 'Test Recording':
        _showComingSoon('Test Recording');
        break;
      case 'File Manager':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FileManagerScreen()),
        );
        break;
    }
  }

  void _handleSOSPress() {
    if (_guardianCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add guardians first to use SOS',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange,
          action: SnackBarAction(
            label: 'Add Now',
            textColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GuardiansScreen()),
              );
            },
          ),
        ),
      );
    } else {
      _showSOSDialog();
    }
  }

  void _showSOSDialog() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    final guardians = await FirebaseService.getGuardians(user.uid);
    if (guardians.isEmpty) {
      _showNoGuardiansDialog();
      return;
    }
    
    // Start emergency recording first
    print('🎬 Starting emergency recording...');
    await RecordingService.initializeCamera();
    final recordingPaths = await RecordingService.startEmergencyRecording();
    print('📊 Recording started - Audio: ${recordingPaths['audio']}, Video: ${recordingPaths['video']}');
    
    // Show SOS options dialog
    await DualSOSService.showSOSOptions(context, guardians);
  }


  


  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature coming soon!',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: const Color(0xFFE53E3E),
      ),
    );
  }

  void _makeCall(String number) async {
    final Uri url = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<Map<String, dynamic>?> _getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return await FirebaseService.getUserProfile(user.uid);
    }
    return null;
  }


  
  void _showNoGuardiansDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange, size: 28),
            const SizedBox(width: 8),
            Text(
              'No Guardians',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        content: Text(
          'पहले guardians add करें, फिर SOS use करें।',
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GuardiansScreen()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text('Add Guardians', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _enableLocationSharing() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFFE53E3E)),
      ),
    );

    final success = await LocationService.enableLocationSharing();
    
    if (mounted) Navigator.pop(context); // Hide loading

    if (success) {
      setState(() {
        _isLocationEnabled = true;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Location sharing enabled successfully!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please enable location permissions in settings',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.orange,
            action: SnackBarAction(
              label: 'Settings',
              textColor: Colors.white,
              onPressed: () async {
                await LocationService.enableLocationSharing();
                _checkLocationStatus();
              },
            ),
          ),
        );
      }
    }
  }
}
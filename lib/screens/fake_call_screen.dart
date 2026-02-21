import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FakeCallScreen extends StatefulWidget {
  const FakeCallScreen({super.key});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  bool _callActive = false;
  String _selectedCaller = 'Mom';
  IconData _selectedIcon = Icons.favorite;
  String _selectedPhone = '+91 98765 43210';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Fake Call', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFE53E3E),
        foregroundColor: Colors.white,
      ),
      body: _callActive ? _buildFakeCallUI() : _buildSetupUI(),
    );
  }

  Widget _buildSetupUI() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue[300]!),
            ),
            child: Column(
              children: [
                Icon(Icons.phone, size: 60, color: Colors.blue[700]),
                const SizedBox(height: 16),
                Text(
                  'Fake Call Feature',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Simulate an incoming call to escape uncomfortable situations',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: Colors.blue[700]),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Preset Contacts
          Text(
            'Choose Caller',
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          _buildCallerOption('Mom', Icons.favorite, () => _startFakeCall('Mom', Icons.favorite, '+91 98765 43210')),
          _buildCallerOption('Dad', Icons.person, () => _startFakeCall('Dad', Icons.person, '+91 98765 43211')),
          _buildCallerOption('Boss', Icons.work, () => _startFakeCall('Boss', Icons.work, '+91 98765 43212')),
          _buildCallerOption('Doctor', Icons.medical_services, () => _startFakeCall('Doctor', Icons.medical_services, '+91 98765 43213')),
          
          const Spacer(),
          
          Text(
            'Tap any contact to start fake call',
            style: GoogleFonts.poppins(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildCallerOption(String name, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE53E3E),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        subtitle: Text('Incoming call from $name', style: GoogleFonts.poppins()),
        trailing: const Icon(Icons.phone_callback, color: Color(0xFFE53E3E)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildFakeCallUI() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1a1a1a), Color(0xFF2d2d2d)],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 50),
          
          Text(
            'Incoming call...',
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Caller Avatar
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[300],
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: Icon(
              _selectedIcon,
              size: 80,
              color: Colors.grey[600],
            ),
          ),
          
          const SizedBox(height: 30),
          
          Text(
            _selectedCaller,
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          
          Text(
            _selectedPhone,
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
          
          const Spacer(),
          
          // Call Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Decline
              GestureDetector(
                onTap: _endFakeCall,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.call_end,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              
              // Accept
              GestureDetector(
                onTap: _endFakeCall,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.call,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  void _startFakeCall(String caller, IconData icon, String phone) {
    setState(() {
      _callActive = true;
      _selectedCaller = caller;
      _selectedIcon = icon;
      _selectedPhone = phone;
    });
    
    // Auto end call after 10 seconds
    Future.delayed(const Duration(seconds: 10), () {
      if (mounted && _callActive) {
        _endFakeCall();
      }
    });
  }

  void _endFakeCall() {
    setState(() {
      _callActive = false;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Fake call ended', style: GoogleFonts.poppins()),
        backgroundColor: Colors.green,
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GuardianDashboardScreen extends StatelessWidget {
  const GuardianDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final people = [
      {'name': 'Mom', 'status': 'Safe', 'location': 'Home', 'time': '5 min ago'},
      {'name': 'Dad', 'status': 'Safe', 'location': 'Office', 'time': '10 min ago'},
      {'name': 'Sister', 'status': 'Alert', 'location': 'Unknown', 'time': '30 min ago'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Guardian Dashboard', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFE53E3E),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.grey[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monitor Others',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Keep track of people who have added you as their guardian',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          
          // Status Summary
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE53E3E), Color(0xFFFF6B6B)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatusCard('2', 'Safe', Colors.green),
                _buildStatusCard('1', 'Alert', Colors.orange),
                _buildStatusCard('0', 'Emergency', Colors.red),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: people.length,
              itemBuilder: (context, index) {
                final person = people[index];
                final isAlert = person['status'] == 'Alert';
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isAlert ? Colors.orange : Colors.green,
                      child: Text(
                        person['name']![0],
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      person['name']!,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isAlert ? Icons.warning : Icons.check_circle,
                              size: 16,
                              color: isAlert ? Colors.orange : Colors.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              person['status']!,
                              style: GoogleFonts.poppins(
                                color: isAlert ? Colors.orange : Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Text('${person['location']} • ${person['time']}', style: GoogleFonts.poppins()),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.location_on, color: Color(0xFFE53E3E)),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Viewing ${person['name']}\'s location', style: GoogleFonts.poppins()),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String count, String label, Color color) {
    return Column(
      children: [
        Text(
          count,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
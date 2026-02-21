import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LocationHistoryScreen extends StatelessWidget {
  const LocationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locations = [
      {'place': 'Home', 'address': '123 Main Street, City', 'time': '2 hours ago'},
      {'place': 'Office', 'address': '456 Business Ave, Downtown', 'time': '5 hours ago'},
      {'place': 'Mall', 'address': '789 Shopping Center', 'time': '1 day ago'},
      {'place': 'Restaurant', 'address': '321 Food Street', 'time': '2 days ago'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Location History', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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
                  'Your Location History',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Track where you\'ve been for safety purposes',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: locations.length,
              itemBuilder: (context, index) {
                final location = locations[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE53E3E),
                      child: Icon(
                        _getLocationIcon(location['place']!),
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      location['place']!,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(location['address']!, style: GoogleFonts.poppins()),
                        const SizedBox(height: 4),
                        Text(
                          location['time']!,
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.map, color: Color(0xFFE53E3E)),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Opening map for ${location['place']}', style: GoogleFonts.poppins()),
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

  IconData _getLocationIcon(String place) {
    switch (place.toLowerCase()) {
      case 'home':
        return Icons.home;
      case 'office':
        return Icons.business;
      case 'mall':
        return Icons.shopping_bag;
      case 'restaurant':
        return Icons.restaurant;
      default:
        return Icons.location_on;
    }
  }
}
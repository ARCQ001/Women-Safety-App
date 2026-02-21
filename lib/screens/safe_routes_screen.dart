import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SafeRoutesScreen extends StatefulWidget {
  const SafeRoutesScreen({super.key});

  @override
  State<SafeRoutesScreen> createState() => _SafeRoutesScreenState();
}

class _SafeRoutesScreenState extends State<SafeRoutesScreen> {
  final List<Map<String, dynamic>> _routes = [
    {
      'name': 'Home to Office',
      'distance': '5.2 km',
      'time': '15 min',
      'safety': 'High',
      'color': Colors.green,
      'icon': Icons.business,
    },
    {
      'name': 'Home to Mall',
      'distance': '3.8 km',
      'time': '12 min',
      'safety': 'Medium',
      'color': Colors.orange,
      'icon': Icons.shopping_bag,
    },
    {
      'name': 'Office to Gym',
      'distance': '2.1 km',
      'time': '8 min',
      'safety': 'High',
      'color': Colors.green,
      'icon': Icons.fitness_center,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Safe Routes', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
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
                  'Safe Navigation',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose well-lit, populated routes for safer travel',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          
          // Search Bar
          Container(
            margin: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search destination...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),
          
          // Quick Actions
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildQuickAction('Current Location', Icons.my_location, Colors.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildQuickAction('Share Route', Icons.share_location, Colors.green),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Saved Routes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  'Saved Safe Routes',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {},
                  child: Text('Add New', style: GoogleFonts.poppins(color: const Color(0xFFE53E3E))),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _routes.length,
              itemBuilder: (context, index) {
                final route = _routes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: route['color'],
                      child: Icon(route['icon'], color: Colors.white),
                    ),
                    title: Text(
                      route['name'],
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${route['distance']} • ${route['time']}', style: GoogleFonts.poppins()),
                        Row(
                          children: [
                            Icon(
                              Icons.security,
                              size: 16,
                              color: route['color'],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${route['safety']} Safety',
                              style: GoogleFonts.poppins(
                                color: route['color'],
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: Text('Navigate', style: GoogleFonts.poppins()),
                          onTap: () => _navigateRoute(route['name']),
                        ),
                        PopupMenuItem(
                          child: Text('Share', style: GoogleFonts.poppins()),
                          onTap: () => _shareRoute(route['name']),
                        ),
                        PopupMenuItem(
                          child: Text('Delete', style: GoogleFonts.poppins(color: Colors.red)),
                          onTap: () => _deleteRoute(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewRoute,
        backgroundColor: const Color(0xFFE53E3E),
        child: const Icon(Icons.add_location, color: Colors.white),
      ),
    );
  }

  Widget _buildQuickAction(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateRoute(String routeName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Navigating to $routeName', style: GoogleFonts.poppins()),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _shareRoute(String routeName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing route: $routeName', style: GoogleFonts.poppins()),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _deleteRoute(int index) {
    setState(() {
      _routes.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Route deleted', style: GoogleFonts.poppins()),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _addNewRoute() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Add new route feature coming soon!', style: GoogleFonts.poppins()),
        backgroundColor: const Color(0xFFE53E3E),
      ),
    );
  }
}
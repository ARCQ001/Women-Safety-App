import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyContactsScreen extends StatefulWidget {
  const EmergencyContactsScreen({super.key});

  @override
  State<EmergencyContactsScreen> createState() => _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState extends State<EmergencyContactsScreen> {
  final List<Map<String, dynamic>> _emergencyServices = [
    {'name': 'Police', 'number': '100', 'icon': Icons.shield, 'color': Colors.blue},
    {'name': 'Fire Brigade', 'number': '101', 'icon': Icons.local_fire_department, 'color': Colors.red},
    {'name': 'Ambulance', 'number': '108', 'icon': Icons.local_hospital, 'color': Colors.green},
    {'name': 'Women Helpline', 'number': '1091', 'icon': Icons.support_agent, 'color': Colors.purple},
    {'name': 'Child Helpline', 'number': '1098', 'icon': Icons.child_care, 'color': Colors.orange},
    {'name': 'Tourist Helpline', 'number': '1363', 'icon': Icons.travel_explore, 'color': Colors.teal},
  ];

  final List<Map<String, String>> _personalContacts = [
    {'name': 'Mom', 'number': '+91 98765 43210', 'relation': 'Mother'},
    {'name': 'Dad', 'number': '+91 98765 43211', 'relation': 'Father'},
    {'name': 'Best Friend', 'number': '+91 98765 43212', 'relation': 'Friend'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Emergency Contacts', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFE53E3E),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          // Emergency Services
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.red[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.emergency, color: Colors.red[700], size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Emergency Services',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Quick access to emergency services',
                  style: GoogleFonts.poppins(color: Colors.red[600]),
                ),
              ],
            ),
          ),
          
          // Emergency Services Grid
          Container(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: _emergencyServices.length,
              itemBuilder: (context, index) {
                final service = _emergencyServices[index];
                return GestureDetector(
                  onTap: () => _makeCall(service['number']),
                  child: Container(
                    decoration: BoxDecoration(
                      color: service['color'].withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: service['color'].withOpacity(0.3)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          service['icon'],
                          size: 40,
                          color: service['color'],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          service['name'],
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: service['color'],
                          ),
                        ),
                        Text(
                          service['number'],
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: service['color'],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          const Divider(thickness: 8),
          
          // Personal Emergency Contacts
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              children: [
                Icon(Icons.contacts, color: Colors.blue[700], size: 24),
                const SizedBox(width: 8),
                Text(
                  'Personal Emergency Contacts',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _addPersonalContact,
                  icon: Icon(Icons.add, color: Colors.blue[700]),
                ),
              ],
            ),
          ),
          
          // Personal Contacts List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _personalContacts.length,
            itemBuilder: (context, index) {
              final contact = _personalContacts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFE53E3E),
                    child: Text(
                      contact['name']![0],
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    contact['name']!,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(contact['number']!, style: GoogleFonts.poppins()),
                      Text(
                        contact['relation']!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _makeCall(contact['number']!),
                        icon: const Icon(Icons.call, color: Colors.green),
                      ),
                      IconButton(
                        onPressed: () => _deletePersonalContact(index),
                        icon: const Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          
          const SizedBox(height: 20),
          
          // Safety Tips
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.amber[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Safety Tips',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '• Save these numbers in your phone\n• Share with family members\n• Keep written copy in wallet\n• Test calls periodically',
                  style: GoogleFonts.poppins(color: Colors.amber[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _makeCall(String number) async {
    final Uri url = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _addPersonalContact() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final relationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Emergency Contact', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: relationController,
              decoration: InputDecoration(
                labelText: 'Relation',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && phoneController.text.isNotEmpty) {
                setState(() {
                  _personalContacts.add({
                    'name': nameController.text,
                    'number': phoneController.text,
                    'relation': relationController.text.isEmpty ? 'Contact' : relationController.text,
                  });
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53E3E)),
            child: Text('Add', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _deletePersonalContact(int index) {
    setState(() {
      _personalContacts.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Contact deleted', style: GoogleFonts.poppins()),
        backgroundColor: Colors.red,
      ),
    );
  }
}
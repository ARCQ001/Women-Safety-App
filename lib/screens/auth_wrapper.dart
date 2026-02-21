import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'emergency_home_screen.dart';

class AuthWrapper extends StatelessWidget {
  final VoidCallback toggleTheme;
  const AuthWrapper({super.key, required this.toggleTheme});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFE53E3E)),
            ),
          );
        }
        
        if (snapshot.hasData) {
          // User is signed in, go to main app
          return EmergencyHomeScreen(toggleTheme: toggleTheme);
        } else {
          // User is not signed in, show welcome screen
          return HomeScreen(toggleTheme: toggleTheme);
        }
      },
    );
  }
}
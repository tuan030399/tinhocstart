import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';
import 'admin_screen.dart';
import 'work_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // User is not signed in
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        // User is signed in, check role
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(snapshot.data!.uid).get(),
          builder: (context, userDocSnapshot) {
            if (userDocSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            // If user doc exists, check role
            if (userDocSnapshot.hasData && userDocSnapshot.data!.exists) {
              final data = userDocSnapshot.data!.data() as Map<String, dynamic>;
              final role = data['role'];

              if (role == 'admin') {
                return const AdminScreen();
              } else if (role == 'user') {
                return const WorkScreen();
              }
            }
            
            // If role is pending, or doc doesn't exist, or any other issue, show login screen.
            // This ensures users who are pending or have corrupted data don't get stuck.
            return const LoginScreen();
          },
        );
      },
    );
  }
}

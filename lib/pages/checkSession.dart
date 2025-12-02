import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:booking_app/pages/login.dart';
import 'package:booking_app/pages/transport.dart';
import 'package:booking_app/pages/verification.dart';

class Session extends StatelessWidget {
  const Session({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Checking if user is already logged in
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          final user = snapshot.data!;
          // Admin check
          if (user.email == "admin@gmail.com") {
            return const TransportPage();
          } else {
            return VerificationPage(onComplete: () {});
          }
        }

        // If user not logged in
        return const Login();
      },
    );
  }
}

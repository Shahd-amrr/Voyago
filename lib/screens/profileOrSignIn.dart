import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';
import 'profile.dart'; // Your profile screen
import 'signIn.dart'; // Your sign in screen

class ProfileOrSignIn extends StatelessWidget {
  final Map<String, Object?>? reservation;
  final Map<String, dynamic>? extra;
  const ProfileOrSignIn({super.key, this.reservation, this.extra});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    if (authProvider.isAuthenticated) {
      return const ProfileScreen();
    } else {
      return SignInScreen(reservation: reservation, extra: extra);
    }
  }
}

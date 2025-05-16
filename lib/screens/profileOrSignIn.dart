import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';
import 'profile.dart'; // Your profile screen
import 'signIn.dart'; // Your sign in screen

class ProfileOrSignIn extends StatelessWidget {
  const ProfileOrSignIn({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    if (authProvider.isAuthenticated || true) {
      return const ProfileScreen();
    } else {
      return const SignInScreen();
    }
  }
}

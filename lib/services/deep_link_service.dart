import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';

class DeepLinkService {
  final BuildContext context;
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  DeepLinkService(this.context) {
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    // Handle initial URI if app was opened from a deep link
    try {
      final uri = await _appLinks.getInitialLink();
      if (uri != null) {
        _handleDeepLink(uri);
      }
    } catch (e) {
      debugPrint('Error getting initial URI: $e');
    }

    // Listen for incoming links while app is running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        debugPrint('Error handling deep link: $err');
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    debugPrint('Handling deep link: $uri');

    // Check if this is an auth verification link
    if (uri.path.contains('/auth/v1/verify')) {
      final token = uri.queryParameters['token'];
      final type = uri.queryParameters['type'];

      if (token != null) {
        if (type == 'recovery') {
          // Navigate to password reset screen
          context.go('/reset-password?token=$token');
        } else {
          // Navigate to email verification screen
          context.go('/verify-email?token=$token');
        }
      }
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}

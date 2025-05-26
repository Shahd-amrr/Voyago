import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../database/auth_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DeepLinkService {
  final BuildContext context;
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  final GlobalKey<NavigatorState> navigatorKey;

  DeepLinkService(this.context, this.navigatorKey) {
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    // Handle initial URI if app was opened from a deep link
    try {
      final uri = await _appLinks.getInitialLink();
      debugPrint('Initial URI received: $uri');
      if (uri != null) {
        _handleDeepLink(uri);
      }
    } catch (e) {
      debugPrint('Error getting initial URI: $e');
    }

    // Listen for incoming links while app is running
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        debugPrint('Received deep link: $uri');
        _handleDeepLink(uri);
      },
      onError: (err) {
        debugPrint('Error handling deep link: $err');
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    debugPrint('Handling deep link: $uri');
    debugPrint('Scheme: ${uri.scheme}');
    debugPrint('Host: ${uri.host}');
    debugPrint('Path: ${uri.path}');
    debugPrint('Query parameters: ${uri.queryParameters}');

    // Handle custom URL scheme
    if (uri.scheme == 'voyago') {
      debugPrint('Handling voyago scheme');
      _handleVoyagoScheme(uri);
      return;
    }

    // Handle Supabase auth redirects
    if (uri.host == 'adnltynysytmwxjtrnzv.supabase.co') {
      debugPrint('Handling Supabase auth redirect');
      if (uri.path.contains('/auth/v1/verify')) {
        final token = uri.queryParameters['token'];
        final type = uri.queryParameters['type'];
        final redirectTo = uri.queryParameters['redirect_to'];

        if (token != null) {
          if (type == 'recovery') {
            debugPrint('Navigating to new password screen');
            _navigateTo('/newPassword?token=$token');
          } else {
            debugPrint('Navigating to email verification screen');
            _navigateTo('/verify-email?token=$token');
          }
        }
      } else if (uri.queryParameters.containsKey('code')) {
        debugPrint('Handling auth code');
        _navigateTo('/profile');
      }
      return;
    }

    // Handle localhost redirects
    if (uri.host == 'localhost' && uri.port == 3000) {
      debugPrint('Handling localhost redirect');
      _handleLocalhostRedirect(uri);
      return;
    }
  }

  void _handleVoyagoScheme(Uri uri) {
    switch (uri.host) {
      case 'verify-email':
        debugPrint('Handling email verification');
        _handleAuthRedirect(uri, isPasswordReset: false);
        break;

      case 'reset-password':
        debugPrint('Handling password reset');
        final error = uri.queryParameters['error'];
        final errorCode = uri.queryParameters['error_code'];
        final errorDescription = uri.queryParameters['error_description'];

        if (error != null) {
          debugPrint('Handling password reset error');
          _handleAuthError(errorCode, errorDescription, isPasswordReset: true);
          return;
        }

        final code = uri.queryParameters['code'];
        if (code != null) {
          debugPrint('Handling password reset code');
          // Store the code without signing in
          try {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            if (authProvider.error == null) {
              debugPrint('Navigating to new password screen');
              // Use replace instead of push to prevent back navigation
              if (navigatorKey.currentContext != null) {
                GoRouter.of(
                  navigatorKey.currentContext!,
                ).push('/newPassword?code=$code');
              }
            } else {
              debugPrint('Error handling reset code: ${authProvider.error}');
              _navigateTo(
                '/error?message=${Uri.encodeComponent(authProvider.error!)}',
              );
            }
          } catch (e) {
            debugPrint('Error accessing AuthProvider: $e');
            if (navigatorKey.currentContext != null) {
              GoRouter.of(
                navigatorKey.currentContext!,
              ).replace('/newPassword?code=$code');
            }
          }
        }
        break;

      case 'login-callback':
        debugPrint('Handling login callback');
        _navigateTo('/profile');
        break;
    }
  }

  void _handleLocalhostRedirect(Uri uri) {
    final code = uri.queryParameters['code'];
    final token = uri.queryParameters['token'];
    final type = uri.queryParameters['type'];
    final error = uri.queryParameters['error'];
    final errorCode = uri.queryParameters['error_code'];
    final errorDescription = uri.queryParameters['error_description'];

    debugPrint('Localhost redirect details:');
    debugPrint('Error: $error');
    debugPrint('Error Code: $errorCode');
    debugPrint('Error Description: $errorDescription');

    if (error != null) {
      _handleAuthError(
        errorCode,
        errorDescription,
        isPasswordReset: type == 'recovery',
      );
      return;
    }

    if (code != null) {
      debugPrint('Handling auth code');
      _navigateTo('/profile');
    } else if (token != null) {
      if (type == 'recovery') {
        debugPrint('Handling password reset token');
        _navigateTo('/reset-password?token=$token');
      } else if (type == 'signup' || type == 'invite') {
        debugPrint('Handling email verification token');
        _navigateTo('/verify-email?token=$token');
      }
    }
  }

  void _handleAuthRedirect(Uri uri, {required bool isPasswordReset}) {
    final token = uri.queryParameters['token'];
    final error = uri.queryParameters['error'];
    final errorCode = uri.queryParameters['error_code'];
    final errorDescription = uri.queryParameters['error_description'];

    if (error != null) {
      _handleAuthError(
        errorCode,
        errorDescription,
        isPasswordReset: isPasswordReset,
      );
    } else if (token != null) {
      if (isPasswordReset) {
        debugPrint('Navigating to password reset screen');
        _navigateTo('/reset-password?token=$token');
      } else {
        debugPrint('Navigating to email verification screen');
        _navigateTo('/verify-email?token=$token');
      }
    }
  }

  void _handleAuthError(
    String? errorCode,
    String? errorDescription, {
    required bool isPasswordReset,
  }) {
    String errorMessage;
    switch (errorCode) {
      case 'otp_expired':
        errorMessage =
            isPasswordReset
                ? 'Password reset link is invalid or has expired. Please request a new one.'
                : 'Email link is invalid or has expired. Please request a new one.';
        break;
      case 'invalid_token':
        errorMessage =
            isPasswordReset
                ? 'The password reset link is invalid. Please request a new one.'
                : 'The verification link is invalid. Please request a new one.';
        break;
      case 'invalid_request':
        errorMessage = 'Invalid request. Please try again.';
        break;
      case 'access_denied':
        errorMessage = errorDescription ?? 'Access denied. Please try again.';
        break;
      default:
        errorMessage =
            errorDescription ?? 'An error occurred during authentication.';
    }
    debugPrint('Navigating to error screen with message: $errorMessage');
    _navigateTo('/error?message=${Uri.encodeComponent(errorMessage)}');
  }

  void _navigateTo(String location) {
    if (navigatorKey.currentContext != null) {
      try {
        // Use replace instead of push for better navigation control
        GoRouter.of(navigatorKey.currentContext!).replace(location);
      } catch (e) {
        debugPrint('Error navigating to $location: $e');
        // If navigation fails, try to show error screen directly
        if (location.startsWith('/error')) {
          final message = Uri.parse(location).queryParameters['message'];
          if (message != null) {
            showDialog(
              context: navigatorKey.currentContext!,
              builder:
                  (context) => AlertDialog(
                    title: const Text('Error'),
                    content: Text(Uri.decodeComponent(message)),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          GoRouter.of(context).go('/');
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  ),
            );
          }
        }
      }
    } else {
      debugPrint('Cannot navigate: No valid context available');
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}

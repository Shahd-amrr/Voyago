import 'package:flutter/foundation.dart';
import 'auth_service.dart';
import '../models/user.dart' show TravelUser;
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  TravelUser? _user;
  bool _isLoading = false;
  String? _error;

  TravelUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _init();
  }

  void _init() {
    _user = _authService.currentUser;
    _authService.authStateChanges.listen((event) {
      _user = _authService.currentUser;
      notifyListeners();
    });
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    String? mobileNumber,
    String? address,
    String? gender,
    DateTime? dateOfBirth,
    String? username,
    String? profilePic,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _user = await _authService.signUp(
        email: email,
        password: password,
        name: name,
        mobileNumber: mobileNumber,
        address: address,
        gender: gender,
        dateOfBirth: dateOfBirth,
        username: username,
        profilePic: profilePic,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _authService.signIn(
        email: email,
        password: password,
      );
      _user = response;
      _error = null;
    } on AuthException catch (e) {
      _error = e.message;
      _user = null;
    } catch (e) {
      _error = e.toString();
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithProvider(OAuthProvider provider) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await Supabase.instance.client.auth.signInWithOAuth(provider);
      // On mobile, this will open a browser for OAuth flow.
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _authService.signOut();
      _user = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await Supabase.instance.client.auth.resetPasswordForEmail(email);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePassword(String newPassword) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      if (response.user == null) {
        _error = 'Password update failed';
      }
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Re-authenticate the user (Supabase requires this for security)
      final email = _user?.email;
      if (email == null) {
        _error = "No user is currently signed in.";
        return;
      }

      final signInResponse = await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: currentPassword);

      if (signInResponse.user == null) {
        _error = "Current password is incorrect.";
        return;
      }

      // Now update the password
      final response = await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      if (response.user == null) {
        _error = 'Password update failed';
      }
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? mobileNumber,
    String? address,
    String? gender,
    DateTime? dateOfBirth,
    String? username,
    String? profilePic,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _user = await _authService.updateProfile(
        name: name,
        mobileNumber: mobileNumber,
        address: address,
        gender: gender,
        dateOfBirth: dateOfBirth,
        username: username,
        profilePic: profilePic,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

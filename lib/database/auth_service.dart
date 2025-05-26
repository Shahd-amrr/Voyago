import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  // Get current user
  TravelUser? get currentUser {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return TravelUser(
      userID: user.id,
      name: user.userMetadata?['name'] ?? '',
      email: user.email ?? '',
      password: user.userMetadata?['password'] ?? '',
      mobileNumber: user.userMetadata?['mobileNumber'] ?? '',
      username: user.userMetadata?['username'] ?? '',
      signedUpAt: DateTime.parse(user.createdAt),
    );
  }

  // Sign up with email and password
  Future<TravelUser> signUp({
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
    if (email.isEmpty) {
      throw Exception('Email is required for sign up');
    }

    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
        'username': username,
        'isVerified': false,
        'mobileNumber': mobileNumber,
      },
      emailRedirectTo: 'voyago://verify-email',
    );

    if (response.user == null) {
      throw Exception('Sign up failed');
    }

    return TravelUser(
      userID: response.user!.id,
      name: name,
      email: email,
      password: password,
      mobileNumber: mobileNumber ?? '',
      username: username ?? '',
      signedUpAt: DateTime.parse(response.user!.createdAt),
    );
  }

  // Sign in with email and password
  Future<TravelUser> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('Sign in failed');
    }

    return TravelUser(
      userID: response.user!.id,
      name: response.user!.userMetadata?['name'] ?? '',
      email: response.user!.email ?? '',
      password: response.user!.userMetadata?['password'] ?? '',
      signedUpAt: DateTime.parse(response.user!.createdAt),
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: 'voyago://reset-password',
    );
  }

  // Update user profile
  Future<TravelUser> updateProfile({
    String? name,
    String? mobileNumber,
    String? address,
    String? gender,
    DateTime? dateOfBirth,
    String? profilePic,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('No user logged in');

    final updates = {
      if (name != null) 'name': name,
      if (mobileNumber != null) 'mobileNumber': mobileNumber,
      if (profilePic != null) 'profilePic': profilePic,
    };

    final response = await _client.auth.updateUser(
      UserAttributes(data: updates),
    );

    if (response.user == null) {
      throw Exception('Profile update failed');
    }

    return TravelUser(
      userID: response.user!.id,
      name: response.user!.userMetadata?['name'] ?? '',
      email: response.user!.email ?? '',
      password: user.userMetadata?['password'] ?? '',
      signedUpAt: DateTime.parse(response.user!.createdAt),
    );
  }

  // Get auth state changes stream
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}

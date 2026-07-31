import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final bool isAnonymous;

  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.isAnonymous = false,
  });
}

class AuthNotifier extends StateNotifier<UserProfile?> {
  AuthNotifier() : super(null) {
    _loadSavedSession();
  }

  Future<void> _loadSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    final name = prefs.getString('user_display_name');
    if (email != null && email.isNotEmpty) {
      state = UserProfile(
        uid: 'user_${email.hashCode}',
        email: email,
        displayName: name ?? email.split('@').first,
      );
    }
    // No auto-login — user must explicitly sign in
  }

  Future<void> signInWithEmail(String email, String password) async {
    // Local auth — will be replaced with Firebase Auth
    if (password.length < 6) {
      throw 'Password must be at least 6 characters';
    }
    final prefs = await SharedPreferences.getInstance();
    final storedEmail = prefs.getString('user_email');
    final storedPassword = prefs.getString('user_password');

    // If user has registered before, validate credentials
    if (storedEmail != null && storedEmail == email) {
      if (storedPassword != null && storedPassword != password) {
        throw 'Incorrect password';
      }
    }

    final name = prefs.getString('user_display_name') ?? email.split('@').first;
    state = UserProfile(
      uid: 'user_${email.hashCode}',
      email: email,
      displayName: name,
    );
    await prefs.setString('user_email', email);
    await prefs.setString('user_password', password);
  }

  Future<void> signUpWithEmail(String name, String email, String password) async {
    if (name.isEmpty) throw 'Name is required';
    if (email.isEmpty) throw 'Email is required';
    if (password.length < 6) throw 'Password must be at least 6 characters';

    state = UserProfile(
      uid: 'user_${email.hashCode}',
      email: email,
      displayName: name,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
    await prefs.setString('user_password', password);
    await prefs.setString('user_display_name', name);
  }

  Future<void> signOut() async {
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('user_password');
    await prefs.remove('user_display_name');
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserProfile?>((ref) {
  return AuthNotifier();
});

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
    final isGuest = prefs.getBool('is_guest') ?? false;
    final email = prefs.getString('user_email');
    if (isGuest) {
      state = const UserProfile(
        uid: 'guest_user',
        email: 'guest@rhythmsheet.local',
        displayName: 'Guest Musician',
        isAnonymous: true,
      );
    } else if (email != null && email.isNotEmpty) {
      state = UserProfile(
        uid: 'user_${email.hashCode}',
        email: email,
        displayName: email.split('@').first,
      );
    } else {
      // Default auto-login as guest for seamless rehearsal access
      signInAsGuest();
    }
  }

  Future<void> signInAsGuest() async {
    state = const UserProfile(
      uid: 'guest_user',
      email: 'guest@rhythmsheet.local',
      displayName: 'Guest Musician',
      isAnonymous: true,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', true);
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = UserProfile(
      uid: 'user_${email.hashCode}',
      email: email,
      displayName: email.split('@').first,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', false);
    await prefs.setString('user_email', email);
  }

  Future<void> signOut() async {
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_guest');
    await prefs.remove('user_email');
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserProfile?>((ref) {
  return AuthNotifier();
});

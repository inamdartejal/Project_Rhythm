import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/firestore_service.dart';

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
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$');
    return emailRegex.hasMatch(email);
  }

  String? _validatePassword(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Password must contain at least one uppercase letter (A-Z)';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Password must contain at least one lowercase letter (a-z)';
    }
    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) {
      return 'Password must contain at least one special character (!@#\$%...)';
    }
    return null;
  }

  Future<void> signInWithEmail(String email, String password) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || password.isEmpty) {
      throw 'Please enter email & password';
    }
    if (!_isValidEmail(cleanEmail)) {
      throw 'Please enter a valid email address';
    }
    final passwordError = _validatePassword(password);
    if (passwordError != null) {
      throw passwordError;
    }

    String uid = '';
    String displayName = cleanEmail.split('@').first;
    bool authenticated = false;

    // 1. Authenticate with Firebase Auth if initialized
    try {
      if (Firebase.apps.isNotEmpty) {
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        if (credential.user != null) {
          uid = credential.user!.uid;
          displayName = credential.user!.displayName ?? displayName;
          authenticated = true;
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        throw 'Account not found for $cleanEmail. Please sign up first.';
      } else if (e.code == 'wrong-password') {
        throw 'Incorrect password. Please try again.';
      }
    } catch (e) {
      if (e is String) rethrow;
    }

    // 2. If not authenticated via Firebase Auth yet, verify against User Database
    if (!authenticated) {
      final userRecord = await FirestoreService.fetchUserFromDatabase(cleanEmail);
      if (userRecord == null) {
        throw 'Account not found for $cleanEmail. Please sign up first.';
      }
      final storedPassword = userRecord['password'] as String?;
      if (storedPassword != null && storedPassword != password) {
        throw 'Incorrect password. Please try again.';
      }
      displayName = (userRecord['name'] ?? userRecord['displayName'] ?? displayName) as String;
      uid = (userRecord['uid'] ?? 'user_${cleanEmail.hashCode}') as String;
    }

    state = UserProfile(
      uid: uid,
      email: cleanEmail,
      displayName: displayName,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', cleanEmail);
    await prefs.setString('user_password', password);
    await prefs.setString('user_display_name', displayName);
  }

  Future<void> signUpWithEmail(String name, String email, String password) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();

    if (cleanName.isEmpty) throw 'Full Name is required';
    if (cleanEmail.isEmpty) throw 'Email address is required';
    if (!_isValidEmail(cleanEmail)) throw 'Please enter a valid email address';
    final passwordError = _validatePassword(password);
    if (passwordError != null) throw passwordError;

    // Check database first to prevent duplicate signups
    final existingUser = await FirestoreService.fetchUserFromDatabase(cleanEmail);
    if (existingUser != null) {
      throw 'An account with $cleanEmail already exists. Please sign in instead.';
    }

    String uid = 'user_${DateTime.now().millisecondsSinceEpoch}_${cleanEmail.hashCode}';

    // 1. Create user in Firebase Auth if initialized and configured
    try {
      if (Firebase.apps.isNotEmpty) {
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        if (credential.user != null) {
          uid = credential.user!.uid;
          await credential.user!.updateDisplayName(cleanName);
        }
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw 'An account with $cleanEmail already exists. Please sign in instead.';
      } else if (e.code == 'invalid-email') {
        throw 'Please enter a valid email address.';
      } else if (e.code == 'weak-password') {
        throw 'Password is too weak. Please use a stronger password.';
      }
      // Fall through to database storage for API key / network exception
    } catch (_) {
      // Fall through to database storage
    }

    // 2. Save user profile to Cloud Firestore & Database
    await FirestoreService.saveUserToDatabase(
      uid: uid,
      email: cleanEmail,
      name: cleanName,
      password: password,
    );

    state = UserProfile(
      uid: uid,
      email: cleanEmail,
      displayName: cleanName,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', cleanEmail);
    await prefs.setString('user_password', password);
    await prefs.setString('user_display_name', cleanName);
  }

  Future<void> signOut() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}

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

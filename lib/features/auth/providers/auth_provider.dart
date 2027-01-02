<<<<<<< Updated upstream
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
=======
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/services/firestore_service.dart';
>>>>>>> Stashed changes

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
<<<<<<< Updated upstream
=======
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
    if (FirebaseService.isInitialized) {
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: cleanEmail,
              password: password,
            )
            .timeout(const Duration(seconds: 8));
        if (credential.user != null) {
          uid = credential.user!.uid;
          displayName = credential.user!.displayName ?? displayName;
          authenticated = true;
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

>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
    if (name.isEmpty) throw 'Name is required';
    if (email.isEmpty) throw 'Email is required';
    if (password.length < 6) throw 'Password must be at least 6 characters';
=======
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
    if (FirebaseService.isInitialized) {
      try {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: cleanEmail,
              password: password,
            )
            .timeout(const Duration(seconds: 8));
        if (credential.user != null) {
          uid = credential.user!.uid;
          await credential.user!.updateDisplayName(cleanName);
        }
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-use' || e.code == 'email-already-in-use') {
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
    }

    // 2. Save user profile to Cloud Firestore & Database
    await FirestoreService.saveUserToDatabase(
      uid: uid,
      email: cleanEmail,
      name: cleanName,
      password: password,
    );
>>>>>>> Stashed changes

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
<<<<<<< Updated upstream
=======
    if (FirebaseService.isInitialized) {
      try {
        await FirebaseAuth.instance.signOut().timeout(const Duration(seconds: 5));
      } catch (_) {}
    }

>>>>>>> Stashed changes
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

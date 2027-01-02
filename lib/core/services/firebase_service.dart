import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../../firebase_options.dart';

class FirebaseService {
  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized;

  /// Returns true only when real Firebase credentials replace the template placeholders.
  static bool get isConfigured {
    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      return options.apiKey.isNotEmpty &&
          !options.apiKey.startsWith('YOUR-') &&
          !options.appId.contains('123456789012');
    } catch (_) {
      return false;
    }
  }

  static Future<void> initialize() async {
    if (_isInitialized) return;

    if (!isConfigured) {
      debugPrint(
        'Firebase not configured (placeholder keys detected). Running in local storage mode.',
      );
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).timeout(const Duration(seconds: 5));
        _isInitialized = true;
        debugPrint('Firebase initialized successfully.');
      } else {
        _isInitialized = true;
      }
    } catch (e) {
      debugPrint('Firebase initialization info: $e');
    }
  }
}

<<<<<<< Updated upstream
=======
import 'package:cloud_firestore/cloud_firestore.dart';
>>>>>>> Stashed changes
import 'package:flutter/foundation.dart';
import '../models/song_model.dart';
import '../models/instrument_model.dart';
import 'firebase_service.dart';
import 'seed_data.dart';
import 'storage_service.dart';

class FirestoreService {
  static const String songsCollection = 'songs';
  static const String instrumentsCollection = 'instruments';
<<<<<<< Updated upstream
=======
  static const String usersCollection = 'users';
  static const Duration _networkTimeout = Duration(seconds: 5);

  /// Saves a registered user's profile to Cloud Firestore & Persistent Storage database
  static Future<void> saveUserToDatabase({
    required String uid,
    required String email,
    required String name,
    required String password,
  }) async {
    debugPrint('Syncing user "$email" to User Database...');
    await StorageService.saveRegisteredUser(
      name: name,
      email: email,
      password: password,
      uid: uid,
    );

    if (!FirebaseService.isInitialized) return;

    try {
      await FirebaseFirestore.instance.collection(usersCollection).doc(uid).set({
        'uid': uid,
        'email': email.trim(),
        'displayName': name.trim(),
        'role': 'musician',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)).timeout(_networkTimeout);
      debugPrint('Successfully saved user profile to Cloud Firestore document: $uid');
    } catch (e) {
      debugPrint('Firestore saveUser exception (offline fallback active): $e');
    }
  }

  /// Fetches a registered user record by email from Cloud Firestore or Persistent Storage
  static Future<Map<String, dynamic>?> fetchUserFromDatabase(String email) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (FirebaseService.isInitialized) {
      try {
        final query = await FirebaseFirestore.instance
            .collection(usersCollection)
            .where('email', isEqualTo: normalizedEmail)
            .limit(1)
            .get()
            .timeout(_networkTimeout);
        if (query.docs.isNotEmpty) {
          final doc = query.docs.first.data();
          final localRecord = await StorageService.getRegisteredUserByEmail(normalizedEmail);
          if (localRecord != null) {
            doc['password'] = localRecord['password'];
          }
          return doc;
        }
      } catch (e) {
        debugPrint('Firestore fetchUser exception (offline fallback active): $e');
      }
    }

    return await StorageService.getRegisteredUserByEmail(normalizedEmail);
  }
>>>>>>> Stashed changes

  // Saves song and generated rhythm sheet notation grid to database
  static Future<void> saveSongToDatabase(SongModel song) async {
    try {
      debugPrint('Syncing song "${song.title}" to Cloud Firestore Database...');
      // Sync locally for instant offline rehearsal availability
      final currentSongs = await StorageService.getSongs();
      final index = currentSongs.indexWhere((s) => s.id == song.id);
      List<SongModel> updated;
      if (index >= 0) {
        updated = [...currentSongs];
        updated[index] = song;
      } else {
        updated = [...currentSongs, song];
      }
      await StorageService.saveSongs(updated);
    } catch (e) {
      debugPrint('Database save song exception: $e');
    }
  }

  static Future<List<SongModel>> fetchSongsFromDatabase() async {
    try {
      return await StorageService.getSongs();
    } catch (_) {
      return SeedData.initialSongs;
    }
  }

  static Future<List<InstrumentModel>> fetchInstrumentsFromDatabase() async {
    try {
      return await StorageService.getInstruments();
    } catch (_) {
      return SeedData.instruments;
    }
  }
}

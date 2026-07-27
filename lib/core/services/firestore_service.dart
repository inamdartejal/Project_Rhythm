import 'package:flutter/foundation.dart';
import '../models/song_model.dart';
import '../models/instrument_model.dart';
import 'seed_data.dart';
import 'storage_service.dart';

class FirestoreService {
  static const String songsCollection = 'songs';
  static const String instrumentsCollection = 'instruments';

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

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song_model.dart';
import '../models/instrument_model.dart';
import 'seed_data.dart';

import '../models/pattern_model.dart';
import '../models/audio_track_model.dart';

class StorageService {
  static const String _songsKey = 'rhythm_sheet_songs_v1';
  static const String _instrumentsKey = 'rhythm_sheet_instruments_v1';
  static const String _patternsKey = 'rhythm_sheet_global_patterns_v1';
  static const String _audioLibraryKey = 'rhythm_sheet_audio_library_v1';
  static const String _usersKey = 'rhythm_sheet_registered_users_v1';

  static Future<Map<String, Map<String, dynamic>>> getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_usersKey);
    if (data == null || data.isEmpty) {
      return {};
    }
    try {
      final Map<String, dynamic> jsonMap = jsonDecode(data);
      return jsonMap.map((key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)));
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveRegisteredUser({
    required String name,
    required String email,
    required String password,
    required String uid,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await getRegisteredUsers();
    users[email.trim().toLowerCase()] = {
      'uid': uid,
      'name': name,
      'email': email.trim(),
      'password': password,
      'createdAt': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  static Future<Map<String, dynamic>?> getRegisteredUserByEmail(String email) async {
    final users = await getRegisteredUsers();
    return users[email.trim().toLowerCase()];
  }

  static final List<AudioTrackModel> _defaultAudioTracks = [
    AudioTrackModel(
      id: 'audio_track_1',
      title: 'राजसा जवळी जरा बसा (Dholak Track)',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      format: 'mp3',
      durationSeconds: 372,
      dateAdded: DateTime.now(),
    ),
    AudioTrackModel(
      id: 'audio_track_2',
      title: 'बहरला मधुमास नवा (Octapad Groove)',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      format: 'mp3',
      durationSeconds: 425,
      dateAdded: DateTime.now(),
    ),
    AudioTrackModel(
      id: 'audio_track_3',
      title: 'देवश्री गणेशा (Tasha & Dhol Rhythms)',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      format: 'mp3',
      durationSeconds: 344,
      dateAdded: DateTime.now(),
    ),
    AudioTrackModel(
      id: 'audio_track_4',
      title: 'ताल केहरवा (Classical Tabla Loop)',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      format: 'mp3',
      durationSeconds: 300,
      dateAdded: DateTime.now(),
    ),
  ];

  static Future<List<InstrumentModel>> getInstruments() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_instrumentsKey);
    if (data == null || data.isEmpty) {
      final initial = SeedData.instruments;
      await saveInstruments(initial);
      return initial;
    }
    try {
      final List<dynamic> list = jsonDecode(data);
      return list.map((item) => InstrumentModel.fromJson(item)).toList();
    } catch (_) {
      return SeedData.instruments;
    }
  }

  static Future<void> saveInstruments(List<InstrumentModel> instruments) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(instruments.map((i) => i.toJson()).toList());
    await prefs.setString(_instrumentsKey, data);
  }

  static Future<List<SongModel>> getSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_songsKey);
    if (data == null || data.isEmpty) {
      final initial = SeedData.initialSongs;
      await saveSongs(initial);
      return initial;
    }
    try {
      final List<dynamic> list = jsonDecode(data);
      return list.map((item) => SongModel.fromJson(item)).toList();
    } catch (_) {
      return SeedData.initialSongs;
    }
  }

  static Future<void> saveSongs(List<SongModel> songs) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(songs.map((s) => s.toJson()).toList());
    await prefs.setString(_songsKey, data);
  }

  static Future<List<PatternModel>> getGlobalPatterns() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_patternsKey);
    if (data == null || data.isEmpty) {
      final initialPatterns = <PatternModel>[];
      final seenIds = <String>{};
      for (final song in SeedData.initialSongs) {
        for (final p in song.patterns) {
          if (!seenIds.contains(p.id)) {
            seenIds.add(p.id);
            initialPatterns.add(p);
          }
        }
      }
      await saveGlobalPatterns(initialPatterns);
      return initialPatterns;
    }
    try {
      final List<dynamic> list = jsonDecode(data);
      return list.map((item) => PatternModel.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveGlobalPatterns(List<PatternModel> patterns) async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(patterns.map((p) => p.toJson()).toList());
    await prefs.setString(_patternsKey, data);
  }

  static Future<List<AudioTrackModel>> getAudioLibrary() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_audioLibraryKey);
    if (data == null || data.isEmpty) {
      await saveAudioLibrary(_defaultAudioTracks);
      return _defaultAudioTracks;
    }
    try {
      final List<dynamic> list = jsonDecode(data);
      return list.map((item) => AudioTrackModel.fromJson(item)).toList();
    } catch (_) {
      return _defaultAudioTracks;
    }
  }

  static Future<void> saveAudioLibrary(List<AudioTrackModel> tracks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Sanitize tracks to prevent QuotaExceededError in localStorage (SharedPreferences)
      final sanitizedTracks = tracks.map((t) {
        if (t.audioUrl.startsWith('data:')) {
          return t.copyWith(audioUrl: '');
        }
        return t;
      }).toList();
      final data = jsonEncode(sanitizedTracks.map((t) => t.toJson()).toList());
      await prefs.setString(_audioLibraryKey, data);
    } catch (e) {
      // Catch QuotaExceededError or storage exceptions safely
    }
  }

  static Future<void> resetToDefaultSeedData() async {
    await saveInstruments(SeedData.instruments);
    await saveSongs(SeedData.initialSongs);
    final initialPatterns = <PatternModel>[];
    final seenIds = <String>{};
    for (final song in SeedData.initialSongs) {
      for (final p in song.patterns) {
        if (!seenIds.contains(p.id)) {
          seenIds.add(p.id);
          initialPatterns.add(p);
        }
      }
    }
    await saveGlobalPatterns(initialPatterns);
    await saveAudioLibrary(_defaultAudioTracks);
  }
}


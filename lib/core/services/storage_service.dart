import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song_model.dart';
import '../models/instrument_model.dart';
import 'seed_data.dart';

import '../models/pattern_model.dart';

class StorageService {
  static const String _songsKey = 'rhythm_sheet_songs_v1';
  static const String _instrumentsKey = 'rhythm_sheet_instruments_v1';
  static const String _patternsKey = 'rhythm_sheet_global_patterns_v1';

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
      // Extract all unique patterns from initial songs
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
  }
}


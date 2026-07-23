import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song_model.dart';
import '../models/instrument_model.dart';
import 'seed_data.dart';

class StorageService {
  static const String _songsKey = 'rhythm_sheet_songs_v1';
  static const String _instrumentsKey = 'rhythm_sheet_instruments_v1';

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

  static Future<void> resetToDefaultSeedData() async {
    await saveInstruments(SeedData.instruments);
    await saveSongs(SeedData.initialSongs);
  }
}

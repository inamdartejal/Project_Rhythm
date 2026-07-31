import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/models/notation_history_model.dart';
import '../../../core/models/song_model.dart';

class NotationHistoryNotifier extends StateNotifier<List<NotationHistoryEntry>> {
  static const String _storageKey = 'rhythm_sheet_notation_history_v1';

  NotationHistoryNotifier() : super([]) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_storageKey);
    if (data != null && data.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(data);
        state = list
            .map((item) =>
                NotationHistoryEntry.fromJson(item as Map<String, dynamic>))
            .toList();
        // Sort by most recent first
        state.sort((a, b) => b.accessedAt.compareTo(a.accessedAt));
      } catch (_) {
        state = [];
      }
    }
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(state.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, data);
  }

  Future<void> addEntry({
    required SongModel song,
    required String action,
  }) async {
    final entry = NotationHistoryEntry(
      id: 'hist_${DateTime.now().millisecondsSinceEpoch}',
      songId: song.id,
      songTitle: song.title,
      instrumentId: song.instrumentId,
      scale: song.scale,
      bpm: song.tempoBpm,
      accessedAt: DateTime.now(),
      action: action,
    );

    // Add to the beginning (most recent first), keep max 100 entries
    state = [entry, ...state].take(100).toList();
    await _saveHistory();
  }

  Future<void> deleteEntry(String id) async {
    state = state.where((e) => e.id != id).toList();
    await _saveHistory();
  }

  Future<void> clearHistory() async {
    state = [];
    await _saveHistory();
  }

  List<NotationHistoryEntry> get recentEntries =>
      state.take(5).toList();
}

final notationHistoryProvider =
    StateNotifierProvider<NotationHistoryNotifier, List<NotationHistoryEntry>>(
        (ref) {
  return NotationHistoryNotifier();
});

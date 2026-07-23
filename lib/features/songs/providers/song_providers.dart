import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/instrument_model.dart';
import '../../../core/models/song_model.dart';
import '../../../core/models/grid_block_model.dart';
import '../../../core/models/pattern_model.dart';
import '../../../core/services/storage_service.dart';

final instrumentsProvider = FutureProvider<List<InstrumentModel>>((ref) async {
  return await StorageService.getInstruments();
});

final selectedInstrumentIdProvider = StateProvider<String?>((ref) => null);

final songSearchQueryProvider = StateProvider<String>((ref) => '');

class SongsNotifier extends AsyncNotifier<List<SongModel>> {
  @override
  Future<List<SongModel>> build() async {
    return await StorageService.getSongs();
  }

  Future<void> saveSong(SongModel song) async {
    final current = state.value ?? [];
    final index = current.indexWhere((s) => s.id == song.id);
    List<SongModel> updated;
    if (index >= 0) {
      updated = [...current];
      updated[index] = song;
    } else {
      updated = [...current, song];
    }
    state = AsyncData(updated);
    await StorageService.saveSongs(updated);
  }

  Future<void> deleteSong(String songId) async {
    final current = state.value ?? [];
    final updated = current.where((s) => s.id != songId).toList();
    state = AsyncData(updated);
    await StorageService.saveSongs(updated);
  }

  Future<SongModel> duplicateSong(SongModel song) async {
    final newId = 'song_${DateTime.now().millisecondsSinceEpoch}';
    final duplicated = song.copyWith(
      id: newId,
      title: '${song.title} (Copy)',
    );
    await saveSong(duplicated);
    return duplicated;
  }

  Future<void> updateNotationGrid(String songId, List<GridBlockModel> newGrid) async {
    final current = state.value ?? [];
    final index = current.indexWhere((s) => s.id == songId);
    if (index >= 0) {
      final updatedSong = current[index].copyWith(notationGrid: newGrid);
      await saveSong(updatedSong);
    }
  }

  Future<void> updatePatterns(String songId, List<PatternModel> newPatterns) async {
    final current = state.value ?? [];
    final index = current.indexWhere((s) => s.id == songId);
    if (index >= 0) {
      final updatedSong = current[index].copyWith(patterns: newPatterns);
      await saveSong(updatedSong);
    }
  }

  Future<void> resetData() async {
    state = const AsyncLoading();
    await StorageService.resetToDefaultSeedData();
    final songs = await StorageService.getSongs();
    state = AsyncData(songs);
  }
}

final songsNotifierProvider = AsyncNotifierProvider<SongsNotifier, List<SongModel>>(() {
  return SongsNotifier();
});

final filteredSongsProvider = Provider<List<SongModel>>((ref) {
  final songsAsync = ref.watch(songsNotifierProvider);
  final selectedInstrument = ref.watch(selectedInstrumentIdProvider);
  final searchQuery = ref.watch(songSearchQueryProvider).toLowerCase().trim();

  return songsAsync.maybeWhen(
    data: (songs) {
      return songs.where((song) {
        final matchesInstrument =
            selectedInstrument == null || song.instrumentId == selectedInstrument;
        final matchesQuery = searchQuery.isEmpty ||
            song.title.toLowerCase().contains(searchQuery) ||
            song.scale.toLowerCase().contains(searchQuery) ||
            (song.notes?.toLowerCase().contains(searchQuery) ?? false);
        return matchesInstrument && matchesQuery;
      }).toList();
    },
    orElse: () => [],
  );
});

final songByIdProvider = Provider.family<SongModel?, String>((ref, id) {
  final songsAsync = ref.watch(songsNotifierProvider);
  return songsAsync.maybeWhen(
    data: (songs) {
      try {
        return songs.firstWhere((s) => s.id == id);
      } catch (_) {
        return null;
      }
    },
    orElse: () => null,
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/audio_track_model.dart';
import '../../../core/services/storage_service.dart';

class AudioLibraryNotifier extends AsyncNotifier<List<AudioTrackModel>> {
  @override
  Future<List<AudioTrackModel>> build() async {
    return await StorageService.getAudioLibrary();
  }

  Future<void> addTrack(AudioTrackModel track) async {
    final current = state.value ?? [];
    final updated = [track, ...current];
    state = AsyncData(updated);
    await StorageService.saveAudioLibrary(updated);
  }

  Future<void> deleteTrack(String id) async {
    final current = state.value ?? [];
    final updated = current.where((t) => t.id != id).toList();
    state = AsyncData(updated);
    await StorageService.saveAudioLibrary(updated);
  }
}

final audioLibraryNotifierProvider =
    AsyncNotifierProvider<AudioLibraryNotifier, List<AudioTrackModel>>(() {
  return AudioLibraryNotifier();
});

final selectedAudioTrackIdProvider = StateProvider<String?>((ref) => null);

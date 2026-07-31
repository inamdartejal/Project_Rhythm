import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../../core/models/song_model.dart';

class PlayerState {
  final bool isPlaying;
  final int currentBpm;
  final String selectedScale;
  final int activeBlockIndex;
  final int currentBeatInBlock;
  final bool isMetronomeEnabled;
  final double volume;
  final String? loadedSongId;
  final Duration position;
  final Duration duration;

  const PlayerState({
    this.isPlaying = false,
    this.currentBpm = 120,
    this.selectedScale = 'D',
    this.activeBlockIndex = 0,
    this.currentBeatInBlock = 1,
    this.isMetronomeEnabled = true,
    this.volume = 1.0,
    this.loadedSongId,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  PlayerState copyWith({
    bool? isPlaying,
    int? currentBpm,
    String? selectedScale,
    int? activeBlockIndex,
    int? currentBeatInBlock,
    bool? isMetronomeEnabled,
    double? volume,
    String? loadedSongId,
    Duration? position,
    Duration? duration,
  }) {
    return PlayerState(
      isPlaying: isPlaying ?? this.isPlaying,
      currentBpm: currentBpm ?? this.currentBpm,
      selectedScale: selectedScale ?? this.selectedScale,
      activeBlockIndex: activeBlockIndex ?? this.activeBlockIndex,
      currentBeatInBlock: currentBeatInBlock ?? this.currentBeatInBlock,
      isMetronomeEnabled: isMetronomeEnabled ?? this.isMetronomeEnabled,
      volume: volume ?? this.volume,
      loadedSongId: loadedSongId ?? this.loadedSongId,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}

class PlayerNotifier extends StateNotifier<PlayerState> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _metronomeTimer;
  SongModel? _currentSong;

  static const List<String> availableScales = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];

  PlayerNotifier() : super(const PlayerState()) {
    _initAudioListeners();
  }

  void _initAudioListeners() {
    _audioPlayer.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _audioPlayer.durationStream.listen((dur) {
      if (dur != null) {
        state = state.copyWith(duration: dur);
      }
    });

    _audioPlayer.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        pause();
      }
    });
  }

  Future<void> loadSong(SongModel song) async {
    if (_currentSong?.id == song.id) return;
    pause();
    _currentSong = song;
    state = state.copyWith(
      loadedSongId: song.id,
      currentBpm: song.tempoBpm,
      selectedScale: song.scale,
      activeBlockIndex: 0,
      currentBeatInBlock: 1,
      position: Duration.zero,
    );

    if (song.audioTrackUrl != null && song.audioTrackUrl!.isNotEmpty) {
      try {
        await _audioPlayer.setUrl(song.audioTrackUrl!);
      } catch (e) {
        debugPrint("Notice: Background audio track initialization: $e");
      }
    }
  }

  void togglePlayPause() {
    if (state.isPlaying) {
      pause();
    } else {
      play();
    }
  }

  Future<void> play() async {
    if (state.isPlaying) return;
    state = state.copyWith(isPlaying: true);
    _startMetronomeTimer();
  }

  void pause() {
    state = state.copyWith(isPlaying: false);
    _metronomeTimer?.cancel();
    _metronomeTimer = null;
  }

  void stop() {
    pause();
    state = state.copyWith(
      activeBlockIndex: 0,
      currentBeatInBlock: 1,
      position: Duration.zero,
    );
  }

  void setScale(String scale) {
    state = state.copyWith(selectedScale: scale);
  }

  double scaleIndexToPitchRatio(int semitones) {
    return 1.0 + (semitones * 0.05946);
  }

  void setBpm(int newBpm) {
    if (newBpm < 30 || newBpm > 280) return;
    state = state.copyWith(currentBpm: newBpm);

    if (state.isPlaying) {
      _startMetronomeTimer();
    }
  }

  void toggleMetronome() {
    state = state.copyWith(isMetronomeEnabled: !state.isMetronomeEnabled);
  }

  void setVolume(double vol) {
    state = state.copyWith(volume: vol);
    try {
      _audioPlayer.setVolume(vol);
    } catch (_) {}
  }

  void jumpToBlock(int blockIndex) {
    if (_currentSong == null) return;
    if (blockIndex < 0 || blockIndex >= _currentSong!.notationGrid.length) return;
    state = state.copyWith(
      activeBlockIndex: blockIndex,
      currentBeatInBlock: 1,
    );
  }

  void _startMetronomeTimer() {
    _metronomeTimer?.cancel();
    final intervalMs = (60000 / state.currentBpm).round();

    _metronomeTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      _onBeatTick();
    });
  }

  void _onBeatTick() {
    if (_currentSong == null || _currentSong!.notationGrid.isEmpty) return;

    final grid = _currentSong!.notationGrid;
    final currentBlock = grid[state.activeBlockIndex];
    final blockBeatLimit = currentBlock.beatCount ?? 8;

    int nextBeat = state.currentBeatInBlock + 1;
    int nextBlockIndex = state.activeBlockIndex;

    if (nextBeat > blockBeatLimit) {
      nextBeat = 1;
      nextBlockIndex = (state.activeBlockIndex + 1) % grid.length;
    }

    state = state.copyWith(
      activeBlockIndex: nextBlockIndex,
      currentBeatInBlock: nextBeat,
    );
    // No bol stroke audio — only visual beat tracking
  }

  @override
  void dispose() {
    _metronomeTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

final playerProvider = StateNotifierProvider<PlayerNotifier, PlayerState>((ref) {
  return PlayerNotifier();
});

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/models/audio_track_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../songs/providers/audio_library_provider.dart';

class CompactAudioPlayerBar extends ConsumerStatefulWidget {
  const CompactAudioPlayerBar({super.key});

  @override
  ConsumerState<CompactAudioPlayerBar> createState() => _CompactAudioPlayerBarState();
}

class _CompactAudioPlayerBarState extends ConsumerState<CompactAudioPlayerBar> {
  late AudioPlayer _audioPlayer;
  String? _selectedTrackId;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing &&
              state.processingState != ProcessingState.completed;
        });
      }
    });

    _positionSub = _audioPlayer.positionStream.listen((pos) {
      if (mounted) {
        setState(() {
          _position = pos;
        });
      }
    });

    _durationSub = _audioPlayer.durationStream.listen((dur) {
      if (mounted && dur != null) {
        setState(() {
          _duration = dur;
        });
      }
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadTrack(AudioTrackModel track) async {
    try {
      setState(() {
        _selectedTrackId = track.id;
      });
      ref.read(selectedAudioTrackIdProvider.notifier).state = track.id;
      await _audioPlayer.setUrl(track.audioUrl);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading track: $e')),
        );
      }
    }
  }

  Future<void> _togglePlayPause() async {
    if (_selectedTrackId == null) return;
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> _stopPlayback() async {
    await _audioPlayer.stop();
    await _audioPlayer.seek(Duration.zero);
    setState(() {
      _position = Duration.zero;
      _isPlaying = false;
    });
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final audioTracksAsync = ref.watch(audioLibraryNotifierProvider);

    return audioTracksAsync.when(
      data: (tracks) {
        if (tracks.isEmpty) {
          return const SizedBox.shrink();
        }

        if (_selectedTrackId == null && tracks.isNotEmpty) {
          _selectedTrackId = tracks.first.id;
          _loadTrack(tracks.first);
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 36,
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: AppTheme.playerBg(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.cardBorderColor(context),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Track Dropdown Selector
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedTrackId,
                  icon: Icon(Icons.arrow_drop_down, color: AppTheme.playerAccent(context), size: 18),
                  dropdownColor: AppTheme.playerBg(context),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.playerTextColor(context),
                  ),
                  onChanged: (String? newId) {
                    if (newId != null) {
                      final track = tracks.firstWhere((t) => t.id == newId);
                      _loadTrack(track);
                    }
                  },
                  items: tracks.map((track) {
                    return DropdownMenuItem<String>(
                      value: track.id,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(
                          track.title,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.playerTextColor(context),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const VerticalDivider(width: 12, indent: 6, endIndent: 6),

              // Play / Pause Toggle
              InkWell(
                onTap: _togglePlayPause,
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.playerAccent(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Stop Button
              InkWell(
                onTap: _stopPlayback,
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(
                    Icons.stop,
                    size: 16,
                    color: AppTheme.redStopColor,
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Scrubber Slider
              SizedBox(
                width: 90,
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                    activeTrackColor: AppTheme.playerAccent(context),
                    inactiveTrackColor: AppTheme.cardBorderColor(context),
                    thumbColor: AppTheme.playerAccent(context),
                  ),
                  child: Slider(
                    value: _duration.inMilliseconds > 0
                        ? _position.inMilliseconds
                            .clamp(0, _duration.inMilliseconds)
                            .toDouble()
                        : 0.0,
                    max: _duration.inMilliseconds > 0
                        ? _duration.inMilliseconds.toDouble()
                        : 1.0,
                    onChanged: (val) {
                      _audioPlayer.seek(Duration(milliseconds: val.toInt()));
                    },
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Time Display (01:12 / 03:45)
              Text(
                '${_formatDuration(_position)} / ${_formatDuration(_duration)}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.playerAccent(context),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (err, stack) => const SizedBox.shrink(),
    );
  }
}

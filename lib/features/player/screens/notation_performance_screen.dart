import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../songs/providers/song_providers.dart';
import '../providers/player_provider.dart';
import '../../editor/widgets/notation_grid_view.dart';
import '../../../core/models/song_model.dart';
import '../../../core/models/pattern_model.dart';

class NotationPerformanceScreen extends ConsumerStatefulWidget {
  final String songId;

  const NotationPerformanceScreen({
    super.key,
    required this.songId,
  });

  @override
  ConsumerState<NotationPerformanceScreen> createState() => _NotationPerformanceScreenState();
}

class _NotationPerformanceScreenState extends ConsumerState<NotationPerformanceScreen> {
  bool _isHorizontalScroll = false;
  bool _isPatternReferenceExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final song = ref.read(songByIdProvider(widget.songId));
      if (song != null) {
        ref.read(playerProvider.notifier).loadSong(song);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final song = ref.watch(songByIdProvider(widget.songId));
    final playerState = ref.watch(playerProvider);
    final playerNotifier = ref.read(playerProvider.notifier);

    if (song == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Performance Mode')),
        body: const Center(child: Text('Song not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              song.title,
              style: GoogleFonts.notoSansDevanagari(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Scale ${song.scale}  •  ${playerState.currentBpm} BPM',
              style: GoogleFonts.outfit(fontSize: 12, color: AppTheme.goldAccent),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isHorizontalScroll ? Icons.view_headline : Icons.view_column,
              color: AppTheme.goldAccent,
            ),
            tooltip: _isHorizontalScroll ? 'Switch to Multi-line Wrap' : 'Switch to Horizontal Scroll',
            onPressed: () {
              setState(() {
                _isHorizontalScroll = !_isHorizontalScroll;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white70),
            tooltip: 'Edit Notation Sheet',
            onPressed: () {
              context.push('/song/${song.id}/edit');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // HEADER BOX: Song Meta & Defined Pattern Index Reference Table
          _buildHeaderPatternIndexCard(song),

          const Divider(color: AppTheme.cardBorderColor, height: 1),

          // NOTATION GRID AREA
          Expanded(
            child: NotationGridView(
              notationGrid: song.notationGrid,
              patterns: song.patterns,
              activeBlockIndex: playerState.isPlaying ? playerState.activeBlockIndex : -1,
              isHorizontalScroll: _isHorizontalScroll,
              onBlockTap: (index, block) {
                playerNotifier.jumpToBlock(index);
              },
            ),
          ),

          // FLOATING PERFORMANCE CONTROL BAR
          _buildFloatingControlBar(playerState, playerNotifier),
        ],
      ),
    );
  }

  Widget _buildHeaderPatternIndexCard(SongModel song) {
    return Card(
      margin: const EdgeInsets.all(12),
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.cardBorderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.format_list_numbered, size: 18, color: AppTheme.goldAccent),
                    const SizedBox(width: 8),
                    Text(
                      'PATTERN REFERENCE TABLE',
                      style: GoogleFonts.outfit(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: AppTheme.goldAccent,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      _isPatternReferenceExpanded = !_isPatternReferenceExpanded;
                    });
                  },
                  child: Icon(
                    _isPatternReferenceExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            if (_isPatternReferenceExpanded && song.patterns.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...song.patterns.map((p) => _buildPatternRow(p)),
            ] else if (_isPatternReferenceExpanded && song.patterns.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'No defined patterns yet. Tap Edit to add pattern references.',
                style: GoogleFonts.notoSansDevanagari(fontSize: 12, color: AppTheme.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPatternRow(PatternModel p) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.goldAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.4)),
            ),
            child: Text(
              p.name,
              style: GoogleFonts.outfit(
                color: AppTheme.goldAccent,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bol: "${p.bolText}"',
              style: GoogleFonts.notoSansDevanagari(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingControlBar(PlayerState state, PlayerNotifier notifier) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF14141E),
        border: Border(top: BorderSide(color: AppTheme.cardBorderColor, width: 1.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Controls Row: Play/Pause, Metronome toggle, BPM adjustment
            Row(
              children: [
                // Play / Pause Button
                IconButton.filled(
                  iconSize: 32,
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.goldAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.all(12),
                  ),
                  icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: () {
                    notifier.togglePlayPause();
                  },
                ),

                const SizedBox(width: 12),

                // Stop Button
                IconButton(
                  icon: const Icon(Icons.stop, color: AppTheme.redStopColor, size: 28),
                  onPressed: () {
                    notifier.stop();
                  },
                ),

                const SizedBox(width: 8),

                // Metronome Pulse Toggle
                FilterChip(
                  avatar: Icon(
                    Icons.graphic_eq,
                    size: 16,
                    color: state.isMetronomeEnabled ? Colors.black : AppTheme.goldAccent,
                  ),
                  label: Text('METRONOME',
                      style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold)),
                  selected: state.isMetronomeEnabled,
                  selectedColor: AppTheme.goldAccent,
                  labelStyle: TextStyle(
                    color: state.isMetronomeEnabled ? Colors.black : Colors.white,
                  ),
                  onSelected: (_) {
                    notifier.toggleMetronome();
                  },
                ),

                const Spacer(),

                // Active Beat Visualizer Ticker
                if (state.isPlaying)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.goldAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.goldAccent),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.music_note, color: AppTheme.goldAccent, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'BEAT ${state.currentBeatInBlock}',
                          style: GoogleFonts.outfit(
                            color: AppTheme.goldAccent,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // BPM Slider Row
            Row(
              children: [
                Text(
                  'TEMPO:',
                  style: GoogleFonts.outfit(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: AppTheme.goldAccent, size: 20),
                  onPressed: () => notifier.setBpm(state.currentBpm - 1),
                ),
                Expanded(
                  child: Slider(
                    value: state.currentBpm.toDouble(),
                    min: 40,
                    max: 220,
                    divisions: 180,
                    label: '${state.currentBpm} BPM',
                    onChanged: (val) {
                      notifier.setBpm(val.round());
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: AppTheme.goldAccent, size: 20),
                  onPressed: () => notifier.setBpm(state.currentBpm + 1),
                ),
                Container(
                  width: 65,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.goldAccent),
                  ),
                  child: Text(
                    '${state.currentBpm} BPM',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: AppTheme.goldAccent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/services/pdf_export_service.dart';
import '../../../core/services/spotify_service.dart';
import '../../../core/services/firestore_service.dart';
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
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(themeProvider);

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
              ),
            ),
            Text(
              'Scale ${playerState.selectedScale}  •  ${playerState.currentBpm} BPM',
              style: GoogleFonts.outfit(fontSize: 12, color: AppTheme.goldAccent),
            ),
          ],
        ),
        actions: [
          // EXPORT PDF BUTTON
          ElevatedButton.icon(
            onPressed: () {
              final instruments = ref.read(instrumentsProvider).value ?? [];
              final inst = instruments.isEmpty
                  ? null
                  : instruments.firstWhere((i) => i.id == song.instrumentId,
                      orElse: () => instruments.first);
              PdfExportService.exportSongPdf(song: song, instrument: inst);
            },
            icon: const Icon(Icons.picture_as_pdf, size: 18, color: Colors.black),
            label: Text(
              AppStrings.get('export_pdf', lang),
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.black),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.goldAccent,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
          ),
          const SizedBox(width: 6),

          // Language Switcher
          TextButton(
            onPressed: () => ref.read(languageProvider.notifier).toggleLanguage(),
            child: Text(
              AppStrings.get('lang_toggle', lang),
              style: GoogleFonts.notoSansDevanagari(
                color: AppTheme.goldAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Theme Toggle
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: AppTheme.goldAccent,
            ),
            onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
          ),

          IconButton(
            icon: Icon(
              _isHorizontalScroll ? Icons.view_headline : Icons.view_column,
              color: AppTheme.goldAccent,
            ),
            tooltip: _isHorizontalScroll ? 'Multi-line Wrap' : 'Horizontal Scroll',
            onPressed: () {
              setState(() {
                _isHorizontalScroll = !_isHorizontalScroll;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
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
          _buildHeaderPatternIndexCard(song, lang),

          const Divider(color: AppTheme.darkCardBorderColor, height: 1),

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
          _buildFloatingControlBar(song, playerState, playerNotifier, lang),
        ],
      ),
    );
  }

  Widget _buildHeaderPatternIndexCard(SongModel song, AppLanguage lang) {
    return Card(
      margin: const EdgeInsets.all(12),
      color: AppTheme.cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.cardBorderColor(context)),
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
                      AppStrings.get('pattern_reference_table', lang),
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
                style: GoogleFonts.notoSansDevanagari(
                  fontSize: 12,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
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

  Widget _buildFloatingControlBar(SongModel song, PlayerState state,
      PlayerNotifier notifier, AppLanguage lang) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor(context),
        border: Border(top: BorderSide(color: AppTheme.cardBorderColor(context), width: 1.5)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black38,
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
            // Original Spotify Song Info & Direct Open / Search Button
            Row(
              children: [
                const Icon(Icons.open_in_new, size: 16, color: AppTheme.goldAccent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    song.audioTrackUrl != null && song.audioTrackUrl!.isNotEmpty
                        ? 'SPOTIFY TRACK: Connected'
                        : 'SPOTIFY TRACK: Search & Open on Spotify',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: song.audioTrackUrl != null && song.audioTrackUrl!.isNotEmpty
                          ? AppTheme.tealAccent
                          : AppTheme.amberAccent,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    final searchUrl =
                        'https://open.spotify.com/search/${Uri.encodeComponent(song.title)}';
                    SpotifyService.openSpotifyTrackInBrowser(searchUrl);
                  },
                  icon: const Icon(Icons.launch, size: 14, color: AppTheme.goldAccent),
                  label: const Text(
                    'Open on Spotify',
                    style: TextStyle(fontSize: 11, color: AppTheme.goldAccent),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showSpotifySearchDialog(song),
                  icon: const Icon(Icons.search, size: 14, color: AppTheme.goldAccent),
                  label: Text(
                    AppStrings.get('search_spotify', lang),
                    style: const TextStyle(fontSize: 11, color: AppTheme.goldAccent),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Controls Row: Play/Pause, Bol Synth Toggle, Scale Transposer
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

                const SizedBox(width: 10),

                // Stop Button
                IconButton(
                  icon: const Icon(Icons.stop, color: AppTheme.redStopColor, size: 28),
                  onPressed: () {
                    notifier.stop();
                  },
                ),

                const SizedBox(width: 8),

                // Bol Audio Synthesizer Toggle
                FilterChip(
                  avatar: Icon(
                    Icons.record_voice_over,
                    size: 14,
                    color: state.isBolSynthEnabled ? Colors.black : AppTheme.goldAccent,
                  ),
                  label: Text(
                    AppStrings.get('bol_synth', lang),
                    style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  selected: state.isBolSynthEnabled,
                  selectedColor: AppTheme.goldAccent,
                  labelStyle: TextStyle(
                    color: state.isBolSynthEnabled ? Colors.black : Colors.white,
                  ),
                  onSelected: (_) {
                    notifier.toggleBolSynth();
                  },
                ),

                const SizedBox(width: 6),

                // Scale Transpose Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.goldAccent),
                  ),
                  child: DropdownButton<String>(
                    value: state.selectedScale,
                    underline: const SizedBox.shrink(),
                    dropdownColor: AppTheme.cardColor(context),
                    icon: const Icon(Icons.arrow_drop_down, color: AppTheme.goldAccent),
                    style: GoogleFonts.outfit(
                      color: AppTheme.goldAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    items: PlayerNotifier.availableScales.map((scale) {
                      return DropdownMenuItem(
                        value: scale,
                        child: Text('Scale $scale'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        notifier.setScale(val);
                      }
                    },
                  ),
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
                  AppStrings.get('tempo', lang),
                  style: GoogleFonts.outfit(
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
                    color: AppTheme.cardColor(context),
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

  void _showSpotifySearchDialog(SongModel song) {
    final searchController = TextEditingController(text: song.title);
    bool isSearching = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          void performSearchAndPlay() async {
            final query = searchController.text.trim();
            if (query.isEmpty) return;

            // 1. Immediately launch Spotify in new browser tab
            final spotifySearchUrl =
                'https://open.spotify.com/search/${Uri.encodeComponent(query)}';
            await SpotifyService.openSpotifyTrackInBrowser(spotifySearchUrl);

            setDialogState(() => isSearching = true);
            final results = await SpotifyService.searchSongs(query);

            if (results.isNotEmpty) {
              final topTrack = results.first;
              final audioUrl = topTrack.previewUrl ?? topTrack.spotifyUrl;
              final updated = song.copyWith(audioTrackUrl: audioUrl);

              await ref.read(songsNotifierProvider.notifier).saveSong(updated);
              await FirestoreService.saveSongToDatabase(updated);
              await ref.read(playerProvider.notifier).loadSong(updated);
              await ref.read(playerProvider.notifier).play();
            } else {
              setDialogState(() {
                isSearching = false;
              });
            }

            if (ctx.mounted) {
              Navigator.pop(ctx);
            }
          }

          return AlertDialog(
            backgroundColor: AppTheme.cardColor(context),
            title: Row(
              children: [
                const Icon(Icons.music_note, color: AppTheme.goldAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Search & Play on Spotify',
                    style: GoogleFonts.outfit(color: AppTheme.goldAccent, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: searchController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Type song title or artist...',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search, color: AppTheme.goldAccent, size: 24),
                        tooltip: 'Search & Open on Spotify',
                        onPressed: performSearchAndPlay,
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onSubmitted: (_) => performSearchAndPlay(),
                  ),
                  const SizedBox(height: 14),
                  if (isSearching)
                    const CircularProgressIndicator(color: AppTheme.goldAccent)
                  else
                    Text(
                      'Click search to open Spotify & play audio track in background.',
                      style: GoogleFonts.notoSansDevanagari(fontSize: 12, color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('CANCEL'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.goldAccent),
                onPressed: performSearchAndPlay,
                icon: const Icon(Icons.open_in_new, color: Colors.black, size: 18),
                label: const Text('SEARCH & PLAY ON SPOTIFY', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }
}

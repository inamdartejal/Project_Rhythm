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
import '../../songs/providers/song_providers.dart';
import '../../dashboard/providers/notation_history_provider.dart';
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
  ConsumerState<NotationPerformanceScreen> createState() =>
      _NotationPerformanceScreenState();
}

class _NotationPerformanceScreenState
    extends ConsumerState<NotationPerformanceScreen> {
  bool _isHorizontalScroll = false;
  bool _isPatternReferenceExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final song = ref.read(songByIdProvider(widget.songId));
      if (song != null) {
        ref.read(playerProvider.notifier).loadSong(song);
        // Record history entry
        ref
            .read(notationHistoryProvider.notifier)
            .addEntry(song: song, action: 'viewed');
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              style: GoogleFonts.outfit(
                  fontSize: 12, color: AppTheme.accentColor(context)),
            ),
          ],
        ),
        actions: [
          // EXPORT PDF BUTTON
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton.icon(
              onPressed: () {
                final instruments =
                    ref.read(instrumentsProvider).value ?? [];
                final inst = instruments.isEmpty
                    ? null
                    : instruments.firstWhere(
                        (i) => i.id == song.instrumentId,
                        orElse: () => instruments.first);
                PdfExportService.exportSongPdf(
                    song: song, instrument: inst);
              },
              icon: const Icon(Icons.picture_as_pdf,
                  size: 18, color: Colors.white),
              label: Text(
                AppStrings.get('export_pdf', lang),
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),
          ),
          const SizedBox(width: 6),

          // Language Switcher
          TextButton(
            onPressed: () =>
                ref.read(languageProvider.notifier).toggleLanguage(),
            child: Text(
              AppStrings.get('lang_toggle', lang),
              style: GoogleFonts.notoSansDevanagari(
                color: AppTheme.accentColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // Theme Toggle
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
              color: AppTheme.accentColor(context),
            ),
            onPressed: () =>
                ref.read(themeProvider.notifier).toggleTheme(),
          ),

          IconButton(
            icon: Icon(
              _isHorizontalScroll ? Icons.view_headline : Icons.view_column,
              color: AppTheme.accentColor(context),
            ),
            tooltip: _isHorizontalScroll
                ? 'Multi-line Wrap'
                : 'Horizontal Scroll',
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
          // HEADER BOX: Pattern Index Reference Table
          _buildHeaderPatternIndexCard(song, lang, isDark),

          Divider(color: AppTheme.cardBorderColor(context), height: 1),

          // NOTATION GRID AREA
          Expanded(
            child: NotationGridView(
              notationGrid: song.notationGrid,
              patterns: song.patterns,
              activeBlockIndex:
                  playerState.isPlaying ? playerState.activeBlockIndex : -1,
              isHorizontalScroll: _isHorizontalScroll,
              onBlockTap: (index, block) {
                playerNotifier.jumpToBlock(index);
              },
            ),
          ),

          // CONTROL BAR (no Spotify, no Bol Synth)
          _buildFloatingControlBar(
              song, playerState, playerNotifier, lang, isDark),
        ],
      ),
    );
  }

  Widget _buildHeaderPatternIndexCard(
      SongModel song, AppLanguage lang, bool isDark) {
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
                    Icon(Icons.format_list_numbered,
                        size: 18, color: AppTheme.accentColor(context)),
                    const SizedBox(width: 8),
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppTheme.primaryGradient.createShader(bounds),
                      child: Text(
                        AppStrings.get('pattern_reference_table', lang),
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      _isPatternReferenceExpanded =
                          !_isPatternReferenceExpanded;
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
            if (_isPatternReferenceExpanded &&
                song.patterns.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...song.patterns.map((p) => _buildPatternRow(p)),
            ] else if (_isPatternReferenceExpanded &&
                song.patterns.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'No defined patterns yet. Tap Edit to add pattern references.',
                style: GoogleFonts.notoSansDevanagari(
                  fontSize: 12,
                  color: isDark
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
              color: AppTheme.pinkAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                  color: AppTheme.pinkAccent.withValues(alpha: 0.4)),
            ),
            child: Text(
              p.name,
              style: GoogleFonts.outfit(
                color: AppTheme.pinkAccent,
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
      PlayerNotifier notifier, AppLanguage lang, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor(context),
        border: Border(
            top: BorderSide(
                color: AppTheme.cardBorderColor(context), width: 1.5)),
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
            // Controls Row: Play (→ Spotify), Stop, Scale Transposer
            Row(
              children: [
                // Play Button → Opens Spotify directly
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.pinkAccent.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: IconButton(
                    iconSize: 32,
                    padding: const EdgeInsets.all(12),
                    icon: const Icon(Icons.play_arrow,
                        color: Colors.white),
                    onPressed: () {
                      // Directly open Spotify search for this song
                      final searchUrl =
                          'https://open.spotify.com/search/${Uri.encodeComponent(song.title)}';
                      SpotifyService.openSpotifyTrackInBrowser(searchUrl);
                    },
                  ),
                ),

                const SizedBox(width: 10),

                // Stop Button
                IconButton(
                  icon: const Icon(Icons.stop,
                      color: AppTheme.redStopColor, size: 28),
                  onPressed: () {
                    notifier.stop();
                  },
                ),

                const SizedBox(width: 8),

                // Scale Transpose Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black12 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppTheme.accentColor(context)),
                  ),
                  child: DropdownButton<String>(
                    value: state.selectedScale,
                    underline: const SizedBox.shrink(),
                    dropdownColor: AppTheme.cardColor(context),
                    icon: Icon(Icons.arrow_drop_down,
                        color: AppTheme.accentColor(context)),
                    style: GoogleFonts.outfit(
                      color: AppTheme.accentColor(context),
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.pinkAccent.withValues(alpha: 0.2),
                          AppTheme.orangeAccent.withValues(alpha: 0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.pinkAccent),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.music_note,
                            color: AppTheme.pinkAccent, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'BEAT ${state.currentBeatInBlock}',
                          style: GoogleFonts.outfit(
                            color: AppTheme.pinkAccent,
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
                  icon: Icon(Icons.remove_circle_outline,
                      color: AppTheme.accentColor(context), size: 20),
                  onPressed: () =>
                      notifier.setBpm(state.currentBpm - 1),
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
                  icon: Icon(Icons.add_circle_outline,
                      color: AppTheme.accentColor(context), size: 20),
                  onPressed: () =>
                      notifier.setBpm(state.currentBpm + 1),
                ),
                Container(
                  width: 65,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor(context),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: AppTheme.accentColor(context)),
                  ),
                  child: Text(
                    '${state.currentBpm} BPM',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: AppTheme.accentColor(context),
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

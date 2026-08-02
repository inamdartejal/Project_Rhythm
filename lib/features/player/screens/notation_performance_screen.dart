import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/services/pdf_export_service.dart';
import '../../songs/providers/song_providers.dart';
import '../../dashboard/providers/notation_history_provider.dart';
import '../providers/player_provider.dart';
import '../../editor/widgets/notation_grid_view.dart';
import '../../../core/models/song_model.dart';
import '../../../core/models/pattern_model.dart';

import '../widgets/compact_audio_player_bar.dart';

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
          // COMPACT AUDIO PLAYER BAR
          const CompactAudioPlayerBar(),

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
}


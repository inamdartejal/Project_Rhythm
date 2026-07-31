import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/models/instrument_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/language_provider.dart';
import '../../songs/providers/song_providers.dart';

class InstrumentSelectionScreen extends ConsumerWidget {
  const InstrumentSelectionScreen({super.key});

  IconData _getInstrumentIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'drum':
        return Icons.graphic_eq;
      case 'music':
        return Icons.album;
      case 'sliders':
        return Icons.tune;
      case 'layer-group':
        return Icons.layers;
      case 'bolt':
        return Icons.bolt;
      default:
        return Icons.queue_music;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instrumentsAsync = ref.watch(instrumentsProvider);
    final songsAsync = ref.watch(songsNotifierProvider);
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.music_note, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppTheme.primaryGradient.createShader(bounds),
              child: Text(
                AppStrings.get('app_title', lang),
                style: GoogleFonts.outfit(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Language Switcher
          TextButton.icon(
            icon: Icon(Icons.language, size: 18,
                color: AppTheme.accentColor(context)),
            label: Text(
              AppStrings.get('lang_toggle', lang),
              style: GoogleFonts.notoSansDevanagari(
                color: AppTheme.accentColor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: () {
              ref.read(languageProvider.notifier).toggleLanguage();
            },
          ),

          // Theme Toggle
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: AppTheme.accentColor(context),
            ),
            tooltip: AppStrings.get('theme_toggle', lang),
            onPressed: () {
              ref.read(themeProvider.notifier).toggleTheme();
            },
          ),

          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: AppStrings.get('reset_data', lang),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppTheme.cardColor(context),
                  title: Text(AppStrings.get('reset_data', lang)),
                  content: Text(AppStrings.get('reset_confirm', lang)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.pinkAccent),
                      child: const Text('Reset',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await ref.read(songsNotifierProvider.notifier).resetData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Seed database restored!')),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Hero Banner
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: isDark
                    ? AppTheme.darkHeroGradient
                    : AppTheme.lightHeroGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.pinkAccent.withValues(alpha: isDark ? 0.15 : 0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.graphic_eq,
                          color: AppTheme.orangeAccent, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.get('hero_title', lang),
                          style: GoogleFonts.outfit(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.get('hero_subtitle', lang),
                    style: GoogleFonts.notoSansDevanagari(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : AppTheme.textSecondaryLight,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Section Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                AppStrings.get('select_instrument', lang),
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
              ),
            ),
          ),

          // Instrument Grid Cards
          instrumentsAsync.when(
            data: (instruments) {
              return SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisExtent: 180,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final instrument = instruments[index];
                      final songsCount = songsAsync.maybeWhen(
                        data: (songs) => songs
                            .where((s) => s.instrumentId == instrument.id)
                            .length,
                        orElse: () => 0,
                      );
                      return _buildInstrumentCard(
                          context, ref, instrument, songsCount, lang);
                    },
                    childCount: instruments.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.pinkAccent)),
            ),
            error: (err, stack) => SliverFillRemaining(
              child:
                  Center(child: Text('Error loading instruments: $err')),
            ),
          ),

          // View All Songs Button
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.pinkAccent.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(selectedInstrumentIdProvider.notifier).state = null;
                    context.push('/songs');
                  },
                  icon: const Icon(Icons.library_music, color: Colors.white),
                  label: Text(
                    AppStrings.get('browse_all_songs', lang),
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstrumentCard(
    BuildContext context,
    WidgetRef ref,
    InstrumentModel instrument,
    int songCount,
    AppLanguage lang,
  ) {
    final iconData = _getInstrumentIcon(instrument.iconName);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        ref.read(selectedInstrumentIdProvider.notifier).state = instrument.id;
        context.push('/songs?instrumentId=${instrument.id}');
      },
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: AppTheme.cardColor(context),
          borderRadius: BorderRadius.circular(16),
          border:
              Border.all(color: AppTheme.cardBorderColor(context), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(iconData, color: Colors.white, size: 22),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.pinkAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.pinkAccent.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      '$songCount ${AppStrings.get('songs_count', lang)}',
                      style: GoogleFonts.outfit(
                        color: AppTheme.accentColor(context),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    instrument.name,
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    instrument.description,
                    style: GoogleFonts.notoSansDevanagari(
                      fontSize: 11,
                      color: isDark
                          ? AppTheme.textSecondaryDark
                          : AppTheme.textSecondaryLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

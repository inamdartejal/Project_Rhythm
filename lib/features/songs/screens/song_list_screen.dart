import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/language_provider.dart';
import '../providers/song_providers.dart';
import '../dialogs/add_edit_song_dialog.dart';
import '../../../core/models/song_model.dart';

class SongListScreen extends ConsumerWidget {
  const SongListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredSongs = ref.watch(filteredSongsProvider);
    final instrumentsAsync = ref.watch(instrumentsProvider);
    final selectedInstrumentId = ref.watch(selectedInstrumentIdProvider);
    final searchQuery = ref.watch(songSearchQueryProvider);
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.primaryGradient.createShader(bounds),
          child: Text(
            selectedInstrumentId == null
                ? AppStrings.get('all_rhythm_sheets', lang)
                : AppStrings.get('instrument_rhythm_sheets', lang),
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
        actions: [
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
          // Theme Switcher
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
            icon: Icon(Icons.add, color: AppTheme.accentColor(context)),
            tooltip: AppStrings.get('new_sheet', lang),
            onPressed: () => _openAddSongDialog(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter & Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                // Search Input
                TextField(
                  onChanged: (val) {
                    ref.read(songSearchQueryProvider.notifier).state = val;
                  },
                  decoration: InputDecoration(
                    hintText: AppStrings.get('search_hint', lang),
                    prefixIcon: Icon(Icons.search,
                        color: AppTheme.accentColor(context)),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              ref.read(songSearchQueryProvider.notifier).state =
                                  '';
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.cardColor(context),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color: AppTheme.cardBorderColor(context)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                          color: AppTheme.accentColor(context)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Instrument Filter Chips
                instrumentsAsync.maybeWhen(
                  data: (instruments) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text(
                                AppStrings.get('all_instruments', lang)),
                            selected: selectedInstrumentId == null,
                            selectedColor: AppTheme.pinkAccent,
                            labelStyle: TextStyle(
                              color: selectedInstrumentId == null
                                  ? Colors.white
                                  : (isDark ? Colors.white : AppTheme.textPrimaryLight),
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                ref
                                    .read(selectedInstrumentIdProvider.notifier)
                                    .state = null;
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ...instruments.map((inst) {
                            final isSelected =
                                selectedInstrumentId == inst.id;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(inst.name),
                                selected: isSelected,
                                selectedColor: AppTheme.pinkAccent,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : (isDark ? Colors.white : AppTheme.textPrimaryLight),
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                                onSelected: (selected) {
                                  ref
                                      .read(selectedInstrumentIdProvider
                                          .notifier)
                                      .state = selected ? inst.id : null;
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  },
                  orElse: () => const SizedBox.shrink(),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Songs List View
          Expanded(
            child: filteredSongs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.music_note,
                            size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          AppStrings.get('no_sheets_found', lang),
                          style: GoogleFonts.outfit(fontSize: 18),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _openAddSongDialog(context, ref),
                            icon: const Icon(Icons.add,
                                color: Colors.white),
                            label: Text(
                              AppStrings.get('create_first_sheet', lang),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredSongs.length,
                    itemBuilder: (context, index) {
                      final song = filteredSongs[index];
                      return _buildSongCard(context, ref, song, lang);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSongDialog(context, ref),
        backgroundColor: AppTheme.pinkAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          AppStrings.get('new_sheet', lang),
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _openAddSongDialog(BuildContext context, WidgetRef ref) {
    final instruments = ref.read(instrumentsProvider).value ?? [];
    final selectedInst = ref.read(selectedInstrumentIdProvider);

    AddEditSongDialog.show(
      context,
      instruments: instruments,
      initialInstrumentId: selectedInst,
      onSave: (newSong) async {
        await ref.read(songsNotifierProvider.notifier).saveSong(newSong);
        if (context.mounted) {
          context.push('/song/${newSong.id}/edit');
        }
      },
    );
  }

  Widget _buildSongCard(
      BuildContext context, WidgetRef ref, SongModel song, AppLanguage lang) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: AppTheme.cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppTheme.cardBorderColor(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Actions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        style: GoogleFonts.notoSansDevanagari(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (song.notes != null && song.notes!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            song.notes!,
                            style: GoogleFonts.notoSansDevanagari(
                              fontSize: 12,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),

                // Popup Options Menu
                PopupMenuButton<String>(
                  color: AppTheme.cardColor(context),
                  onSelected: (val) async {
                    if (val == 'edit_meta') {
                      final instruments =
                          ref.read(instrumentsProvider).value ?? [];
                      AddEditSongDialog.show(
                        context,
                        song: song,
                        instruments: instruments,
                        onSave: (updated) {
                          ref
                              .read(songsNotifierProvider.notifier)
                              .saveSong(updated);
                        },
                      );
                    } else if (val == 'duplicate') {
                      final dup = await ref
                          .read(songsNotifierProvider.notifier)
                          .duplicateSong(song);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content:
                                  Text('Duplicated to "${dup.title}"')),
                        );
                      }
                    } else if (val == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: AppTheme.cardColor(context),
                          title: const Text('Delete Rhythm Sheet?'),
                          content: Text(
                              'Are you sure you want to delete "${song.title}"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.redStopColor),
                              child: const Text('Delete',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ref
                            .read(songsNotifierProvider.notifier)
                            .deleteSong(song.id);
                      }
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'edit_meta',
                      child: Row(
                        children: [
                          Icon(Icons.edit,
                              size: 18,
                              color: AppTheme.accentColor(context)),
                          const SizedBox(width: 8),
                          const Text('Edit Metadata'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'duplicate',
                      child: Row(
                        children: [
                          Icon(Icons.copy,
                              size: 18, color: AppTheme.tealAccent),
                          SizedBox(width: 8),
                          Text('Duplicate Sheet'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete,
                              size: 18, color: AppTheme.redStopColor),
                          SizedBox(width: 8),
                          Text('Delete Sheet'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Chips Row
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(
                  avatar: const Icon(Icons.speed,
                      size: 14, color: AppTheme.pinkAccent),
                  label: Text('${song.tempoBpm} BPM'),
                  backgroundColor:
                      AppTheme.pinkAccent.withValues(alpha: 0.12),
                  side: const BorderSide(color: AppTheme.pinkAccent),
                ),
                Chip(
                  avatar: const Icon(Icons.music_note,
                      size: 14, color: AppTheme.orangeAccent),
                  label: Text('Scale ${song.scale}'),
                  backgroundColor:
                      AppTheme.orangeAccent.withValues(alpha: 0.12),
                  side: const BorderSide(color: AppTheme.orangeAccent),
                ),
                Chip(
                  avatar: const Icon(Icons.grid_on,
                      size: 14, color: AppTheme.tealAccent),
                  label: Text('${song.patterns.length} Patterns'),
                  backgroundColor:
                      AppTheme.tealAccent.withValues(alpha: 0.12),
                  side: const BorderSide(color: AppTheme.tealAccent),
                ),
                Chip(
                  avatar: const Icon(Icons.view_array,
                      size: 14, color: AppTheme.purpleSectionColor),
                  label: Text('${song.notationGrid.length} Bars'),
                  backgroundColor:
                      AppTheme.purpleSectionColor.withValues(alpha: 0.12),
                  side:
                      const BorderSide(color: AppTheme.purpleSectionColor),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.pinkAccent
                              .withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.push('/song/${song.id}/view');
                      },
                      icon: const Icon(Icons.play_arrow,
                          color: Colors.white),
                      label: Text(
                        AppStrings.get('performance_view', lang),
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding:
                            const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    context.push('/song/${song.id}/edit');
                  },
                  icon: const Icon(Icons.edit_note),
                  label: Text(
                    AppStrings.get('edit_grid', lang),
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    side: BorderSide(
                        color: AppTheme.cardBorderColor(context)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          selectedInstrumentId == null ? 'All Rhythm Sheets' : 'Instrument Rhythm Sheets',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.goldAccent),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.goldAccent),
            tooltip: 'New Rhythm Sheet',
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
                    hintText: 'Search songs by title, scale, or notes...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.goldAccent),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.white54),
                            onPressed: () {
                              ref.read(songSearchQueryProvider.notifier).state = '';
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.cardColor,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.cardBorderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.goldAccent),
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
                            label: const Text('All Instruments'),
                            selected: selectedInstrumentId == null,
                            selectedColor: AppTheme.goldAccent,
                            labelStyle: TextStyle(
                              color: selectedInstrumentId == null ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (selected) {
                              if (selected) {
                                ref.read(selectedInstrumentIdProvider.notifier).state = null;
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          ...instruments.map((inst) {
                            final isSelected = selectedInstrumentId == inst.id;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(inst.name),
                                selected: isSelected,
                                selectedColor: AppTheme.goldAccent,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.black : Colors.white,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                                onSelected: (selected) {
                                  ref.read(selectedInstrumentIdProvider.notifier).state =
                                      selected ? inst.id : null;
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

          const Divider(color: AppTheme.cardBorderColor, height: 1),

          // Songs List View
          Expanded(
            child: filteredSongs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.music_note, size: 48, color: Colors.white24),
                        const SizedBox(height: 16),
                        Text(
                          'No rhythm sheets found',
                          style: GoogleFonts.outfit(fontSize: 18, color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => _openAddSongDialog(context, ref),
                          icon: const Icon(Icons.add, color: Colors.black),
                          label: const Text('CREATE FIRST RHYTHM SHEET',
                              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.goldAccent),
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
                      return _buildSongCard(context, ref, song);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSongDialog(context, ref),
        backgroundColor: AppTheme.goldAccent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text('NEW SHEET', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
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

  Widget _buildSongCard(BuildContext context, WidgetRef ref, SongModel song) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.cardBorderColor),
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
                          color: Colors.white,
                        ),
                      ),
                      if (song.notes != null && song.notes!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            song.notes!,
                            style: GoogleFonts.notoSansDevanagari(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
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
                  icon: const Icon(Icons.more_vert, color: Colors.white70),
                  color: AppTheme.cardColor,
                  onSelected: (val) async {
                    if (val == 'edit_meta') {
                      final instruments = ref.read(instrumentsProvider).value ?? [];
                      AddEditSongDialog.show(
                        context,
                        song: song,
                        instruments: instruments,
                        onSave: (updated) {
                          ref.read(songsNotifierProvider.notifier).saveSong(updated);
                        },
                      );
                    } else if (val == 'duplicate') {
                      final dup =
                          await ref.read(songsNotifierProvider.notifier).duplicateSong(song);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Duplicated to "${dup.title}"')),
                        );
                      }
                    } else if (val == 'delete') {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Rhythm Sheet?'),
                          content: Text('Are you sure you want to delete "${song.title}"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.redStopColor),
                              child: const Text('Delete', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ref.read(songsNotifierProvider.notifier).deleteSong(song.id);
                      }
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'edit_meta',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18, color: AppTheme.goldAccent),
                          SizedBox(width: 8),
                          Text('Edit Metadata'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'duplicate',
                      child: Row(
                        children: [
                          Icon(Icons.copy, size: 18, color: AppTheme.tealAccent),
                          SizedBox(width: 8),
                          Text('Duplicate Sheet'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: AppTheme.redStopColor),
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

            // Chips Row: Tempo, Scale, Patterns, Blocks
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                // Tempo BPM
                Chip(
                  avatar: const Icon(Icons.speed, size: 14, color: AppTheme.goldAccent),
                  label: Text('${song.tempoBpm} BPM'),
                  backgroundColor: AppTheme.goldAccent.withValues(alpha: 0.12),
                  side: const BorderSide(color: AppTheme.goldAccent),
                ),
                // Scale
                Chip(
                  avatar: const Icon(Icons.music_note, size: 14, color: AppTheme.amberAccent),
                  label: Text('Scale ${song.scale}'),
                  backgroundColor: AppTheme.amberAccent.withValues(alpha: 0.12),
                  side: const BorderSide(color: AppTheme.amberAccent),
                ),
                // Patterns
                Chip(
                  avatar: const Icon(Icons.grid_on, size: 14, color: AppTheme.tealAccent),
                  label: Text('${song.patterns.length} Patterns'),
                  backgroundColor: AppTheme.tealAccent.withValues(alpha: 0.12),
                  side: const BorderSide(color: AppTheme.tealAccent),
                ),
                // Notation Blocks
                Chip(
                  avatar: const Icon(Icons.view_array, size: 14, color: Colors.purpleAccent),
                  label: Text('${song.notationGrid.length} Bars'),
                  backgroundColor: Colors.purpleAccent.withValues(alpha: 0.12),
                  side: const BorderSide(color: Colors.purpleAccent),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Action Buttons: Performance View vs Edit Mode
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.push('/song/${song.id}/view');
                    },
                    icon: const Icon(Icons.play_arrow, color: Colors.black),
                    label: Text(
                      'PERFORMANCE VIEW',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                        fontSize: 13,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.goldAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    context.push('/song/${song.id}/edit');
                  },
                  icon: const Icon(Icons.edit_note, color: Colors.white),
                  label: Text(
                    'EDIT GRID',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    side: const BorderSide(color: AppTheme.cardBorderColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

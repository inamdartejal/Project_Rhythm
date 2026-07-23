import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../songs/providers/song_providers.dart';
import '../widgets/notation_grid_view.dart';
import '../widgets/block_editor_modal.dart';
import '../../../core/models/song_model.dart';
import '../../../core/models/grid_block_model.dart';
import '../../../core/models/pattern_model.dart';

class NotationEditorScreen extends ConsumerStatefulWidget {
  final String songId;

  const NotationEditorScreen({
    super.key,
    required this.songId,
  });

  @override
  ConsumerState<NotationEditorScreen> createState() => _NotationEditorScreenState();
}

class _NotationEditorScreenState extends ConsumerState<NotationEditorScreen> {
  int? _selectedBlockIndex;

  @override
  Widget build(BuildContext context) {
    final song = ref.watch(songByIdProvider(widget.songId));

    if (song == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Notation Sheet')),
        body: const Center(child: Text('Song not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Editing: ${song.title}',
              style: GoogleFonts.notoSansDevanagari(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.goldAccent,
              ),
            ),
            Text(
              '${song.notationGrid.length} Measure Blocks',
              style: GoogleFonts.outfit(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              context.push('/song/${song.id}/view');
            },
            icon: const Icon(Icons.play_arrow, size: 18, color: Colors.black),
            label: Text(
              'PERFORMANCE VIEW',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.black),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.goldAccent,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Toolbar: Add Block, Add Section Badge, Manage Patterns
          _buildEditorToolbar(song),

          const Divider(color: AppTheme.cardBorderColor, height: 1),

          // Main Interactive Grid
          Expanded(
            child: NotationGridView(
              notationGrid: song.notationGrid,
              patterns: song.patterns,
              selectedBlockIndex: _selectedBlockIndex,
              onBlockTap: (index, block) {
                setState(() {
                  _selectedBlockIndex = index;
                });
                _editBlockModal(song, index, block);
              },
              onBlockLongPress: (index, block) {
                _showBlockQuickActions(song, index, block);
              },
            ),
          ),
        ],
      ),

      // Bottom Bar / FAB for quick additions
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: AppTheme.cardColor,
          border: Border(top: BorderSide(color: AppTheme.cardBorderColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _addNewBlock(song),
                icon: const Icon(Icons.add_box, color: Colors.black),
                label: Text(
                  'ADD MEASURE BLOCK',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w800, color: Colors.black),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.goldAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              icon: const Icon(Icons.copy),
              tooltip: 'Duplicate Selected Block',
              onPressed: _selectedBlockIndex != null &&
                      _selectedBlockIndex! < song.notationGrid.length
                  ? () => _duplicateBlock(song, _selectedBlockIndex!)
                  : null,
            ),
            IconButton.filledTonal(
              icon: const Icon(Icons.delete_outline, color: AppTheme.redStopColor),
              tooltip: 'Delete Selected Block',
              onPressed: _selectedBlockIndex != null &&
                      _selectedBlockIndex! < song.notationGrid.length
                  ? () => _deleteBlock(song, _selectedBlockIndex!)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditorToolbar(SongModel song) {
    return Container(
      color: Colors.black26,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          // Manage Patterns Button
          OutlinedButton.icon(
            onPressed: () => _showPatternsDialog(song),
            icon: const Icon(Icons.layers, size: 16, color: AppTheme.goldAccent),
            label: Text(
              'PATTERNS (${song.patterns.length})',
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppTheme.goldAccent),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppTheme.goldAccent),
            ),
          ),

          const SizedBox(width: 10),

          // Quick Section Adders: M1, S1, Pickup, Repeat %
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 14, color: Colors.white),
                    label: const Text('+ M1 (Mukhda)'),
                    onPressed: () => _addQuickBlock(song, sectionMarker: 'M1'),
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 14, color: Colors.white),
                    label: const Text('+ S1 (Antara)'),
                    onPressed: () => _addQuickBlock(song, sectionMarker: 'S1'),
                  ),
                  const SizedBox(width: 6),
                  ActionChip(
                    avatar: const Icon(Icons.percent, size: 14, color: AppTheme.goldAccent),
                    label: const Text('+ Repeat (%)'),
                    onPressed: () => _addQuickBlock(song, isRepeat: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addNewBlock(SongModel song) {
    BlockEditorModal.show(
      context,
      availablePatterns: song.patterns,
      onSave: (newBlock) {
        final currentGrid = List<GridBlockModel>.from(song.notationGrid);
        final blockWithIndex = newBlock.copyWith(blockIndex: currentGrid.length + 1);
        currentGrid.add(blockWithIndex);
        ref.read(songsNotifierProvider.notifier).updateNotationGrid(song.id, currentGrid);
      },
    );
  }

  void _addQuickBlock(SongModel song, {String? sectionMarker, bool isRepeat = false}) {
    final currentGrid = List<GridBlockModel>.from(song.notationGrid);
    final newBlock = GridBlockModel(
      id: const Uuid().v4(),
      blockIndex: currentGrid.length + 1,
      beatCount: isRepeat ? null : 8,
      sectionMarker: sectionMarker,
      isRepeatPrevious: isRepeat,
    );
    currentGrid.add(newBlock);
    ref.read(songsNotifierProvider.notifier).updateNotationGrid(song.id, currentGrid);
  }

  void _editBlockModal(SongModel song, int index, GridBlockModel block) {
    BlockEditorModal.show(
      context,
      block: block,
      availablePatterns: song.patterns,
      onSave: (updatedBlock) {
        final currentGrid = List<GridBlockModel>.from(song.notationGrid);
        currentGrid[index] = updatedBlock;
        ref.read(songsNotifierProvider.notifier).updateNotationGrid(song.id, currentGrid);
      },
      onDelete: () {
        _deleteBlock(song, index);
      },
    );
  }

  void _duplicateBlock(SongModel song, int index) {
    final currentGrid = List<GridBlockModel>.from(song.notationGrid);
    final target = currentGrid[index];
    final copy = target.copyWith(
      id: const Uuid().v4(),
      blockIndex: index + 2,
    );
    currentGrid.insert(index + 1, copy);

    // Re-index remaining blocks
    for (int i = 0; i < currentGrid.length; i++) {
      currentGrid[i] = currentGrid[i].copyWith(blockIndex: i + 1);
    }

    ref.read(songsNotifierProvider.notifier).updateNotationGrid(song.id, currentGrid);
  }

  void _deleteBlock(SongModel song, int index) {
    final currentGrid = List<GridBlockModel>.from(song.notationGrid);
    currentGrid.removeAt(index);

    for (int i = 0; i < currentGrid.length; i++) {
      currentGrid[i] = currentGrid[i].copyWith(blockIndex: i + 1);
    }

    ref.read(songsNotifierProvider.notifier).updateNotationGrid(song.id, currentGrid);
    setState(() {
      _selectedBlockIndex = null;
    });
  }

  void _showBlockQuickActions(SongModel song, int index, GridBlockModel block) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      builder: (ctx) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.edit, color: AppTheme.goldAccent),
            title: const Text('Edit Block Details'),
            onTap: () {
              Navigator.pop(ctx);
              _editBlockModal(song, index, block);
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy, color: AppTheme.tealAccent),
            title: const Text('Duplicate Block'),
            onTap: () {
              Navigator.pop(ctx);
              _duplicateBlock(song, index);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: AppTheme.redStopColor),
            title: const Text('Delete Block'),
            onTap: () {
              Navigator.pop(ctx);
              _deleteBlock(song, index);
            },
          ),
        ],
      ),
    );
  }

  void _showPatternsDialog(SongModel song) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final patterns = song.patterns;

          return AlertDialog(
            backgroundColor: AppTheme.cardColor,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Manage Song Patterns', style: GoogleFonts.outfit(color: AppTheme.goldAccent)),
                IconButton(
                  icon: const Icon(Icons.add, color: AppTheme.goldAccent),
                  onPressed: () {
                    _openPatternEditDialog(song, null, setDialogState);
                  },
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: patterns.isEmpty
                  ? const Text('No patterns defined yet. Click + to add one.')
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: patterns.length,
                      itemBuilder: (context, idx) {
                        final p = patterns[idx];
                        return ListTile(
                          title: Text(p.name, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            'Bol: "${p.bolText}"',
                            style: GoogleFonts.notoSansDevanagari(color: Colors.white70),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18, color: AppTheme.goldAccent),
                                onPressed: () {
                                  _openPatternEditDialog(song, p, setDialogState);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 18, color: AppTheme.redStopColor),
                                onPressed: () {
                                  final updatedPatterns =
                                      patterns.where((item) => item.id != p.id).toList();
                                  ref
                                      .read(songsNotifierProvider.notifier)
                                      .updatePatterns(song.id, updatedPatterns);
                                  setDialogState(() {});
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('CLOSE'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openPatternEditDialog(
      SongModel song, PatternModel? pattern, StateSetter parentSetState) {
    final nameController = TextEditingController(text: pattern?.name ?? 'Pattern ${song.patterns.length + 1}');
    final bolController = TextEditingController(text: pattern?.bolText ?? 'धा धी धाधा तीं | ता तीं धाधा धीं');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(pattern == null ? 'Add Pattern' : 'Edit Pattern',
            style: GoogleFonts.outfit(color: AppTheme.goldAccent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Pattern Name (e.g. Pattern 01 / Laggie)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: bolController,
              style: GoogleFonts.notoSansDevanagari(),
              decoration: const InputDecoration(
                labelText: 'Bol Phrase (Marathi / English)',
                hintText: 'धा धी धाधा तीं | ता तीं धाधा धीं',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              final newPattern = PatternModel(
                id: pattern?.id ?? const Uuid().v4(),
                name: nameController.text.trim(),
                bolText: bolController.text.trim(),
              );

              final currentPatterns = List<PatternModel>.from(song.patterns);
              if (pattern != null) {
                final idx = currentPatterns.indexWhere((p) => p.id == pattern.id);
                if (idx >= 0) currentPatterns[idx] = newPattern;
              } else {
                currentPatterns.add(newPattern);
              }

              ref.read(songsNotifierProvider.notifier).updatePatterns(song.id, currentPatterns);
              parentSetState(() {});
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.goldAccent),
            child: const Text('SAVE PATTERN', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/models/audio_track_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/audio_blob_helper.dart';
import '../../songs/providers/audio_library_provider.dart';

class AudioLibraryModal extends ConsumerStatefulWidget {
  const AudioLibraryModal({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const AudioLibraryModal(),
    );
  }

  @override
  ConsumerState<AudioLibraryModal> createState() => _AudioLibraryModalState();
}

class _AudioLibraryModalState extends ConsumerState<AudioLibraryModal> {
  AudioPlayer? _previewPlayer;
  String? _previewingTrackId;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _previewPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _previewPlayer?.dispose();
    super.dispose();
  }

  Future<void> _togglePreview(AudioTrackModel track) async {
    if (_previewPlayer == null) return;

    if (_previewingTrackId == track.id && _isPlaying) {
      await _previewPlayer!.pause();
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
      return;
    }

    try {
      if (_previewingTrackId != track.id) {
        _previewingTrackId = track.id;
        await _previewPlayer!.setUrl(track.audioUrl);
      }
      await _previewPlayer!.play();
      if (mounted) {
        setState(() {
          _isPlaying = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not play preview: $e')),
        );
      }
    }
  }

  void _showAddTrackDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _AddAudioTrackDialog(
        onTrackAdded: (track) async {
          await ref.read(audioLibraryNotifierProvider.notifier).addTrack(track);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final audioTracksAsync = ref.watch(audioLibraryNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: AppTheme.cardColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.audio_file, color: AppTheme.pinkAccent, size: 28),
              const SizedBox(width: 10),
              Text(
                'Local Audio Library',
                style: GoogleFonts.outfit(
                  color: AppTheme.pinkAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: _showAddTrackDialog,
            icon: const Icon(Icons.upload_file, size: 16, color: Colors.black),
            label: Text(
              'UPLOAD AUDIO',
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                color: Colors.black,
                fontSize: 12,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.pinkAccent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 580,
        height: 400,
        child: audioTracksAsync.when(
          data: (tracks) {
            if (tracks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.music_off, size: 54, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(
                      'No local audio tracks uploaded yet.',
                      style: GoogleFonts.outfit(color: Colors.grey, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Supported formats: .mp3, .wav, .aac, .m4a, .ogg, .flac',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              itemCount: tracks.length,
              separatorBuilder: (ctx, i) => const Divider(height: 1),
              itemBuilder: (ctx, index) {
                final track = tracks[index];
                final isCurrent = _previewingTrackId == track.id;
                final isPlayingCurrent = isCurrent && _isPlaying;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  leading: IconButton(
                    icon: Icon(
                      isPlayingCurrent ? Icons.pause_circle : Icons.play_circle,
                      color: AppTheme.pinkAccent,
                      size: 34,
                    ),
                    onPressed: () => _togglePreview(track),
                  ),
                  title: Text(
                    track.title,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Format: .${track.format.toUpperCase()} • Added ${track.dateAdded.day}/${track.dateAdded.month}/${track.dateAdded.year}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.pinkAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '.${track.format.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.pinkAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppTheme.redStopColor, size: 22),
                        tooltip: 'Remove Track',
                        onPressed: () {
                          ref
                              .read(audioLibraryNotifierProvider.notifier)
                              .deleteTrack(track.id);
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error loading audio library: $err')),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('CLOSE', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

class _AddAudioTrackDialog extends StatefulWidget {
  final Future<void> Function(AudioTrackModel track) onTrackAdded;

  const _AddAudioTrackDialog({required this.onTrackAdded});

  @override
  State<_AddAudioTrackDialog> createState() => _AddAudioTrackDialogState();
}

class _AddAudioTrackDialogState extends State<_AddAudioTrackDialog> {
  final _titleController = TextEditingController();
  PlatformFile? _selectedFile;
  String? _generatedAudioUrl;
  bool _isProcessing = false;

  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'aac', 'm4a', 'ogg', 'flac'],
        withData: kIsWeb,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.single;
        final extension = file.extension?.toLowerCase() ?? 'mp3';
        final fileNameWithoutExt = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');

        String audioUrl = '';
        if (kIsWeb) {
          if (file.bytes != null) {
            final mimeType = _getMimeType(extension);
            audioUrl = AudioBlobHelper.createBlobUrl(file.bytes!, mimeType);
          }
        } else {
          audioUrl = file.path ?? '';
        }

        setState(() {
          _selectedFile = file;
          _generatedAudioUrl = audioUrl;
          _titleController.text = fileNameWithoutExt;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error selecting audio file: $e')),
        );
      }
    }
  }

  String _getMimeType(String ext) {
    switch (ext) {
      case 'mp3':
        return 'audio/mpeg';
      case 'wav':
        return 'audio/wav';
      case 'aac':
        return 'audio/aac';
      case 'm4a':
        return 'audio/mp4';
      case 'ogg':
        return 'audio/ogg';
      case 'flac':
        return 'audio/flac';
      default:
        return 'audio/mpeg';
    }
  }

  String _formatFileSize(int sizeBytes) {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: AppTheme.cardColor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Upload / Add Audio Track',
        style: GoogleFonts.outfit(
          color: AppTheme.pinkAccent,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select a local audio file from your device (.mp3, .wav, .aac, .m4a, .ogg, .flac)',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              const SizedBox(height: 16),

              // BROWSE DEVICE FILES / DROP ZONE BUTTON
              InkWell(
                onTap: _pickAudioFile,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: _selectedFile != null
                        ? AppTheme.pinkAccent.withValues(alpha: 0.08)
                        : (isDark ? Colors.black26 : Colors.grey.shade100),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedFile != null
                          ? AppTheme.pinkAccent
                          : AppTheme.pinkAccent.withValues(alpha: 0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        _selectedFile != null ? Icons.audio_file : Icons.cloud_upload_outlined,
                        size: 38,
                        color: AppTheme.pinkAccent,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _selectedFile != null
                            ? _selectedFile!.name
                            : 'Browse Device Files',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedFile != null
                            ? '${_formatFileSize(_selectedFile!.size)} • Click to change file'
                            : 'Click to choose .mp3, .wav, .aac, .m4a, .ogg, .flac',
                        style: TextStyle(
                          fontSize: 11,
                          color: _selectedFile != null
                              ? AppTheme.pinkAccent
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // AUTO-FILLED TRACK TITLE FIELD
              TextFormField(
                controller: _titleController,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                decoration: InputDecoration(
                  labelText: 'Track Title',
                  hintText: 'e.g., Lavani Dholak Beat 01',
                  prefixIcon: const Icon(Icons.music_note, color: AppTheme.pinkAccent, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _isProcessing || _selectedFile == null
              ? null
              : () async {
                  final title = _titleController.text.trim();
                  if (title.isEmpty || _generatedAudioUrl == null) return;

                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);

                  setState(() {
                    _isProcessing = true;
                  });

                  try {
                    final ext = _selectedFile!.extension?.toLowerCase() ?? 'mp3';
                    final track = AudioTrackModel(
                      id: const Uuid().v4(),
                      title: title,
                      audioUrl: _generatedAudioUrl!,
                      format: ext,
                      dateAdded: DateTime.now(),
                    );

                    await widget.onTrackAdded(track);

                    if (mounted) {
                      nav.pop();
                    }
                  } catch (e) {
                    messenger.showSnackBar(
                      SnackBar(content: Text('Failed to add track: $e')),
                    );
                  } finally {
                    if (mounted) {
                      setState(() {
                        _isProcessing = false;
                      });
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.pinkAccent,
            disabledBackgroundColor: Colors.grey.withValues(alpha: 0.3),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: _isProcessing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                )
              : Text(
                  'ADD TO LIBRARY',
                  style: GoogleFonts.outfit(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ],
    );
  }
}

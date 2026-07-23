import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/song_model.dart';
import '../../../core/models/instrument_model.dart';
import '../../../core/theme/app_theme.dart';

class AddEditSongDialog extends StatefulWidget {
  final SongModel? song;
  final List<InstrumentModel> instruments;
  final String? initialInstrumentId;
  final Function(SongModel song) onSave;

  const AddEditSongDialog({
    super.key,
    this.song,
    required this.instruments,
    this.initialInstrumentId,
    required this.onSave,
  });

  static void show(
    BuildContext context, {
    SongModel? song,
    required List<InstrumentModel> instruments,
    String? initialInstrumentId,
    required Function(SongModel song) onSave,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AddEditSongDialog(
        song: song,
        instruments: instruments,
        initialInstrumentId: initialInstrumentId,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddEditSongDialog> createState() => _AddEditSongDialogState();
}

class _AddEditSongDialogState extends State<AddEditSongDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _tempoController;
  late TextEditingController _scaleController;
  late TextEditingController _notesController;
  late TextEditingController _audioUrlController;
  late String _selectedInstrumentId;

  @override
  void initState() {
    super.initState();
    final song = widget.song;
    _titleController = TextEditingController(text: song?.title ?? '');
    _tempoController = TextEditingController(text: song?.tempoBpm.toString() ?? '120');
    _scaleController = TextEditingController(text: song?.scale ?? 'D');
    _notesController = TextEditingController(text: song?.notes ?? '');
    _audioUrlController = TextEditingController(text: song?.audioTrackUrl ?? '');

    if (song != null) {
      _selectedInstrumentId = song.instrumentId;
    } else if (widget.initialInstrumentId != null) {
      _selectedInstrumentId = widget.initialInstrumentId!;
    } else if (widget.instruments.isNotEmpty) {
      _selectedInstrumentId = widget.instruments.first.id;
    } else {
      _selectedInstrumentId = 'dholak';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tempoController.dispose();
    _scaleController.dispose();
    _notesController.dispose();
    _audioUrlController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final song = SongModel(
      id: widget.song?.id ?? 'song_${const Uuid().v4()}',
      title: _titleController.text.trim(),
      instrumentId: _selectedInstrumentId,
      tempoBpm: int.tryParse(_tempoController.text.trim()) ?? 120,
      scale: _scaleController.text.trim().toUpperCase(),
      audioTrackUrl:
          _audioUrlController.text.trim().isEmpty ? null : _audioUrlController.text.trim(),
      patterns: widget.song?.patterns ?? [],
      notationGrid: widget.song?.notationGrid ?? [],
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    widget.onSave(song);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.song != null;

    return AlertDialog(
      backgroundColor: AppTheme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        isEditing ? 'Edit Song Metadata' : 'Create New Rhythm Sheet',
        style: GoogleFonts.outfit(color: AppTheme.goldAccent, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title (Devanagari support)
              TextFormField(
                controller: _titleController,
                style: GoogleFonts.notoSansDevanagari(fontSize: 16, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  labelText: 'Song Title (मराठी / Devanagari)',
                  hintText: 'e.g., राजसा जवळी जरा बसा',
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? 'Please enter song title' : null,
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: widget.instruments.any((i) => i.id == _selectedInstrumentId)
                    ? _selectedInstrumentId
                    : (widget.instruments.isNotEmpty ? widget.instruments.first.id : null),
                dropdownColor: AppTheme.cardColor,
                decoration: InputDecoration(
                  labelText: 'Instrument',
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: widget.instruments.map((inst) {
                  return DropdownMenuItem(
                    value: inst.id,
                    child: Text(inst.name),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedInstrumentId = val;
                    });
                  }
                },
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  // Scale Input
                  Expanded(
                    child: TextFormField(
                      controller: _scaleController,
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: 'Scale (Pitch)',
                        hintText: 'e.g. D, C#, Fm',
                        filled: true,
                        fillColor: Colors.black26,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Tempo BPM
                  Expanded(
                    child: TextFormField(
                      controller: _tempoController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: 'Tempo (BPM)',
                        hintText: '120',
                        filled: true,
                        fillColor: Colors.black26,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (val) =>
                          int.tryParse(val ?? '') == null ? 'Invalid BPM' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Notes / Comments
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                style: GoogleFonts.notoSansDevanagari(fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Notes / Performance Instructions',
                  hintText: 'e.g., लावणी ठेका, फास्ट उत्तारासह',
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),

              const SizedBox(height: 12),

              // Audio Track URL
              TextFormField(
                controller: _audioUrlController,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  labelText: 'Audio Backing Track URL (Optional)',
                  hintText: 'https://...',
                  filled: true,
                  fillColor: Colors.black26,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.goldAccent,
            foregroundColor: Colors.black,
          ),
          child: Text(isEditing ? 'SAVE CHANGES' : 'CREATE SONG'),
        ),
      ],
    );
  }
}

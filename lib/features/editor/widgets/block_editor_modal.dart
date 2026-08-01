import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/grid_block_model.dart';
import '../../../core/models/pattern_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../songs/providers/global_patterns_provider.dart';

class BlockEditorModal extends ConsumerStatefulWidget {
  final GridBlockModel? initialBlock;
  final List<PatternModel> availablePatterns;
  final Function(GridBlockModel updatedBlock) onSave;
  final VoidCallback? onDelete;

  const BlockEditorModal({
    super.key,
    this.initialBlock,
    required this.availablePatterns,
    required this.onSave,
    this.onDelete,
  });

  static void show(
    BuildContext context, {
    GridBlockModel? block,
    required List<PatternModel> availablePatterns,
    required Function(GridBlockModel block) onSave,
    VoidCallback? onDelete,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: BlockEditorModal(
          initialBlock: block,
          availablePatterns: availablePatterns,
          onSave: onSave,
          onDelete: onDelete,
        ),
      ),
    );
  }

  @override
  ConsumerState<BlockEditorModal> createState() => _BlockEditorModalState();
}

class _BlockEditorModalState extends ConsumerState<BlockEditorModal> {
  late TextEditingController _beatCountController;
  late TextEditingController _pickupTextController;
  late TextEditingController _customTextController;

  String? _selectedPatternId;
  bool _isRepeatPrevious = false;
  bool _isPickup = false;
  bool _isStop = false;
  String? _selectedSectionMarker;

  final List<String> _sectionMarkers = [
    'None',
    'M1',
    'M2',
    'M3',
    'S1',
    'S2',
    'S3',
    'Intro',
    'Pick Up',
    'Utaran',
    'Tihai',
    'Break',
    'Fade Out',
    'End',
  ];

  @override
  void initState() {
    super.initState();
    final block = widget.initialBlock;
    _beatCountController = TextEditingController(
      text: block?.beatCount?.toString() ?? '8',
    );
    _pickupTextController = TextEditingController(
      text: block?.pickupText ?? '',
    );
    _customTextController = TextEditingController(
      text: block?.customText ?? '',
    );

    _selectedPatternId = block?.patternId;
    _isRepeatPrevious = block?.isRepeatPrevious ?? false;
    _isPickup = block?.isPickup ?? false;
    _isStop = block?.isStop ?? false;
    _selectedSectionMarker = block?.sectionMarker ?? 'None';
    if (!_sectionMarkers.contains(_selectedSectionMarker)) {
      _sectionMarkers.add(_selectedSectionMarker!);
    }
  }

  @override
  void dispose() {
    _beatCountController.dispose();
    _pickupTextController.dispose();
    _customTextController.dispose();
    super.dispose();
  }

  void _renamePatternDialog(BuildContext context, WidgetRef ref, PatternModel pattern) {
    final nameCtrl = TextEditingController(text: pattern.name);
    final descCtrl = TextEditingController(text: pattern.description ?? '');
    final bolCtrl = TextEditingController(text: pattern.bolText);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor(context),
        title: Text('Rename Pattern & Description', style: GoogleFonts.outfit(color: AppTheme.pinkAccent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Pattern Name (e.g. Pattern 01 dholki tabla)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: descCtrl,
              style: GoogleFonts.notoSansDevanagari(),
              decoration: const InputDecoration(labelText: 'Beat Description / Note (e.g. धोलकी ठेका)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: bolCtrl,
              style: GoogleFonts.notoSansDevanagari(),
              decoration: const InputDecoration(labelText: 'Bol Phrase'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () {
              final updatedP = pattern.copyWith(
                name: nameCtrl.text.trim(),
                description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                bolText: bolCtrl.text.trim(),
              );
              ref.read(globalPatternsNotifierProvider.notifier).savePattern(updatedP);
              Navigator.pop(ctx);
              setState(() {});
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.pinkAccent),
            child: const Text('SAVE', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _submit() {
    final beatCountInt = int.tryParse(_beatCountController.text.trim());
    final marker = _selectedSectionMarker == 'None' ? null : _selectedSectionMarker;

    final block = GridBlockModel(
      id: widget.initialBlock?.id ?? const Uuid().v4(),
      blockIndex: widget.initialBlock?.blockIndex ?? 0,
      beatCount: beatCountInt ?? 8,
      patternId: _selectedPatternId,
      isRepeatPrevious: _isRepeatPrevious,
      isPickup: _isPickup,
      pickupText: _pickupTextController.text.trim().isEmpty ? null : _pickupTextController.text.trim(),
      customText: _customTextController.text.trim().isEmpty ? null : _customTextController.text.trim(),
      sectionMarker: marker,
      isStop: _isStop,
    );

    widget.onSave(block);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialBlock != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEditing ? 'Edit Notation Block' : 'Add Notation Block',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.pinkAccent,
                ),
              ),
              if (widget.onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.redStopColor),
                  onPressed: () {
                    widget.onDelete!();
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 12),

          // 1. Repeat Bar % Checkbox
          Container(
            decoration: BoxDecoration(
              color: _isRepeatPrevious ? AppTheme.pinkAccent.withValues(alpha: 0.12) : Colors.black12,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isRepeatPrevious ? AppTheme.pinkAccent : AppTheme.cardBorderColor(context),
              ),
            ),
            child: CheckboxListTile(
              activeColor: AppTheme.pinkAccent,
              checkColor: Colors.black,
              title: Text(
                'Repeat Previous Bar (%)',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Renders shorthand % symbol repeating preceding pattern'),
              value: _isRepeatPrevious,
              onChanged: (val) {
                setState(() {
                  _isRepeatPrevious = val ?? false;
                });
              },
            ),
          ),

          const SizedBox(height: 16),

          if (!_isRepeatPrevious) ...[
            // 2. Beat Count Input
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _beatCountController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: 'Beat Count (e.g. 8, 13, 16, 58)',
                      labelStyle: const TextStyle(color: AppTheme.pinkAccent),
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: AppTheme.pinkAccent, width: 2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Quick beat buttons
                Wrap(
                  spacing: 6,
                  children: [8, 13, 16, 58].map((b) {
                    return ActionChip(
                      label: Text('$b'),
                      backgroundColor: _beatCountController.text == '$b'
                          ? AppTheme.pinkAccent
                          : AppTheme.cardColor(context),
                      labelStyle: TextStyle(
                        color: _beatCountController.text == '$b' ? Colors.black : Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      onPressed: () {
                        setState(() {
                          _beatCountController.text = '$b';
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 3. Pattern Selector Dropdown (Global + Song Patterns)
            Consumer(
              builder: (context, ref, _) {
                final globalPatternsAsync = ref.watch(globalPatternsNotifierProvider);
                final globalPatterns = globalPatternsAsync.value ?? [];

                final patternMap = <String, PatternModel>{};
                for (final p in globalPatterns) {
                  patternMap[p.id] = p;
                }
                for (final p in widget.availablePatterns) {
                  patternMap[p.id] = p;
                }
                final allPatterns = patternMap.values.toList();

                return Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _selectedPatternId,
                        dropdownColor: AppTheme.cardColor(context),
                        decoration: InputDecoration(
                          labelText: 'Select Associated Pattern',
                          filled: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('No Specific Pattern (Custom)'),
                          ),
                          ...allPatterns.map((p) {
                            final descTag = (p.description != null && p.description!.isNotEmpty)
                                ? ' (${p.description})'
                                : '';
                            return DropdownMenuItem<String?>(
                              value: p.id,
                              child: Text('${p.name}$descTag - "${p.bolText}"',
                                  overflow: TextOverflow.ellipsis),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedPatternId = val;
                          });
                        },
                      ),
                    ),
                    if (_selectedPatternId != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit, color: AppTheme.pinkAccent),
                        tooltip: 'Rename Pattern / Edit Description',
                        onPressed: () {
                          final selectedP = patternMap[_selectedPatternId];
                          if (selectedP != null) {
                            _renamePatternDialog(context, ref, selectedP);
                          }
                        },
                      ),
                    ],
                  ],
                );
              },
            ),

            const SizedBox(height: 16),
          ],

          // 4. Section Marker Picker
          Text(
            'Section Marker Badge (M1, M2, S1, S2, Utaran...)',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _sectionMarkers.map((marker) {
              final isSelected = _selectedSectionMarker == marker;
              return ChoiceChip(
                label: Text(marker),
                selected: isSelected,
                selectedColor: AppTheme.pinkAccent,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                onSelected: (selected) {
                  setState(() {
                    _selectedSectionMarker = selected ? marker : 'None';
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          // 5. Pickup Option & Custom Phrase Input
          SwitchListTile(
            title: const Text('Is Pick Up Bar?'),
            subtitle: const Text('Top slot pickup phrase tag'),
            activeTrackColor: AppTheme.amberAccent,
            value: _isPickup,
            onChanged: (val) {
              setState(() {
                _isPickup = val;
              });
            },
          ),
          if (_isPickup) ...[
            TextFormField(
              controller: _pickupTextController,
              style: GoogleFonts.notoSansDevanagari(),
              decoration: InputDecoration(
                labelText: 'Pickup Phrase (Marathi / English)',
                hintText: 'e.g., ताता ताता ताता धाता तात s',
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 6. Free-text Custom Bol / Notes Input
          TextFormField(
            controller: _customTextController,
            style: GoogleFonts.notoSansDevanagari(),
            decoration: InputDecoration(
              labelText: 'Custom Bol / Performance Note',
              hintText: 'e.g., ताकीट डता sधा तीट / शेवटी ०६ बार नंतर थांबणे',
              filled: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),

          const SizedBox(height: 12),

          // 7. Is Stop Switch
          SwitchListTile(
            title: const Text('Mark as STOP / Sam Bar'),
            subtitle: const Text('Displays red STOP indicator'),
            activeTrackColor: AppTheme.redStopColor,
            value: _isStop,
            onChanged: (val) {
              setState(() {
                _isStop = val;
              });
            },
          ),

          const SizedBox(height: 20),

          // Save Button
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check, color: Colors.black),
            label: Text(
              isEditing ? 'UPDATE BLOCK' : 'ADD TO SHEET',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.pinkAccent,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

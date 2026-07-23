import 'package:flutter/material.dart';
import '../../../core/models/grid_block_model.dart';
import '../../../core/models/pattern_model.dart';
import 'notation_grid_block.dart';

class NotationGridView extends StatelessWidget {
  final List<GridBlockModel> notationGrid;
  final List<PatternModel> patterns;
  final int activeBlockIndex;
  final int? selectedBlockIndex;
  final Function(int index, GridBlockModel block)? onBlockTap;
  final Function(int index, GridBlockModel block)? onBlockLongPress;
  final bool isHorizontalScroll;

  const NotationGridView({
    super.key,
    required this.notationGrid,
    required this.patterns,
    this.activeBlockIndex = -1,
    this.selectedBlockIndex,
    this.onBlockTap,
    this.onBlockLongPress,
    this.isHorizontalScroll = false,
  });

  PatternModel? _findPattern(String? patternId) {
    if (patternId == null) return null;
    try {
      return patterns.firstWhere((p) => p.id == patternId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (notationGrid.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'No rhythm blocks added yet.\nTap "+" to add a measure block.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 16),
          ),
        ),
      );
    }

    if (isHorizontalScroll) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: List.generate(notationGrid.length, (index) {
            final block = notationGrid[index];
            final pattern = _findPattern(block.patternId);
            return NotationGridBlock(
              block: block,
              pattern: pattern,
              isActive: index == activeBlockIndex,
              isSelected: index == selectedBlockIndex,
              onTap: () => onBlockTap?.call(index, block),
              onLongPress: () => onBlockLongPress?.call(index, block),
            );
          }),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(12),
      child: Wrap(
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: 4,
        runSpacing: 4,
        children: List.generate(notationGrid.length, (index) {
          final block = notationGrid[index];
          final pattern = _findPattern(block.patternId);
          return NotationGridBlock(
            block: block,
            pattern: pattern,
            isActive: index == activeBlockIndex,
            isSelected: index == selectedBlockIndex,
            onTap: () => onBlockTap?.call(index, block),
            onLongPress: () => onBlockLongPress?.call(index, block),
          );
        }),
      ),
    );
  }
}

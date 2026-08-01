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
  final int blocksPerLine;

  const NotationGridView({
    super.key,
    required this.notationGrid,
    required this.patterns,
    this.activeBlockIndex = -1,
    this.selectedBlockIndex,
    this.onBlockTap,
    this.onBlockLongPress,
    this.isHorizontalScroll = false,
    this.blocksPerLine = 8,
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = 16.0;
        final spacing = 6.0;
        final availableWidth = constraints.maxWidth - (padding * 2);
        final calculatedWidth =
            (availableWidth - (spacing * (blocksPerLine - 1))) / blocksPerLine;
        final blockWidth = calculatedWidth < 90 ? 110.0 : calculatedWidth;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(padding),
          child: Wrap(
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.start,
            spacing: spacing,
            runSpacing: 10,
            children: List.generate(notationGrid.length, (index) {
              final block = notationGrid[index];
              final pattern = _findPattern(block.patternId);
              return SizedBox(
                width: blockWidth,
                child: NotationGridBlock(
                  block: block,
                  pattern: pattern,
                  isActive: index == activeBlockIndex,
                  isSelected: index == selectedBlockIndex,
                  onTap: () => onBlockTap?.call(index, block),
                  onLongPress: () => onBlockLongPress?.call(index, block),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

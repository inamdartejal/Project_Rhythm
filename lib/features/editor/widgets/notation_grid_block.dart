import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/grid_block_model.dart';
import '../../../core/models/pattern_model.dart';
import '../../../core/theme/app_theme.dart';

class NotationGridBlock extends StatelessWidget {
  final GridBlockModel block;
  final PatternModel? pattern;
  final bool isActive;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const NotationGridBlock({
    super.key,
    required this.block,
    this.pattern,
    this.isActive = false,
    this.isSelected = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    // Section Marker badge styling
    Color badgeColor = AppTheme.goldAccent;
    if (block.sectionMarker != null) {
      final marker = block.sectionMarker!.toUpperCase();
      if (marker.startsWith('M')) {
        badgeColor = const Color(0xFF3B82F6); // Blue for Mukhda
      } else if (marker.startsWith('S')) {
        badgeColor = const Color(0xFF10B981); // Green for Antara (Stanza)
      } else if (marker.contains('PICK') || block.isPickup) {
        badgeColor = const Color(0xFFF59E0B); // Amber for Pickup
      } else if (marker.contains('FADE') || marker.contains('STOP') || block.isStop) {
        badgeColor = const Color(0xFFEF4444); // Red for Stop/Fade
      } else {
        badgeColor = const Color(0xFF8B5CF6); // Purple for Utaran/Others
      }
    }

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minWidth: 120, maxWidth: 190, minHeight: 140),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.goldAccent.withValues(alpha: 0.18)
              : isSelected
                  ? AppTheme.amberAccent.withValues(alpha: 0.22)
                  : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? AppTheme.goldAccent
                : isSelected
                    ? AppTheme.amberAccent
                    : AppTheme.cardBorderColor,
            width: isActive ? 2.5 : (isSelected ? 2 : 1),
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppTheme.goldAccent.withValues(alpha: 0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Left Double Measure Bar ||
            _buildDoubleBar(isLeft: true),

            // Content Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // TOP SLOT: Pickup phrase / Section marker / Custom text
                    _buildTopSlot(badgeColor),

                    const SizedBox(height: 4),

                    // CENTER SLOT: Large Beat Count or Repeat % Symbol
                    _buildCenterSlot(),

                    const SizedBox(height: 4),

                    // BOTTOM SLOT: Pattern Tag / Shorthand Repeat / Notes
                    _buildBottomSlot(),
                  ],
                ),
              ),
            ),

            // Right Double Measure Bar ||
            _buildDoubleBar(isLeft: false),
          ],
        ),
      ),
    );
  }

  Widget _buildDoubleBar({required bool isLeft}) {
    return Container(
      width: 8,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(width: 2, color: isActive ? AppTheme.goldAccent : Colors.white70),
          Container(width: 2, color: isActive ? AppTheme.goldAccent : Colors.white70),
        ],
      ),
    );
  }

  Widget _buildTopSlot(Color badgeColor) {
    if (block.sectionMarker != null && block.sectionMarker!.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: badgeColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: badgeColor, width: 1),
        ),
        child: Text(
          block.sectionMarker!,
          style: TextStyle(
            color: badgeColor,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    if (block.isPickup && block.pickupText != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          block.pickupText!,
          style: GoogleFonts.notoSansDevanagari(
            color: const Color(0xFFF59E0B),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    if (block.customText != null && block.customText!.isNotEmpty) {
      return Text(
        block.customText!,
        style: GoogleFonts.notoSansDevanagari(
          color: AppTheme.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return const SizedBox(height: 14);
  }

  Widget _buildCenterSlot() {
    if (block.isRepeatPrevious) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '%',
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppTheme.goldAccent,
              height: 1.0,
            ),
          ),
          Text(
            'Repeat Bar',
            style: TextStyle(
              fontSize: 9,
              color: AppTheme.textSecondary.withValues(alpha: 0.8),
            ),
          ),
        ],
      );
    }

    final beatStr = block.beatCount != null
        ? block.beatCount.toString().padLeft(2, '0')
        : '--';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          beatStr,
          style: GoogleFonts.outfit(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: isActive ? AppTheme.goldAccent : Colors.white,
            letterSpacing: 1.0,
            height: 1.0,
          ),
        ),
        Text(
          'BEATS',
          style: TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: isActive ? AppTheme.goldAccent : AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSlot() {
    if (block.isStop) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppTheme.redStopColor.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppTheme.redStopColor),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stop_circle, size: 12, color: AppTheme.redStopColor),
            SizedBox(width: 4),
            Text(
              'STOP',
              style: TextStyle(
                color: AppTheme.redStopColor,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ],
        ),
      );
    }

    if (pattern != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          pattern!.name,
          style: GoogleFonts.notoSansDevanagari(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (block.customText != null && block.customText!.isNotEmpty) {
      return Text(
        block.customText!,
        style: GoogleFonts.notoSansDevanagari(
          color: AppTheme.amberAccent,
          fontSize: 10,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return const SizedBox(height: 14);
  }
}

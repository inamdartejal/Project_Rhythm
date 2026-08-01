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
    Color badgeColor = AppTheme.pinkAccent;
    if (block.sectionMarker != null) {
      final marker = block.sectionMarker!.toUpperCase();
      if (marker.startsWith('M')) {
        badgeColor = const Color(0xFF3B82F6); // Blue for Mukhda
      } else if (marker.startsWith('S')) {
        badgeColor = const Color(0xFF10B981); // Green for Antara (Stanza)
      } else if (marker.contains('PICK') || block.isPickup) {
        badgeColor = const Color(0xFFFF7043); // Orange for Pickup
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
              ? AppTheme.pinkAccent.withValues(alpha: 0.22)
              : isSelected
                  ? AppTheme.orangeAccent.withValues(alpha: 0.22)
                  : AppTheme.cardColor(context),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? AppTheme.pinkAccent
                : isSelected
                    ? AppTheme.orangeAccent
                    : AppTheme.cardBorderColor(context),
            width: isActive ? 2.5 : (isSelected ? 2 : 1),
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppTheme.pinkAccent.withValues(alpha: 0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Left Double Measure Bar ||
            _buildDoubleBar(context, isLeft: true),

            // Content Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // TOP SLOT: Pickup phrase / Section marker / Custom text
                    _buildTopSlot(context, badgeColor),

                    const SizedBox(height: 4),

                    // CENTER SLOT: Large Beat Count or Repeat % Symbol
                    _buildCenterSlot(context),

                    const SizedBox(height: 4),

                    // BOTTOM SLOT: Pattern Tag / Shorthand Repeat / Notes
                    _buildBottomSlot(context),
                  ],
                ),
              ),
            ),

            // Right Double Measure Bar ||
            _buildDoubleBar(context, isLeft: false),
          ],
        ),
      ),
    );
  }

  Widget _buildDoubleBar(BuildContext context, {required bool isLeft}) {
    final barColor = isActive
        ? AppTheme.pinkAccent
        : (Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black87);

    return Container(
      width: 8,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(width: 2, color: barColor),
          Container(width: 2, color: barColor),
        ],
      ),
    );
  }

  Widget _buildTopSlot(BuildContext context, Color badgeColor) {
    if (block.sectionMarker != null && block.sectionMarker!.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: badgeColor,
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: badgeColor.withValues(alpha: 0.4),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          block.sectionMarker!,
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 0.5,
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
          color: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.textSecondaryDark
              : AppTheme.textSecondaryLight,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return const SizedBox(height: 20);
  }

  Widget _buildCenterSlot(BuildContext context) {
    if (block.isRepeatPrevious) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '%',
            style: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: AppTheme.pinkAccent,
              height: 1.0,
            ),
          ),
          Text(
            'Repeat Bar',
            style: TextStyle(
              fontSize: 9,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
            ),
          ),
        ],
      );
    }

    final beatStr = block.beatCount != null
        ? block.beatCount.toString().padLeft(2, '0')
        : '--';

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          beatStr,
          style: GoogleFonts.outfit(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: isActive
                ? AppTheme.pinkAccent
                : (isDark ? Colors.white : Colors.black87),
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
            color: isActive ? AppTheme.pinkAccent : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSlot(BuildContext context) {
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
      final desc = pattern!.description;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white10
              : Colors.black12,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              pattern!.name,
              style: GoogleFonts.notoSansDevanagari(
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            if (desc != null && desc.isNotEmpty)
              Text(
                desc,
                style: GoogleFonts.notoSansDevanagari(
                  fontSize: 8.5,
                  color: Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      );
    }

    if (block.customText != null && block.customText!.isNotEmpty) {
      return Text(
        block.customText!,
        style: GoogleFonts.notoSansDevanagari(
          color: AppTheme.orangeAccent,
          fontSize: 10,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return const SizedBox(height: 14);
  }
}

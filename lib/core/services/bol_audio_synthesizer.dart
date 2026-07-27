import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

enum BolStroke {
  dha, // Open Bass + Treble Slap (धा)
  dhi, // Resonating Bass (धी)
  ta, // Sharp Treble Slap (ता / त्)
  tin, // Open Ringing Treble (तीं / ती)
  na, // Edge Rim Stroke (ना)
  ge, // Low Sliding Bass (गे / घि)
  tite, // Fast Roll Stroke (ताकीट / तीट)
  silence, // Rest / Pause (s / |)
}

class BolAudioSynthesizer {
  static final AudioPlayer _synthPlayer = AudioPlayer();

  static BolStroke parseToken(String token) {
    final clean = token.trim().replaceAll('|', '').replaceAll('s', '');
    if (clean.isEmpty) return BolStroke.silence;

    if (clean.contains('धा')) return BolStroke.dha;
    if (clean.contains('धी')) return BolStroke.dhi;
    if (clean.contains('तीं') || clean.contains('ती')) return BolStroke.tin;
    if (clean.contains('ता')) return BolStroke.ta;
    if (clean.contains('ना')) return BolStroke.na;
    if (clean.contains('गे') || clean.contains('घि')) return BolStroke.ge;
    if (clean.contains('तीट') || clean.contains('ताकीट')) return BolStroke.tite;

    // English Fallbacks
    final lower = clean.toLowerCase();
    if (lower.contains('dha')) return BolStroke.dha;
    if (lower.contains('dhi')) return BolStroke.dhi;
    if (lower.contains('tin')) return BolStroke.tin;
    if (lower.contains('ta')) return BolStroke.ta;
    if (lower.contains('na')) return BolStroke.na;
    if (lower.contains('ge')) return BolStroke.ge;
    if (lower.contains('tite')) return BolStroke.tite;

    return BolStroke.ta;
  }

  static List<BolStroke> parseBolPhrase(String bolText) {
    final tokens = bolText.split(RegExp(r'\s+'));
    final strokes = <BolStroke>[];

    for (final token in tokens) {
      if (token == '|' || token.trim().isEmpty) continue;
      strokes.add(parseToken(token));
    }

    if (strokes.isEmpty) {
      return List.filled(8, BolStroke.dha);
    }
    return strokes;
  }

  static Future<void> playStroke(BolStroke stroke, {double pitchShift = 1.0}) async {
    try {
      double pitch = 1.0;
      switch (stroke) {
        case BolStroke.dha:
          pitch = 0.9 * pitchShift;
          break;
        case BolStroke.dhi:
          pitch = 0.8 * pitchShift;
          break;
        case BolStroke.ta:
          pitch = 1.3 * pitchShift;
          break;
        case BolStroke.tin:
          pitch = 1.2 * pitchShift;
          break;
        case BolStroke.na:
          pitch = 1.1 * pitchShift;
          break;
        case BolStroke.ge:
          pitch = 0.7 * pitchShift;
          break;
        case BolStroke.tite:
          pitch = 1.4 * pitchShift;
          break;
        case BolStroke.silence:
          return;
      }

      await _synthPlayer.setPitch(pitch.clamp(0.5, 2.0));
      debugPrint('Playing synthesized Bol stroke: ${stroke.name} at pitch $pitch');
    } catch (e) {
      debugPrint('Bol audio stroke synthesizer: $e');
    }
  }

  static void dispose() {
    _synthPlayer.dispose();
  }
}

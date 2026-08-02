import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/song_model.dart';
import '../models/instrument_model.dart';
import '../models/pattern_model.dart';

class PdfExportService {
  static Future<void> exportSongPdf({
    required SongModel song,
    InstrumentModel? instrument,
  }) async {
    try {
      final pdf = pw.Document();

      // Load Devanagari / Unicode Fonts with try-catch safety
      pw.Font fontData = pw.Font.helvetica();
      pw.Font fontBoldData = pw.Font.helveticaBold();

      try {
        fontData = await PdfGoogleFonts.notoSansDevanagariRegular();
        fontBoldData = await PdfGoogleFonts.notoSansDevanagariBold();
      } catch (e) {
        debugPrint('PdfGoogleFonts fallback: $e');
      }

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          build: (pw.Context context) {
            return [
              // HEADER BLOCK (Shrunk & Compact)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.amber, width: 1.5),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                  color: PdfColors.grey900,
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          song.title,
                          style: pw.TextStyle(
                            font: fontBoldData,
                            fontSize: 16,
                            color: PdfColors.amber,
                          ),
                        ),
                        if (song.notes != null && song.notes!.isNotEmpty) ...[
                          pw.SizedBox(height: 2),
                          pw.Text(
                            song.notes!,
                            style: pw.TextStyle(
                              font: fontData,
                              fontSize: 9.5,
                              color: PdfColors.grey300,
                            ),
                          ),
                        ],
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'INSTRUMENT: ${instrument?.name.toUpperCase() ?? "PERCUSSION"}',
                          style: pw.TextStyle(
                            font: fontBoldData,
                            fontSize: 10,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'SCALE: ${song.scale}  |  TEMPO: ${song.tempoBpm} BPM',
                          style: pw.TextStyle(
                            font: fontBoldData,
                            fontSize: 10.5,
                            color: PdfColors.amberAccent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 6),

              // PATTERN REFERENCE TABLE (Compressed Padding & Space)
              if (song.patterns.isNotEmpty) ...[
                pw.Text(
                  'PATTERN REFERENCE TABLE (बोल संकलन)',
                  style: pw.TextStyle(
                    font: fontBoldData,
                    fontSize: 10,
                    color: PdfColors.amber,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey700),
                  children: song.patterns.map((p) {
                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: pw.Text(
                            p.name,
                            style: pw.TextStyle(
                              font: fontBoldData,
                              fontSize: 8.5,
                              color: PdfColors.amberAccent,
                            ),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: pw.Text(
                            'Bol: "${p.bolText}"',
                            style: pw.TextStyle(
                              font: fontData,
                              fontSize: 9,
                              color: PdfColors.black,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                pw.SizedBox(height: 6),
              ],

              // NOTATION GRID TITLE
              pw.Text(
                'MEASURE RHYTHM SHEET GRID (||)',
                style: pw.TextStyle(
                  font: fontBoldData,
                  fontSize: 10,
                  color: PdfColors.amber,
                ),
              ),
              pw.SizedBox(height: 4),

              // NOTATION GRID BLOCKS (8x4 Grid: 95x86 Layout)
              pw.Wrap(
                spacing: 4,
                runSpacing: 4,
                children: song.notationGrid.map((block) {
                  final PatternModel? matchedPattern = song.patterns.isEmpty
                      ? null
                      : song.patterns.firstWhere(
                          (p) => p.id == block.patternId,
                          orElse: () => song.patterns.first,
                        );

                  return pw.Container(
                    width: 95,
                    height: 86,
                    padding: const pw.EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey900, width: 1.2),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                      color: PdfColors.white,
                    ),
                    child: pw.Row(
                      children: [
                        // Left Double Bar ||
                        pw.Container(
                          width: 3,
                          margin: const pw.EdgeInsets.only(right: 2),
                          child: pw.Row(
                            children: [
                              pw.Container(width: 1, color: PdfColors.black),
                              pw.SizedBox(width: 1),
                              pw.Container(width: 1, color: PdfColors.black),
                            ],
                          ),
                        ),

                        // Block Content
                        pw.Expanded(
                          child: pw.Column(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              // TOP: Section Badge / Pickup
                              if (block.sectionMarker != null && block.sectionMarker!.isNotEmpty)
                                pw.Container(
                                  padding: const pw.EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 1),
                                  decoration: const pw.BoxDecoration(
                                    color: PdfColors.amber,
                                    borderRadius:
                                        pw.BorderRadius.all(pw.Radius.circular(3)),
                                  ),
                                  child: pw.Text(
                                    block.sectionMarker!,
                                    style: pw.TextStyle(
                                      font: fontBoldData,
                                      fontSize: 8.5,
                                      color: PdfColors.black,
                                    ),
                                  ),
                                )
                              else if (block.isPickup && block.pickupText != null)
                                pw.Text(
                                  block.pickupText!,
                                  style: pw.TextStyle(
                                    font: fontBoldData,
                                    fontSize: 7.5,
                                    color: PdfColors.orange900,
                                  ),
                                  maxLines: 1,
                                )
                              else
                                pw.SizedBox(height: 8),

                              // CENTER: Beat Count or % Repeat Symbol
                              if (block.isRepeatPrevious)
                                pw.Text(
                                  '%',
                                  style: pw.TextStyle(
                                    font: fontBoldData,
                                    fontSize: 22,
                                    color: PdfColors.amber900,
                                  ),
                                )
                              else
                                pw.Column(
                                  mainAxisSize: pw.MainAxisSize.min,
                                  children: [
                                    pw.Text(
                                      block.beatCount != null
                                          ? block.beatCount.toString().padLeft(2, '0')
                                          : '08',
                                      style: pw.TextStyle(
                                        font: fontBoldData,
                                        fontSize: 20,
                                        color: PdfColors.black,
                                      ),
                                    ),
                                    pw.Text(
                                      'BEATS',
                                      style: pw.TextStyle(
                                        font: fontBoldData,
                                        fontSize: 6.5,
                                        color: PdfColors.grey800,
                                      ),
                                    ),
                                  ],
                                ),

                              // BOTTOM: Pattern Name or Stop
                              if (block.isStop)
                                pw.Text(
                                  'STOP',
                                  style: pw.TextStyle(
                                    font: fontBoldData,
                                    fontSize: 8.5,
                                    color: PdfColors.red900,
                                  ),
                                )
                              else if (matchedPattern != null && !block.isRepeatPrevious)
                                pw.Text(
                                  matchedPattern.name,
                                  style: pw.TextStyle(
                                    font: fontBoldData,
                                    fontSize: 7.5,
                                    color: PdfColors.grey900,
                                  ),
                                  maxLines: 1,
                                )
                              else
                                pw.SizedBox(height: 6),
                            ],
                          ),
                        ),

                        // Right Double Bar ||
                        pw.Container(
                          width: 3,
                          margin: const pw.EdgeInsets.only(left: 2),
                          child: pw.Row(
                            children: [
                              pw.Container(width: 1, color: PdfColors.black),
                              pw.SizedBox(width: 1),
                              pw.Container(width: 1, color: PdfColors.black),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ];
          },
        ),
      );

      // Launch Printing / Tablet Preview / Save PDF Dialog
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: '${song.title}_RhythmSheet.pdf',
      );
    } catch (e) {
      debugPrint('Export PDF Error: $e');
    }
  }
}

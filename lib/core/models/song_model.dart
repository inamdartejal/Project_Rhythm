import 'pattern_model.dart';
import 'grid_block_model.dart';

class SongModel {
  final String id;
  final String title;
  final String instrumentId;
  final int tempoBpm;
  final String scale;
  final String? audioTrackUrl;
  final List<PatternModel> patterns;
  final List<GridBlockModel> notationGrid;
  final String? notes;

  const SongModel({
    required this.id,
    required this.title,
    required this.instrumentId,
    required this.tempoBpm,
    required this.scale,
    this.audioTrackUrl,
    required this.patterns,
    required this.notationGrid,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'instrumentId': instrumentId,
      'tempoBpm': tempoBpm,
      'scale': scale,
      'audioTrackUrl': audioTrackUrl,
      'patterns': patterns.map((p) => p.toJson()).toList(),
      'notationGrid': notationGrid.map((b) => b.toJson()).toList(),
      'notes': notes,
    };
  }

  factory SongModel.fromJson(Map<String, dynamic> json) {
    return SongModel(
      id: json['id'] as String,
      title: json['title'] as String,
      instrumentId: json['instrumentId'] as String,
      tempoBpm: json['tempoBpm'] as int? ?? 120,
      scale: json['scale'] as String? ?? 'C',
      audioTrackUrl: json['audioTrackUrl'] as String?,
      patterns: (json['patterns'] as List<dynamic>?)
              ?.map((p) => PatternModel.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      notationGrid: (json['notationGrid'] as List<dynamic>?)
              ?.map((b) => GridBlockModel.fromJson(b as Map<String, dynamic>))
              .toList() ??
          [],
      notes: json['notes'] as String?,
    );
  }

  SongModel copyWith({
    String? id,
    String? title,
    String? instrumentId,
    int? tempoBpm,
    String? scale,
    String? audioTrackUrl,
    List<PatternModel>? patterns,
    List<GridBlockModel>? notationGrid,
    String? notes,
  }) {
    return SongModel(
      id: id ?? this.id,
      title: title ?? this.title,
      instrumentId: instrumentId ?? this.instrumentId,
      tempoBpm: tempoBpm ?? this.tempoBpm,
      scale: scale ?? this.scale,
      audioTrackUrl: audioTrackUrl ?? this.audioTrackUrl,
      patterns: patterns ?? this.patterns,
      notationGrid: notationGrid ?? this.notationGrid,
      notes: notes ?? this.notes,
    );
  }
}

class NotationHistoryEntry {
  final String id;
  final String songId;
  final String songTitle;
  final String instrumentId;
  final String scale;
  final int bpm;
  final DateTime accessedAt;
  final String action; // 'created', 'edited', 'viewed'

  const NotationHistoryEntry({
    required this.id,
    required this.songId,
    required this.songTitle,
    required this.instrumentId,
    required this.scale,
    required this.bpm,
    required this.accessedAt,
    required this.action,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'songId': songId,
      'songTitle': songTitle,
      'instrumentId': instrumentId,
      'scale': scale,
      'bpm': bpm,
      'accessedAt': accessedAt.toIso8601String(),
      'action': action,
    };
  }

  factory NotationHistoryEntry.fromJson(Map<String, dynamic> json) {
    return NotationHistoryEntry(
      id: json['id'] as String,
      songId: json['songId'] as String,
      songTitle: json['songTitle'] as String,
      instrumentId: json['instrumentId'] as String? ?? '',
      scale: json['scale'] as String? ?? 'C',
      bpm: json['bpm'] as int? ?? 120,
      accessedAt: DateTime.parse(json['accessedAt'] as String),
      action: json['action'] as String? ?? 'viewed',
    );
  }
}

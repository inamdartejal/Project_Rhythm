class AudioTrackModel {
  final String id;
  final String title;
  final String audioUrl; // file URL, blob URL, or data URI
  final String format;
  final int? durationSeconds;
  final DateTime dateAdded;

  const AudioTrackModel({
    required this.id,
    required this.title,
    required this.audioUrl,
    required this.format,
    this.durationSeconds,
    required this.dateAdded,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'audioUrl': audioUrl,
      'format': format,
      'durationSeconds': durationSeconds,
      'dateAdded': dateAdded.toIso8601String(),
    };
  }

  factory AudioTrackModel.fromJson(Map<String, dynamic> json) {
    return AudioTrackModel(
      id: json['id'] as String,
      title: json['title'] as String,
      audioUrl: json['audioUrl'] as String,
      format: json['format'] as String? ?? 'mp3',
      durationSeconds: json['durationSeconds'] as int?,
      dateAdded: json['dateAdded'] != null
          ? DateTime.parse(json['dateAdded'] as String)
          : DateTime.now(),
    );
  }

  AudioTrackModel copyWith({
    String? id,
    String? title,
    String? audioUrl,
    String? format,
    int? durationSeconds,
    DateTime? dateAdded,
  }) {
    return AudioTrackModel(
      id: id ?? this.id,
      title: title ?? this.title,
      audioUrl: audioUrl ?? this.audioUrl,
      format: format ?? this.format,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }
}

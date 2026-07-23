class GridBlockModel {
  final String id;
  final int blockIndex;
  final int? beatCount;
  final String? patternId;
  final bool isRepeatPrevious;
  final bool isPickup;
  final String? pickupText;
  final String? customText;
  final String? sectionMarker;
  final bool isStop;

  const GridBlockModel({
    required this.id,
    required this.blockIndex,
    this.beatCount,
    this.patternId,
    this.isRepeatPrevious = false,
    this.isPickup = false,
    this.pickupText,
    this.customText,
    this.sectionMarker,
    this.isStop = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'blockIndex': blockIndex,
      'beatCount': beatCount,
      'patternId': patternId,
      'isRepeatPrevious': isRepeatPrevious,
      'isPickup': isPickup,
      'pickupText': pickupText,
      'customText': customText,
      'sectionMarker': sectionMarker,
      'isStop': isStop,
    };
  }

  factory GridBlockModel.fromJson(Map<String, dynamic> json) {
    return GridBlockModel(
      id: json['id'] as String,
      blockIndex: json['blockIndex'] as int? ?? 0,
      beatCount: json['beatCount'] as int?,
      patternId: json['patternId'] as String?,
      isRepeatPrevious: json['isRepeatPrevious'] as bool? ?? false,
      isPickup: json['isPickup'] as bool? ?? false,
      pickupText: json['pickupText'] as String?,
      customText: json['customText'] as String?,
      sectionMarker: json['sectionMarker'] as String?,
      isStop: json['isStop'] as bool? ?? false,
    );
  }

  GridBlockModel copyWith({
    String? id,
    int? blockIndex,
    int? beatCount,
    String? patternId,
    bool? isRepeatPrevious,
    bool? isPickup,
    String? pickupText,
    String? customText,
    String? sectionMarker,
    bool? isStop,
  }) {
    return GridBlockModel(
      id: id ?? this.id,
      blockIndex: blockIndex ?? this.blockIndex,
      beatCount: beatCount ?? this.beatCount,
      patternId: patternId ?? this.patternId,
      isRepeatPrevious: isRepeatPrevious ?? this.isRepeatPrevious,
      isPickup: isPickup ?? this.isPickup,
      pickupText: pickupText ?? this.pickupText,
      customText: customText ?? this.customText,
      sectionMarker: sectionMarker ?? this.sectionMarker,
      isStop: isStop ?? this.isStop,
    );
  }
}

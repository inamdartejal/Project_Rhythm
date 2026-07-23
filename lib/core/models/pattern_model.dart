class PatternModel {
  final String id;
  final String name;
  final String bolText; // e.g. "धा धी धाधा तीं | ता तीं धाधा धीं"
  final String? description;

  const PatternModel({
    required this.id,
    required this.name,
    required this.bolText,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'bolText': bolText,
      'description': description,
    };
  }

  factory PatternModel.fromJson(Map<String, dynamic> json) {
    return PatternModel(
      id: json['id'] as String,
      name: json['name'] as String,
      bolText: json['bolText'] as String? ?? '',
      description: json['description'] as String?,
    );
  }

  PatternModel copyWith({
    String? id,
    String? name,
    String? bolText,
    String? description,
  }) {
    return PatternModel(
      id: id ?? this.id,
      name: name ?? this.name,
      bolText: bolText ?? this.bolText,
      description: description ?? this.description,
    );
  }
}

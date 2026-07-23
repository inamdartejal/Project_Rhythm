import 'package:flutter/material.dart';

class InstrumentModel {
  final String id;
  final String name;
  final String iconName;
  final int order;
  final String category;
  final String description;
  final Color accentColor;

  const InstrumentModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.order,
    this.category = 'Percussion',
    this.description = '',
    this.accentColor = const Color(0xFFFFD700),
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconName': iconName,
      'order': order,
      'category': category,
      'description': description,
      'accentColor': accentColor.toARGB32(),
    };
  }

  factory InstrumentModel.fromJson(Map<String, dynamic> json) {
    return InstrumentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      iconName: json['iconName'] as String? ?? 'drum',
      order: json['order'] as int? ?? 0,
      category: json['category'] as String? ?? 'Percussion',
      description: json['description'] as String? ?? '',
      accentColor: json['accentColor'] != null
          ? Color(json['accentColor'] as int)
          : const Color(0xFFFFD700),
    );
  }
}

import 'package:flutter/material.dart';

enum InterventionType {
  oilChange('Vidange', Icons.opacity),
  chainReplacement('Changement de chaine', Icons.settings),
  battery('Batterie', Icons.battery_full),
  tires('Pneus', Icons.circle),
  wipers('Essuie-glaces', Icons.wash),
  filters('Filtres', Icons.filter_alt),
  lights('Optiques', Icons.lightbulb),
  suspension('Suspension', Icons.airport_shuttle),
  steering('Direction', Icons.streetview_rounded),
  other('Autre', Icons.more_horiz);

  final String label;
  final IconData icon;
  const InterventionType(this.label, this.icon);

  static InterventionType fromString(String value) {
    return InterventionType.values.firstWhere(
      (e) => e.label == value,
      orElse: () => InterventionType.other,
    );
  }
}

class InterventionModel {
  final String id;
  final String vehicleId;
  final DateTime date;
  final int mileage;
  final InterventionType type;
  final String description;
  final String location;
  final double price;
  final List<String> spareParts;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  InterventionModel({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.mileage,
    required this.type,
    required this.description,
    required this.location,
    required this.price,
    this.spareParts = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'date': date.toIso8601String(),
      'mileage': mileage,
      'type': type.label,
      'description': description,
      'location': location,
      'price': price,
      'spareParts': spareParts,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory InterventionModel.fromJson(Map<String, dynamic> json) {
    return InterventionModel(
      id: json['id'] ?? '',
      vehicleId: json['vehicleId'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      mileage: json['mileage'] ?? 0,
      type: InterventionType.fromString(json['type'] ?? 'Autre'),
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      spareParts: List<String>.from(json['spareParts'] ?? []),
      notes: json['notes'],
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt:
          DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  InterventionModel copyWith({
    String? id,
    String? vehicleId,
    DateTime? date,
    int? mileage,
    InterventionType? type,
    String? description,
    String? location,
    double? price,
    List<String>? spareParts,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InterventionModel(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      mileage: mileage ?? this.mileage,
      type: type ?? this.type,
      description: description ?? this.description,
      location: location ?? this.location,
      price: price ?? this.price,
      spareParts: spareParts ?? this.spareParts,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

import 'package:material_ui/material_ui.dart';

enum GrowthStage {
  seedling('Seedling', Icons.grain_rounded),
  sapling('Sapling', Icons.eco_outlined),
  established('Established', Icons.park_outlined),
  thriving('Thriving', Icons.park_rounded);

  const GrowthStage(this.label, this.icon);
  final String label;
  final IconData icon;

  static GrowthStage fromName(String? name) {
    return GrowthStage.values.firstWhere(
      (value) => value.name == name,
      orElse: () => GrowthStage.sapling,
    );
  }
}

/// Persisted record of a real-world tree plantation log entry.
class PlantationRecord {
  const PlantationRecord({
    required this.id,
    required this.speciesName,
    required this.quantity,
    required this.plantedDate,
    required this.location,
    this.growthStage = GrowthStage.sapling,
    this.heightCm = 0,
    this.notes = '',
  });

  final String id;
  final String speciesName;
  final int quantity;
  final DateTime plantedDate;
  final String location;
  final GrowthStage growthStage;
  final double heightCm;
  final String notes;

  PlantationRecord copyWith({
    String? id,
    String? speciesName,
    int? quantity,
    DateTime? plantedDate,
    String? location,
    GrowthStage? growthStage,
    double? heightCm,
    String? notes,
  }) {
    return PlantationRecord(
      id: id ?? this.id,
      speciesName: speciesName ?? this.speciesName,
      quantity: quantity ?? this.quantity,
      plantedDate: plantedDate ?? this.plantedDate,
      location: location ?? this.location,
      growthStage: growthStage ?? this.growthStage,
      heightCm: heightCm ?? this.heightCm,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'speciesName': speciesName,
        'quantity': quantity,
        'plantedDate': plantedDate.toIso8601String(),
        'location': location,
        'growthStage': growthStage.name,
        'heightCm': heightCm,
        'notes': notes,
      };

  factory PlantationRecord.fromJson(Map<String, dynamic> json) {
    return PlantationRecord(
      id: json['id'] as String? ?? '',
      speciesName: json['speciesName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      plantedDate:
          DateTime.tryParse(json['plantedDate'] as String? ?? '') ??
              DateTime.now(),
      location: json['location'] as String? ?? '',
      growthStage: GrowthStage.fromName(json['growthStage'] as String?),
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String? ?? '',
    );
  }
}

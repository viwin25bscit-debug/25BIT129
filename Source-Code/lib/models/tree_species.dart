import 'package:material_ui/material_ui.dart';

enum TreeCategory {
  shade('Shade', Icons.park_rounded),
  flowering('Flowering', Icons.local_florist_rounded),
  fruit('Fruit', Icons.eco_rounded),
  medicinal('Medicinal', Icons.spa_rounded),
  native('Native', Icons.forest_rounded);

  const TreeCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Offline-first record representing a tree species in the TREVIA catalogue.
class TreeSpecies {
  const TreeSpecies({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.category,
    required this.description,
    required this.sunlight,
    required this.waterNeeds,
    required this.matureHeight,
    required this.growthRate,
    required this.plantedCount,
    required this.colorIndex,
    this.benefits = const [],
    this.plantingSteps = const [],
  });

  final String id;
  final String commonName;
  final String scientificName;
  final TreeCategory category;
  final String description;
  final String sunlight;
  final String waterNeeds;
  final String matureHeight;
  final String growthRate;
  final int plantedCount;
  final int colorIndex;
  final List<String> benefits;
  final List<String> plantingSteps;
}

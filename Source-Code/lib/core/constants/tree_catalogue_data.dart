import '../../models/tree_species.dart';

/// Curated offline tree catalogue data for TREVIA.
class TreeCatalogueData {
  TreeCatalogueData._();

  static const List<TreeSpecies> species = [
    TreeSpecies(
      id: 'tree-neem',
      commonName: 'Neem',
      scientificName: 'Azadirachta indica',
      category: TreeCategory.medicinal,
      description:
          'Drought-hardy evergreen valued for natural pest resistance, cool shade, and purifying air in urban greenbelts.',
      sunlight: 'Full sun',
      waterNeeds: 'Low',
      matureHeight: '15–20 m',
      growthRate: 'Fast',
      plantedCount: 420,
      colorIndex: 0,
    ),
    TreeSpecies(
      id: 'tree-banyan',
      commonName: 'Banyan',
      scientificName: 'Ficus benghalensis',
      category: TreeCategory.shade,
      description:
          'Iconic broad-canopy fig tree with aerial roots that creates deep shade and supports local bird biodiversity.',
      sunlight: 'Full sun',
      waterNeeds: 'Moderate',
      matureHeight: '20–30 m',
      growthRate: 'Medium',
      plantedCount: 148,
      colorIndex: 5,
    ),
    TreeSpecies(
      id: 'tree-peepal',
      commonName: 'Peepal',
      scientificName: 'Ficus religiosa',
      category: TreeCategory.native,
      description:
          'Sacred native fig known for high oxygen output, heart-shaped leaves, and thriving resilience across climates.',
      sunlight: 'Full sun',
      waterNeeds: 'Moderate',
      matureHeight: '15–25 m',
      growthRate: 'Medium',
      plantedCount: 265,
      colorIndex: 2,
    ),
    TreeSpecies(
      id: 'tree-gulmohar',
      commonName: 'Gulmohar',
      scientificName: 'Delonix regia',
      category: TreeCategory.flowering,
      description:
          'Ornamental flame tree celebrated for its vibrant canopy blooms and fern-like foliage along avenues and parks.',
      sunlight: 'Full sun',
      waterNeeds: 'Low–Mod',
      matureHeight: '10–15 m',
      growthRate: 'Fast',
      plantedCount: 195,
      colorIndex: 3,
    ),
    TreeSpecies(
      id: 'tree-mango',
      commonName: 'Mango',
      scientificName: 'Mangifera indica',
      category: TreeCategory.fruit,
      description:
          'Deep-rooted evergreen fruit tree offering dense shade, long lifespan, and seasonal harvests for local communities.',
      sunlight: 'Full sun',
      waterNeeds: 'Moderate',
      matureHeight: '12–25 m',
      growthRate: 'Medium',
      plantedCount: 112,
      colorIndex: 1,
    ),
    TreeSpecies(
      id: 'tree-amla',
      commonName: 'Amla',
      scientificName: 'Phyllanthus emblica',
      category: TreeCategory.medicinal,
      description:
          'Hardy deciduous tree producing vitamin-rich gooseberries and thriving well in dry, rocky soils.',
      sunlight: 'Full sun',
      waterNeeds: 'Low',
      matureHeight: '8–12 m',
      growthRate: 'Slow',
      plantedCount: 84,
      colorIndex: 4,
    ),
    TreeSpecies(
      id: 'tree-bamboo',
      commonName: 'Giant Bamboo',
      scientificName: 'Bambusa vulgaris',
      category: TreeCategory.native,
      description:
          'Rapidly growing grass ideal for soil stabilization, riparian erosion control, and high carbon sequestration.',
      sunlight: 'Partial–Full',
      waterNeeds: 'High',
      matureHeight: '10–18 m',
      growthRate: 'Fast',
      plantedCount: 220,
      colorIndex: 2,
    ),
    TreeSpecies(
      id: 'tree-amaltas',
      commonName: 'Golden Shower',
      scientificName: 'Cassia fistula',
      category: TreeCategory.flowering,
      description:
          'Graceful native flowering tree known for cascading golden blooms that attract pollinators during warm months.',
      sunlight: 'Full sun',
      waterNeeds: 'Low',
      matureHeight: '10–15 m',
      growthRate: 'Medium',
      plantedCount: 76,
      colorIndex: 1,
    ),
  ];
}

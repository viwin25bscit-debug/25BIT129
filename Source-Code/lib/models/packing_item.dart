enum PackingCategory {
  essentials('Essentials'),
  clothing('Clothing'),
  electronics('Electronics'),
  toiletries('Toiletries'),
  misc('Misc');

  const PackingCategory(this.label);
  final String label;

  static PackingCategory fromName(String? name) {
    return PackingCategory.values.firstWhere(
      (value) => value.name == name,
      orElse: () => PackingCategory.misc,
    );
  }
}

class PackingItem {
  const PackingItem({
    required this.id,
    required this.name,
    this.category = PackingCategory.essentials,
    this.isPacked = false,
  });

  final String id;
  final String name;
  final PackingCategory category;
  final bool isPacked;

  PackingItem copyWith({
    String? id,
    String? name,
    PackingCategory? category,
    bool? isPacked,
  }) {
    return PackingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      isPacked: isPacked ?? this.isPacked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'isPacked': isPacked,
      };

  factory PackingItem.fromJson(Map<String, dynamic> json) {
    return PackingItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: PackingCategory.fromName(json['category'] as String?),
      isPacked: json['isPacked'] as bool? ?? false,
    );
  }
}

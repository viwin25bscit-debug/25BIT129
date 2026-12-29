enum ActivityCategory {
  sightseeing('Sightseeing'),
  food('Food'),
  transport('Transport'),
  stay('Stay'),
  other('Other');

  const ActivityCategory(this.label);
  final String label;

  static ActivityCategory fromName(String? name) {
    return ActivityCategory.values.firstWhere(
      (value) => value.name == name,
      orElse: () => ActivityCategory.other,
    );
  }
}

class ItineraryItem {
  const ItineraryItem({
    required this.id,
    required this.dayIndex,
    required this.time,
    required this.title,
    this.location = '',
    this.category = ActivityCategory.sightseeing,
    this.isDone = false,
    this.notes = '',
  });

  final String id;
  final int dayIndex;
  final String time;
  final String title;
  final String location;
  final ActivityCategory category;
  final bool isDone;
  final String notes;

  ItineraryItem copyWith({
    String? id,
    int? dayIndex,
    String? time,
    String? title,
    String? location,
    ActivityCategory? category,
    bool? isDone,
    String? notes,
  }) {
    return ItineraryItem(
      id: id ?? this.id,
      dayIndex: dayIndex ?? this.dayIndex,
      time: time ?? this.time,
      title: title ?? this.title,
      location: location ?? this.location,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dayIndex': dayIndex,
        'time': time,
        'title': title,
        'location': location,
        'category': category.name,
        'isDone': isDone,
        'notes': notes,
      };

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    return ItineraryItem(
      id: json['id'] as String? ?? '',
      dayIndex: json['dayIndex'] as int? ?? 1,
      time: json['time'] as String? ?? '09:00',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      category: ActivityCategory.fromName(json['category'] as String?),
      isDone: json['isDone'] as bool? ?? false,
      notes: json['notes'] as String? ?? '',
    );
  }
}

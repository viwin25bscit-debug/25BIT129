/// Summary metrics for community tree-planting progress.
class PlantingStats {
  const PlantingStats({
    required this.treesPlanted,
    required this.goalTrees,
    required this.activeMembers,
    required this.upcomingEvents,
    required this.co2OffsetKg,
    required this.survivalRatePercent,
  });

  final int treesPlanted;
  final int goalTrees;
  final int activeMembers;
  final int upcomingEvents;
  final int co2OffsetKg;
  final double survivalRatePercent;

  double get goalProgress =>
      goalTrees <= 0 ? 0 : (treesPlanted / goalTrees).clamp(0.0, 1.0);
}

enum EventStatus {
  upcoming('Upcoming'),
  ongoing('Ongoing'),
  completed('Completed');

  const EventStatus(this.label);
  final String label;

  static EventStatus fromName(String? name) {
    return EventStatus.values.firstWhere(
      (value) => value.name == name,
      orElse: () => EventStatus.upcoming,
    );
  }
}

/// A scheduled, ongoing, or completed community planting drive or workshop.
class PlantingEvent {
  const PlantingEvent({
    required this.id,
    required this.title,
    required this.location,
    required this.dateLabel,
    required this.volunteersCount,
    required this.targetSaplings,
    this.status = EventStatus.upcoming,
    this.description = '',
    this.isJoined = false,
  });

  final String id;
  final String title;
  final String location;
  final String dateLabel;
  final int volunteersCount;
  final int targetSaplings;
  final EventStatus status;
  final String description;
  final bool isJoined;

  PlantingEvent copyWith({
    String? id,
    String? title,
    String? location,
    String? dateLabel,
    int? volunteersCount,
    int? targetSaplings,
    EventStatus? status,
    String? description,
    bool? isJoined,
  }) {
    return PlantingEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      dateLabel: dateLabel ?? this.dateLabel,
      volunteersCount: volunteersCount ?? this.volunteersCount,
      targetSaplings: targetSaplings ?? this.targetSaplings,
      status: status ?? this.status,
      description: description ?? this.description,
      isJoined: isJoined ?? this.isJoined,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'location': location,
        'dateLabel': dateLabel,
        'volunteersCount': volunteersCount,
        'targetSaplings': targetSaplings,
        'status': status.name,
        'description': description,
        'isJoined': isJoined,
      };

  factory PlantingEvent.fromJson(Map<String, dynamic> json) {
    return PlantingEvent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      dateLabel: json['dateLabel'] as String? ?? '',
      volunteersCount: (json['volunteersCount'] as num?)?.toInt() ?? 0,
      targetSaplings: (json['targetSaplings'] as num?)?.toInt() ?? 0,
      status: EventStatus.fromName(json['status'] as String?),
      description: json['description'] as String? ?? '',
      isJoined: json['isJoined'] as bool? ?? false,
    );
  }
}

/// A volunteer or coordinator in the TREVIA community.
class CommunityMember {
  const CommunityMember({
    required this.id,
    required this.name,
    required this.role,
    required this.treesPlanted,
    required this.initials,
    this.colorIndex = 0,
  });

  final String id;
  final String name;
  final String role;
  final int treesPlanted;
  final String initials;
  final int colorIndex;
}

enum CommunityActivityType {
  planting,
  event,
  member,
  milestone,
}

/// A recent eco-action logged in the community feed.
class RecentActivity {
  const RecentActivity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.type,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timeAgo;
  final CommunityActivityType type;
}

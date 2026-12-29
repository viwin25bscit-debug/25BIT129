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

/// A scheduled community planting drive or workshop.
class PlantingEvent {
  const PlantingEvent({
    required this.id,
    required this.title,
    required this.location,
    required this.dateLabel,
    required this.volunteersCount,
    required this.targetSaplings,
    this.isJoined = false,
  });

  final String id;
  final String title;
  final String location;
  final String dateLabel;
  final int volunteersCount;
  final int targetSaplings;
  final bool isJoined;

  PlantingEvent copyWith({
    bool? isJoined,
    int? volunteersCount,
  }) {
    return PlantingEvent(
      id: id,
      title: title,
      location: location,
      dateLabel: dateLabel,
      volunteersCount: volunteersCount ?? this.volunteersCount,
      targetSaplings: targetSaplings,
      isJoined: isJoined ?? this.isJoined,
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

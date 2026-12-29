import '../../models/community_models.dart';

/// Curated offline sample data for the TREVIA home dashboard.
class CommunitySampleData {
  CommunitySampleData._();

  static const PlantingStats stats = PlantingStats(
    treesPlanted: 1248,
    goalTrees: 2000,
    activeMembers: 86,
    upcomingEvents: 4,
    co2OffsetKg: 27456,
    survivalRatePercent: 92.5,
  );

  static const List<PlantingEvent> events = [
    PlantingEvent(
      id: 'ev-1',
      title: 'Riverside Sapling Drive',
      location: 'Greenbelt Park, Zone A',
      dateLabel: 'Jan 4 • 7:30 AM',
      volunteersCount: 24,
      targetSaplings: 150,
      isJoined: true,
    ),
    PlantingEvent(
      id: 'ev-2',
      title: 'Campus Shade Grove',
      location: 'East Courtyard Lawn',
      dateLabel: 'Jan 11 • 8:00 AM',
      volunteersCount: 18,
      targetSaplings: 90,
    ),
    PlantingEvent(
      id: 'ev-3',
      title: 'Soil & Mulch Workshop',
      location: 'Community Nursery',
      dateLabel: 'Jan 18 • 9:00 AM',
      volunteersCount: 12,
      targetSaplings: 40,
    ),
  ];

  static const List<CommunityMember> members = [
    CommunityMember(
      id: 'm-1',
      name: 'Aarav Patel',
      role: 'Lead Planter',
      treesPlanted: 142,
      initials: 'AP',
      colorIndex: 0,
    ),
    CommunityMember(
      id: 'm-2',
      name: 'Meera Nair',
      role: 'Botanist',
      treesPlanted: 118,
      initials: 'MN',
      colorIndex: 1,
    ),
    CommunityMember(
      id: 'm-3',
      name: 'Rohan Sharma',
      role: 'Coordinator',
      treesPlanted: 96,
      initials: 'RS',
      colorIndex: 2,
    ),
    CommunityMember(
      id: 'm-4',
      name: 'Diya Verma',
      role: 'Volunteer',
      treesPlanted: 74,
      initials: 'DV',
      colorIndex: 3,
    ),
    CommunityMember(
      id: 'm-5',
      name: 'Kabir Rao',
      role: 'Volunteer',
      treesPlanted: 61,
      initials: 'KR',
      colorIndex: 4,
    ),
  ];

  static const List<RecentActivity> activities = [
    RecentActivity(
      id: 'act-1',
      title: '35 Neem saplings planted',
      subtitle: 'Aarav Patel • Greenbelt Park',
      timeAgo: '2h ago',
      type: CommunityActivityType.planting,
    ),
    RecentActivity(
      id: 'act-2',
      title: 'Meera Nair joined Riverside Drive',
      subtitle: '24 volunteers confirmed',
      timeAgo: '5h ago',
      type: CommunityActivityType.event,
    ),
    RecentActivity(
      id: 'act-3',
      title: 'Reached 1,200+ trees milestone',
      subtitle: '62% of annual goal completed',
      timeAgo: '1d ago',
      type: CommunityActivityType.milestone,
    ),
    RecentActivity(
      id: 'act-4',
      title: '3 new members joined TREVIA',
      subtitle: 'Welcome to the local chapter',
      timeAgo: '2d ago',
      type: CommunityActivityType.member,
    ),
  ];
}

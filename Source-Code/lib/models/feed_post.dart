import 'package:material_ui/material_ui.dart';

enum FeedPostType {
  announcement('Announcement', Icons.campaign_outlined),
  planting('Planting', Icons.eco_outlined),
  event('Event', Icons.event_available_outlined),
  milestone('Milestone', Icons.emoji_events_outlined);

  const FeedPostType(this.label, this.icon);
  final String label;
  final IconData icon;

  static FeedPostType fromName(String? name) {
    return FeedPostType.values.firstWhere(
      (value) => value.name == name,
      orElse: () => FeedPostType.planting,
    );
  }
}

/// Offline-persisted community post for announcements and planting activities.
class FeedPost {
  const FeedPost({
    required this.id,
    required this.authorName,
    required this.authorInitials,
    required this.authorRole,
    required this.type,
    required this.title,
    required this.body,
    this.location = '',
    required this.createdAt,
    this.likesCount = 0,
    this.isLiked = false,
    this.isPinned = false,
  });

  final String id;
  final String authorName;
  final String authorInitials;
  final String authorRole;
  final FeedPostType type;
  final String title;
  final String body;
  final String location;
  final DateTime createdAt;
  final int likesCount;
  final bool isLiked;
  final bool isPinned;

  FeedPost copyWith({
    int? likesCount,
    bool? isLiked,
    bool? isPinned,
  }) {
    return FeedPost(
      id: id,
      authorName: authorName,
      authorInitials: authorInitials,
      authorRole: authorRole,
      type: type,
      title: title,
      body: body,
      location: location,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'authorInitials': authorInitials,
        'authorRole': authorRole,
        'type': type.name,
        'title': title,
        'body': body,
        'location': location,
        'createdAt': createdAt.toIso8601String(),
        'likesCount': likesCount,
        'isLiked': isLiked,
        'isPinned': isPinned,
      };

  factory FeedPost.fromJson(Map<String, dynamic> json) {
    return FeedPost(
      id: json['id'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'TREVIA Member',
      authorInitials: json['authorInitials'] as String? ?? 'TM',
      authorRole: json['authorRole'] as String? ?? 'Volunteer',
      type: FeedPostType.fromName(json['type'] as String?),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      location: json['location'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
              DateTime.now(),
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      isLiked: json['isLiked'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
    );
  }
}

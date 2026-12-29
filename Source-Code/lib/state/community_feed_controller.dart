import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/feed_post.dart';
import '../services/storage_service.dart';

/// Persists offline-friendly community announcements and planting activity posts.
class CommunityFeedController extends ChangeNotifier {
  CommunityFeedController(this._storage);

  static const String storageKey = 'trevia_community_feed_v1';

  final StorageService _storage;
  List<FeedPost> _posts = [];

  List<FeedPost> get posts => List.unmodifiable(_posts);

  Future<void> load() async {
    final raw = await _storage.readString(storageKey);
    if (raw == null || raw.isEmpty) {
      final now = DateTime.now();
      _posts = [
        FeedPost(
          id: 'post-1',
          authorName: 'Rohan Sharma',
          authorInitials: 'RS',
          authorRole: 'Coordinator',
          type: FeedPostType.announcement,
          title: 'Weekend Sapling Pickup Schedule',
          body:
              'Neem, Peepal, and Gulmohar saplings will be ready at the Community Nursery this Saturday from 7:00 AM. Please bring reusable gloves and a water bottle.',
          location: 'Community Nursery',
          createdAt: now.subtract(const Duration(hours: 2)),
          likesCount: 19,
          isPinned: true,
        ),
        FeedPost(
          id: 'post-2',
          authorName: 'Aarav Patel',
          authorInitials: 'AP',
          authorRole: 'Lead Planter',
          type: FeedPostType.planting,
          title: '35 Neem saplings planted!',
          body:
              'Our morning crew completed Zone A along Greenbelt Park. Soil moisture looked great and we added a fresh layer of leaf mulch around every pit.',
          location: 'Greenbelt Park, Zone A',
          createdAt: now.subtract(const Duration(hours: 6)),
          likesCount: 28,
          isLiked: true,
        ),
        FeedPost(
          id: 'post-3',
          authorName: 'Meera Nair',
          authorInitials: 'MN',
          authorRole: 'Botanist',
          type: FeedPostType.milestone,
          title: '1,200+ Trees Milestone Reached',
          body:
              'Thanks to 86 active volunteers, our local chapter has crossed 62% of the annual 2,000-tree goal with a 92.5% survival rate.',
          createdAt: now.subtract(const Duration(days: 1)),
          likesCount: 44,
        ),
        FeedPost(
          id: 'post-4',
          authorName: 'Diya Verma',
          authorInitials: 'DV',
          authorRole: 'Volunteer',
          type: FeedPostType.event,
          title: 'North Slope Bamboo Care Update',
          body:
              'Staking and watering are underway on the ridge trail. Join us today if you can spare an hour in the evening.',
          location: 'North Ridge Trail',
          createdAt: now.subtract(const Duration(days: 2)),
          likesCount: 15,
        ),
      ];
      await _persist();
    } else {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _posts = decoded
          .whereType<Map<String, dynamic>>()
          .map(FeedPost.fromJson)
          .toList();
      _sortPosts();
    }
    notifyListeners();
  }

  Future<void> addPost(FeedPost post) async {
    _posts = [post, ..._posts];
    _sortPosts();
    await _persist();
    notifyListeners();
  }

  Future<void> toggleLike(String postId) async {
    _posts = [
      for (final post in _posts)
        if (post.id == postId)
          post.copyWith(
            isLiked: !post.isLiked,
            likesCount: post.isLiked
                ? (post.likesCount > 0 ? post.likesCount - 1 : 0)
                : post.likesCount + 1,
          )
        else
          post,
    ];
    await _persist();
    notifyListeners();
  }

  Future<void> deletePost(String postId) async {
    _posts = _posts.where((post) => post.id != postId).toList();
    await _persist();
    notifyListeners();
  }

  void _sortPosts() {
    _posts.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  Future<void> _persist() async {
    await _storage.writeString(
      storageKey,
      jsonEncode(_posts.map((post) => post.toJson()).toList()),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../core/constants/community_sample_data.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/community_models.dart';
import '../models/feed_post.dart';
import '../state/community_feed_controller.dart';
import '../widgets/empty_state.dart';

/// Offline-friendly community hub with Announcements/Activity Feed and Members leaderboard.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({
    super.key,
    required this.feedController,
  });

  final CommunityFeedController feedController;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  FeedPostType? _selectedType;

  void _openComposeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ComposePostSheet(
        onPublish: (post) {
          widget.feedController.addPost(post);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Posted "${post.title}"'),
                duration: const Duration(seconds: 2),
              ),
            );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.feedController,
      builder: (context, _) {
        final allPosts = widget.feedController.posts;
        final filteredPosts = _selectedType == null
            ? allPosts
            : allPosts.where((post) => post.type == _selectedType).toList();

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Community'),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Feed'),
                  Tab(text: 'Members'),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _openComposeSheet(context),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('New Post'),
            ),
            body: TabBarView(
              children: [
                _FeedTab(
                  posts: filteredPosts,
                  selectedType: _selectedType,
                  onSelectType: (type) {
                    setState(() => _selectedType = type);
                  },
                  onToggleLike: widget.feedController.toggleLike,
                  onCompose: () => _openComposeSheet(context),
                ),
                const _MembersTab(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FeedTab extends StatelessWidget {
  const _FeedTab({
    required this.posts,
    required this.selectedType,
    required this.onSelectType,
    required this.onToggleLike,
    required this.onCompose,
  });

  final List<FeedPost> posts;
  final FeedPostType? selectedType;
  final ValueChanged<FeedPostType?> onSelectType;
  final ValueChanged<String> onToggleLike;
  final VoidCallback onCompose;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.screenPadding,
        AppTheme.screenPadding,
        AppTheme.screenPadding,
        96,
      ),
      children: [
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('All'),
                  selected: selectedType == null,
                  onSelected: (_) => onSelectType(null),
                ),
              ),
              for (final type in FeedPostType.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(type.icon, size: 16),
                    label: Text(type.label),
                    selected: selectedType == type,
                    onSelected: (selected) {
                      onSelectType(selected ? type : null);
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (posts.isEmpty)
          EmptyState(
            icon: Icons.forum_outlined,
            title: 'No posts in this category',
            message: 'Share an announcement or planting update with the team.',
            actionLabel: 'New Post',
            onAction: onCompose,
          )
        else
          for (final post in posts) ...[
            _FeedPostCard(
              post: post,
              onToggleLike: () => onToggleLike(post.id),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _FeedPostCard extends StatelessWidget {
  const _FeedPostCard({
    required this.post,
    required this.onToggleLike,
  });

  final FeedPost post;
  final VoidCallback onToggleLike;

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return Formatters.shortDate(time);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isAnnouncement = post.type == FeedPostType.announcement;

    return Card(
      color: post.isPinned ? colorScheme.primaryContainer.withAlpha(70) : null,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: isAnnouncement
                      ? colorScheme.primary
                      : colorScheme.primaryContainer,
                  child: Text(
                    post.authorInitials,
                    style: textTheme.labelMedium?.copyWith(
                      color: isAnnouncement
                          ? colorScheme.onPrimary
                          : colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${post.authorRole} • ${_relativeTime(post.createdAt)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (post.isPinned)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.push_pin_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    post.type.label,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(post.title, style: textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              post.body,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (post.location.isNotEmpty) ...[
                  Icon(
                    Icons.location_on_outlined,
                    size: 15,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      post.location,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ] else
                  const Spacer(),
                TextButton.icon(
                  onPressed: onToggleLike,
                  icon: Icon(
                    post.isLiked
                        ? Icons.thumb_up_rounded
                        : Icons.thumb_up_outlined,
                    size: 16,
                  ),
                  label: Text('${post.likesCount}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MembersTab extends StatelessWidget {
  const _MembersTab();

  @override
  Widget build(BuildContext context) {
    final members = CommunitySampleData.members;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.screenPadding,
        AppTheme.screenPadding,
        AppTheme.screenPadding,
        96,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppTheme.heroGradient,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          ),
          child: Row(
            children: [
              const Icon(Icons.groups_rounded, color: Colors.white, size: 36),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${CommunitySampleData.stats.activeMembers} Active Members',
                      style: textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Planting together for greener neighborhoods',
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.sectionSpacing),
        Text('Top Planters', style: textTheme.titleMedium),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < members.length; i++) ...[
                _MemberRow(member: members[i], rank: i + 1),
                if (i < members.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.rank});

  final CommunityMember member;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = AppTheme.tripPalette[
        member.colorIndex.abs() % AppTheme.tripPalette.length];

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: accent.withAlpha(36),
        child: Text(
          member.initials,
          style: textTheme.labelLarge?.copyWith(color: accent),
        ),
      ),
      title: Text(
        '#$rank ${member.name}',
        style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(member.role, style: textTheme.bodySmall),
      trailing: Text(
        '${member.treesPlanted} trees',
        style: textTheme.labelLarge?.copyWith(color: colorScheme.primary),
      ),
    );
  }
}

class _ComposePostSheet extends StatefulWidget {
  const _ComposePostSheet({required this.onPublish});

  final ValueChanged<FeedPost> onPublish;

  @override
  State<_ComposePostSheet> createState() => _ComposePostSheetState();
}

class _ComposePostSheetState extends State<_ComposePostSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _locationController = TextEditingController();
  FeedPostType _type = FeedPostType.planting;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final post = FeedPost(
      id: 'post-${DateTime.now().microsecondsSinceEpoch}',
      authorName: 'TREVIA Planter',
      authorInitials: 'TP',
      authorRole: 'Volunteer',
      type: _type,
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      location: _locationController.text.trim(),
      createdAt: DateTime.now(),
    );

    widget.onPublish(post);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.of(context).viewInsets;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + viewInsets.bottom),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Share Community Update', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final type in FeedPostType.values)
                      ChoiceChip(
                        avatar: Icon(type.icon, size: 16),
                        label: Text(type.label),
                        selected: _type == type,
                        onSelected: (_) => setState(() => _type = type),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a headline';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bodyController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Details *',
                    hintText: 'Share planting progress or announcement details...',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter post details';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location (optional)',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Publish Offline'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

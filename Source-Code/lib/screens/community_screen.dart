import 'package:material_ui/material_ui.dart';

import '../core/constants/community_sample_data.dart';
import '../core/theme/app_theme.dart';
import '../models/community_models.dart';

/// Community leaderboard and active members directory.
class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final members = CommunitySampleData.members;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.heroGradient,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.groups_rounded,
                  color: Colors.white,
                  size: 36,
                ),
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
          const SizedBox(height: AppTheme.sectionSpacing),
          Text('Recent Highlights', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          for (final activity in CommunitySampleData.activities) ...[
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.eco_outlined,
                  color: colorScheme.primary,
                ),
                title: Text(
                  activity.title,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(activity.subtitle, style: textTheme.bodySmall),
                trailing: Text(activity.timeAgo, style: textTheme.labelSmall),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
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

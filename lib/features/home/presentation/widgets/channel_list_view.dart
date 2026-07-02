import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../community/domain/entities/channel_entity.dart';
import '../../../community/domain/entities/community_entity.dart';
import '../../../community/presentation/community_colors_x.dart';

/// Channel list for a selected community: banner header + categorized channels.
class ChannelListView extends StatelessWidget {
  const ChannelListView({super.key, required this.community});

  final CommunityEntity community;

  @override
  Widget build(BuildContext context) {
    // Group channels by their category, preserving insertion order.
    final categories = <String, List<ChannelEntity>>{};
    for (final ch in community.channels) {
      categories.putIfAbsent(ch.category, () => []).add(ch);
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _Banner(community: community)),
        for (final entry in categories.entries) ...[
          SliverToBoxAdapter(child: _CategoryHeader(title: entry.key)),
          SliverList.builder(
            itemCount: entry.value.length,
            itemBuilder: (context, i) => _ChannelTile(
              channel: entry.value[i],
              onTap: () => context.push(AppRoutes.chatWith(entry.value[i].id)),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.community});

  final CommunityEntity community;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            community.accentColor,
            community.bannerColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                community.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.circle, color: AppColors.online, size: 9),
                  const SizedBox(width: 5),
                  Text(
                    '${Formatters.compact(community.onlineCount)} Online',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  const SizedBox(width: 14),
                  const Icon(Icons.people, color: Colors.white70, size: 12),
                  const SizedBox(width: 5),
                  Text(
                    '${Formatters.compact(community.memberCount)} Members',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 16, 6),
      child: Row(
        children: [
          const Icon(Icons.keyboard_arrow_down,
              color: AppColors.textMuted, size: 16),
          const SizedBox(width: 4),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChannelTile extends StatelessWidget {
  const _ChannelTile({required this.channel, required this.onTap});

  final ChannelEntity channel;
  final VoidCallback onTap;

  IconData get _icon => switch (channel.type) {
        ChannelType.text => Icons.tag,
        ChannelType.voice => Icons.volume_up,
        ChannelType.announcement => Icons.campaign,
      };

  @override
  Widget build(BuildContext context) {
    final highlighted = channel.unread;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        child: Row(
          children: [
            Icon(_icon,
                color: highlighted
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
                size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                channel.name,
                style: TextStyle(
                  color: highlighted
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                  fontWeight:
                      highlighted ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 15.5,
                ),
              ),
            ),
            if (channel.type == ChannelType.voice && channel.connectedCount > 0)
              Text(
                '${channel.connectedCount}',
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 12),
              ),
            if (highlighted)
              Container(
                height: 8,
                width: 8,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

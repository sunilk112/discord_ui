import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/discord_avatar.dart';
import '../../../chat/domain/entities/conversation_entity.dart';
import '../../../chat/presentation/providers/chat_providers.dart';

/// Direct-messages home: search bar, quick shortcuts and the conversation list.
class DmListView extends ConsumerWidget {
  const DmListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SearchBar(),
        const _QuickShortcuts(),
        conversationsAsync.maybeWhen(
          data: (conversations) => _ActiveNowRow(
            conversations: conversations
                .where((c) =>
                    !c.isGroup && c.status == PresenceStatus.online)
                .toList(),
            onTap: (id) => context.push(AppRoutes.chatWith(id)),
          ),
          orElse: () => const SizedBox.shrink(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Text(
            'DIRECT MESSAGES',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Expanded(
          child: conversationsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.blurple),
            ),
            error: (e, _) => const Center(
              child: Text('Failed to load chats',
                  style: TextStyle(color: AppColors.textMuted)),
            ),
            data: (conversations) => ListView.builder(
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: conversations.length,
              itemBuilder: (_, i) => _ConversationTile(
                conversation: conversations[i],
                onTap: () =>
                    context.push(AppRoutes.chatWith(conversations[i].id)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.backgroundTertiary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: AppColors.textMuted, size: 20),
            SizedBox(width: 10),
            Text('Search',
                style: TextStyle(color: AppColors.textMuted, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class _QuickShortcuts extends StatelessWidget {
  const _QuickShortcuts();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.group, 'Friends'),
      (Icons.forum, 'Nitro'),
      (Icons.tag, 'Threads'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          for (final (icon, label) in items)
            ListTile(
              dense: true,
              leading: Icon(icon, color: AppColors.textSecondary),
              title: Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500)),
              onTap: () {},
            ),
        ],
      ),
    );
  }
}

class _ActiveNowRow extends StatelessWidget {
  const _ActiveNowRow({required this.conversations, required this.onTap});

  final List<ConversationEntity> conversations;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    if (conversations.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Text(
            'ACTIVE NOW',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: conversations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = conversations[i];
              return GestureDetector(
                onTap: () => onTap(c.id),
                child: SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      DiscordAvatar(
                        name: c.name,
                        size: 56,
                        status: c.status,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.name.split(' ').first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation, required this.onTap});

  final ConversationEntity conversation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasUnread = conversation.unreadCount > 0;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: DiscordAvatar(
        name: conversation.name,
        size: 46,
        status: conversation.isGroup ? null : conversation.status,
      ),
      title: Text(
        conversation.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: hasUnread ? AppColors.textPrimary : AppColors.textSecondary,
          fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        conversation.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: hasUnread ? AppColors.textSecondary : AppColors.textMuted,
          fontSize: 13.5,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            Formatters.timeAgo(conversation.lastMessageAt),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 6),
          if (hasUnread)
            Container(
              padding: const EdgeInsets.all(6),
              constraints: const BoxConstraints(minWidth: 22),
              decoration: const BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${conversation.unreadCount}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            )
          else
            const SizedBox(height: 22),
        ],
      ),
    );
  }
}

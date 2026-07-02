import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/discord_avatar.dart';
import '../../domain/entities/friend_entity.dart';

/// A single friend / request row with contextual trailing actions.
class FriendTile extends StatelessWidget {
  const FriendTile({
    super.key,
    required this.friend,
    required this.onAccept,
    required this.onRemove,
    required this.onMessage,
  });

  final FriendEntity friend;
  final VoidCallback onAccept;
  final VoidCallback onRemove;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: DiscordAvatar(name: friend.name, size: 44, status: friend.status),
      title: Text(
        friend.name,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        friend.subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      ),
      trailing: _buildTrailing(),
    );
  }

  Widget _buildTrailing() {
    switch (friend.relation) {
      case FriendRelation.incomingRequest:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CircleAction(
              icon: Icons.check,
              color: AppColors.success,
              onTap: onAccept,
            ),
            const SizedBox(width: 10),
            _CircleAction(
              icon: Icons.close,
              color: AppColors.danger,
              onTap: onRemove,
            ),
          ],
        );
      case FriendRelation.outgoingRequest:
        return _CircleAction(
          icon: Icons.close,
          color: AppColors.textMuted,
          onTap: onRemove,
        );
      case FriendRelation.friend:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CircleAction(
              icon: Icons.chat_bubble,
              color: AppColors.textSecondary,
              onTap: onMessage,
            ),
            const SizedBox(width: 10),
            _CircleAction(
              icon: Icons.more_vert,
              color: AppColors.textSecondary,
              onTap: onRemove,
            ),
          ],
        );
      case FriendRelation.blocked:
        return const SizedBox.shrink();
    }
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        width: 38,
        decoration: const BoxDecoration(
          color: AppColors.backgroundTertiary,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

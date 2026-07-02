import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/discord_avatar.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/reaction_entity.dart';

/// Discord-style full-width message row. When [grouped] is true the avatar and
/// header are hidden (consecutive message from the same author).
class MessageTile extends StatelessWidget {
  const MessageTile({
    super.key,
    required this.message,
    this.grouped = false,
    this.onLongPress,
    this.onReactionTap,
  });

  final MessageEntity message;
  final bool grouped;

  /// Invoked on long-press (used to open the emoji picker).
  final VoidCallback? onLongPress;

  /// Invoked when an existing reaction chip is tapped.
  final ValueChanged<String>? onReactionTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onLongPress: onLongPress,
      child: Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: grouped ? 2 : 12,
        bottom: 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: grouped
                ? null
                : DiscordAvatar(name: message.authorName, size: 40),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!grouped)
                  Row(
                    children: [
                      Text(
                        message.authorName,
                        style: TextStyle(
                          color: message.isMine
                              ? AppColors.blurpleLight
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Formatters.clock(message.sentAt),
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                if (!grouped) const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        message.content,
                        style: TextStyle(
                          color: message.pending
                              ? AppColors.textMuted
                              : AppColors.textSecondary,
                          fontSize: 15,
                          height: 1.35,
                        ),
                      ),
                    ),
                    if (message.pending)
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(
                          Icons.schedule,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
                if (message.reactions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final r in message.reactions)
                          _ReactionChip(
                            reaction: r,
                            onTap: () => onReactionTap?.call(r.emoji),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({required this.reaction, required this.onTap});

  final ReactionEntity reaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final mine = reaction.reactedByMe;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: mine ? AppColors.mention : AppColors.backgroundInput,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: mine ? AppColors.blurple : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(reaction.emoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 5),
            Text(
              '${reaction.count}',
              style: TextStyle(
                color: mine ? AppColors.textPrimary : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

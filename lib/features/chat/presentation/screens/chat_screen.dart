import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/discord_avatar.dart';
import '../../domain/entities/message_entity.dart';
import '../providers/chat_providers.dart';
import '../providers/messages_controller.dart';
import '../widgets/message_tile.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _inputController.addListener(() {
      final can = _inputController.text.trim().isNotEmpty;
      if (can != _canSend) setState(() => _canSend = can);
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _inputController.text;
    if (text.trim().isEmpty) return;
    _inputController.clear();
    await ref
        .read(messagesControllerProvider(widget.conversationId).notifier)
        .send(text);
    _scrollToBottom();
  }

  Future<void> _openReactionPicker(String messageId) async {
    const quickEmojis = ['👍', '❤️', '😂', '🔥', '🎉', '😮', '😢', '🙌'];
    final emoji = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.backgroundCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 14),
                child: Text(
                  'React',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in quickEmojis)
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx, e),
                      child: Container(
                        height: 52,
                        width: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundInput,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(e, style: const TextStyle(fontSize: 26)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (emoji != null && mounted) {
      await ref
          .read(messagesControllerProvider(widget.conversationId).notifier)
          .toggleReaction(messageId, emoji);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync =
        ref.watch(messagesControllerProvider(widget.conversationId));
    final conversationAsync =
        ref.watch(conversationByIdProvider(widget.conversationId));
    final conversation = conversationAsync.asData?.value;

    ref.listen(messagesControllerProvider(widget.conversationId), (_, _) {
      _scrollToBottom();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundSecondary,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            DiscordAvatar(
              name: conversation?.name ?? 'Chat',
              size: 34,
              status: conversation?.status,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    conversation?.name ?? 'Chat',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    (conversation?.status == PresenceStatus.online)
                        ? 'Active now'
                        : 'Tap to view profile',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: const [
          Icon(Icons.call_outlined, color: AppColors.textSecondary),
          SizedBox(width: 20),
          Icon(Icons.videocam_outlined, color: AppColors.textSecondary),
          SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.blurple),
              ),
              error: (e, _) => const Center(
                child: Text(
                  'Could not load messages',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return _EmptyConversation(name: conversation?.name ?? '');
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final m = messages[i];
                    final grouped = _isGrouped(messages, i);
                    final showDate = _needsDateSeparator(messages, i);
                    return Column(
                      children: [
                        if (showDate) _DateSeparator(date: m.sentAt),
                        MessageTile(
                          message: m,
                          grouped: grouped && !showDate,
                          onLongPress: () => _openReactionPicker(m.id),
                          onReactionTap: (emoji) => ref
                              .read(messagesControllerProvider(
                                      widget.conversationId)
                                  .notifier)
                              .toggleReaction(m.id, emoji),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          _Composer(
            controller: _inputController,
            canSend: _canSend,
            onSend: _send,
          ),
        ],
      ),
    );
  }

  bool _isGrouped(List<MessageEntity> messages, int i) {
    if (i == 0) return false;
    final prev = messages[i - 1];
    final curr = messages[i];
    return prev.authorId == curr.authorId &&
        curr.sentAt.difference(prev.sentAt).inMinutes < 5;
  }

  bool _needsDateSeparator(List<MessageEntity> messages, int i) {
    if (i == 0) return true;
    final prev = messages[i - 1].sentAt;
    final curr = messages[i].sentAt;
    return prev.year != curr.year ||
        prev.month != curr.month ||
        prev.day != curr.day;
  }
}

/// Centered pill marking the start of a new day in the message log.
class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date});

  final DateTime date;

  String get _label {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final that = DateTime(date.year, date.month, date.day);
    final diff = today.difference(that).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.divider)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              _label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const Expanded(child: Divider(color: AppColors.divider)),
        ],
      ),
    );
  }
}

class _EmptyConversation extends StatelessWidget {
  const _EmptyConversation({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DiscordAvatar(name: name.isEmpty ? '?' : name, size: 72),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'This is the beginning of your conversation.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.canSend,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool canSend;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.backgroundInput,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.add_circle,
                    color: AppColors.textMuted, size: 26),
                onPressed: () {},
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 5,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 15),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    hintText: 'Message',
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: canSend
                    ? IconButton(
                        key: const ValueKey('send'),
                        icon: const Icon(Icons.send_rounded,
                            color: AppColors.blurple, size: 24),
                        onPressed: onSend,
                      )
                    : Row(
                        key: const ValueKey('actions'),
                        children: const [
                          Icon(Icons.mic_none_rounded,
                              color: AppColors.textMuted, size: 24),
                          SizedBox(width: 12),
                          Icon(Icons.emoji_emotions_outlined,
                              color: AppColors.textMuted, size: 24),
                          SizedBox(width: 8),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

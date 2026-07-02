import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/friend_entity.dart';
import '../providers/friends_providers.dart';
import '../widgets/friend_tile.dart';

/// Friends hub with Online / All / Pending tabs.
class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendsAsync = ref.watch(friendsControllerProvider);
    final pending = ref.watch(pendingRequestCountProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.backgroundSecondary,
        appBar: AppBar(
          backgroundColor: AppColors.backgroundSecondary,
          title: Row(
            children: const [
              Icon(Icons.people_alt, color: AppColors.textSecondary, size: 22),
              SizedBox(width: 10),
              Text('Friends',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          actions: const [
            Icon(Icons.person_add_alt_1, color: AppColors.textSecondary),
            SizedBox(width: 16),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.blurple,
              indicatorWeight: 3,
              labelColor: AppColors.textPrimary,
              unselectedLabelColor: AppColors.textMuted,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: [
                const Tab(text: 'Online'),
                const Tab(text: 'All'),
                Tab(
                  child: Row(
                    children: [
                      const Text('Pending'),
                      if (pending > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                          child: Text('$pending',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        body: friendsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.blurple),
          ),
          error: (e, _) => const Center(
            child: Text('Could not load friends',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          data: (friends) {
            final online = friends
                .where((f) =>
                    f.relation == FriendRelation.friend && f.isOnline)
                .toList();
            final all = friends
                .where((f) => f.relation == FriendRelation.friend)
                .toList();
            final pendingList = friends
                .where((f) =>
                    f.relation == FriendRelation.incomingRequest ||
                    f.relation == FriendRelation.outgoingRequest)
                .toList();

            return TabBarView(
              children: [
                _FriendList(
                  friends: online,
                  emptyLabel: 'No one is online right now.',
                  ref: ref,
                ),
                _FriendList(
                  friends: all,
                  emptyLabel: 'Add some friends to get started!',
                  ref: ref,
                ),
                _FriendList(
                  friends: pendingList,
                  emptyLabel: 'No pending requests.',
                  ref: ref,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FriendList extends StatelessWidget {
  const _FriendList({
    required this.friends,
    required this.emptyLabel,
    required this.ref,
  });

  final List<FriendEntity> friends;
  final String emptyLabel;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    if (friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sentiment_satisfied_alt,
                color: AppColors.textMuted, size: 56),
            const SizedBox(height: 12),
            Text(emptyLabel,
                style: const TextStyle(color: AppColors.textMuted)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: friends.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              '${friends.length} ${friends.length == 1 ? "RESULT" : "RESULTS"}',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          );
        }
        final friend = friends[i - 1];
        final controller = ref.read(friendsControllerProvider.notifier);
        return FriendTile(
          friend: friend,
          onAccept: () => controller.accept(friend.id),
          onRemove: () => controller.remove(friend.id),
          onMessage: () => context.push(AppRoutes.chatWith(friend.id)),
        );
      },
    );
  }
}

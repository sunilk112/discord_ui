import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../community/domain/entities/community_entity.dart';
import '../../../community/presentation/community_colors_x.dart';
import '../../../community/presentation/providers/community_providers.dart';

/// The vertical server rail on the left edge — Direct Messages button, joined
/// community icons, and add/explore actions.
class ServerRail extends ConsumerWidget {
  const ServerRail({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedCommunityIdProvider);
    final joinedAsync = ref.watch(joinedCommunitiesProvider);

    return Container(
      width: 72,
      color: AppColors.backgroundTertiary,
      child: SafeArea(
        right: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            _RailButton(
              selected: selectedId == null,
              onTap: () =>
                  ref.read(selectedCommunityIdProvider.notifier).select(null),
              background:
                  selectedId == null ? AppColors.blurple : AppColors.background,
              child: Icon(
                Icons.forum_rounded,
                color: selectedId == null ? Colors.white : AppColors.blurple,
                size: 26,
              ),
            ),
            const _RailDivider(),
            joinedAsync.maybeWhen(
              data: (communities) => Column(
                children: [
                  for (final c in communities)
                    _ServerIcon(
                      community: c,
                      selected: selectedId == c.id,
                      onTap: () => ref
                          .read(selectedCommunityIdProvider.notifier)
                          .select(c.id),
                    ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
            _RailButton(
              onTap: onExplore,
              background: AppColors.background,
              child: const Icon(Icons.add, color: AppColors.online, size: 26),
            ),
            _RailButton(
              onTap: onExplore,
              background: AppColors.background,
              child:
                  const Icon(Icons.explore, color: AppColors.online, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServerIcon extends StatelessWidget {
  const _ServerIcon({
    required this.community,
    required this.selected,
    required this.onTap,
  });

  final CommunityEntity community;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        // Selection / unread pill indicator.
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 6),
          height: selected ? 40 : (community.unread ? 8 : 0),
          width: 4,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.horizontal(right: Radius.circular(4)),
          ),
        ),
        _RailButton(
          selected: selected,
          background: community.accentColor,
          onTap: onTap,
          child: Text(
            community.iconLabel,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.child,
    required this.onTap,
    this.selected = false,
    this.background = AppColors.background,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool selected;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 48,
            width: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(selected ? 16 : 24),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _RailDivider extends StatelessWidget {
  const _RailDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      width: 32,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../community/presentation/providers/community_providers.dart';
import '../../../community/presentation/screens/community_screen.dart';
import '../../../friends/presentation/screens/friends_screen.dart';
import '../widgets/channel_list_view.dart';
import '../widgets/dm_list_view.dart';
import '../widgets/profile_view.dart';
import '../widgets/server_rail.dart';

/// The main authenticated surface. Hosts the server rail + content (Messages),
/// the Discover tab and the profile tab behind a bottom navigation bar.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;

  void _goToTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      body: IndexedStack(
        index: _tab,
        children: [
          _MessagesTab(onExplore: () => _goToTab(2)),
          const FriendsScreen(),
          const CommunityScreen(),
          const ProfileView(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        index: _tab,
        onChanged: _goToTab,
      ),
    );
  }
}

/// Server rail + (DM list OR selected-community channel list).
class _MessagesTab extends ConsumerWidget {
  const _MessagesTab({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedCommunityIdProvider);
    final joined = ref.watch(joinedCommunitiesProvider).asData?.value ?? [];
    final selected = selectedId == null
        ? null
        : joined.where((c) => c.id == selectedId).firstOrNull;

    return Row(
      children: [
        ServerRail(onExplore: onExplore),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.backgroundSecondary,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(18)),
            ),
            clipBehavior: Clip.antiAlias,
            child: selected == null
                ? const _DmHomeContent()
                : ChannelListView(community: selected),
          ),
        ),
      ],
    );
  }
}

class _DmHomeContent extends StatelessWidget {
  const _DmHomeContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 6),
            child: Row(
              children: [
                Text(
                  'Messages',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Spacer(),
                Icon(Icons.person_add_alt_1_outlined,
                    color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
        Expanded(child: DmListView()),
      ],
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.backgroundTertiary,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: Colors.transparent,
            indicatorColor: AppColors.blurple.withValues(alpha: 0.18),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: states.contains(WidgetState.selected)
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
              ),
            ),
          ),
          child: NavigationBar(
            height: 64,
            selectedIndex: index,
            onDestinationSelected: onChanged,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.forum_outlined, color: AppColors.textMuted),
                selectedIcon: Icon(Icons.forum, color: AppColors.textPrimary),
                label: 'Messages',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_alt_outlined,
                    color: AppColors.textMuted),
                selectedIcon:
                    Icon(Icons.people_alt, color: AppColors.textPrimary),
                label: 'Friends',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined, color: AppColors.textMuted),
                selectedIcon:
                    Icon(Icons.explore, color: AppColors.textPrimary),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline, color: AppColors.textMuted),
                selectedIcon: Icon(Icons.person, color: AppColors.textPrimary),
                label: 'You',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

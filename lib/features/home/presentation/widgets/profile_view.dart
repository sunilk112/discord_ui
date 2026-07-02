import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/discord_avatar.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

/// "You" tab — profile header, status and account actions including sign out.
class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    return ListView(
      children: [
        Container(
          height: 110,
          decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        ),
        Transform.translate(
          offset: const Offset(0, -44),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: DiscordAvatar(
                  name: user?.username ?? 'User',
                  size: 88,
                  status: PresenceStatus.online,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user?.username ?? 'Guest',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                user?.handle ?? '',
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -28),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _StatusCard(email: user?.email ?? ''),
                const SizedBox(height: 16),
                const _SettingsGroup(
                  items: [
                    (Icons.account_circle_outlined, 'Account'),
                    (Icons.shield_outlined, 'Privacy & Safety'),
                    (Icons.notifications_none, 'Notifications'),
                    (Icons.brush_outlined, 'Appearance'),
                  ],
                ),
                const SizedBox(height: 16),
                const _SettingsGroup(
                  items: [
                    (Icons.help_outline, 'Support'),
                    (Icons.info_outline, 'About'),
                  ],
                ),
                const SizedBox(height: 16),
                _SignOutButton(
                  onTap: () => _confirmSignOut(context, ref),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        title: const Text('Log Out',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log Out',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.circle, color: AppColors.online, size: 12),
          const SizedBox(width: 10),
          const Text('Online',
              style: TextStyle(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
          const Spacer(),
          Flexible(
            child: Text(
              email,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.items});

  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              leading: Icon(items[i].$1, color: AppColors.textSecondary),
              title: Text(items[i].$2,
                  style: const TextStyle(color: AppColors.textPrimary)),
              trailing: const Icon(Icons.chevron_right,
                  color: AppColors.textMuted, size: 20),
              onTap: () {},
            ),
            if (i != items.length - 1)
              const Divider(indent: 56, height: 1),
          ],
        ],
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: AppColors.backgroundCard,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.logout, color: AppColors.danger, size: 20),
        label: const Text('Log Out',
            style: TextStyle(
                color: AppColors.danger, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

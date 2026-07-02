import 'package:flutter/material.dart';

import '../domain/presence_status.dart';
import '../theme/app_colors.dart';

// Re-export so existing UI widgets that import the avatar keep getting the enum.
export '../domain/presence_status.dart';

extension PresenceStatusColor on PresenceStatus {
  Color get color => switch (this) {
        PresenceStatus.online => AppColors.online,
        PresenceStatus.idle => AppColors.idle,
        PresenceStatus.dnd => AppColors.dnd,
        PresenceStatus.offline => AppColors.offline,
      };
}

/// Circular avatar that renders initials over a deterministic brand color,
/// with an optional presence indicator — used for users and DMs everywhere.
class DiscordAvatar extends StatelessWidget {
  const DiscordAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.status,
    this.color,
    this.imageUrl,
  });

  final String name;
  final double size;
  final PresenceStatus? status;
  final Color? color;
  final String? imageUrl;

  static const _palette = [
    Color(0xFF5865F2),
    Color(0xFFEB459E),
    Color(0xFF57F287),
    Color(0xFFFEE75C),
    Color(0xFFED4245),
    Color(0xFF9B59B6),
    Color(0xFF1ABC9C),
  ];

  Color get _bgColor {
    if (color != null) return color!;
    if (name.isEmpty) return _palette.first;
    return _palette[name.codeUnitAt(0) % _palette.length];
  }

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final indicatorSize = size * 0.32;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: _bgColor,
              shape: BoxShape.circle,
              image: imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(imageUrl!), fit: BoxFit.cover)
                  : null,
            ),
            alignment: Alignment.center,
            child: imageUrl == null
                ? Text(
                    _initials,
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: size * 0.38,
                    ),
                  )
                : null,
          ),
          if (status != null)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: indicatorSize + 4,
                height: indicatorSize + 4,
                decoration: const BoxDecoration(
                  color: AppColors.backgroundSecondary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: indicatorSize,
                  height: indicatorSize,
                  decoration: BoxDecoration(
                    color: status!.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

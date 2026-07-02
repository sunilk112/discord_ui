import 'package:flutter/material.dart';

/// Discord-inspired color palette.
///
/// Names follow Discord's design-token vocabulary so the values are easy to
/// reason about and tweak in one place.
class AppColors {
  AppColors._();

  // Brand
  static const Color blurple = Color(0xFF5865F2);
  static const Color blurpleDark = Color(0xFF4752C4);
  static const Color blurpleLight = Color(0xFF7289DA);

  // Surfaces (dark theme)
  static const Color background = Color(0xFF313338); // primary chat area
  static const Color backgroundSecondary = Color(0xFF2B2D31); // channel list
  static const Color backgroundTertiary = Color(0xFF1E1F22); // server rail
  static const Color backgroundFloating = Color(0xFF111214); // modals, tooltips
  static const Color backgroundInput = Color(0xFF383A40);
  static const Color backgroundCard = Color(0xFF232428);

  // Text
  static const Color textPrimary = Color(0xFFF2F3F5);
  static const Color textSecondary = Color(0xFFB5BAC1);
  static const Color textMuted = Color(0xFF949BA4);
  static const Color textLink = Color(0xFF00A8FC);

  // Status
  static const Color online = Color(0xFF23A55A);
  static const Color idle = Color(0xFFF0B232);
  static const Color dnd = Color(0xFFF23F42);
  static const Color offline = Color(0xFF80848E);

  // Feedback
  static const Color danger = Color(0xFFDA373C);
  static const Color success = Color(0xFF248046);

  // Misc
  static const Color divider = Color(0xFF3F4147);
  static const Color hover = Color(0xFF35373C);
  static const Color mention = Color(0x335865F2);
  static const Color white = Color(0xFFFFFFFF);

  /// Branded gradient used on splash / auth hero areas.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5865F2), Color(0xFF404EED)],
  );

  /// Softer brand wash for surfaces (banners, headers).
  static const LinearGradient brandGradientSoft = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF5865F2), Color(0xFF3C45A5)],
  );

  /// Subtle elevation shadow used on cards / floating surfaces.
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}

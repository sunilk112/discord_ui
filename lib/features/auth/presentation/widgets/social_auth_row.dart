import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Row of social / alternative sign-in options (visual only in this demo).
class SocialAuthRow extends StatelessWidget {
  const SocialAuthRow({super.key, this.onTap});

  final ValueChanged<String>? onTap;

  @override
  Widget build(BuildContext context) {
    const providers = [
      (Icons.g_mobiledata_rounded, 'Google', Color(0xFFEA4335)),
      (Icons.apple, 'Apple', AppColors.textPrimary),
      (Icons.qr_code_rounded, 'QR', AppColors.blurpleLight),
    ];
    return Row(
      children: [
        for (final (icon, label, color) in providers) ...[
          Expanded(
            child: _SocialButton(
              icon: icon,
              iconColor: color,
              label: label,
              onTap: () => onTap?.call(label),
            ),
          ),
          if (label != 'QR') const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundCard,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 26),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "OR" divider with a centered label.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, this.label = 'OR'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.divider)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.divider)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:personal_vault/app/theme/app_colors.dart';

/// The Lumizec vault shield icon — used in onboarding, lock screen, and branding.
class VaultIcon extends StatelessWidget {
  const VaultIcon({
    super.key,
    this.size = 80,
    this.showGlow = false,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.25),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.4),
                  blurRadius: size * 0.4,
                  spreadRadius: size * 0.05,
                ),
              ]
            : null,
      ),
      child: Icon(
        Icons.shield_rounded,
        size: size * 0.5,
        color: Colors.white,
      ),
    );
  }
}

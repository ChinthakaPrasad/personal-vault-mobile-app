import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/shared/widgets/gradient_button.dart';

class BiometricSetupScreen extends StatelessWidget {
  const BiometricSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go(RouteNames.createMasterPassword),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: Column(
            children: [
              const Spacer(),

              // ── Icon ──────────────────────────────────────────────
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.fingerprint_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // ── Title ─────────────────────────────────────────────
              Text(
                'Enable Biometric\nUnlock',
                style: AppTypography.displayMedium.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Use your fingerprint, Face ID, or device passcode\n'
                'for quick and secure vault access.',
                style: AppTypography.bodyLarge.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppSpacing.sectionGap),

              // ── Benefits ──────────────────────────────────────────
              _BiometricBenefit(
                icon: Icons.speed_rounded,
                text: 'Instant unlock without typing your password',
                isDark: isDark,
              ),
              const SizedBox(height: AppSpacing.md),
              _BiometricBenefit(
                icon: Icons.security_rounded,
                text: 'Your master password is still required periodically',
                isDark: isDark,
              ),
              const SizedBox(height: AppSpacing.md),
              _BiometricBenefit(
                icon: Icons.devices_rounded,
                text: 'Secured by your device\'s hardware',
                isDark: isDark,
              ),

              const Spacer(flex: 2),

              // ── Actions ───────────────────────────────────────────
              GradientButton(
                text: 'Enable Biometrics',
                icon: Icons.fingerprint_rounded,
                onPressed: () {
                  // TODO: Stage 4 — trigger native biometric enrollment,
                  //   create biometric-bound key, wrap DEK.
                  context.go(RouteNames.dashboard);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: TextButton(
                  onPressed: () {
                    context.go(RouteNames.dashboard);
                  },
                  child: Text(
                    'Skip for now',
                    style: AppTypography.labelLarge.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _BiometricBenefit extends StatelessWidget {
  const _BiometricBenefit({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  final IconData icon;
  final String text;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.success,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

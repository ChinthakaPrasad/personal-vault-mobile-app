import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/constants/app_constants.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/shared/widgets/gradient_button.dart';
import 'package:personal_vault/shared/widgets/vault_icon.dart';
import 'package:personal_vault/features/onboarding/presentation/widgets/feature_card.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
    );
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 1, curve: Curves.easeOutCubic),
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: FadeTransition(
            opacity: _fadeIn,
            child: SlideTransition(
              position: _slideUp,
              child: Column(
                children: [
                  // ── Scrollable content ────────────────────────────
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          const SizedBox(height: AppSpacing.xxxl),

                          // ── Logo & Title ──────────────────────────
                          const VaultIcon(size: 88, showGlow: true),
                          const SizedBox(height: AppSpacing.xxl),
                          Text(
                            AppConstants.appName,
                            style: AppTypography.displayLarge.copyWith(
                              color: context.colorScheme.onSurface,
                              fontWeight: FontWeight.w300,
                              letterSpacing: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'by Lumi',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: context.colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                TextSpan(
                                  text: 'zec',
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Your secrets, encrypted on your device.\nNo servers. No tracking. Zero knowledge.',
                            style: AppTypography.bodyLarge.copyWith(
                              color: context.isDarkMode
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                              height: 1.6,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: AppSpacing.sectionGap),

                          // ── Feature highlights ────────────────────
                          const FeatureCard(
                            icon: Icons.lock_rounded,
                            title: 'Military-Grade Encryption',
                            subtitle: 'AES-256 encryption keeps your data secure',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const FeatureCard(
                            icon: Icons.wifi_off_rounded,
                            title: 'Completely Offline',
                            subtitle: 'Your vault never touches the internet',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const FeatureCard(
                            icon: Icons.fingerprint_rounded,
                            title: 'Biometric Unlock',
                            subtitle: 'Face ID, Touch ID, and fingerprint supported',
                          ),

                          const SizedBox(height: AppSpacing.sectionGap),
                        ],
                      ),
                    ),
                  ),

                  // ── Fixed bottom CTA ──────────────────────────────
                  GradientButton(
                    text: 'Create Your Vault',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () {
                      context.go(RouteNames.createMasterPassword);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Version ${AppConstants.appVersion}',
                    style: AppTypography.labelSmall.copyWith(
                      color: context.isDarkMode
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

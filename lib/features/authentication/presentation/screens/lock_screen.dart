import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/shared/widgets/gradient_button.dart';
import 'package:personal_vault/shared/widgets/vault_icon.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController
      ..clear()
      ..dispose();
    super.dispose();
  }

  String? _errorMessage;

  Future<void> _unlock() async {
    if (_passwordController.text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final success = await ref
        .read(vaultStateProvider.notifier)
        .unlock(_passwordController.text);

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        context.go(RouteNames.dashboard);
      } else {
        setState(() => _errorMessage = 'Incorrect password');
        _passwordController.clear();
      }
    }
  }

  Future<void> _biometricUnlock() async {
    // TODO: Stage 4 — trigger biometric prompt, unwrap DEK
    //   from biometric-bound key, open DB.
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      setState(() => _isLoading = false);
      context.go(RouteNames.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // ── Logo ──────────────────────────────────────────────
              const VaultIcon(size: 72, showGlow: true),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Welcome Back',
                style: AppTypography.displaySmall.copyWith(
                  color: context.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Enter your master password to unlock',
                style: AppTypography.bodyMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),

              const Spacer(),

              // ── Password field ────────────────────────────────────
              TextFormField(
                controller: _passwordController,
                obscureText: _obscure,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.go,
                onFieldSubmitted: (_) => _unlock(),
                decoration: InputDecoration(
                  hintText: 'Master password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),


              if (_errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _errorMessage!,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),

              // ── Unlock button ─────────────────────────────────────
              GradientButton(
                text: 'Unlock Vault',
                icon: Icons.lock_open_rounded,
                isLoading: _isLoading,
                onPressed: _unlock,
              ),

              const SizedBox(height: AppSpacing.lg),

              // ── Biometric shortcut ────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _biometricUnlock,
                  icon: const Icon(Icons.fingerprint_rounded),
                  label: const Text('Use Biometrics'),
                ),
              ),

              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/shared/widgets/gradient_button.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

class RecoveryKeyScreen extends ConsumerStatefulWidget {
  const RecoveryKeyScreen({super.key});

  @override
  ConsumerState<RecoveryKeyScreen> createState() => _RecoveryKeyScreenState();
}

class _RecoveryKeyScreenState extends ConsumerState<RecoveryKeyScreen> {
  bool _hasCopied = false;
  bool _hasConfirmed = false;

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultStateProvider);
    final recoveryDisplay =
        vaultState.creationResult?.recoveryKeyDisplay ?? '---';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Key'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.xl),

                      // Warning banner
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.warning.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.warning,
                              size: 24,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'This is your ONLY way to recover your vault '
                                'if you forget your master password. '
                                'Write it down and store it somewhere safe.',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      Text(
                        'Your Recovery Key',
                        style: AppTypography.headlineMedium.copyWith(
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Recovery key display
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? AppColors.darkSurfaceVariant
                              : AppColors.lightSurfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: context.colorScheme.outline.withOpacity(0.3),
                          ),
                        ),
                        child: SelectableText(
                          recoveryDisplay,
                          style: AppTypography.titleMedium.copyWith(
                            fontFamily: 'monospace',
                            color: context.colorScheme.primary,
                            letterSpacing: 1.2,
                            height: 1.8,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // Copy button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: recoveryDisplay));
                            setState(() => _hasCopied = true);
                            context.showSnackBar(
                              'Recovery key copied to clipboard',
                            );
                          },
                          icon: Icon(
                            _hasCopied
                                ? Icons.check_rounded
                                : Icons.copy_rounded,
                          ),
                          label: Text(
                            _hasCopied ? 'Copied!' : 'Copy to Clipboard',
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.sectionGap),

                      // Confirmation checkbox
                      CheckboxListTile(
                        value: _hasConfirmed,
                        onChanged: (v) =>
                            setState(() => _hasConfirmed = v ?? false),
                        title: Text(
                          'I have saved my recovery key in a safe place',
                          style: AppTypography.bodyMedium.copyWith(
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),

              GradientButton(
                text: 'Continue to Vault',
                icon: Icons.arrow_forward_rounded,
                onPressed: _hasConfirmed
                    ? () {
                        ref
                            .read(vaultStateProvider.notifier)
                            .clearCreationResult();
                        context.go(RouteNames.dashboard);
                      }
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

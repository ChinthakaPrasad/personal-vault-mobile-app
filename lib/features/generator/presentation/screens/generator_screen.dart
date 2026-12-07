import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/features/authentication/services/clipboard_clear_service.dart';
import 'package:personal_vault/features/settings/presentation/providers/security_settings_provider.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/core/constants/app_constants.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/features/generator/domain/password_generator.dart';
import 'package:personal_vault/shared/widgets/password_strength_indicator.dart';

class GeneratorScreen extends ConsumerStatefulWidget {
  const GeneratorScreen({super.key});

  @override
  ConsumerState<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends ConsumerState<GeneratorScreen> {
  var _options = const PasswordGeneratorOptions();
  late String _password;

  @override
  void initState() {
    super.initState();
    _password = PasswordGenerator.generate(_options);
  }

  void _regenerate() {
    setState(() {
      _password = PasswordGenerator.generate(_options);
    });
  }

  void _updateOptions(PasswordGeneratorOptions newOptions) {
    final hasAnyCharSet = newOptions.uppercase ||
        newOptions.lowercase ||
        newOptions.numbers ||
        newOptions.symbols;
    if (!hasAnyCharSet) return;

    setState(() {
      _options = newOptions;
      _password = PasswordGenerator.generate(_options);
    });
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _password));
    final clearSeconds =
        ref.read(securitySettingsProvider)?.clipboardClearSeconds ?? 30;
    if (clearSeconds > 0) {
      ClipboardClearService.scheduleClean(clearSeconds);
    }
    if (mounted) {
      context.showSnackBar('Password copied to clipboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final strength = estimatePasswordStrength(_password);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Password Generator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.xl),

            // Generated password display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurfaceVariant,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                ),
              ),
              child: Column(
                children: [
                  SelectableText(
                    _password,
                    style: AppTypography.titleLarge.copyWith(
                      fontFamily: 'monospace',
                      color: context.colorScheme.onSurface,
                      letterSpacing: 1.2,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PasswordStrengthIndicator(strength: strength),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.copy_rounded,
                    label: 'Copy',
                    onTap: _copyToClipboard,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.refresh_rounded,
                    label: 'Regenerate',
                    onTap: _regenerate,
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sectionGap),

            // Length slider
            Text(
              'Length',
              style: AppTypography.titleMedium.copyWith(
                color: context.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Text(
                  '${_options.length}',
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(
                  child: Slider(
                    value: _options.length.toDouble(),
                    min: AppConstants.minPasswordLength.toDouble(),
                    max: AppConstants.maxPasswordLength.toDouble(),
                    divisions: AppConstants.maxPasswordLength -
                        AppConstants.minPasswordLength,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      _updateOptions(
                        _options.copyWith(length: val.round()),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Character set toggles
            Text(
              'Characters',
              style: AppTypography.titleMedium.copyWith(
                color: context.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            _CharToggle(
              label: 'Uppercase (A-Z)',
              value: _options.uppercase,
              onChanged: (v) =>
                  _updateOptions(_options.copyWith(uppercase: v)),
              isDark: isDark,
            ),
            _CharToggle(
              label: 'Lowercase (a-z)',
              value: _options.lowercase,
              onChanged: (v) =>
                  _updateOptions(_options.copyWith(lowercase: v)),
              isDark: isDark,
            ),
            _CharToggle(
              label: 'Numbers (0-9)',
              value: _options.numbers,
              onChanged: (v) =>
                  _updateOptions(_options.copyWith(numbers: v)),
              isDark: isDark,
            ),
            _CharToggle(
              label: 'Symbols (!@#\$%...)',
              value: _options.symbols,
              onChanged: (v) =>
                  _updateOptions(_options.copyWith(symbols: v)),
              isDark: isDark,
            ),

            const SizedBox(height: AppSpacing.giant),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CharToggle extends StatelessWidget {
  const _CharToggle({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
    );
  }
}

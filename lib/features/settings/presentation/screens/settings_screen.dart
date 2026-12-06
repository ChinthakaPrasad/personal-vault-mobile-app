import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/app/theme/theme_provider.dart';
import 'package:personal_vault/core/constants/app_constants.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';
import 'package:personal_vault/features/authentication/services/biometric_service.dart';
import 'package:personal_vault/features/settings/presentation/providers/security_settings_provider.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final themeMode = ref.watch(themeModeProvider);
    final secSettings = ref.watch(securitySettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: AppTypography.headlineMedium.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.lg,
        ),
        children: [
          // ── Security section ───────────────────────────────────────
          _SectionHeader(title: 'Security', isDark: isDark),
          const SizedBox(height: AppSpacing.sm),
          _SettingsTile(
            icon: Icons.lock_clock_rounded,
            title: 'Auto-lock',
            subtitle: _autoLockLabel(secSettings?.autoLockSeconds ?? 300),
            isDark: isDark,
            onTap: () => _showAutoLockPicker(context, ref, secSettings?.autoLockSeconds ?? 300),
          ),
          if (!kIsWeb)
            _SettingsTile(
              icon: Icons.fingerprint_rounded,
              title: 'Biometric unlock',
              subtitle: (secSettings?.biometricEnabled ?? false)
                  ? 'Enabled'
                  : 'Disabled',
              isDark: isDark,
              trailing: Switch(
                value: secSettings?.biometricEnabled ?? false,
                onChanged: (value) => _toggleBiometric(context, ref, value),
                activeColor: AppColors.primary,
              ),
            ),
          _SettingsTile(
            icon: Icons.content_copy_rounded,
            title: 'Clipboard auto-clear',
            subtitle: _clipboardLabel(secSettings?.clipboardClearSeconds ?? 30),
            isDark: isDark,
            onTap: () => _showClipboardClearPicker(context, ref, secSettings?.clipboardClearSeconds ?? 30),
          ),
          if (!kIsWeb)
            _SettingsTile(
              icon: Icons.screenshot_monitor_rounded,
              title: 'Block screenshots',
              subtitle: (secSettings?.screenshotBlock ?? true)
                  ? 'Enabled'
                  : 'Disabled',
              isDark: isDark,
              trailing: Switch(
                value: secSettings?.screenshotBlock ?? true,
                onChanged: (value) {
                  ref.read(securitySettingsProvider.notifier).setScreenshotBlock(value);
                },
                activeColor: AppColors.primary,
              ),
            ),
          _SettingsTile(
            icon: Icons.key_rounded,
            title: 'Change master password',
            isDark: isDark,
            onTap: () => context.go('/dashboard/settings/change-password'),
          ),
          _SettingsTile(
            icon: Icons.vpn_key_rounded,
            title: 'View recovery key',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 5 — requires current password, then shows key
            },
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // ── Appearance section ─────────────────────────────────────
          _SectionHeader(title: 'Appearance', isDark: isDark),
          const SizedBox(height: AppSpacing.sm),
          _SettingsTile(
            icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            title: 'Theme',
            subtitle: themeMode == ThemeMode.dark ? 'Dark' : 'Light',
            isDark: isDark,
            trailing: Switch(
              value: themeMode == ThemeMode.dark,
              onChanged: (value) {
                ref.read(themeModeProvider.notifier).toggleTheme();
              },
              activeColor: AppColors.primary,
            ),
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // ── Data section ───────────────────────────────────────────
          _SectionHeader(title: 'Data', isDark: isDark),
          const SizedBox(height: AppSpacing.sm),
          _SettingsTile(
            icon: Icons.backup_rounded,
            title: 'Export backup',
            subtitle: 'Create encrypted backup file',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 6 — encrypted backup export
            },
          ),
          _SettingsTile(
            icon: Icons.restore_rounded,
            title: 'Import backup',
            subtitle: 'Restore from backup file',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 6 — encrypted backup import
            },
          ),

          const SizedBox(height: AppSpacing.sectionGap),

          // ── About section ─────────────────────────────────────────
          _SectionHeader(title: 'About', isDark: isDark),
          const SizedBox(height: AppSpacing.sm),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: AppConstants.appName,
            subtitle:
                'Version ${AppConstants.appVersion} • ${AppConstants.companyName}',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 5 — about screen
            },
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy policy',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 7 — link to privacy policy
            },
          ),

          const SizedBox(height: AppSpacing.giant),
        ],
      ),
    );
  }
}

String _autoLockLabel(int seconds) {
  if (seconds <= 0) return 'Never';
  if (seconds < 60) return '$seconds seconds';
  final mins = seconds ~/ 60;
  return '$mins ${mins == 1 ? 'minute' : 'minutes'}';
}

String _clipboardLabel(int seconds) {
  if (seconds <= 0) return 'Never';
  return '$seconds seconds';
}

void _showAutoLockPicker(BuildContext context, WidgetRef ref, int current) {
  final options = [
    (30, '30 seconds'),
    (60, '1 minute'),
    (120, '2 minutes'),
    (300, '5 minutes'),
    (600, '10 minutes'),
    (1800, '30 minutes'),
    (0, 'Never'),
  ];

  showDialog(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: const Text('Auto-lock timeout'),
      children: options.map((opt) {
        return RadioListTile<int>(
          value: opt.$1,
          groupValue: current,
          title: Text(opt.$2),
          activeColor: AppColors.primary,
          onChanged: (val) {
            if (val != null) {
              ref.read(securitySettingsProvider.notifier).setAutoLockSeconds(val);
            }
            Navigator.pop(ctx);
          },
        );
      }).toList(),
    ),
  );
}

void _showClipboardClearPicker(BuildContext context, WidgetRef ref, int current) {
  final options = [
    (10, '10 seconds'),
    (15, '15 seconds'),
    (30, '30 seconds'),
    (60, '1 minute'),
    (120, '2 minutes'),
    (0, 'Never'),
  ];

  showDialog(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: const Text('Clipboard auto-clear'),
      children: options.map((opt) {
        return RadioListTile<int>(
          value: opt.$1,
          groupValue: current,
          title: Text(opt.$2),
          activeColor: AppColors.primary,
          onChanged: (val) {
            if (val != null) {
              ref.read(securitySettingsProvider.notifier).setClipboardClearSeconds(val);
            }
            Navigator.pop(ctx);
          },
        );
      }).toList(),
    ),
  );
}

Future<void> _toggleBiometric(BuildContext context, WidgetRef ref, bool enable) async {
  final notifier = ref.read(vaultStateProvider.notifier);
  final settingsNotifier = ref.read(securitySettingsProvider.notifier);

  if (enable) {
    final available = await BiometricService.isAvailable();
    if (!available) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Biometric authentication is not available on this device')),
        );
      }
      return;
    }
    final authenticated = await BiometricService.authenticate(reason: 'Verify to enable biometric unlock');
    if (!authenticated) return;

    await notifier.enableBiometric();
    await settingsNotifier.setBiometricEnabled(true);
  } else {
    await notifier.disableBiometric();
    await settingsNotifier.setBiometricEnabled(false);
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.isDark});

  final String title;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.labelLarge.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isDark,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isDark;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing ??
          (onTap != null
              ? Icon(
                  Icons.chevron_right_rounded,
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.lightTextTertiary,
                )
              : null),
      onTap: onTap,
    );
  }
}

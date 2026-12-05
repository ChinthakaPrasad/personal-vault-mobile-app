import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/app/theme/app_colors.dart';
import 'package:personal_vault/app/theme/app_spacing.dart';
import 'package:personal_vault/app/theme/app_typography.dart';
import 'package:personal_vault/app/theme/theme_provider.dart';
import 'package:personal_vault/core/constants/app_constants.dart';
import 'package:personal_vault/core/extensions/build_context_extensions.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final themeMode = ref.watch(themeModeProvider);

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
            subtitle: '5 minutes',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 4 — configure auto-lock timeout
            },
          ),
          _SettingsTile(
            icon: Icons.fingerprint_rounded,
            title: 'Biometric unlock',
            subtitle: 'Enabled',
            isDark: isDark,
            trailing: Switch(
              value: true,
              onChanged: (value) {
                // TODO: Stage 4 — toggle biometric
              },
              activeColor: AppColors.primary,
            ),
          ),
          _SettingsTile(
            icon: Icons.content_copy_rounded,
            title: 'Clipboard auto-clear',
            subtitle: '30 seconds',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 4 — configure clipboard clear
            },
          ),
          _SettingsTile(
            icon: Icons.key_rounded,
            title: 'Change master password',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 4 — change master password flow
            },
          ),
          _SettingsTile(
            icon: Icons.vpn_key_rounded,
            title: 'View recovery key',
            isDark: isDark,
            onTap: () {
              // TODO: Stage 4 — requires current password, then shows key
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

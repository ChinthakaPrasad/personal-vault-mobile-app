import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/app/router/app_router.dart';
import 'package:personal_vault/app/theme/app_theme.dart';
import 'package:personal_vault/app/theme/theme_provider.dart';
import 'package:personal_vault/features/authentication/services/auto_lock_service.dart';
import 'package:personal_vault/features/authentication/services/screenshot_blocker.dart';
import 'package:personal_vault/features/settings/presentation/providers/security_settings_provider.dart';

class PersonalVaultApp extends ConsumerStatefulWidget {
  const PersonalVaultApp({super.key});

  @override
  ConsumerState<PersonalVaultApp> createState() => _PersonalVaultAppState();
}

class _PersonalVaultAppState extends ConsumerState<PersonalVaultApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(autoLockServiceProvider).initialize();
    });
  }

  @override
  void dispose() {
    ref.read(autoLockServiceProvider).dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);

    final secSettings = ref.watch(securitySettingsProvider);
    if (secSettings != null && secSettings.screenshotBlock) {
      ScreenshotBlocker.enable();
    } else {
      ScreenshotBlocker.disable();
    }

    return MaterialApp.router(
      title: 'Personal Vault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

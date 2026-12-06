import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/features/settings/presentation/providers/security_settings_provider.dart';
import 'package:personal_vault/features/vault/presentation/providers/vault_state_provider.dart';

final autoLockServiceProvider = Provider<AutoLockService>((ref) {
  return AutoLockService(ref);
});

class AutoLockService with WidgetsBindingObserver {
  final Ref _ref;
  Timer? _lockTimer;
  DateTime? _pausedAt;
  bool _initialized = false;

  AutoLockService(this._ref);

  void initialize() {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
  }

  void dispose() {
    _lockTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _initialized = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final vaultState = _ref.read(vaultStateProvider);
    if (vaultState.status != VaultStatus.unlocked) return;

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        _pausedAt = DateTime.now();
        _startLockTimer();
      case AppLifecycleState.resumed:
        _checkAutoLock();
        _lockTimer?.cancel();
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _ref.read(vaultStateProvider.notifier).lock();
    }
  }

  void _startLockTimer() {
    _lockTimer?.cancel();
    final settings = _ref.read(securitySettingsProvider);
    if (settings == null) return;

    final seconds = settings.autoLockSeconds;
    if (seconds <= 0) return;

    _lockTimer = Timer(Duration(seconds: seconds), () {
      final vaultState = _ref.read(vaultStateProvider);
      if (vaultState.status == VaultStatus.unlocked) {
        _ref.read(vaultStateProvider.notifier).lock();
      }
    });
  }

  void _checkAutoLock() {
    if (_pausedAt == null) return;
    final settings = _ref.read(securitySettingsProvider);
    if (settings == null) return;

    final elapsed = DateTime.now().difference(_pausedAt!).inSeconds;
    if (elapsed >= settings.autoLockSeconds) {
      _ref.read(vaultStateProvider.notifier).lock();
    }
    _pausedAt = null;
  }

  void resetTimer() {
    if (_ref.read(vaultStateProvider).status != VaultStatus.unlocked) return;
    _lockTimer?.cancel();
  }
}

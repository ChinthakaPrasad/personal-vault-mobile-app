import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_vault/core/security/vault_crypto_engine.dart';

final cryptoEngineProvider = Provider<VaultCryptoEngine>((ref) {
  return VaultCryptoEngine();
});

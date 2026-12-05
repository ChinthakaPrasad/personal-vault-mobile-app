import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';

/// Low-level cryptographic operations for the vault.
///
/// Pure Dart — no Flutter imports.
class CryptoService {
  static final _aesGcm = AesGcm.with256bits();
  static final _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

  /// Generate cryptographically secure random bytes.
  static Uint8List randomBytes(int length) {
    final list = SecretKeyData.random(length: length);
    return Uint8List.fromList(list.bytes);
  }

  /// Derive a key from [input] using HKDF-SHA256 with the given [info] label.
  static Future<Uint8List> hkdfDerive({
    required Uint8List input,
    required String info,
    Uint8List? salt,
  }) async {
    final secretKey = await _hkdf.deriveKey(
      secretKey: SecretKey(input),
      nonce: salt ?? Uint8List(0),
      info: utf8.encode(info),
    );
    final bytes = await secretKey.extractBytes();
    return Uint8List.fromList(bytes);
  }

  /// Encrypt [plaintext] with AES-256-GCM.
  ///
  /// Returns `nonce ‖ ciphertext ‖ mac` (12 + N + 16 bytes).
  static Future<Uint8List> encrypt({
    required Uint8List plaintext,
    required Uint8List key,
    Uint8List? aad,
  }) async {
    final secretBox = await _aesGcm.encrypt(
      plaintext,
      secretKey: SecretKey(key),
      aad: aad ?? const <int>[],
    );
    final nonce = Uint8List.fromList(secretBox.nonce);
    final ciphertext = Uint8List.fromList(secretBox.cipherText);
    final mac = Uint8List.fromList(secretBox.mac.bytes);
    final result = Uint8List(nonce.length + ciphertext.length + mac.length);
    result.setAll(0, nonce);
    result.setAll(nonce.length, ciphertext);
    result.setAll(nonce.length + ciphertext.length, mac);
    return result;
  }

  /// Decrypt a blob produced by [encrypt].
  ///
  /// Throws [SecretBoxAuthenticationError] if the key or AAD is wrong.
  static Future<Uint8List> decrypt({
    required Uint8List cipherBlob,
    required Uint8List key,
    Uint8List? aad,
  }) async {
    final nonce = cipherBlob.sublist(0, 12);
    final ciphertext = cipherBlob.sublist(12, cipherBlob.length - 16);
    final mac = Mac(cipherBlob.sublist(cipherBlob.length - 16));

    final secretBox = SecretBox(
      ciphertext,
      nonce: nonce,
      mac: mac,
    );

    final plaintext = await _aesGcm.decrypt(
      secretBox,
      secretKey: SecretKey(key),
      aad: aad ?? const <int>[],
    );
    return Uint8List.fromList(plaintext);
  }

  /// Build the AAD bytes for a vault operation.
  ///
  /// Format: `vault_id ‖ purpose ‖ format_version` (UTF-8 encoded).
  static Uint8List buildAad({
    required String vaultId,
    required String purpose,
    int formatVersion = 1,
  }) {
    return Uint8List.fromList(
      utf8.encode('$vaultId\x00$purpose\x00$formatVersion'),
    );
  }

  /// Wrap (encrypt) a DEK with a KEK using AES-256-GCM.
  static Future<({Uint8List wrappedDek, Uint8List nonce})> wrapKey({
    required Uint8List dek,
    required Uint8List kek,
    required Uint8List aad,
  }) async {
    final secretBox = await _aesGcm.encrypt(
      dek,
      secretKey: SecretKey(kek),
      aad: aad,
    );
    final nonce = Uint8List.fromList(secretBox.nonce);
    final wrapped = Uint8List.fromList(
      [...secretBox.cipherText, ...secretBox.mac.bytes],
    );
    return (wrappedDek: wrapped, nonce: nonce);
  }

  /// Unwrap (decrypt) a DEK from a wrapped blob.
  static Future<Uint8List> unwrapKey({
    required Uint8List wrappedDek,
    required Uint8List nonce,
    required Uint8List kek,
    required Uint8List aad,
  }) async {
    final ciphertext = wrappedDek.sublist(0, wrappedDek.length - 16);
    final mac = Mac(wrappedDek.sublist(wrappedDek.length - 16));

    final secretBox = SecretBox(ciphertext, nonce: nonce, mac: mac);
    final dek = await _aesGcm.decrypt(
      secretBox,
      secretKey: SecretKey(kek),
      aad: aad,
    );
    return Uint8List.fromList(dek);
  }
}

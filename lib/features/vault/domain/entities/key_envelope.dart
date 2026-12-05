import 'dart:typed_data';

enum KeyEnvelopeKind { password, recovery }

class KeyEnvelope {
  final String id;
  final String vaultId;
  final KeyEnvelopeKind kind;
  final Uint8List wrappedDek;
  final Uint8List nonce;
  final Uint8List aad;
  final DateTime createdAt;

  const KeyEnvelope({
    required this.id,
    required this.vaultId,
    required this.kind,
    required this.wrappedDek,
    required this.nonce,
    required this.aad,
    required this.createdAt,
  });
}

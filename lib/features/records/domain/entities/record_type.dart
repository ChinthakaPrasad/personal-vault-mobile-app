import 'package:flutter/material.dart';
import 'package:personal_vault/features/records/domain/entities/record_field.dart';

/// Built-in record type definitions with their default fields.
enum RecordType {
  login(
    label: 'Login',
    icon: Icons.language_rounded,
    defaultFields: [
      _FieldDef('Username', FieldType.text, false),
      _FieldDef('Password', FieldType.secret, true),
      _FieldDef('Website', FieldType.url, false),
      _FieldDef('Notes', FieldType.text, false),
    ],
  ),
  socialMedia(
    label: 'Social Media',
    icon: Icons.people_rounded,
    defaultFields: [
      _FieldDef('Username', FieldType.text, false),
      _FieldDef('Email', FieldType.email, false),
      _FieldDef('Password', FieldType.secret, true),
      _FieldDef('Profile URL', FieldType.url, false),
      _FieldDef('Recovery Email', FieldType.email, false),
    ],
  ),
  apiKey(
    label: 'API Key',
    icon: Icons.key_rounded,
    defaultFields: [
      _FieldDef('Service Name', FieldType.text, false),
      _FieldDef('API Key', FieldType.secret, true),
      _FieldDef('API Secret', FieldType.secret, true),
      _FieldDef('Base URL', FieldType.url, false),
      _FieldDef('Notes', FieldType.text, false),
    ],
  ),
  creditCard(
    label: 'Credit Card',
    icon: Icons.credit_card_rounded,
    defaultFields: [
      _FieldDef('Card Name', FieldType.text, false),
      _FieldDef('Card Number', FieldType.secret, true),
      _FieldDef('Expiry Date', FieldType.text, false),
      _FieldDef('CVV', FieldType.secret, true),
      _FieldDef('PIN', FieldType.secret, true),
      _FieldDef('Billing Address', FieldType.text, false),
    ],
  ),
  note(
    label: 'Secure Note',
    icon: Icons.note_rounded,
    defaultFields: [
      _FieldDef('Content', FieldType.secret, true),
    ],
  ),
  identity(
    label: 'Identity',
    icon: Icons.person_rounded,
    defaultFields: [
      _FieldDef('Full Name', FieldType.text, false),
      _FieldDef('Email', FieldType.email, false),
      _FieldDef('Phone', FieldType.text, false),
      _FieldDef('Address', FieldType.text, false),
      _FieldDef('Date of Birth', FieldType.date, false),
      _FieldDef('ID Number', FieldType.secret, true),
    ],
  ),
  wifi(
    label: 'Wi-Fi',
    icon: Icons.wifi_rounded,
    defaultFields: [
      _FieldDef('Network Name (SSID)', FieldType.text, false),
      _FieldDef('Password', FieldType.secret, true),
      _FieldDef('Security Type', FieldType.text, false),
    ],
  ),
  custom(
    label: 'Custom',
    icon: Icons.edit_note_rounded,
    defaultFields: [],
  );

  final String label;
  final IconData icon;
  final List<_FieldDef> defaultFields;

  const RecordType({
    required this.label,
    required this.icon,
    required this.defaultFields,
  });

  String get value => name;
}

class _FieldDef {
  final String label;
  final FieldType type;
  final bool isSecret;

  const _FieldDef(this.label, this.type, this.isSecret);
}

/// Extension to access field definitions from outside.
extension RecordTypeFields on RecordType {
  List<({String label, FieldType type, bool isSecret})> get fields =>
      defaultFields
          .map((f) => (label: f.label, type: f.type, isSecret: f.isSecret))
          .toList();
}

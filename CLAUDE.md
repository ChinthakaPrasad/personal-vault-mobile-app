# Personal Vault — CLAUDE.md

## Project
Offline-first encrypted personal vault mobile app by Lumizec.
Flutter + Riverpod + Drift + SQLCipher + AES-256-GCM.

## Architecture
- Clean Architecture, feature-first layout
- Security layer is pure Dart (no Flutter imports) under `core/security/`
- Never log sensitive data — use `SecureLogger`
- Never store passwords or keys in plaintext
- All database access through repository pattern

## Development Stages
- Stage 1: Architecture (done)
- Stage 2: Foundation (current) — theme, nav, project structure
- Stage 3: Vault & folders — CRUD, custom fields, attachments, DB encryption from day 1
- Stage 4: Security — master password, biometrics, auto-lock
- Stage 5: UX — dashboard data, search, favorites, generator
- Stage 6: Backup — encrypted export/import
- Stage 7: Release — testing, performance

## Commands
```bash
flutter pub get                    # Install dependencies
flutter run                        # Run on connected device
flutter pub run build_runner build --delete-conflicting-outputs  # Codegen
flutter test                       # Run unit tests
flutter test integration_test/     # Run integration tests
```

## Key Files
- `lib/app/theme/` — Lumizec brand theme system
- `lib/core/errors/` — Exception hierarchy + Result type
- `lib/core/constants/app_constants.dart` — All constants (never secrets)
- `docs/architecture/` — ADRs, key hierarchy, DB schema

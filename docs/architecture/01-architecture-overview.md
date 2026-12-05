# Architecture Overview — Personal Vault by Lumizec

## Document Status
- **Version:** 1.0
- **Date:** 2026-12-05
- **Status:** Approved, pre-implementation

---

## 1. Product Summary

Personal Vault is a production-quality, offline-first mobile application for
Android and iOS. It provides users with an encrypted personal information
vault — hierarchical folders containing records with flexible custom fields,
attachments, tags, and a secure password manager.

**Company:** Lumizec
**Architecture:** Zero-knowledge, client-side encryption, no backend in Phase 1.

---

## 2. Architecture Layers

```
┌──────────────────────────────────────────────────┐
│  Presentation (Flutter widgets, Riverpod)        │
│  View models only — never raw DB rows            │
├──────────────────────────────────────────────────┤
│  Domain (pure Dart: entities, repos, use cases)  │
│  Business logic, no Flutter imports              │
├──────────────────────────────────────────────────┤
│  Data (Drift repos, attachment store, backup)    │
│  Implements domain interfaces                    │
├──────────────────────────────────────────────────┤
│  Core                                            │
│  ├─ security/   KDF, AEAD, key wrapping          │
│  ├─ platform/   Keystore, biometrics, privacy    │
│  └─ database/   SQLCipher + Drift, migrations    │
└──────────────────────────────────────────────────┘
```

## 3. Key Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| State management | Riverpod | Compile-safe, testable, no context dependency |
| Database | Drift + SQLCipher | Encrypted at rest, typed queries, migrations |
| Encryption | AES-256-GCM (fields/attachments) + SQLCipher (whole DB) | Defense in depth |
| KDF | Argon2id | Memory-hard, resists GPU/ASIC attacks |
| ID format | UUIDv7 | Time-ordered, sync-friendly for future phases |
| Folder model | Adjacency list + recursive CTE | Unlimited depth, single-query subtree |
| Ordering | Fractional string keys | Reorder without rewriting siblings |
| Navigation | GoRouter | Declarative, deep-link ready |
| Project layout | Feature-first Clean Architecture | Scales to teams, testable layers |

## 4. Security Principles

1. All sensitive data encrypted at rest — no plaintext database ever exists.
2. Master password never stored; verified via key unwrapping.
3. DEK/KEK separation — changing the password re-wraps the DEK, no re-encrypt.
4. Recovery key generated once, wraps DEK independently.
5. Biometric-bound key uses hardware-backed Keystore/Keychain.
6. Attachments encrypted per-file (own random FEK), enabling crypto-erase.
7. Automatic vault lock on inactivity, background, and device lock.
8. Sensitive data never logged — redacting logger enforced.
9. Clipboard auto-clear after configurable timeout.
10. App-switcher privacy cover on both platforms.

## 5. Development Stages

| Stage | Scope | Status |
|-------|-------|--------|
| 1. Architecture | This document, schema, key design | ✅ Done |
| 2. Foundation | Flutter project, theme, nav, SQLCipher init | 🔄 In progress |
| 3. Vault & folders | CRUD, custom fields, attachments (encrypted from day 1) | Pending |
| 4. Security | Master password, biometrics, auto-lock, privacy | Pending |
| 5. UX polish | Dashboard, search, favorites, generator, settings | Pending |
| 6. Backup | Encrypted export/import, recovery workflow | Pending |
| 7. Release | Testing, performance, real-device QA | Pending |

## 6. Future Phases (Out of Scope for Phase 1)

- Google Drive encrypted backup sync
- Multi-vault support
- Shared vaults
- Browser extension auto-fill
- Secure notes with rich text

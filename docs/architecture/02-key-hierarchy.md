# Key Hierarchy — Personal Vault

## Overview

```
Master password ──Argon2id(salt, m=64MiB, t=3, p=1)──► KEK_P (256-bit)
                                                              │ AES-256-GCM key-wrap
Recovery key (256-bit, shown once) ──HKDF-SHA256──► KEK_R     │
                                                              ▼
                                   DEK (256-bit, CSPRNG) ◄────┘
                                     │
                  ┌──────────────────┼───────────────────────┐
           HKDF "vault-db"    HKDF "vault-field"     wrap per attachment
           SQLCipher key      field-level AES-GCM     FEK (per-file key)
                                                        │
                                   Biometric: device-bound key
                                   wraps a copy of DEK
```

## Components

### Master Password → KEK_P
- Argon2id with random 16-byte salt
- Parameters: memory 64 MiB, iterations 3, parallelism 1
- Output: 256-bit key (KEK_P)
- Salt and parameters stored in `vaults` table (plaintext — not secret)
- Target latency: 0.5–1 second on mid-range device

### Recovery Key → KEK_R
- 256-bit CSPRNG random, encoded as 24-word mnemonic or base32
- Shown once during setup, confirmed by user
- HKDF-SHA256 derives KEK_R from recovery key
- Wraps DEK independently of master password

### Data Encryption Key (DEK)
- 256-bit CSPRNG random, generated once at vault creation
- Wrapped by KEK_P → stored in `key_envelopes` (kind = 'password')
- Wrapped by KEK_R → stored in `key_envelopes` (kind = 'recovery')
- Wrapped by biometric key → stored in platform secure storage

### Derived Keys (from DEK via HKDF)
- `HKDF(DEK, "vault-db")` → SQLCipher database key
- `HKDF(DEK, "vault-field")` → Field-level encryption key
- Each attachment gets its own random FEK, wrapped by DEK

### Biometric Key
- Android: AES key in AndroidKeystore, `setUserAuthenticationRequired(true)`
- iOS: kSecAttrAccessibleWhenUnlockedThisDeviceOnly + biometryCurrentSet
- Wraps a copy of the DEK
- Invalidated when biometric enrollment changes

## Operations

### Vault Creation
1. User enters master password
2. Generate salt (16 bytes), DEK (32 bytes), recovery key (32 bytes)
3. Derive KEK_P from password via Argon2id
4. Derive KEK_R from recovery key via HKDF
5. Wrap DEK with KEK_P → store envelope
6. Wrap DEK with KEK_R → store envelope
7. Derive DB key from DEK → initialize SQLCipher
8. Show recovery key to user, require confirmation
9. Zero KEK_P, KEK_R, password from memory

### Password Unlock
1. User enters password
2. Derive KEK_P via Argon2id (using stored salt + params)
3. Unwrap DEK from password envelope
4. If unwrap fails → wrong password (increment attempt counter)
5. Derive DB key from DEK → open SQLCipher
6. Zero KEK_P, password from memory

### Password Change
1. Require current password (verify by unwrapping DEK)
2. Derive new KEK_P from new password
3. Re-wrap DEK with new KEK_P → replace password envelope
4. Recovery envelope unchanged — DEK unchanged
5. Database unchanged — no re-encryption needed

### Recovery
1. User enters recovery key
2. Derive KEK_R via HKDF
3. Unwrap DEK from recovery envelope
4. Prompt for new master password
5. Re-wrap DEK with new KEK_P → replace password envelope

## AAD (Additional Authenticated Data)
Every AES-256-GCM operation binds:
- `vault_id` (UUID)
- `purpose` string (e.g. "dek-wrap", "field-encrypt", "attachment")
- `format_version` (integer)

This prevents cross-purpose or cross-vault ciphertext substitution.

# Database Schema — Personal Vault

## Engine
SQLite 3 with SQLCipher encryption, accessed via Drift ORM.

## Tables

### vaults
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| name | TEXT | Default "My Vault" |
| schema_version | INTEGER | Current migration version |
| kdf_algorithm | TEXT | "argon2id" |
| kdf_params_json | TEXT | {"memory":65536,"iterations":3,"parallelism":1} |
| kdf_salt | BLOB | 16 bytes |
| created_at | INTEGER | Unix ms |
| updated_at | INTEGER | Unix ms |

### key_envelopes
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| vault_id | TEXT | FK → vaults |
| kind | TEXT | 'password' / 'recovery' |
| wrapped_dek | BLOB | AES-256-GCM ciphertext |
| nonce | BLOB | 12 bytes |
| aad | BLOB | vault_id ‖ purpose ‖ version |
| created_at | INTEGER | Unix ms |

### security_settings
| Column | Type | Notes |
|--------|------|-------|
| vault_id | TEXT | PK, FK → vaults |
| auto_lock_seconds | INTEGER | Default 300 |
| clipboard_clear_seconds | INTEGER | Default 30 |
| biometric_enabled | INTEGER (bool) | 0/1 |
| password_reauth_days | INTEGER | Default 7 |
| screenshot_block | INTEGER (bool) | Default 1 |
| max_failed_attempts | INTEGER | Default 10 |
| failed_attempt_count | INTEGER | Current counter |
| last_failed_at | INTEGER | Unix ms, nullable |
| updated_at | INTEGER | Unix ms |

### folders
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| vault_id | TEXT | FK → vaults |
| parent_id | TEXT | FK → folders, nullable (root) |
| name | TEXT | Max 100 chars |
| description | TEXT | Nullable |
| icon | TEXT | Material icon name or emoji |
| color | TEXT | Hex color code |
| sort_key | TEXT | Fractional ordering |
| created_at | INTEGER | Unix ms |
| updated_at | INTEGER | Unix ms |
| deleted_at | INTEGER | Nullable (soft delete) |

**Indexes:** `(parent_id, sort_key)`, `(vault_id, deleted_at)`
**Trigger:** Prevent cycles on parent_id update

### records
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| folder_id | TEXT | FK → folders |
| template_id | TEXT | Nullable, FK → templates |
| type | TEXT | 'login', 'social', 'api_key', 'custom', etc. |
| title | TEXT | Max 200 chars |
| username | TEXT | Nullable |
| email | TEXT | Nullable |
| url | TEXT | Nullable |
| description | TEXT | Nullable |
| notes_enc | BLOB | Encrypted, nullable |
| is_favorite | INTEGER (bool) | Default 0 |
| sort_key | TEXT | Fractional ordering |
| created_at | INTEGER | Unix ms |
| updated_at | INTEGER | Unix ms |
| last_accessed_at | INTEGER | Unix ms |
| password_changed_at | INTEGER | Nullable |
| expires_at | INTEGER | Nullable |
| deleted_at | INTEGER | Nullable (soft delete) |

**Indexes:** `(folder_id, sort_key)`, `(is_favorite)`, `(deleted_at)`

### record_fields
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| record_id | TEXT | FK → records (cascade) |
| label | TEXT | "Password", "API Key", etc. |
| field_type | TEXT | 'text', 'secret', 'url', 'email', 'number', 'date', 'toggle' |
| is_secret | INTEGER (bool) | Whether value is encrypted |
| value_plain | TEXT | Nullable — for non-secret fields |
| value_enc | BLOB | Nullable — for secret fields |
| position | INTEGER | Display order |

**Index:** `(record_id, position)`

### attachments
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| record_id | TEXT | FK → records (cascade) |
| file_name_enc | BLOB | Encrypted original filename |
| mime_type | TEXT | e.g. "image/png" |
| plain_size | INTEGER | Original size in bytes |
| chunk_count | INTEGER | Number of 64 KiB encrypted chunks |
| file_key_wrapped | BLOB | FEK wrapped by DEK |
| storage_ref | TEXT | Relative path to encrypted file |
| status | TEXT | 'ready', 'uploading', 'corrupted' |
| created_at | INTEGER | Unix ms |

### tags
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| name | TEXT | UNIQUE, max 50 chars |
| color | TEXT | Hex color code |
| created_at | INTEGER | Unix ms |

### record_tags
| Column | Type | Notes |
|--------|------|-------|
| record_id | TEXT | FK → records (cascade) |
| tag_id | TEXT | FK → tags (cascade) |
| PK | (record_id, tag_id) | |

### password_history
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT (UUIDv7) | PK |
| record_id | TEXT | FK → records (cascade) |
| field_id | TEXT | FK → record_fields |
| value_enc | BLOB | Encrypted previous value |
| changed_at | INTEGER | Unix ms |

**Retention:** Max 20 entries per field, oldest pruned on insert.

### templates
| Column | Type | Notes |
|--------|------|-------|
| id | TEXT | PK |
| name | TEXT | e.g. "YouTube Channel" |
| definition_json | TEXT | JSON array of field definitions |
| is_builtin | INTEGER (bool) | 1 for factory templates |
| created_at | INTEGER | Unix ms |

### search_fts (FTS5 virtual table)
| Column | Source |
|--------|--------|
| record_id | records.id |
| title | records.title |
| username | records.username |
| email | records.email |
| url | records.url |
| description | records.description |
| tags | Comma-joined tag names |
| custom_fields | Concatenated non-secret field values |

**Maintained by:** Repository-layer insert/update/delete, not triggers.

## Constraints
- Foreign keys enabled per connection (`PRAGMA foreign_keys = ON`)
- WAL mode for concurrent reads
- 4096-byte page size (SQLCipher default)
- Folder cycle prevention trigger
- All timestamps are Unix milliseconds (UTC)

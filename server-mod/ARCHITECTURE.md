# RODNOI RP server architecture

## Scope

The Pawn gamemode is a separate product from the Android launcher. The launcher remains unchanged in this phase. The server must be matched to the exact mobile client protocol before production networking is configured.

## Module boundaries

- `core`: startup, configuration, shared constants and lifecycle.
- `accounts`: account lookup, password verification and launcher-session validation.
- `characters`: character slots, creation, selection and persistence.
- `world`: spawn, interiors, virtual worlds and safe position handling.
- `economy`: cash, bank, transactions and audit trail.
- `vehicles`: ownership, spawning, storage and persistence.
- `jobs`: job definitions and progression.
- `factions`: membership, ranks, permissions and duty state.
- `admin`: staff permissions, moderation and immutable audit logs.

Each module owns its data access and public API. Do not put all gameplay logic into the gamemode entry point.

## Authentication contract

1. The launcher authenticates against the RODNOI account API over HTTPS.
2. The API issues a cryptographically random, short-lived session token.
3. Only a SHA-256 hash of that token is stored server-side.
4. The client presents the token to the game server using a protocol supported by the selected CRMP client.
5. The server validates the token through a trusted backend channel, binds the account to the connection and then offers character selection.
6. Passwords are never passed as game command-line arguments and are never stored in Pawn variables or logs.

The exact token transport and server-to-API validation mechanism are intentionally not implemented until the target CRMP server binary and client protocol are confirmed.

## Database

The first migration is `sql/migrations/001_initial_schema.sql`. It defines accounts, character slots and revocable launcher sessions. Password hashing belongs in the account API, using Argon2id or bcrypt with appropriate parameters. The Pawn gamemode must never implement password hashing itself.

## Compatibility gate

Before adding runtime-specific plugins or network code, record:

- exact CRMP server distribution and version;
- server executable architecture and operating system;
- Pawn compiler version and include set;
- MySQL plugin name/version and callback model;
- client network protocol and authentication handoff support;
- required native plugins and their ABI.

No production build is claimed until this matrix is verified against the actual server package.

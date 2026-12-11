# RODNOI RP server architecture

## Scope

The Pawn gamemode is independent from the Android launcher. The first goal is a stable server that accepts the exact SA-MP 0.3.7-based client bundled in the launcher. The client interface, Android Java layer and JNI are not being redesigned.

See [COMPATIBILITY.md](COMPATIBILITY.md) for the protocol facts verified in the launcher source and the required runtime test matrix.

## Initial runtime candidate

Use open.mp as the first isolated compatibility-test candidate with SA-MP 0.3.7 clients enabled. Do not mark it production-compatible until the bundled Android APK has passed the full handshake, dialogs, spawn, chat and sync test matrix. Keep the first test server free of third-party plugins.

If this client rejects the open.mp handshake or differs on custom client extensions, compare against the matching SA-MP 0.3.7 server runtime and document the first failing packet/RPC. Do not patch the launcher just to make the test pass without first identifying the protocol mismatch.

## Current implemented development layer

The active gamemode entry point is `gamemodes/rodnoi.pwn`. It currently loads these project includes:

- `core.inc`: server lifecycle boundary.
- `player.inc`: session-only connected state, level, experience, cash, bank and skin fields. Values reset on disconnect.
- `world.inc`: temporary Los Santos starter spawn with two default skins; health, armour, interior and virtual world are initialized on spawn.
- `chat.inc`: 25-metre local text chat plus `/me`, `/do` and `/b` roleplay/OOC actions.
- `commands.inc`: `/help`, `/stats`, `/id` and `/spawn`, with RP chat actions routed to the chat module.

This is a development foundation, not a finished account/economy implementation. The player profile is deliberately non-persistent and displays a notice to the player. The permanent account and character layers must be added only after the database connection and password-hashing implementation are selected and tested.

## Module boundaries

- `core`: startup, configuration, shared constants and lifecycle.
- `accounts`: account lookup, in-game registration/login, password verification and session state.
- `characters`: character slots, creation, selection and persistence.
- `world`: spawn, interiors, virtual worlds and safe position handling.
- `economy`: cash, bank, transactions and audit trail.
- `vehicles`: ownership, spawning, storage and persistence.
- `jobs`: job definitions and progression.
- `factions`: membership, ranks, permissions and duty state.
- `admin`: staff permissions, moderation and immutable audit logs.

Each module owns its data access and public API. Keep the gamemode entry point small; do not put all gameplay logic in one file.

## Authentication that works with the current launcher boundary

The inspected client JNI connect method passes host and port to native code. Native game networking reads the player nickname and the RakNet server password from the client's settings. It does **not** currently pass a Firebase account token, launcher account ID or web-session token to the game server.

Therefore the first compatible RODNOI MVP will use standard server-driven SA-MP dialogs:
1. Player connects using the existing launcher flow.
2. Server displays registration or login dialog.
3. Pawn handles the response in `OnDialogResponse`.
4. Account data is verified/stored using a vetted password-hashing implementation outside plaintext storage.
5. Successful login proceeds to character selection.

The RakNet server password is not the player's RODNOI account password and must not be reused for account authentication.

A future shared launcher/game account can use an HTTPS account API and short-lived revocable session token. That requires an explicit client/API bridge and new tests; do not pretend that the existing JNI method already transports such a token.

## Database

The initial migration is `sql/migrations/001_initial_schema.sql`. It defines accounts, character slots and a future launcher-session table. The session table is reserved for a later verified launcher/API integration; current in-game dialog authentication does not depend on it.

Password hashing must use a vetted algorithm such as Argon2id or bcrypt with appropriate parameters. Never store plaintext passwords or write passwords/tokens to server logs. Use parameterized SQL queries and asynchronous database operations where the selected database plugin supports them.

## Compatibility gate

Before adding runtime-specific plugins or network code, record:
- exact server runtime/version and OS/architecture;
- Pawn compiler version and include set;
- MySQL plugin name/version and callback model;
- whether the bundled client completes the 0.3.7 handshake;
- whether standard dialogs, spawn, chat and sync work;
- any custom packet/RPC requirements and their verified payloads;
- native plugin ABI and required runtime libraries.

No production compatibility or zero-error claim is made until these tests pass on the target server and real Android devices.

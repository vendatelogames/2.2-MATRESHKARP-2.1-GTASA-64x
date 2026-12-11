# RODNOI RP — server gamemode

This directory contains the new server-side Pawn gamemode. It is separate from the Android app. Gradle does not compile or package this directory.

## Target

The bundled Android game client is based on SA-MP 0.3.7 and uses a RakNet networking client. The initial runtime candidate is open.mp with 0.3.7 compatibility enabled. This is a test target, not yet a production-verified selection.

Read [COMPATIBILITY.md](COMPATIBILITY.md) before choosing server binaries or third-party plugins. Do not assume a generic desktop SA-MP/CRMP plugin is compatible with every runtime or ABI.

## Structure

    server-mod/
      gamemodes/
        rodnoi.pwn
      include/
        rodnoi/
          core.inc
          player.inc
      sql/
        migrations/
          001_initial_schema.sql
      tests/
        launcher_smoke.pwn
      ARCHITECTURE.md
      COMPATIBILITY.md

## Development rules

- Keep account, character, economy, inventory, vehicles, jobs, factions, property, administration and logging as independent modules.
- Use parameterized MySQL queries and asynchronous database operations where supported by the selected plugin.
- Never store plaintext passwords or log passwords/session tokens.
- The current launcher-to-game JNI boundary does not pass a web/launcher account token. The first MVP uses standard in-game server dialogs for account login and registration.
- Treat the RakNet server password and the RODNOI account password as different credentials.
- Keep schema changes as versioned SQL migrations.
- Add third-party includes/plugins only after the target server runtime and plugin ABI are fixed.

## Current implementation

- `gamemodes/rodnoi.pwn`: gamemode entry point and callback routing.
- `include/rodnoi/core.inc`: core lifecycle boundary.
- `include/rodnoi/player.inc`: player connection lifecycle boundary.
- `sql/migrations/001_initial_schema.sql`: initial account, character and future launcher-session schema.
- `COMPATIBILITY.md`: client protocol contract and test matrix.
- `tests/launcher_smoke.pwn`: temporary, plugin-free client dialog/spawn/chat smoke test.
- `tests/README.md`: test execution sequence.
- `ARCHITECTURE.md`: module boundaries and authentication plan.

This is a small development foundation, not yet a playable roleplay mode. It has not yet been compiled against the final runtime or tested from the bundled Android client.

## Build

Compile with the Pawn compiler and matching includes supplied by the selected server runtime. Add `server-mod/include` to the compiler include path for the project-owned `rodnoi` includes. Do not copy plugin binaries from unrelated server distributions.

The current repository does not include a verified server binary, Pawn compiler or production plugin set, so no successful server build is claimed yet.

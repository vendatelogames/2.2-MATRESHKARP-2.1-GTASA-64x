# RODNOI RP — server gamemode

This directory is the independent server-side codebase for the new RODNOI RP gamemode. It is deliberately separate from the Android launcher module. Android Gradle does not compile or package this directory.

## Current target

A Pawn-based SA-MP/CRMP server gamemode. Before selecting the exact runtime, verify the server binary, client protocol, Pawn compiler version, and plugin ABI against the mobile client already shipped with the launcher.

Do not assume that every desktop SA-MP plugin is compatible with the target CRMP server.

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
        README.md
      ARCHITECTURE.md

## Development rules

- Build a modular gamemode, not one giant Pawn file.
- Keep account, character, economy, inventory, vehicles, jobs, factions, property, administration and logging systems independent.
- Use parameterized MySQL queries and asynchronous database operations where the selected MySQL plugin supports them.
- Never store plaintext passwords.
- Never send account passwords to the game process in launch arguments.
- Treat launcher sessions as short-lived, revocable tokens validated by the server.
- Keep schema changes as versioned SQL migrations.
- Add a feature only after its data model, server callbacks, permissions and failure cases are defined.

## First implementation

- `gamemodes/rodnoi.pwn`: gamemode entry point and callback routing.
- `include/rodnoi/core.inc`: core lifecycle boundary.
- `include/rodnoi/player.inc`: player connection lifecycle boundary.
- `sql/migrations/001_initial_schema.sql`: initial account, character and launcher-session schema.
- `ARCHITECTURE.md`: module boundaries and authentication flow.

This is a compile-oriented foundation, not yet a playable roleplay mode. Database operations, account authentication, character creation and gameplay systems remain to be implemented and tested against the selected CRMP runtime.

## Build

Compile the gamemode using the Pawn compiler supplied for the selected server runtime and the matching `a_samp.inc`. The Android launcher repository currently does not include the server binary, Pawn compiler or server plugin set, so a verified server build is not claimed yet.

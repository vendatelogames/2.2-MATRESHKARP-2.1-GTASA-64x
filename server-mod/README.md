# RODNOI RP — server gamemode

This directory contains the new server-side Pawn gamemode. It is separate from the Android app. Gradle does not compile or package this directory.

## Client target

The bundled Android game client identifies as SA-MP 0.3.7 and uses RakNet. The first isolated server candidate is open.mp v1.6.7.3218 with 0.3.7 clients explicitly allowed. This is a compatibility-test target, not yet a production-verified runtime.

Read [COMPATIBILITY.md](COMPATIBILITY.md) before selecting server binaries or third-party plugins. Do not assume a generic desktop SA-MP/CRMP plugin is compatible with this mobile client.

## First validation

GitHub Actions compiles both Pawn entry points against the pinned open.mp compiler and treats warnings as errors. The workflow uploads temporary AMX test artifacts; it does not create a production server or publish a launcher APK.

### Windows VPS

Run the bootstrap in a new, empty folder:

    .\server-mod\setup-smoke-server.ps1 -DestinationPath D:\RODNOI-SMOKE

It downloads the official open.mp Windows package, verifies SHA-256, compiles the test and main gamemode, extracts an isolated server, backs up the package's default config, and installs the smoke-test config and AMX.

### Linux VPS (Ubuntu/Debian)

Download `launcher_smoke.amx` from the latest successful **rodnoi-pawn-amx** GitHub Actions artifact, then copy it to the Linux host. From the checked-out repository root run:

    chmod +x server-mod/deploy/setup-smoke-server-linux.sh
    ./server-mod/deploy/setup-smoke-server-linux.sh /opt/rodnoi-smoke /path/to/launcher_smoke.amx

The Linux bootstrap downloads the official open.mp Linux archive, verifies its published SHA-256 digest, and prepares an isolated server folder. It does not install system packages or start the server. Follow the official open.mp Linux guide for 32-bit runtime dependencies before starting it.

Both bootstrap paths require a separate empty destination. Review the resulting `config.json`, open inbound **UDP 2093** in the OS and provider firewalls, and start the server manually. Never run the smoke bootstrap against the production server directory.

See [tests/README.md](tests/README.md) for the phone test sequence.

## Standard server folders

The repository now contains the familiar SA-MP/open.mp directory set:

    server-mod/
      gamemodes/
      pawno/
        include/
      include/
        rodnoi/
      filterscripts/
      scriptfiles/
        data/
        logs/
      sql/
        migrations/

- `gamemodes/`: Pawn source and AMX entry points.
- `pawno/`: compiler workspace placeholder. Use the pinned open.mp compiler and matching standard includes; compiler binaries are not committed.
- `include/`: RODNOI-specific Pawn modules (`core`, `player`, `world`, `chat`, `commands`).
- `filterscripts/`: reserved; no filterscripts are loaded in the first compatibility test.
- `scriptfiles/`: runtime file-I/O folder. No player data is stored there yet.
- `sql/`: database migrations.

A ready-to-extract project layout ZIP with all five folders and the two CI-built AMX files is available as the `RODNOI_RP_Server_Kit` package. It contains the smoke-test `config.json`; it does not bundle the open.mp server executable.

## Development rules

- Keep accounts, characters, economy, inventory, vehicles, jobs, factions, property, administration and logging as independent modules.
- Use parameterized MySQL queries and asynchronous database operations where supported by the selected plugin.
- Never store plaintext passwords or log passwords/session tokens.
- The current launcher-to-game JNI boundary does not pass a Firebase/web-session token. The first MVP uses standard in-game server dialogs for account login and registration.
- Treat the RakNet server password and the RODNOI account password as different credentials.
- Keep schema changes as versioned SQL migrations.
- Add third-party includes/plugins only after the target server runtime and plugin ABI are fixed.

## Current implementation status

- The modular gamemode now has session-only player data, a starter Los Santos spawn, local proximity chat (25-metre range), `/me`, `/do`, `/b`, `/help`, `/stats`, `/id` and `/spawn` commands.
- These profile values are temporary and intentionally reset on disconnect; they are not account or character persistence.
- The plugin-free client smoke-test gamemode remains separate from the main development gamemode.
- No database adapter or permanent account/character storage is enabled yet.
- No successful Android client-to-server session has been recorded; that requires a reachable test host and phone test.
- No production server, signed APK or launcher host change has been made.

## Build

Run `server-mod/compile-pawn.ps1` with the `pawncc.exe` and `open.mp.inc` from the pinned open.mp server package. The script fails on warnings when `-TreatWarningsAsErrors` is used.

The server remains a development candidate until the exact Android APK passes the connection, dialog, spawn, chat and sync tests in [COMPATIBILITY.md](COMPATIBILITY.md).

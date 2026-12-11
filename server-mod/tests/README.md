# Android launcher smoke test

This test is intentionally plugin-free. It isolates the base SA-MP 0.3.7 handshake and ordinary server callbacks before database, account or roleplay modules are introduced.

## Prepare a Windows test server

1. Install a current PowerShell 7+ environment.
2. Run the bootstrap from the repository root:

       .\server-mod\setup-smoke-server.ps1 -DestinationPath D:\RODNOI-SMOKE

3. The script downloads the pinned open.mp v1.6.7.3218 Windows package and verifies the archive checksum before extracting it.
4. It compiles `launcher_smoke.pwn` and `rodnoi.pwn` with warnings treated as errors, then installs only `launcher_smoke.amx` as the test gamemode.
5. Review the generated `config.json`. It has 0.3.7 compatibility enabled, open.mp encryption disabled, RCON disabled, no third-party plugins, and UDP port `2093`.
6. Allow inbound **UDP 2093** in the test host firewall and any VPS/provider firewall. Do not expose RCON; it is disabled.
7. Start `omp-server.exe` manually from the isolated test folder and retain its console output/log.

## Prepare a Linux test server (Ubuntu/Debian)

1. Download the latest successful `rodnoi-pawn-amx` artifact from the repository's [GitHub Actions runs](https://github.com/vendatelogames/2.2-MATRESHKARP-2.1-GTASA-64x/actions). Extract `launcher_smoke.amx`.
2. Copy the repository's `server-mod/deploy` folder (including `config.smoke.json` and `setup-smoke-server-linux.sh`) and the AMX file to the Linux host, or run the script from a checkout of this branch.
3. Ensure `curl`, `sha256sum`, `tar`, `find`, `cp` and `chmod` are installed.
4. From the repository root, prepare a new empty directory:

       chmod +x server-mod/deploy/setup-smoke-server-linux.sh
       ./server-mod/deploy/setup-smoke-server-linux.sh /opt/rodnoi-smoke /path/to/launcher_smoke.amx

5. The script verifies the official open.mp v1.6.7.3218 Linux archive digest, extracts it into the isolated destination, backs up the shipped config and installs the test config and AMX. It does not start the server.
6. Follow the official [open.mp Linux server guide](https://open.mp/docs/server/LinuxServerInstallation) for required 32-bit runtime libraries. Open inbound **UDP 2093** in the Linux firewall and the VPS/provider firewall.
7. Review the generated `config.json`, then start manually from the server folder printed by the setup script:

       ./omp-server

Keep the output/log. Do not run this test against a production folder. The bootstrap requires an empty destination and never edits the Android launcher.

## Connect the phone

The launcher source currently reads its server host/port from `EdgarConectV2.java`; the checked-in default port is `2093`. Its host value still points to the original configured endpoint. Do not change it until a test host is deployed and reachable. For a controlled test build, set only the host to the test server's public IP or DNS name, keep port `2093`, and do not change JNI or native libraries.

## Test sequence

1. Connect from the controlled Android test build.
2. Confirm the `OnPlayerConnect` message and the input dialog render correctly.
3. Enter `READY`; confirm the positive dialog response message.
4. Cancel the dialog on a separate test connection; confirm cancellation handling.
5. Complete class selection and spawn; confirm the spawn callback message.
6. Send `/rodnoi_test` in chat; confirm the command callback.
7. Verify server name, client messages, disconnect and reconnect behavior.
8. Repeat with each supported Android ABI/device combination that will be supported.

Keep the server console and Android logcat from every test. Any disconnect, stuck loading screen, missing dialog or sync problem is a compatibility failure to investigate before enabling account/database/gameplay modules.

This test does not implement accounts or save player data. It exists only to prove the client/server boundary.

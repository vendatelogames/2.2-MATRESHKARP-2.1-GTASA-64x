# RODNOI RP — compatibility contract for the bundled Android client

## Status

This document records protocol details verified in the launcher repository. It is not a claim that a server build has already been tested against a phone.

**Initial server runtime candidate: open.mp v1.6.7.3218 in SA-MP 0.3.7 compatibility mode.** This was the latest official release found on 11 December 2026; choose the platform archive that matches the actual host OS. Set `network.allow_037_clients` explicitly to `true`. Do not move this candidate to production until the test matrix below passes with the actual APK. A vanilla SA-MP 0.3.7 server is a fallback comparison target, not a reason to guess at plugin compatibility.

## Facts verified in the client source

| Area | Verified implementation |
|---|---|
| Android game client | Bundled GTA:SA client plus a native SAMP networking client |
| Protocol label | `SAMP_VERSION = "0.3.7"` |
| Join version integer | `4057` |
| Client mod flag in join payload | `1` |
| Transport | RakNet `RakClientInterface` |
| Connect call | `Connect(host, port, 0, 0, 2)` |
| Nickname | Stored in client settings; max 24 characters in the native settings struct |
| Client server password | Applied to RakNet with `SetPassword` |
| Standard game features | SA-MP RPC-based dialogs, chat, player/vehicle sync, spawn and world events |
| Supported Android ABIs in the app | `armeabi-v7a` and `arm64-v8a` |

Source locations:
- `app/src/main/cpp/samp/main.h`: protocol version constant and client definitions.
- `app/src/main/cpp/samp/net/netgame.cpp`: RakNet connection, 0.3.7 join handshake and network states.
- `app/src/main/cpp/samp/net/netgame.h`: client-side network limits and sync pools.
- `app/src/main/cpp/samp/main.cpp`: JNI bridge from the Android activity to the native game networking client.
- `app/src/main/cpp/samp/settings.h` and `settings.cpp`: client nickname, host, port and server password settings.
- `app/src/main/cpp/samp/net/netrpc.cpp`: incoming server RPC parsing, including game initialization and dialogs.
- `app/src/main/java/ru/edgar/space/SAMP.java`: Java-side game activity, dialog bridge and native connection method.
- `app/src/main/java/ru/edgar/space/EdgarConectV2.java`: host and port used by `SAMP.connectEdgar()` for the native connection entry point.

## Important authentication boundary

The current `SAMP.connectEdgar()` path reads its game-server host and port from `EdgarConectV2.java`, then calls the native `connn(host, port)` entry point. The native connection entry point accepts only host and port. The native bridge then creates the game connection using the nickname and server password stored in client settings.

It does **not** currently pass a Firebase account token, launcher account ID or separate web-session token into the native game connection.

Therefore:
- Do not assume a Firebase/Google launcher login automatically authenticates the player to the Pawn gamemode.
- Do not repurpose the RakNet server password as a player's account password.
- For the first compatible MVP, use standard server-driven SA-MP dialogs for in-game account registration/login and handle responses in `OnDialogResponse`.
- Store account passwords only as strong password hashes in the database.
- A shared launcher/game account can be added later through a deliberate API/JNI session-token bridge. That requires a separate design and compatibility tests; it is not present today.

The client contains Java/native dialog support: it renders server dialogs and routes a player's response back to the native network client. This is the lowest-risk first authentication route because it does not require changing the launcher UI or its JNI interface.

Do not change the configured host/port until the target test server is deployed and reachable. At that point, change only the endpoint values needed for the test, preserving the existing native libraries and launcher flow.

## Custom client extensions

The client source contains custom code in addition to the standard 0.3.7 protocol, including a custom RakNet packet handler (packet ID 251) and project-specific asset/check logic.

The first RODNOI test gamemode must avoid relying on undocumented custom packet extensions. Start with standard 0.3.7 RPCs and only add custom packets after their payloads and behavior are verified against this exact client build.

Do not copy private or project-specific handshake constants into a new server implementation. The compatibility adapter must be tested with the actual client instead.

## Runtime candidate: open.mp

The official open.mp FAQ states that the server accepts SA-MP clients, and open.mp documents that 0.3.7 compatibility can be enabled through `network.allow_037_clients` (enabled by default in the referenced release notes).

This makes open.mp a sensible test candidate for the first isolated server, but it does not prove compatibility with every custom extension in this mobile client.

References:
- https://github.com/openmultiplayer/open.mp/releases (v1.6.7.3218, published 14 October 2026)
- https://open.mp/downloads/server
- https://open.mp/docs/faq
- https://open.mp/fa/blog/server-beta-9

Keep the initial test server plugin-free. Do not add MySQL, streamer, voice or other native plugins until the base handshake and gameplay RPCs work. Then pin versions only after confirming that the plugin ABI matches the chosen runtime and host OS.

## Smoke-test gamemode

A plugin-free test gamemode is available at `tests/launcher_smoke.pwn`. It checks connection callback, standard input dialog rendering/response, cancellation, spawn and chat command callbacks. The isolated open.mp test package is prepared by `setup-smoke-server.ps1`, which pins the runtime version and verifies the release archive SHA-256 before extraction. Instructions are in `tests/README.md`.

## Required validation matrix

Do not mark the server runtime as compatible until all checks pass:

1. Server starts from a clean directory with only the selected runtime and the minimal compiled gamemode.
2. The Android client connects using its existing launcher flow and reaches the server's player-connect callback.
3. Run `tests/launcher_smoke.pwn` and confirm its dialog, response, spawn and command checks.
4. Server name, join, chat, client messages and standard dialogs render correctly.
5. A dialog response reaches `OnDialogResponse` with the expected dialog ID, button, list item and input.
6. Character class selection and spawn complete without a stuck loading screen.
7. On-foot, passenger and vehicle synchronization work in both directions.
8. Server restart, intentional disconnect, reconnect and invalid server password behave predictably.
9. No custom packet is sent unless the corresponding client handler has been validated.
10. Run on both `armeabi-v7a` and `arm64-v8a` Android builds, plus an older API 26/27 device if those devices remain supported.
11. Capture server logs and Android logcat for every failed test; fix the root cause before adding gameplay features.

## Release gate

The Pawn source is not considered compatible merely because it compiles. The release gate is a successful end-to-end session with this exact launcher APK, the chosen server runtime and the tested device ABIs.

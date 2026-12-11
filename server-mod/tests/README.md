# Android launcher smoke test

Compile `launcher_smoke.pwn` as a temporary test gamemode using the exact Pawn compiler and include set supplied by the chosen server runtime.

## Test sequence

1. Start a clean, plugin-free test server and load this gamemode.
2. Connect from the existing RODNOI Android launcher flow.
3. Confirm `OnPlayerConnect` message and the input dialog render correctly.
4. Enter `READY`; confirm the positive dialog response message.
5. Cancel the dialog on a separate test connection; confirm cancellation handling.
6. Spawn and confirm the spawn callback message.
7. Send `/rodnoi_test` in chat; confirm the command callback.
8. Repeat on both supported Android ABIs if separate devices/builds are available.

This test intentionally has no database, no account storage and no third-party plugins. It verifies the first client/server boundary only. Delete it from the production server configuration after compatibility is proven.

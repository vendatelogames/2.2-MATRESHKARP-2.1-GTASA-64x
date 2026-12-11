# Gamemodes

Pawn source files live here. The CI build generates matching AMX files in its `rodnoi-pawn-amx` artifact.

- `rodnoi.pwn`: modular RODNOI RP development gamemode.
- `launcher_smoke.pwn`: temporary plugin-free client compatibility test (source is in `tests/`).

The smoke test is loaded by `config.smoke.json`. The roleplay gamemode is compiled but not enabled until client/server compatibility has passed.
# Pawn includes

The initial runtime candidate is open.mp, so project gamemodes include `<open.mp>`. The matching open.mp server package/compiler must provide the corresponding include set.

The `rodnoi/` subfolder contains project-owned modules. Add `server-mod/include` to the Pawn compiler include path.

If the compatibility test later selects a classic SA-MP runtime instead, switch the main include to the matching `<a_samp>` include only as a deliberate runtime-specific change. Do not mix include sets or plugin binaries from different distributions.

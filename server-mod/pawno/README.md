# Pawno compiler tools

This folder reserves the familiar SA-MP server layout for Pawn compiler tooling.

The project pins the compiler and standard includes from the official open.mp v1.6.7.3218 package in CI and in the Windows bootstrap. Compiler binaries are intentionally not committed to Git. The Linux test bootstrap deploys the precompiled AMX file and does not require a Pawn compiler on the VPS.

For local Windows compilation, use `server-mod/compile-pawn.ps1` with `pawncc.exe` and the matching open.mp include directory from the pinned package.
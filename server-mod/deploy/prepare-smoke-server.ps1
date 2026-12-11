param(
    [Parameter(Mandatory = $true)]
    [string]$ServerRoot,

    [string]$AmxPath,

    [switch]$ReplaceExistingConfig
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
if (-not $AmxPath) {
    $AmxPath = Join-Path $PSScriptRoot "build\launcher_smoke.amx"
}

$ServerRoot = (Resolve-Path $ServerRoot).Path
$ServerExecutable = Join-Path $ServerRoot "omp-server.exe"
$GameModesDirectory = Join-Path $ServerRoot "gamemodes"
$TargetConfig = Join-Path $ServerRoot "config.json"
$SourceConfig = Join-Path $PSScriptRoot "config.smoke.json"
$TargetAmx = Join-Path $GameModesDirectory "launcher_smoke.amx"

if (-not (Test-Path $ServerExecutable)) {
    throw "omp-server.exe was not found. Extract the official open.mp Windows server package into a separate test folder first."
}
if (-not (Test-Path $GameModesDirectory)) {
    throw "The server package is incomplete: gamemodes directory is missing."
}
if (-not (Test-Path $AmxPath)) {
    throw "Compiled smoke-test AMX was not found: $AmxPath. Run compile-pawn.ps1 first."
}
if (-not (Test-Path $SourceConfig)) {
    throw "Smoke-test config template is missing: $SourceConfig"
}

if (Test-Path $TargetConfig) {
    if (-not $ReplaceExistingConfig) {
        throw "config.json already exists. Review it, then rerun with -ReplaceExistingConfig to back it up and install the smoke-test configuration."
    }

    $Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $Backup = "$TargetConfig.rodnoi-backup-$Stamp"
    Copy-Item -Path $TargetConfig -Destination $Backup
    Write-Host "Existing config backed up to: $Backup"
}

Copy-Item -Path $AmxPath -Destination $TargetAmx -Force
Copy-Item -Path $SourceConfig -Destination $TargetConfig -Force

Write-Host ""
Write-Host "RODNOI smoke-test files installed:"
Write-Host "  Gamemode: $TargetAmx"
Write-Host "  Config:   $TargetConfig"
Write-Host ""
Write-Host "Start only this isolated test server with:"
Write-Host "  Push-Location '$ServerRoot'"
Write-Host "  .\omp-server.exe"
Write-Host "  Pop-Location"
Write-Host ""
Write-Host "The configured UDP port is 2093. Do not point the launcher at this server until the test host and firewall are ready."

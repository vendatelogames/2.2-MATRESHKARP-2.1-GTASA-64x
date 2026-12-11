param(
    [Parameter(Mandatory = $true)]
    [string]$OldKeystorePath,

    [Parameter(Mandatory = $true)]
    [string]$NewKeystorePath,

    [Parameter(Mandatory = $true)]
    [string]$OutputLineagePath,

    [string]$ApkSignerPath
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $OldKeystorePath)) { throw "Old signing keystore not found: $OldKeystorePath" }
if (-not (Test-Path $NewKeystorePath)) { throw "New signing keystore not found: $NewKeystorePath" }

if (-not $ApkSignerPath) {
    $SdkRoot = $env:ANDROID_SDK_ROOT
    if (-not $SdkRoot) { $SdkRoot = $env:ANDROID_HOME }
    if (-not $SdkRoot) { throw "Set ANDROID_SDK_ROOT or ANDROID_HOME, or pass -ApkSignerPath." }
    $BuildToolsRoot = Join-Path $SdkRoot "build-tools"
    $BuildTools = Get-ChildItem $BuildToolsRoot -Directory | Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1
    if (-not $BuildTools) { throw "Android SDK Build Tools were not found." }
    $ApkSignerPath = Join-Path $BuildTools.FullName "apksigner.bat"
}

if (-not (Test-Path $ApkSignerPath)) { throw "apksigner not found: $ApkSignerPath" }
$OutputDirectory = Split-Path -Parent $OutputLineagePath
if ($OutputDirectory -and -not (Test-Path $OutputDirectory)) { New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null }

# apksigner asks for both private-key passwords interactively.
& $ApkSignerPath rotate `
    --out $OutputLineagePath `
    --old-signer --ks $OldKeystorePath `
    --new-signer --ks $NewKeystorePath

if ($LASTEXITCODE -ne 0) { throw "Signing lineage creation failed with exit code $LASTEXITCODE." }
if (-not (Test-Path $OutputLineagePath)) { throw "Signing lineage file was not created." }
$Hash = Get-FileHash -Path $OutputLineagePath -Algorithm SHA256
Write-Host "Signing lineage created outside the repository:"
Write-Host $OutputLineagePath
Write-Host ("SHA-256: " + $Hash.Hash)

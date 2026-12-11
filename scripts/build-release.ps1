param(
    [Parameter(Mandatory = $true)]
    [string]$OldKeystorePath,

    [Parameter(Mandatory = $true)]
    [string]$NewKeystorePath,

    [Parameter(Mandatory = $true)]
    [string]$LineagePath,

    [string]$ApkSignerPath
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$GradleWrapper = Join-Path $ProjectRoot "gradlew.bat"

foreach ($RequiredPath in @($GradleWrapper, $OldKeystorePath, $NewKeystorePath, $LineagePath)) {
    if (-not (Test-Path $RequiredPath)) {
        throw "Required file not found: $RequiredPath"
    }
}

if (-not $ApkSignerPath) {
    $SdkRoot = $env:ANDROID_SDK_ROOT
    if (-not $SdkRoot) { $SdkRoot = $env:ANDROID_HOME }
    if (-not $SdkRoot) {
        throw "Set ANDROID_SDK_ROOT or ANDROID_HOME, or pass -ApkSignerPath."
    }

    $BuildToolsRoot = Join-Path $SdkRoot "build-tools"
    $BuildTools = Get-ChildItem $BuildToolsRoot -Directory |
        Sort-Object { [version]$_.Name } -Descending |
        Select-Object -First 1

    if (-not $BuildTools) { throw "Android SDK Build Tools were not found." }
    $ApkSignerPath = Join-Path $BuildTools.FullName "apksigner.bat"
}
if (-not (Test-Path $ApkSignerPath)) { throw "apksigner not found: $ApkSignerPath" }

Push-Location $ProjectRoot
try {
    & $GradleWrapper ":app:assembleRelease" "-ProdnoiAllowUnsignedRelease=true"
    if ($LASTEXITCODE -ne 0) {
        throw "Gradle Release build failed with exit code $LASTEXITCODE."
    }
}
finally {
    Pop-Location
}

$UnsignedApk = Join-Path $ProjectRoot "app\build\outputs\apk\release\app-release-unsigned.apk"
$SignedApk = Join-Path $ProjectRoot "app\build\outputs\apk\release\rodnoi-rp-release.apk"
if (-not (Test-Path $UnsignedApk)) { throw "Unsigned Release APK not found: $UnsignedApk" }

# Both signers are required by the certificate lineage: the oldest signer
# maintains compatibility for legacy Android; the newest signer is used
# on platforms that support the rotation.
# apksigner prompts for private-key passwords; no secrets are stored here.
& $ApkSignerPath sign `
    --ks $OldKeystorePath `
    --next-signer --ks $NewKeystorePath `
    --lineage $LineagePath `
    --rotation-min-sdk-version 28 `
    --out $SignedApk `
    $UnsignedApk
if ($LASTEXITCODE -ne 0) { throw "APK signing failed with exit code $LASTEXITCODE." }

& $ApkSignerPath verify --verbose --print-certs --min-sdk-version 26 $SignedApk
if ($LASTEXITCODE -ne 0) { throw "APK signature verification failed." }

$Hash = Get-FileHash -Path $SignedApk -Algorithm SHA256
Write-Host ""
Write-Host "Release APK successfully signed and verified:"
Write-Host $SignedApk
Write-Host ("SHA-256: " + $Hash.Hash)

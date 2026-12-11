param(
    [Parameter(Mandatory = $true)]
    [string]$DestinationPath
)

$ErrorActionPreference = "Stop"

$Version = "v1.6.7.3218"
$AssetName = "open.mp-win-x86.zip"
$ExpectedSha256 = "DB44B6CEDC78E79FA4C7470EC81186AD9E880AD34529AE78FDD FEA70EC603223".Replace(" ", "")
$DownloadUrl = "https://github.com/openmultiplayer/open.mp/releases/download/$Version/$AssetName"

$DestinationPath = [IO.Path]::GetFullPath($DestinationPath)
if (-not (Test-Path $DestinationPath)) { New-Item -ItemType Directory -Path $DestinationPath -Force | Out-Null }
if ((Get-ChildItem -LiteralPath $DestinationPath -Force | Measure-Object).Count -gt 0) { throw "DestinationPath must be empty. Use a separate isolated folder: $DestinationPath" }

$TempArchive = Join-Path $env:TEMP $AssetName
$ExtractPath = Join-Path $env:TEMP ("rodnoi-openmp-" + [guid]::NewGuid().ToString("N"))
$CompileScript = Join-Path $PSScriptRoot "compile-pawn.ps1"
$PrepareScript = Join-Path $PSScriptRoot "deploy\prepare-smoke-server.ps1"
$BuildOutput = Join-Path $PSScriptRoot "build"

try {
    Write-Host "Downloading official open.mp $Version package..."
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $TempArchive

    $ActualHash = (Get-FileHash -Path $TempArchive -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($ActualHash -ne $ExpectedSha256) { throw "SHA-256 mismatch for $AssetName. Expected $ExpectedSha256, received $ActualHash." }
    Write-Host "PASS: official release archive SHA-256 verified."

    New-Item -ItemType Directory -Path $ExtractPath -Force | Out-Null
    Expand-Archive -Path $TempArchive -DestinationPath $ExtractPath -Force

    $PawnCompiler = Get-ChildItem -Path $ExtractPath -Recurse -Filter "pawncc.exe" | Select-Object -First 1
    $OpenMpInclude = Get-ChildItem -Path $ExtractPath -Recurse -Filter "open.mp.inc" | Select-Object -First 1
    $ServerBinary = Get-ChildItem -Path $ExtractPath -Recurse -Filter "omp-server.exe" | Select-Object -First 1
    if (-not $PawnCompiler) { throw "The official package does not contain pawncc.exe." }
    if (-not $OpenMpInclude) { throw "The official package does not contain open.mp.inc." }
    if (-not $ServerBinary) { throw "The official package does not contain omp-server.exe." }

    Write-Host "Compiling both RODNOI Pawn entry points..."
    & $CompileScript -PawnCompiler $PawnCompiler.FullName -RuntimeInclude $OpenMpInclude.DirectoryName -OutputDirectory $BuildOutput -TreatWarningsAsErrors
    if ($LASTEXITCODE -ne 0) { throw "Pawn compilation failed. The test server was not deployed." }

    Write-Host "Extracting isolated server package..."
    Expand-Archive -Path $TempArchive -DestinationPath $DestinationPath -Force
    $ExtractedServerBinary = Get-ChildItem -Path $DestinationPath -Recurse -Filter "omp-server.exe" | Select-Object -First 1
    if (-not $ExtractedServerBinary) { throw "The extracted server executable was not found in DestinationPath." }

    & $PrepareScript -ServerRoot $ExtractedServerBinary.DirectoryName -AmxPath (Join-Path $BuildOutput "launcher_smoke.amx") -ReplaceExistingConfig

    Write-Host ""
    Write-Host "RODNOI isolated compatibility test is prepared."
    Write-Host "Server folder: $($ExtractedServerBinary.DirectoryName)"
    Write-Host "Pinned runtime: open.mp $Version"
    Write-Host "Configured game port: UDP 2093"
    Write-Host "Start the server manually only after reviewing its config and firewall."
}
finally {
    if (Test-Path $TempArchive) { Remove-Item $TempArchive -Force }
    if (Test-Path $ExtractPath) { Remove-Item $ExtractPath -Recurse -Force }
}

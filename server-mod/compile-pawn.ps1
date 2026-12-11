param(
    [Parameter(Mandatory = $true)]
    [string]$PawnCompiler,

    [Parameter(Mandatory = $true)]
    [string]$RuntimeInclude,

    [string]$OutputDirectory,

    [switch]$TreatWarningsAsErrors
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$ProjectInclude = Join-Path $PSScriptRoot "include"
$Sources = @(
    (Join-Path $PSScriptRoot "tests\launcher_smoke.pwn"),
    (Join-Path $PSScriptRoot "gamemodes\rodnoi.pwn")
)

foreach ($Required in @($PawnCompiler, $RuntimeInclude, $ProjectInclude)) {
    if (-not (Test-Path $Required)) {
        throw "Required compiler path does not exist: $Required"
    }
}
if (-not (Test-Path (Join-Path $RuntimeInclude "open.mp.inc"))) {
    throw "Runtime include folder does not contain open.mp.inc: $RuntimeInclude"
}
if (-not $OutputDirectory) {
    $OutputDirectory = Join-Path $PSScriptRoot "build"
}
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null

$Failed = $false
foreach ($Source in $Sources) {
    $Name = [IO.Path]::GetFileNameWithoutExtension($Source)
    $Output = Join-Path $OutputDirectory ($Name + ".amx")
    Write-Host ""
    Write-Host "Compiling $Source"

    $CompilerOutput = & $PawnCompiler $Source "-i$RuntimeInclude" "-i$ProjectInclude" "-o$Output" 2>&1
    $ExitCode = $LASTEXITCODE
    $CompilerOutput | ForEach-Object { Write-Host $_ }

    if ($ExitCode -ne 0) {
        Write-Error "Pawn compiler failed for $Name with exit code $ExitCode."
        $Failed = $true
        continue
    }

    $OutputText = ($CompilerOutput | Out-String)
    if ($OutputText -match "(?im)\b\d+\s+error\(s\)") {
        if ($OutputText -notmatch "(?im)^\s*0\s+error\(s\)") {
            Write-Error "Compiler reported errors for $Name."
            $Failed = $true
            continue
        }
    }

    if ($TreatWarningsAsErrors -and $OutputText -match "(?im)warning\s+\d+") {
        Write-Error "Compiler reported warnings for $Name; warnings are treated as errors."
        $Failed = $true
        continue
    }

    if (-not (Test-Path $Output)) {
        Write-Error "Compiler returned success but did not create $Output."
        $Failed = $true
        continue
    }

    Write-Host "PASS: $Name -> $Output"
}

if ($Failed) {
    throw "One or more Pawn compile checks failed."
}
Write-Host ""
Write-Host "All Pawn compile checks passed."

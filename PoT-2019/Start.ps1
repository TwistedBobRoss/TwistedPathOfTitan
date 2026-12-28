# Adapted from Captain Gecko's Start.ps1 (public image, with permission).
# Keep the GSA environment contract and persistent install root.
$ErrorActionPreference = 'Stop'
$installDir = 'C:\serverfiles'
$updater = 'C:\AlderonGamesCmd-Win64.exe'
$serverExe = Join-Path $installDir 'PathOfTitans\Binaries\Win64\PathOfTitansServer-Win64-Shipping.exe'

Write-Host '--- Path of Titans GSA Boot (PoT 2019) ---'

try {
    foreach ($name in @('AG_AUTH_TOKEN', 'BRANCH', 'GUID', 'DATABASE', 'GAME_PORT')) {
        $value = [Environment]::GetEnvironmentVariable($name, 'Process')
        if ([string]::IsNullOrWhiteSpace($value)) {
            throw "Required GSA environment variable $name is empty."
        }
    }
    $guidValue = [Guid]::Empty
    if (-not [Guid]::TryParse($env:GUID, [ref]$guidValue) -or $guidValue -eq [Guid]::Empty) {
        throw 'GUID must be a non-empty UUID.'
    }
    $port = 0
    if (-not [int]::TryParse($env:GAME_PORT, [ref]$port) -or $port -lt 1 -or $port -gt 65535) {
        throw 'GAME_PORT must be a valid port number.'
    }
    if ($env:DATABASE -notin @('Local','Remote')) {
        throw 'DATABASE must be Local or Remote.'
    }
    if ($env:BRANCH -notmatch '^[a-zA-Z0-9_.-]+$') {
        throw 'BRANCH contains unsupported characters.'
    }
    if (-not (Test-Path -LiteralPath $updater -PathType Leaf)) {
        throw 'AlderonGamesCmd is missing from the image.'
    }
    New-Item -Path $installDir -ItemType Directory -Force | Out-Null
    Write-Host '[UPDATE] Checking server files...'
    & $updater --game path-of-titans --server true --beta-branch $env:BRANCH --auth-token $env:AG_AUTH_TOKEN --install-dir $installDir
    $updateExit = $LASTEXITCODE
    if ($updateExit -ne 0) {
        Write-Warning "AlderonGamesCmd failed (exit code $updateExit)."
        exit $updateExit
    }
    if (-not (Test-Path -LiteralPath $serverExe -PathType Leaf)) {
        throw 'Game server executable is missing after update.'
    }

    & cmd.exe /d /c C:\Start.bat
    $serverExit = $LASTEXITCODE
    exit $serverExit
} catch {
    Write-Error -Message $_.Exception.Message -ErrorAction Continue
    exit 1
}

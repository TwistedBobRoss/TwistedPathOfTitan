# Prefer an OS-matched Windows Server LTSC host; Hyper-V isolation is an alternative for candidate builds on compatible newer hosts.
[CmdletBinding()]
param(
    [ValidateSet('2019','2022','2025')][string]$Version = '2019',
    [string]$ImageRepository = 'ghcr.io/twistedbobross/pot-2019',
    [ValidateSet('process','hyperv')][string]$Isolation = 'process',
    [switch]$SkipSmokeTest
)
$ErrorActionPreference = 'Stop'
Get-Command docker -ErrorAction Stop | Out-Null
$builds = @{ '2019' = 17763; '2022' = 20348; '2025' = 26100 }
$expected = $builds[$Version]
$hostBuild = [int](Get-CimInstance Win32_OperatingSystem).BuildNumber
if ($Isolation -eq 'process' -and $hostBuild -ne $expected) {
    throw "Server $Version requires OS build $expected for this process-isolated build; current host is $hostBuild."
}
if ($Isolation -eq 'hyperv' -and $hostBuild -lt $expected) { throw 'Hyper-V isolation cannot run a newer Windows image on an older host.' }
$dockerOS = & docker info --format '{{.OSType}}'
if ($LASTEXITCODE -ne 0 -or $dockerOS -ne 'windows') { throw 'A running Windows Docker engine is required.' }
$image = "$($ImageRepository):server-$Version"
$base = if ($Version -eq '2019') { 'mcr.microsoft.com/windows:ltsc2019' } else { "mcr.microsoft.com/windows/server:ltsc$Version" }
$env:DOCKER_BUILDKIT = '0'

& docker build --pull --isolation=$Isolation --build-arg "WINDOWS_BASE=$base" --tag $image $PSScriptRoot
if ($LASTEXITCODE -ne 0) { throw "Docker build failed: $LASTEXITCODE" }
$actualVersion = & docker image inspect --format '{{.OsVersion}}' $image
if ($LASTEXITCODE -ne 0 -or ([version]$actualVersion).Build -ne $expected) { throw "Unexpected image OS version: $actualVersion" }

if (-not $SkipSmokeTest) {
    # Verify that the image starts and contains its runtime entrypoint and updater.
    & docker run --rm --isolation=$Isolation --entrypoint powershell $image -NoProfile -NonInteractive -Command "if (-not (Test-Path C:/AlderonGamesCmd-Win64.exe) -or -not (Test-Path C:/Start.ps1) -or -not (Test-Path C:/Start.bat)) { exit 1 }; exit 0"
    if ($LASTEXITCODE -ne 0) { throw 'Container dependency smoke test failed.' }

    # A missing token must fail before downloads or game launch. Read docker logs
    # after the container exits so Hyper-V and process isolation use the same check.
    $probeName = "pot-missing-token-$([Guid]::NewGuid().ToString('N'))"
    $status = $null
    $runOutput = @()
    $containerLogs = @()
    $oldPreference = $ErrorActionPreference
    try {
        # Docker writes the expected nonzero container exit to stderr; keep that
        # native-command diagnostic capturable instead of terminating this script.
        $ErrorActionPreference = 'Continue'
        $runOutput = & docker run --name $probeName --isolation=$Isolation $image 2>&1
        $status = $LASTEXITCODE
        $containerLogs = & docker logs $probeName 2>&1
    } finally {
        $ErrorActionPreference = $oldPreference
        & docker rm -f $probeName 2>$null | Out-Null
        $global:LASTEXITCODE = 0
    }
    $startupText = (@($runOutput) + @($containerLogs) | ForEach-Object { "$_" }) -join [Environment]::NewLine
    if ($status -ne 1 -or $startupText -notmatch 'Required GSA environment variable AG_AUTH_TOKEN is empty') {
        throw "Missing-token startup check failed (exit $status). Container output: $startupText"
    }
}
Write-Host "Local candidate image: $image ($actualVersion). Full GameServerApp/game testing still required."

# The expected missing-token run exits 1; reset the native status after successful smoke checks.
$global:LASTEXITCODE = 0

# Run on a Windows Server 2022 Docker host, or another compatible Windows
# container host. The image is downloaded and a stopped container is created.
# No game server starts, and no existing GSA container is accessed.
[CmdletBinding()]
param(
    [string]$Image = 'captaingecko/pot-server@sha256:81caab743c73b3fa0af62aad20832ecef3741971ae24bb0e1b89a50002cfa76e',
    [string]$Destination = (Join-Path $PSScriptRoot 'upstream-reference')
)

$ErrorActionPreference = 'Stop'
function Assert-DockerSuccess([string]$Operation) {
    if ($LASTEXITCODE -ne 0) { throw "$Operation failed (Docker exit code $LASTEXITCODE)." }
}

Get-Command docker -ErrorAction Stop | Out-Null
$Destination = [IO.Path]::GetFullPath($Destination)
New-Item -ItemType Directory -Force -Path $Destination | Out-Null
foreach ($file in @('Start.ps1', 'Start.bat')) {
    if (Test-Path -LiteralPath (Join-Path $Destination $file)) {
        throw "Refusing to overwrite existing file: $file"
    }
}

$container = 'pot2019-source-' + [Guid]::NewGuid().ToString('N')
$created = $false
try {
    docker pull $Image
    Assert-DockerSuccess 'Image pull'
    docker create --name $container $Image
    Assert-DockerSuccess 'Stopped container creation'
    $created = $true
    foreach ($file in @('Start.ps1', 'Start.bat')) {
        $source = '{0}:C:/{1}' -f $container, $file
        docker cp $source (Join-Path $Destination $file)
        Assert-DockerSuccess "Copy $file"
    }
    Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $Destination 'Start.ps1'), (Join-Path $Destination 'Start.bat') | Format-Table -AutoSize
} finally {
    if ($created) { docker rm $container | Out-Null; if ($LASTEXITCODE -ne 0) { Write-Warning "Temporary stopped container could not be removed: $container" } }
}

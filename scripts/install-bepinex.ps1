# Installs BepInEx 6 (IL2CPP, win-x64) into the game folder.
. (Join-Path $PSScriptRoot 'common.ps1')

$BepInExUrl = 'https://builds.bepinex.dev/projects/bepinex_be/793/BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.793%2Bdbc82f0.zip'
$BepInExSha256 = '5b63d7d0e92a2448ccd13b738ff95ff1cc1026c6d718555d4df8e6c824953ac4'
$CacheBase = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { [IO.Path]::GetTempPath() }
$Cache = Join-Path $CacheBase 'silent-dungeon'

if ((Test-Path -LiteralPath (Join-Path $GameDir 'winhttp.dll')) -or
    (Test-Path -LiteralPath (Join-Path $GameDir 'BepInEx\core'))) {
    Write-Host "BepInEx is already installed in $GameDir."
    exit 0
}

New-Item -ItemType Directory -Force -Path $Cache | Out-Null
$Zip = Join-Path $Cache 'bepinex-be793.zip'
if (-not (Test-Path -LiteralPath $Zip)) {
    Write-Host 'Downloading BepInEx 6.0.0-be.793...'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $BepInExUrl -OutFile $Zip -UseBasicParsing
}
if ((Get-FileHash -LiteralPath $Zip -Algorithm SHA256).Hash -ne $BepInExSha256) {
    throw "Checksum mismatch for $Zip; delete it and rerun."
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$Archive = [IO.Compression.ZipFile]::OpenRead($Zip)
try {
    # File list used by uninstall.ps1 -All (same format as the .sh scripts)
    $Names = ($Archive.Entries | ForEach-Object { $_.FullName }) -join "`n"
    [IO.File]::WriteAllText((Join-Path $GameDir '.silent-dungeon-bepinex-files'), "$Names`n",
        (New-Object Text.UTF8Encoding $false))
    foreach ($Entry in $Archive.Entries) {
        $Target = Join-Path $GameDir $Entry.FullName
        if ($Entry.FullName.EndsWith('/')) {
            New-Item -ItemType Directory -Force -Path $Target | Out-Null
        } elseif (-not (Test-Path -LiteralPath $Target)) {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Target) | Out-Null
            [IO.Compression.ZipFileExtensions]::ExtractToFile($Entry, $Target)
        }
    }
} finally {
    $Archive.Dispose()
}
New-Item -ItemType Directory -Force -Path (Join-Path $GameDir 'BepInEx\plugins') | Out-Null

Write-Host @"

BepInEx installed into: $GameDir

Next steps:
  1. Launch the game once, wait for the main menu, then quit.
     This generates BepInEx\interop\ (takes a few minutes).
  2. .\scripts\build.ps1
"@

# Dot-sourced by the other .ps1 scripts. Sets $GameDir.
# Order: GAME_DIR environment variable, then .game-dir (saved path), then a prompt.

$ErrorActionPreference = 'Stop'
$GameFolder = 'ENDLESS Dungeon'
$RepoDir = Split-Path -Parent $PSScriptRoot
$GameDirFile = Join-Path $RepoDir '.game-dir'

function Test-GameDir([string]$Path) {
    return $Path -and (Test-Path -LiteralPath (Join-Path $Path "$GameFolder.exe") -PathType Leaf)
}

# Strips surrounding whitespace, quotes and trailing slashes from a pasted path
function Get-CleanPath([string]$Path) {
    $p = $Path.Trim().Trim('"', "'")
    if ($p.Length -gt 3) { $p = $p.TrimEnd('\', '/') }
    return $p
}

function Read-GameDir {
    if (-not [Environment]::UserInteractive -or [Console]::IsInputRedirected) {
        throw "Game folder not set. Set `$env:GAME_DIR = 'C:\path\to\$GameFolder' or run this script in a terminal."
    }
    while ($true) {
        Write-Host "Enter the path to your $GameFolder folder (the one containing '$GameFolder.exe')."
        $p = Get-CleanPath (Read-Host 'Path')
        if (Test-GameDir $p) { return $p }
        Write-Host "'$GameFolder.exe' not found in: $p" -ForegroundColor Red
    }
}

function Save-GameDir([string]$Path) {
    [IO.File]::WriteAllText($GameDirFile, "$Path`n", (New-Object Text.UTF8Encoding $false))
    Write-Host "Saved to $GameDirFile"
}

if ($env:GAME_DIR) {
    $GameDir = Get-CleanPath $env:GAME_DIR
} elseif (Test-Path -LiteralPath $GameDirFile) {
    $GameDir = Get-CleanPath ([IO.File]::ReadAllLines($GameDirFile)[0])
    if (-not (Test-GameDir $GameDir)) {
        Write-Host "Saved game folder is no longer valid: $GameDir" -ForegroundColor Yellow
        $GameDir = Read-GameDir
        Save-GameDir $GameDir
    }
} else {
    $GameDir = Read-GameDir
    Save-GameDir $GameDir
}

if (-not (Test-GameDir $GameDir)) {
    throw "'$GameFolder.exe' not found in: $GameDir"
}

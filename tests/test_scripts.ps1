# Runs install-bepinex.ps1 / uninstall.ps1 against a fake game folder.
# Downloads BepInEx (~75 MB) unless it is already cached.
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $PSScriptRoot
$Scripts = Join-Path $Repo 'scripts'
$Work = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid().ToString())
$Shell = (Get-Process -Id $PID).Path

function Fail([string]$Message) { throw "FAIL: $Message" }
function Pass([string]$Message) { Write-Host "ok: $Message" }
function Invoke-Script([string]$Name, [string[]]$Arguments = @()) {
    $out = & $Shell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Scripts $Name) @Arguments 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { Fail "$Name exited $LASTEXITCODE`n$out" }
    return $out
}

try {
    $Game = Join-Path $Work 'ENDLESS Dungeon'
    New-Item -ItemType Directory -Force -Path $Game | Out-Null
    New-Item -ItemType File -Path (Join-Path $Game 'ENDLESS Dungeon.exe') | Out-Null
    $env:GAME_DIR = $Game

    Invoke-Script 'install-bepinex.ps1' | Out-Null
    if (-not (Test-Path (Join-Path $Game 'winhttp.dll')) -or
        -not (Test-Path (Join-Path $Game 'BepInEx\core\BepInEx.Core.dll'))) { Fail 'install' }
    if (-not (Test-Path (Join-Path $Game 'BepInEx\plugins')) -or
        -not (Test-Path (Join-Path $Game '.silent-dungeon-bepinex-files'))) { Fail 'install record' }
    Pass 'install'

    if ((Invoke-Script 'install-bepinex.ps1') -notmatch 'already installed') { Fail 'second install not skipped' }
    Pass 'install is idempotent'

    $Plugin = Join-Path $Game 'BepInEx\plugins\SilentDungeon'
    New-Item -ItemType Directory -Force -Path $Plugin | Out-Null
    New-Item -ItemType File -Path (Join-Path $Plugin 'SilentDungeon.dll') | Out-Null
    Invoke-Script 'uninstall.ps1' | Out-Null
    if ((Test-Path $Plugin) -or -not (Test-Path (Join-Path $Game 'winhttp.dll'))) { Fail 'plugin only uninstall' }
    Pass 'plugin only uninstall'

    Invoke-Script 'uninstall.ps1' @('-All') | Out-Null
    foreach ($p in 'BepInEx', 'winhttp.dll', 'dotnet', '.silent-dungeon-bepinex-files') {
        if (Test-Path (Join-Path $Game $p)) { Fail "full uninstall left $p" }
    }
    if (-not (Test-Path (Join-Path $Game 'ENDLESS Dungeon.exe'))) { Fail 'full uninstall removed the game' }
    Pass 'full uninstall'

    $FakeRepo = Join-Path $Work 'repo'
    New-Item -ItemType Directory -Force -Path (Join-Path $FakeRepo 'scripts') | Out-Null
    Copy-Item (Join-Path $Scripts 'common.ps1') (Join-Path $FakeRepo 'scripts')
    [IO.File]::WriteAllText((Join-Path $FakeRepo '.game-dir'), "`"$Game\`"`n")
    Remove-Item Env:GAME_DIR
    $Resolved = & $Shell -NoProfile -ExecutionPolicy Bypass -Command ". '$FakeRepo\scripts\common.ps1'; `$GameDir"
    if ($Resolved -ne $Game) { Fail "saved .game-dir not read (got '$Resolved')" }
    Pass 'reads saved .game-dir'

    Write-Host 'all script tests passed'
} finally {
    Remove-Item Env:GAME_DIR -ErrorAction SilentlyContinue
    if (Test-Path $Work) { Remove-Item -LiteralPath $Work -Recurse -Force }
}

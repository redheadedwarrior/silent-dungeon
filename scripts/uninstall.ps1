# Removes the plugin. -All also removes BepInEx (including other plugins and configs).
param([switch]$All)
. (Join-Path $PSScriptRoot 'common.ps1')

$Plugin = Join-Path $GameDir 'BepInEx\plugins\SilentDungeon'
if (Test-Path -LiteralPath $Plugin) { Remove-Item -LiteralPath $Plugin -Recurse -Force }
Write-Host 'Removed the Silent Dungeon plugin.'

if ($All) {
    $List = Join-Path $GameDir '.silent-dungeon-bepinex-files'
    if (-not (Test-Path -LiteralPath $List)) {
        throw 'No install record found; not touching BepInEx.'
    }
    [IO.File]::ReadAllLines($List) | Where-Object { $_ -and -not $_.EndsWith('/') } | ForEach-Object {
        $f = Join-Path $GameDir $_
        if (Test-Path -LiteralPath $f) { Remove-Item -LiteralPath $f -Force }
    }
    foreach ($d in 'BepInEx', 'dotnet') {
        $p = Join-Path $GameDir $d
        if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force }
    }
    Remove-Item -LiteralPath $List -Force
    Write-Host 'Removed BepInEx.'
}

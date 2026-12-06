# Builds the plugin into <game>\BepInEx\plugins\SilentDungeon.
. (Join-Path $PSScriptRoot 'common.ps1')

if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    throw 'dotnet SDK (6.0 or newer) not found.'
}
if (-not (Test-Path -LiteralPath (Join-Path $GameDir 'BepInEx\interop\TED.Runtime.dll'))) {
    throw "Missing $GameDir\BepInEx\interop\. Run scripts\install-bepinex.ps1, then launch the game once."
}

dotnet build (Join-Path $RepoDir 'src\SilentDungeon.csproj') -c Release "-p:GameDir=$GameDir"
exit $LASTEXITCODE

# Silent Dungeon

A BepInEx mod for **ENDLESS Dungeon** that strips out the scripted story presentation to get closer to the quiet, unguided and open feel of *Dungeon of the Endless*.

## Why?

I loved *Dungeon of the Endless* and the feel it had when you learning everything without much help or forced story/dialouge. I think that's one of the biggest issues people have with the game. I'm in the process of making a series of mods to bring that feel to Endless Dungeon.

This plan includes:

- Unlock all heroes from the start and optionally locking heroes behind challenges similar to *Dungeon of the Endless*.
- Bringing back more modes/challenges from the original *Dungeon of the Endless*.
- Heros from the original *Dungeon of the Endless*.
- Rebalancing.
- Higher difficulty modes.

The above changes will likely not be in this repo/mod, but will be linked here when (and if) released.

## What it does

| Setting (`BepInEx/config/silentdungeon.cfg`) | Default | Effect |
|---|---|---|
| `SkipCinematics` | on | Skips every cinematic the game lets you skip. |
| `NoBarks` | on | No hero/NPC one liners (text or voice). Patches `TalkSystem.TriggerBark`. WIP - not everything covered yet. |
| `NoAutomaticTalks` | on | No conversations that open on their own. Patches `TalkSystem.ShowAutomaticTalk`. |
| `NoAssignedTalks` | on | Characters have no conversation to start when you interact with them. Patches `TalkSystem.AssignTalk`. |
| `NoHeroQuests` | off | Turns off per hero story quests. Patches `QuestManager.ActivateQuests`. WIP - locks content, need to either unlock everything from the start or make them unlockable through challenge quests like *Dungeon of the Endless*. |

### Trade offs

- Talks and hero quests are tied to any meta progression. With `NoAssignedTalks` or `NoHeroQuests`, the rewards behind them won't unlock.
  - Will likely make them unlockable through challenge quests, but this requires some thought into what is 'fair'.
- Co-op untested. Ideally everyone should run the same settings. The host's game decides most story events... needs work.
- Windows/macOS: the install scripts are tested, but the mod itself has only been played on Linux so far.

## Install

The game only ships for Windows; Linux (Proton) and macOS (CrossOver/Whisky) run that same build, so there is one release zip for everyone. To find your game folder (the one with `ENDLESS Dungeon.exe`): Steam → right click ENDLESS Dungeon → Manage → Browse local files.

1. **Install BepInEx** [6.0.0-be.793, IL2CPP, win-x64](https://builds.bepinex.dev/projects/bepinex_be/793/BepInEx-Unity.IL2CPP-win-x64-6.0.0-be.793%2Bdbc82f0.zip): unzip it into the game folder. (Or run `scripts/install-bepinex.sh` / `scripts\install-bepinex.ps1`, which also checks the download's SHA256.)
2. **Let the game load BepInEx:**
   - **Windows:** nothing to do.
   - **Linux (Steam/Proton):** set the launch option `WINEDLLOVERRIDES="winhttp=n,b" %command%` (Properties → General → Launch Options).
   - **macOS (CrossOver/Whisky):** open the bottle's Wine configuration, Libraries tab, add `winhttp` and set it to *Native then Builtin*.
3. **Launch the game once** and wait for the main menu, then quit. The first start takes a few minutes while BepInEx generates `BepInEx/interop/`.
4. **Install the mod:** download `SilentDungeon-x.y.z.zip` from [Releases](https://github.com/redheadedwarrior/silent-dungeon/releases) and unzip it into the game folder. It only adds `BepInEx/plugins/SilentDungeon/`.
5. **Launch again.** `BepInEx/LogOutput.log` should contain `Silent Dungeon 0.1.0 loaded.` Settings are in `BepInEx/config/silentdungeon.cfg` after the first launch with the mod.

### Uninstall

- **Mod only:** delete `BepInEx/plugins/SilentDungeon/`.
- **BepInEx too:** delete `BepInEx/`, `dotnet/`, `winhttp.dll`, `doorstop_config.ini`, `.doorstop_version` and `changelog.txt` from the game folder, and remove the launch option or `winhttp` override.

The scripts do the same: `uninstall.sh` / `uninstall.ps1` (mod only), `uninstall.sh --all` / `uninstall.ps1 -All` (BepInEx too).

## Building from source

Requires the [.NET SDK](https://dotnet.microsoft.com/download) 6 or newer and BepInEx installed with `BepInEx/interop/` generated (steps 1 to 3 above).

| | Linux / macOS | Windows (PowerShell) |
|---|---|---|
| .NET SDK | `sudo apt install dotnet-sdk-8.0` / `brew install --cask dotnet-sdk` | `winget install Microsoft.DotNet.SDK.8` |
| Install BepInEx | `./scripts/install-bepinex.sh` | `.\scripts\install-bepinex.ps1` |
| Build and install the mod | `./scripts/build.sh` | `.\scripts\build.ps1` |
| Uninstall | `./scripts/uninstall.sh [--all]` | `.\scripts\uninstall.ps1 [-All]` |

- The first script you run asks for the game folder and saves it in `.game-dir` (not committed). Set `GAME_DIR` to override it.
- On macOS the game folder is inside the bottle, typically `~/Library/Application Support/CrossOver/Bottles/<bottle>/drive_c/Program Files (x86)/Steam/steamapps/common/ENDLESS Dungeon` for CrossOver.
- If Windows blocks the scripts, run them with `powershell -ExecutionPolicy Bypass -File scripts\install-bepinex.ps1` (same for the others).

## Finding things to patch

The game is IL2CPP (Unity 2021.3.22f1, metadata v29). `tools/dump_metadata.py` lists every type with its assembly, fields, methods and parameter names, without running any third party tool:

```sh
python3 tools/dump_metadata.py \
  "<game>/Endless Dungeon_Data/il2cpp_data/Metadata/global-metadata.dat" dumps/types.txt
```

Parameter and return types are not resolved. For those, open `BepInEx/interop/TED.Runtime.dll` (generated on first launch) in ILSpy, or run Cpp2IL. Almost all gameplay code is in `TED.Runtime.dll`. The story systems are `Game.TalkSystem`, `Game.CinematicSystem`, `Game.QuestManager` and `Game.UnlockableManager`.

## Releasing

Versions follow [Semantic Versioning](https://semver.org/) and changes are tracked in [`CHANGELOG.md`](CHANGELOG.md) ([Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format). Add entries under `## [Unreleased]` as you work.

1. Pick the version: `x.y.Z` for fixes, `x.Y.0` for new settings/features, `X.0.0` for breaking changes (e.g. renamed config keys).
2. Set it in both `src/SilentDungeon.csproj` (`<Version>`) and `src/Plugin.cs` (`Version`).
3. In `CHANGELOG.md`, add `## [x.y.z] - YYYY-MM-DD` below `## [Unreleased]` so the pending entries move under it, and update the links at the bottom:
   ```
   [Unreleased]: https://github.com/redheadedwarrior/silent-dungeon/compare/vx.y.z...HEAD
   [x.y.z]: https://github.com/redheadedwarrior/silent-dungeon/compare/vPREVIOUS...vx.y.z
   ```
   For the first release, link `[0.1.0]` to `https://github.com/redheadedwarrior/silent-dungeon/releases/tag/v0.1.0` instead.
4. Commit, then build the zip:
   ```sh
   ./scripts/release.sh   # dist/SilentDungeon-x.y.z.zip
   ```
   It refuses to build with uncommitted changes, mismatched versions, or no changelog entry for the version.
5. Tag and push:
   ```sh
   git tag vx.y.z
   git push origin main vx.y.z
   ```
   The `Release` workflow checks the tag against both versions and creates a draft GitHub release with that version's changelog section as notes.
6. Upload `dist/SilentDungeon-x.y.z.zip` to the draft and publish it.

The build needs the game's BepInEx interop assemblies, so the zip is built locally rather than in CI. CI (`.github/workflows/ci.yml`) checks C# formatting, runs the Python tests, tests the install scripts on Linux, macOS and Windows, and lints the scripts.

# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-06

### Added
- `SkipCinematics` setting: skips every cinematic the game allows to be skipped.
- `NoBarks` setting: removes hero and NPC one liners (text and voice).
- `NoAutomaticTalks` setting: blocks conversations that open on their own.
- `NoAssignedTalks` setting: characters no longer offer a conversation when interacted with.
- `NoHeroQuests` setting (off by default): disables per-hero story quests.
- `VerboseLogging` setting: logs every blocked bark, talk and skipped cinematic.
- Scripts to install BepInEx, build and uninstall: bash for Linux (Proton) and macOS (CrossOver/Whisky), PowerShell for Windows.
- `scripts/release.sh` to package a release zip.
- `tools/dump_metadata.py`: lists types and methods from the game's IL2CPP metadata.

[Unreleased]: https://github.com/redheadedwarrior/silent-dungeon/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/redheadedwarrior/silent-dungeon/releases/tag/v0.1.0

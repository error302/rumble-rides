# Apex Coast — Changelog

All notable changes to Project Apex Coast will be documented in this file.

---

## [0.2.0] - 2026-09-29

### Added
- Created `ApexTheme.luau` with Gran Turismo / modern motorsport palette (slate dark surfaces, amber primary, electric cyan secondary, Michroma / Gotham typography).
- Created `ARCHITECTURE.md` documenting server/client authority boundaries, remotes, and folder layouts.
- Created `DEVLOG.md` tracking build milestones and verification results.
- Added dynamic checkpoint count detection in `RaceManager.luau` via `TotalCheckpoints` attribute and track hierarchy query.

### Changed
- Rebranded core project namespaces from `RumbleRides` to `ApexCoast` across shared config, server bootstrap, client controllers, and bootloader.
- Overhauled `MainMenu.client.luau` to the Apex Coast motorsport UI standard ("APEX COAST", "KISIWA K1", "KISIWA COAST").
- Replaced arcade countdown exclamation ("RUMBLE!") with motorsport standard ("GO!").
- Expanded `Config.RACE_STATES` to the 8-state lifecycle (`IDLE`, `QUEUING`, `FORMING_GRID`, `COUNTDOWN`, `RACING`, `FINISHING`, `RESULTS`, `CLEANUP`).
- Updated `tools/build_installer.py` and `tools/prepare_studio_sync.py` to target `ApexCoast` folders.
- Regenerated `src/setup/MasterInstaller.luau` and `build/source-manifest.json` for 43 runtime scripts.

### Fixed
- Fixed critical P0 layout crash in `MainMenu.client.luau` where `versionTag`, `footer`, and `workout` were accessed before declaration on mobile/compact viewports.
- Fixed `VehicleController.client.luau`, `RaceHUD.client.luau`, and `EffectsController.client.luau` to safely check for optional remotes rather than indefinitely blocking on deleted arcade remotes.
- Fixed `EffectsController.client.luau` drift key detection and overlay references.

### Retired / Archived
- Archived `PowerUpService.luau`, `RumbleMomentService.luau`, `PowerUpTypes.luau`, and `RumbleMomentRules.luau` into `_archived/` subdirectories to strictly honor the Master Build Manual's motorsport direction.

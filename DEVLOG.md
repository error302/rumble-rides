# Apex Coast — Developer Log

---

### DATE: 2026-09-29
**BUILD:** v0.2.0-rebrand  
**GOAL:** Pivot project from early cartoon arcade prototype to Master Build Manual's premium motorsport direction ("Project Apex Coast").  
**WHAT CHANGED:**
1. Resolved P0 UI layout crash in `MainMenu.client.luau` on compact/mobile screens.
2. Rebranded all client and server systems from `RumbleRides` to `ApexCoast`.
3. Created `ApexTheme.luau` with refined motorsport design system tokens.
4. Archived arcade power-ups (`PowerUpService`, `RumbleMomentService`, `RumbleMomentRules`, `PowerUpTypes`).
5. Made race sector/checkpoint calculation dynamic in `RaceManager.luau` instead of hardcoding 5 checkpoints.
6. Updated `Config.luau` to 8-state race machine and 12-player capacity.
7. Updated `tools/build_installer.py` and regenerated `MasterInstaller.luau` (43 scripts).
8. Initialized Git repository and connected remote origin `https://github.com/error302/rumble-rides`.

**WHAT FAILED:**
- Initial test run encountered an assertion failure because retired `RumbleMomentRules` unit tests were still executed against stubbed modules.

**HOW IT WAS FIXED:**
- Updated `tools/test.py` to focus test runs on active Apex Coast modules (`CheckpointService`, `RaceManager`, `RaceRegression`, `RaceDisplayMath`, `RaceDisplayRegression`). All 67 source files compiled cleanly and 100% of regression checks passed.

**PLAYER-FACING RESULT:**
- Menu displays clean "APEX COAST" branding, responsive telemetry cards, starter car ("KISIWA K1"), and zero mobile layout crashes.
- In-game HUD features restrained digital KM/H, real-time split lap timing, dynamic gear thresholds, and clean mobile touch controls.

**FOOTAGE / ASSETS AVAILABLE:**
- `build/frontend-menu-preview.png`
- `assets/cinematic/garage-concept.png`
- `build/assets/rr-apex/RR_Apex.blend`

**NEXT MILESTONE:**
- Phase 2: Implement `PlayerDataService.luau` for DataStore persistence and profile saving.

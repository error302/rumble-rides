# Cinematic opening and alpine circuit verification

Pass started September 23 and completed September 24, 2026 (Africa/Nairobi).
Studio place: 135666456473770. Changes are installed in the open Studio place;
local source files and generated payloads are written. Studio place save and
publication have not been verified.

## What changed

Replaced the oversized slogan-led opening with original automotive concept art,
charcoal/white motorsport typography and Race/Garage/Controls/Settings navigation.
Artwork fills the viewport; controls use the actual safe rectangle independently
of the background. Continue, readiness/retry and server-acknowledged join remain.
The car pictured in the menu is explicitly a concept preview, not the race car.

Rebuilt the existing Glacier route with 348 overlapping road segments, white edge
paint, red/white curbs, gravel runoff and guardrails. Added pit garages, grandstands,
grid/finish markings, vegetation and sculpted rocky/snowy terrain mountains.
Preserved the existing checkpoint rules and prototype vehicle mechanics.

## Live Studio evidence

- Desktop loading and menu layout checks passed; Continue opened the menu.
- Controls/settings dialogs opened and passed visible-text/button checks.
- Reduced Motion and Impact Flash session switches passed the settings check.
- Simulated iPhone 17 Pro portrait and landscape layouts were inspected. Portrait
  viewport was 400 x 776; landscape safe canvas was 749 x 303. Artwork loaded.
- All eight starting grid slots raycast onto road. 3,132 road surface probes
  across the 348 segments found no missing surface at sampled positions.
- ENTER RACE hid the menu and seated the player; Road_20 was beneath the first
  grid slot. The camera and race HUD displayed the circuit.
- Final keyboard driving sample: 109.6718 studs/s, seated, up-axis Y 0.999778,
  C selected WIDE and camera FOV was 77.99995 degrees. Client error log was empty.
  This is a short movement check, not full-course completion evidence.
- Terrain sculpt completed all 12 regions with AlpineTerrainVersion 2 and
  AlpineGridVersion 1. Editor simulator restored to default desktop device.

The Studio screenshot tool captures the game viewport, not the whole editor.
Phone simulation with Physical Size can still exceed the editor pane: use Fit to
Window for emulator testing. A full native-editor screenshot was unavailable.

## Local verification

34 Luau sources compile. All 13 race regressions, moment rule/lifecycle checks,
race display checks, 10 front-end viewport layouts, six session presentation
checks and two packaging tests pass. Generated installer and sync payload contain
22 runtime scripts. The full installer was generated, not run against Studio:
pre-existing live/server source differences must be reconciled first.

Commands:

```powershell
python tools/build_installer.py
python tools/prepare_studio_sync.py
python tools/test.py
.\.tools\luau\luau.exe tests/FrontendLayoutRegression.luau
.\.tools\luau\luau.exe tests/SessionPresentationRegression.luau
python -m unittest discover -s tests -p test_packaging.py
```

## Preservation and reproduction

- Local snapshot: `build/before-cinematic-20260923-230559.zip`.
- Live script snapshot: `build/before-cinematic-scripts.json`.
- Full world/scripts/lighting backup: `ServerStorage.CinematicPassBackup_1790193968`.
- Original track/presentation: `ServerStorage.AlpinePresentationBefore_1790195922`.
- Terrain snapshot: `ServerStorage.TerrainBeforeAlpine_1790196180`, including CellMin.
- Grid markers retain their BeforeSurfaceFix CFrame attributes.

World setup scripts are Edit-only and are not runtime startup scripts. On a
preserved original world, run BuildAlpinePresentation, RefineAlpineTerrain,
SculptAlpineRidgeline (wait for TerrainSculptProgress 12 and check for errors),
then AlignAlpineGrid. Back up first; do not replay scripts over unrelated edits.
For rollback, stop Play, restore the archived world/lighting and terrain region
at its recorded CellMin, and restore the saved script sources. Keep newer user
changes separate before restoring a snapshot.

## Remaining work

The current vehicle is still a primitive prototype. Final vehicle/circuit meshes,
materials and mobile performance budgets belong to the Blender pass described in
`visual-direction-and-blender-brief.md`. Jev and Blender MCP were not callable in
this session. Full three-lap races, multiplayer, physical touch/controller input,
actual phone performance, Studio save and published-server behavior remain
unverified. The implementation is not a claim of Gran Turismo 7 visual fidelity.

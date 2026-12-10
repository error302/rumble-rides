# Rumble Rides

Roblox arcade-racing prototype. The current Studio place is **135666456473770**.
`http://localhost:3000` on this computer serves METARDU, not this game.

## Cinematic opening and alpine circuit — latest 23 September pass

The previous slogan-led loading/menu has been replaced in Studio with cinematic
automotive artwork, restrained motorsport navigation, and safe-area layouts.
Desktop and simulated phone portrait/landscape flows were checked. Continue opens
the menu; **ENTER RACE** joins the existing race. The pictured silver coupe is
concept art; the drivable car is still the prototype pending Blender production.

Glacier Gauntlet now has a rebuilt road, curbs/runoff, guardrails, pit garages,
grandstands, grid markings and sculpted alpine terrain. All eight grid positions
have road beneath them; 3,132 road surface probes found no gaps. A live keyboard
check reached 109.67 studs/s, stayed upright and switched to Wide with C.

See [current verification](docs/cinematic-pass-verification-2026-09-23.md) and
[visual direction / Blender brief](docs/visual-direction-and-blender-brief.md).
Studio save/publication, complete races, multiplayer and physical phone/controller
tests remain unverified. Earlier visual descriptions below are historical.
Do not blanket-install over Studio: pre-existing server/local differences remain.

## Race display and camera — earlier 23 September continuation

Studio now has a circuit map, measured speed, lap/best timing, server standings,
separate phone driving buttons and Chase/Wide/Low cameras. Use **C**, **gamepad Y**
or the camera button to cycle views. Desktop and simulated phone layouts were
inspected; keyboard driving and C switching worked in Play. Physical touch and
controller input, full races and publication remain unverified. Vehicle/track
models remain unfinished; the newer cinematic pass above replaces the opening artwork.
See `docs/race-session-verification-2026-09-23.md` for checks and backups.
Do not run the full installer over the live place until older server/local
differences are reconciled; this pass installed only four selected sources.

## Loading screen and menu — 23 September 2026

The new opening experience is installed in Studio: readiness stages with retry,
Enter Garage, an original 3D vehicle showcase, Race/Garage navigation, controls,
session preferences, and a working Race Now handoff to the existing circuit.
Desktop and simulated phone layouts were inspected. In a fresh Studio Play test,
Race Now seated the player, hid the menu, enabled driving, and loaded the HUD
with zero client errors. Physical phone/controller testing remains unverified.

See `docs/frontend-verification-2026-09-23.md` for evidence and source backups.
`build/frontend-menu-preview.png` is the captured Studio menu.
Four front-end sources match local files in Studio; other Studio race code differs
from the local baseline. Reconcile that difference before a blanket installer run.

## Chaos Cup bridge progress — 23 September 2026

The approved visual direction is original stylized realism / stylized PBR.
The bridge is currently a mechanics blockout, not the finished art standard.
The isolated `Workspace.ChaosCupBridgePrototype` now has a permanent deck and
an entrance barrier that waits for the shortcut and entrance area to clear.
Cooldown and reset never remove the road beneath a car.

Verified locally: 25 Luau source files compile, 13 race regressions pass,
event policy/lifecycle safety checks pass, and both packaging tests pass.
The regenerated installer and sync payload contain 17 runtime scripts.
Verified in Studio Edit: 507 outside-route surface samples had no gaps;
the actual overlap query held the barrier open for an unanchored test object
during cooldown and reset, then closed it after the object moved clear.
`tests/StudioRumbleMomentSafety.luau` contains the reproducible engine check.

The new runtime modules are not yet installed into the active race. Driving,
route containment, synchronized world warnings, two-client replication, and
actual touch/controller validation remain pending. The active Glacier circuit
is preserved. Source backup: `build/baseline-2026-09-23.zip`; Studio world backup:
`ServerStorage.RumbleRidesWorld_Backup_2026_09_23`.

## Earlier verification — 21 September 2026

The current 15 runtime scripts were installed through Studio MCP's script editor
and read back to confirm that they match the local files. Existing script sources
were backed up in `build/studio-before-2026-09-21.json` before replacement.

Verified in a single-player Studio playtest:

- A personal vehicle spawns and seats the player.
- The race reaches Racing and the HUD shows one racer and lap 1 of 3.
- Accelerating initially overturned the vehicle; the repeated test after the
  ground-alignment fix kept its up axis upright (Y approximately 0.992).
- Space initially ejected the driver. After the input-priority fix, a test using
  throttle, steering, and Space retained the seat weld.
- Archived track copies and the static display car move into ServerStorage
  during Play, preventing duplicate scenery, collisions, and spawn points.
- The prototype still spawns when the optional imported visual is absent.

Local validation: 12 race regressions, 2 packaging tests, and compilation of all
22 Luau files pass. These are not a substitute for engine or multiplayer tests.
The Studio console tool truncates output; a comprehensive clean-console claim
has not been established.

## Track, menu, and loading screen

The active Glacier Gauntlet circuit now has dark road surfacing, lane markings,
cyan curbs, checkpoint arches, flags, snow-covered pines, and glacier scenery.
Original scenery and track backups are preserved in ServerStorage. Sampling
957 points along the centerline of 87 road pieces found a road surface at every
sample; this is a seam check, not a full driving test.

The main menu has a moving track view, working race join, controls instructions,
and session settings for camera motion and impact flashes. Players remain out
of the race until they join. Walking and driving touch controls stay hidden while
browsing. Desktop, phone portrait, and phone landscape layouts were inspected
in Studio. The phone controls dialog was activated with keyboard navigation;
actual finger input remains untested.

The ReplicatedFirst loading screen tracks service, world, and menu readiness.
A controlled timeout showed its retry button, and retry succeeded after the
dependency was restored. Phone loading text and touch target sizes were checked.
Evidence: `build/frontend-verification-2026-09-21.json`; previews:
`build/menu-desktop.png`, `build/menu-phone.png`, `build/loading-phone.png`,
and `build/track-overview.png`.

`src/setup/PolishGlacierTrack.luau` applies this presentation to the existing
Glacier circuit in Edit mode. The general installer installs runtime scripts;
it does not rebuild or replace the existing track.

## Finish the Blender import

Studio was left in Edit mode. The available MCP tools do not operate Studio's
local-file 3D Importer. Use [Studio's Importer](https://create.roblox.com/docs/studio/importer)
to import `build/assets/RR_BoulderRacer_GameReady.fbx`.

1. Name the imported **Model** `BoulderMobileVisual`.
2. Move the model into **ServerStorage**.
3. Play: the vehicle spawner attaches a scaled, welded, noncolliding visual to
   its chassis. The existing template stays unchanged. The player avatar hides
   while seated because the assembled model includes its own drivers.
4. Verify facing, scale, seating, and mesh permissions. Optional model attributes:
   `VisualYawDegrees` (default 0), `VisualLength` (default 14 studs), and
   `HidePlayerAvatar` (default true). These need visual tuning after import.
5. Stop Play and save the place in Studio. Publishing has not been performed.

The saved `.blend` was audited in a separate background Blender process without
modifying the open scene. `RR_REDESIGN_ASSEMBLED` has 87 meshes and 4,776 triangles.
Fresh FBX and GLB exports were independently re-imported and checked for matching
mesh and triangle counts. See `build/assets/RR_BoulderRacer_Audit.json` and the
render `build/assets/RR_BoulderRacer_Preview.png`. This does not establish Studio
mesh permissions, appearance, or animation behavior.

## Controls

- Keyboard: WASD/arrows to drive, Space to drift, E to use an item.
- Controller bindings: R2 throttle, L2 reverse, left stick steering, A drift,
  X item. Actual controller hardware testing is pending.
- Touch buttons are bound for driving, braking, steering, drift, and item use.
  Menu and loading phone layouts are checked; driving touch-device playtesting
  remains pending.

## Rebuild and test

Use Python 3 and the official Windows [Luau CLI](https://luau.org/getting-started/)
in `.tools/luau/`. This session used Luau 0.739.

```powershell
python tools/build_installer.py
python tools/prepare_studio_sync.py
python tools/test.py
python -m unittest discover -s tests -p test_packaging.py
```

The Luau tests execute the actual checkpoint and race-manager source with an
isolated clock, scheduler, and Roblox service boundary. They cover race timing,
checkpoint order, stale racer cleanup, standings, HUD payloads, disconnects,
restart, and timeout. They do not simulate Roblox physics or real networking.

`src/setup/MasterInstaller.luau` is generated from `src`, not maintained by hand.
Run it only in the Edit-mode Command Bar of the intended existing Rumble Rides
place. It backs up script instances in ServerStorage and preserves the world.
It expects a built track. Do not run the track builders casually: they replace
the active track's contents. The prior hand-written installer is preserved at
`.tools/backups/MasterInstaller.before-2026-09-21.luau`.

## Remaining release work

This is **not a completed production game**. Pending work includes the imported
vehicle's visual/animation check, a complete three-lap engine race, a two-client
race with disconnect and respawn cases, rocket interactions, device testing,
save verification, and a published-server test. The broader GAME_DESIGN.md also
describes unimplemented features: bots, stunt hub, tiered mini-turbos, the full
power-up roster, five vehicles, podium animations, and persistent rewards.

Voice configuration attempts are now reported honestly. A successful request
does not establish player voice eligibility or prove that spatial voice works.

## Connection findings

Studio MCP now supports live Edit, Client, and Server Luau execution again.
During the earlier connection problem, its
`execute_luau` calls encountered a Codex approval-review stream disconnect before
execution; no bypass of that review was used. Script edits used the dedicated
MCP editor. The cause of the remote approval connection failure is unconfirmed.

A separate legacy Studio plugin was also requesting `localhost:3000/ready` and
receiving HTTP 404 from the unrelated METARDU server. That is a local plugin
configuration issue, not evidence of weak Wi-Fi, and is not proof of the cause
of the Codex approval-review disconnect. METARDU was not modified.

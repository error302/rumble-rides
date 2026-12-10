# Race session continuation — 23 September 2026

Resumed the interrupted race HUD/camera request using the user's Gran Turismo reference screenshots. Scope delivered here is the race instruments and camera; vehicle, track and cinematic garage art remain unfinished.

## Installed changes

- New restrained HUD with server-supplied position/standings, lap timer, best lap, power-up status, measured speed, D/N/R direction, and an 87-segment map traced from the active Glacier road pieces.
- Chase, Wide and Low cameras; C / gamepad Y / camera button switches views. A single camera owner replaces competing FOV writers. Smoothing is independent of frame rate, speed FOV is bounded to 70–82 degrees, reduced motion targets 70, and a raycast shortens the camera against obstacles.
- Touch controls moved out of Roblox's small default button container into separate 56 × 56 targets. Default walking controls are disabled after race handoff.
- Lap timing now changes only at a new lap, rather than every standings update after lap one. Timing is client-observed display timing, not an authoritative competitive timing record.
- Speed uses horizontal vehicle motion and 0.28 metres per stud. No simulated RPM or fabricated gears are displayed.

## Evidence

- Original live client sources saved in `build/race-session-resume-backup.json`; Studio scripts also cloned to `ServerStorage.SessionResumeBackup_<timestamp>` before replacement.
- SessionPresentation, RaceHUD, EffectsController and VehicleController installed with exact source readback. Only these scripts were deployed; the full installer was not run.
- Studio Play: loading → Enter Garage → Race Now seated the player and enabled the HUD. Desktop capture showed live standings and the circuit trace; no client errors in sampled LogService history.
- Keyboard W input reached 109.1638 studs/s in a runtime observer; driver remained seated. C changed camera mode to Wide.
- iPhone 17 Pro simulator: landscape 749 × 361 and portrait 401 × 777. Screenshots exposed overlapping default controls and crowded instruments; landscape was corrected and captured again. Driving buttons measured 56 × 56. Portrait camera-button placement received a subsequent adjustment.
- Simulator mouse input did not establish working touch throttle. Hardware touch/controller operation is not verified.
- A controlled lap-transition probe was interrupted by normal race updates; it is not evidence of a complete multi-lap race. No three-lap/multiplayer completion claim is made.
- Local final checks: 28 source files compile; 13 race regressions, event rules/lifecycle tests, 6 display math checks and 2 packaging tests pass. Installer/sync payload regenerated with 20 scripts.

## Remaining work

- Full three-lap and two-client driving, finish/restart, camera collision feel, physical touch and hardware controller tests.
- Cinematic loading/garage imagery, production vehicle models/materials and track scenery. Current race car and track remain blockouts.
- Blender MCP was not exposed in this session and no listener was found on the previously used port 9876. No Blender edits were performed. Jev was unavailable.
- Other local/server source differences predate this pass. In particular, live server standings contain the Standings array; the local RaceManager baseline does not. Do not deploy the full installer until these differences are reconciled.
- Studio save and publication were not performed or verified.

## Final follow-up checks

- Final portrait capture showed the camera button above the speed panel; their measured rectangles do not overlap. Player remained seated and HUD visible.
- A longer test exposed an unconsumed RaceStateChanged remote. Added a HUD listener to stop timing in Waiting/Finished and reset for Countdown. A fresh Play session accepted 100 controlled state messages without client errors.
- A final controlled remote probe sent a start, a lap transition, then ten repeated lap-2 updates. This checks display handling only, not physical lap completion.
- Stopped the test session; Studio device simulation was reset to the default viewport. No publication performed.

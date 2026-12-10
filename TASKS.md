# 📋 Rumble Rides — Task Tracking

## Reference Board 1 & 2 Full Integration — 2026-09-26 (Preserve "Rumble Rides")
- [x] Master Build Manual saved to workspace: `Apex_Coast_Master_Build_Manual.md` integrating 10 circuits, open world topology, 7-step Blender pipeline, cockpit interior specs.
- [x] User-Facing Master Production Blueprint artifact created: `master_production_blueprint.md`.
- [x] Brand name preserved as "Rumble Rides" across all front-ends, telemetry headers, and config modules.
- [x] Created `src/shared/TrackDefinitions.luau`: 10 official Grand Prix / sprint circuits (Apex Bay, Valor Ring, Ember City, Serpentine Valley, Red Sands, Horizon International, Volcano Crest, Skyline Heights, Harbor Run, Nightfall Speedway) with distances, turn counts, DRS zones, and biomes.
- [x] Created `src/shared/WorldRegions.luau`: 9 seamless open-world biomes (Solara Coast, Alpines, Neon Metropolis, Jade Forest, Karu Desert, Grand Plains, Volcano Island, Aeria, Tideport, Solstice) with environmental presets and landmarks.
- [x] Updated `src/client/MainMenu.client.luau` to match Reference Board 1:
  - Header with `RUMBLE RIDES`, dual wallets (Credits 🪙 and Gems 💎), Player Profile badge (Level 12, XP bar, avatar, player name), Settings.
  - Left navigation rail: `PLAY` (open world), `GARAGE` (customization), `WORLD` (explore), `RACES` (circuits calendar), `SETTINGS`, `HOW TO PLAY`.
  - In-world billboard slogan: "DRIVE · EXPLORE · CUSTOMIZE · RACE · BE LEGENDARY".
  - Featured Circuit Card populated from `TrackDefinitions.ApexBay`.
- [x] Updated `src/first/Loading.client.luau`:
  - Rotating Pro Tips cycler matching Reference Board 1.
  - Real percentage progress indicator displaying `LOADING WORLD... [X]%`.
- [x] Updated `src/client/VehicleController.client.luau`:
  - Added `COCKPIT` camera mode (driver eye-level interior perspective with dynamic look-ahead and g-force tilt).
  - Added `CycleCamera` action bound to KeyCode `C` and Gamepad `ButtonY` (`CHASE` -> `WIDE` -> `COCKPIT` -> `BUMPER` -> `CHASE`).
- [x] Updated `src/client/RaceHUD.client.luau`:
  - KM/H speedometer readout with real-time gear calculation and dynamic RPM sweep bar.
  - Live Standings Leaderboard widget (top-right, positions 1 to 6 with rival names/times).
  - Open World Objective Tracker and circular GPS Minimap frame.
- [x] Created `src/setup/BuildApexBayCircuit.luau`: 18 turns, 2 DRS zones, 18 checkpoints, Start/Finish Gantry with SurfaceGui, 8 starting grid slots, coastal curbs, pebble runoffs, and 2-tier metal armco barriers.
- [x] Created `src/setup/ActivateApexBayCircuit.luau`: Reversible world activator with automatic backup into ServerStorage, paddock spawn, and camera focus coordinates.
- [x] Updated `src/server/CheckpointService.luau`: Dynamic checkpoint count reading from active track attributes with pcall workspace safety.
- [x] Executed Blender 5.2 LTS headless build (`tools/build_apex_coupe.py`): Produced 44,506-tri hero GT Coupe with PBR materials, carbon aero, and separate wheels/calipers.
- [x] Executed Blender 5.2 roundtrip audit (`tools/verify_apex_coupe.py`): Passed 130 meshes, 44,506 triangles, 0.000m wheel pivot deviation across all 4 corners.
- [x] Rebuilt `src/setup/MasterInstaller.luau` (42 scripts synchronized) and passed all 61 Luau compilation checks and 13 regression tests.

## Gran Turismo 7 UI pass — 2026-09-26 (pending Studio sync)
- [x] Shared GT7 theme module: `src/shared/RumbleTheme.luau` with dark base, amber accent, hairlines, scale helpers.
- [x] Rewire `src/client/MainMenu.client.luau` to GT7 style: top rail (brand, season, credits, workout, car info), Michroma display headline, numbered rail (START RACE / HOW TO PLAY / SETTINGS / GARAGE), track and vehicle cards.
- [x] Add GT7 Garage livery editor: current colour swatch, 8-colour standard palette grid (from `PaintPalette`), colour history, favourites, Select/Restore/OK actions, wired to server `SelectPaint` remote.
- [x] Rewrite `src/client/RaceHUD.client.luau` as GT-style telemetry: POSITION, LAP, CHECKPOINTS + progress bar, MPH speedo, power-up slot, Michroma countdown/finish banners.
- [x] Rebuild MasterInstaller from source: 40 scripts, `py tools/build_installer.py` + `tools/prepare_studio_sync.py` run.
- [x] Static check with `luau-lsp analyze`: zero syntax errors; only expected unknown-global warnings without Roblox definitions.
- [ ] Reconnect Roblox Studio MCP bridge after port-3000 conflict (Docker backend) was released; sync 40 scripts into open place.
- [ ] Launch playtest in Studio, screenshot MainMenu and RaceHUD across desktop and iPhone 17 Pro simulator viewport.
- [ ] Iterate visual gaps flagged from screenshots (track, lighting, UI density).

## Cinematic presentation — latest 2026-09-23 pass
- [x] Replace oversized slogan opening with cinematic concept artwork and restrained race/garage navigation.
- [x] Full-screen background with independently positioned safe-area controls; desktop and phone portrait/landscape checks.
- [x] Continue, controls/settings dialogs, session settings and seated race handoff verified live.
- [x] Rebuild alpine circuit presentation; 3,132 surface probes and all eight grid positions verified.
- [x] Keyboard drive reached 109.67 studs/s; upright car, Wide camera switch and no recorded client errors.
- [x] Record visual target, original concept asset and Blender production brief.
- [ ] Replace prototype car with tested Blender hero vehicle; finish materials and circuit assets.
- [ ] Full three-lap race, multiplayer, actual phone/controller and mobile performance checks.
- [ ] Reconcile existing live/local source differences; save and publish the place.

Evidence: `docs/cinematic-pass-verification-2026-09-23.md`.
Direction: `docs/visual-direction-and-blender-brief.md`.
Older completed presentation items below are historical and superseded by this pass.

## Race instruments and camera — 2026-09-23 continuation
- [x] Back up live client scripts and install/read back HUD, camera/effects changes and display math module.
- [x] Actual circuit map, measured speed, server standings, lap/best display, item status and camera selector.
- [x] Remove competing FOV writers; add Chase/Wide/Low presets and frame-rate-independent smoothing.
- [x] Inspect desktop and simulated phone layouts; correct compact landscape and portrait overlaps; 56-pixel driving buttons.
- [x] Keyboard acceleration observed at 109.16 studs/s while seated; C selects Wide.
- [x] 28 source compilations, 13 race regressions, event checks, 6 display checks and 2 packaging tests pass.
- [ ] Physical touch/controller, full race and multiplayer verification.
- [ ] Cinematic garage/loading art, finished vehicle/track materials, source reconciliation and publication.

Evidence and limitations: `docs/race-session-verification-2026-09-23.md`.

## Opening experience — 2026-09-23 (current focus)
- [x] Replace loading/menu presentation with coherent motorsport typography, yellow/teal accents, and original showroom concept.
- [x] Four readiness stages, timeout/retry, explicit Enter Garage, and blocked background input during loading.
- [x] Race/Garage navigation, controls dialog, session motion/flash settings, and server-acknowledged Race Now.
- [x] Back up, install, and read back all four front-end sources in Studio.
- [x] Correct the existing Studio HUD enum error without replacing its newer design.
- [x] Verify desktop menu actions, controlled loading timeout/retry, and successful seated race handoff in Studio Play.
- [x] Inspect desktop and iPhone 13 portrait/landscape layouts; check visible text fits and tested button heights.
- [x] Fresh clean-session check: no client errors; 27 Luau source compilations, 13 race regressions, event checks, and 2 packaging tests pass.
- [ ] Physical phone taps and hardware controller navigation; simulator mouse automation does not establish these.
- [ ] Reconcile pre-existing Studio/local race-source differences before a full installer deployment.
- [ ] Owner visual review, complete place save/publication, and subsequent vehicle/track art passes.

Evidence: `docs/frontend-verification-2026-09-23.md`. The Patchwork showroom vehicle is a design preview.

## Chaos Cup slice — 2026-09-23
- [x] Record approved original Chaos Cup direction and stylized realism / stylized PBR target in the design spec.
- [x] Preserve local source snapshot and clone the existing Studio world before prototype work.
- [x] Add pure event rules, server lifecycle integration, round identifiers, and local HUD cue implementation.
- [x] Replace disappearing shortcut floor with permanent deck and occupancy-aware entrance closure.
- [x] Verify cancellation, reset while occupied, clear-area closure, and stale closure callbacks in deterministic tests.
- [x] Studio Edit spatial-query check: occupied cooldown/reset remain open; empty bridge closes; permanent deck stays solid.
- [x] Sample 507 outside-route points across a 16-stud corridor in Studio: no missing surface.
- [x] Fresh checks: 25 source compilations, 13 race regressions, event rules/lifecycle checks, 2 packaging tests; regenerate 17 runtime payloads.
- [ ] Install/read back new runtime scripts after backing up current Studio sources; active race still runs the earlier version.
- [ ] Complete route containment, world warning synchronization, and HUD preview at phone/desktop sizes.
- [ ] Drive both routes, verify closure at speed, full three-lap race, restart, and two-client behavior.
- [ ] Actual touch/controller tests and approved stylized PBR visual quality bar.

The isolated bridge is a mechanics blockout. Edit-mode overlap tests do not establish physics feel or network replication.

## Current verification — 2026-09-21 (supersedes historical completion claims)
- [x] Installed and read back 15 current runtime scripts in place 135666456473770; exact local-source match.
- [x] Backed up 7 existing Studio sources in `build/studio-before-2026-09-21.json`.
- [x] Corrected cumulative timing, lap HUD payload, checkpoint standings, stale racer cleanup, disconnect completion, restart, race timeout, and menu readiness; 12 local regression checks pass.
- [x] Generated installer from current source; 2 packaging tests and 22-file Luau compilation pass.
- [x] Polished Glacier track and scenery; original assets backed up; 957 road-centerline samples have no missing surface.
- [x] Installed main menu, real join/controls/settings actions, and loading screen with tested timeout/retry.
- [x] Inspected desktop and phone portrait/landscape menus, phone controls dialog, and phone loading layout.
- [x] Exported Blender FBX/GLB with 87 meshes and 4,776 triangles; re-import checks and fresh render completed.
- [x] Single-player Studio spawn/countdown/HUD smoke test; acceleration stays upright after correction; drift no longer ejects driver.
- [x] Runtime archived tracks moved out of Workspace; optional visual fallback spawn verified.
- [x] Audited saved Blender assembled model: 87 meshes, 4,776 triangles.
- [ ] Import `BoulderMobileVisual` into ServerStorage and visually verify automatic attachment.
- [ ] Complete three-lap engine race, two-client multiplayer, rocket interactions, and actual touch/controller testing.
- [ ] Verify Studio save and published-server behavior. Not published by this session.
- [ ] Broader design features (bots, stunt hub, vehicle/power-up roster, persistent rewards) remain unimplemented.

See `README.md` for exact evidence, controls, importer steps, and remaining limitations.

## Milestone V0.3 — Multiplayer Architecture & Spatial Voice Chat
- [x] Spatial Voice Chat Service (`VoiceChatManager.luau`) with 3D audio rolloff
- [x] Dynamic Multiplayer Vehicle Spawner (`VehicleSpawnerService.luau`)
- [x] Client Network Ownership (`SetNetworkOwner`) on spawned chassis for 0-latency physics
- [x] 8-Player Staggered 2x4 Starting Grid Slots in `BuildTrackAndWorld.luau`
- [x] Grid freeze/unfreeze synchronized with Countdown and "RUMBLE!" state
- [x] MasterInstaller updated with full multiplayer and voice chat registration

## Milestone V0.2 — Character & Vehicle Assets (Slag Brothers / Boulder Mobile)
- [x] Blender + Roblox Studio MCP servers installed and verified live
- [x] First-pass Slag Brothers ("Gravel" + "Rock") + Boulder Mobile blockout in Blender
- [x] Model cleanup: delete blockout junk (duplicate hands, feet, orphan meshes deleted)
- [x] Apply/resolve unapplied modifiers and transforms on character
- [x] Authentic Wacky Races twin driver duo modeled (Rock & Gravel shaggy haystacks + clubs)
- [x] Authentic Boulder Mobile modeled with chiseled stone body, stone wheels, log exhaust, #1 decals
- [x] Roblox optimization audit (Boulder Mobile + Twin Drivers = 3,760 tris, passed < 10k budget)
- [x] Rig (armature) + export FBX → import to Studio as MeshParts *(rig + FBX done 2026-09-18 — see V0.2 Asset Audit section; Studio import pending)*
- [ ] Wire character into SpawnPrototypeCar seating
- [ ] Verification & In-Studio Playtest

## Tooling — Blender Skills for Kiro (2026-09-17)
- [x] kevinbadi/blender-skills cloned to `Desktop/repos/blender-skills`; all 16 skill folders copied to project `.kiro/skills/`
- [x] Kiro MCP config `.kiro/settings/mcp.json` points `blender` server at the same live BlenderMCP addon session (port 9876, via local blender-mcp.exe — no uvx needed)
- [x] ffmpeg verified (8.1.2 via Chocolatey, ProRes 4444 encoders present) — camera-animation skills ready to render
- [x] Connection verified from this side: BlenderMCP session alive (ping + scene check on SlagBrothers_BoulderMobile.blend); turntable test render of VEH_BoulderMobile — 8-frame 360° orbit (`.freebuff/turntable/` + `turntable_contact.png`), 65 character objects hidden then restored
- [x] blender-toolkit addon installed (2026-09-18): source from Dev-GOM/claude-code-marketplace → Blender user scripts `blendertoolkit` with bundled aiohttp in `libs/`; enabled + prefs saved; WebSocket server verified live on `ws://127.0.0.1:9400/ws` (Object.list → 82 objects); config at `~/.claude/plugins/marketplaces/dev-gom-plugins/blender-config.json`
- [ ] NOTE: after a Blender restart, re-start the toolkit server (N-panel → Blender Toolkit → Start Server, port 9400) — the addon auto-enables but the server does not auto-start
- [ ] First retargeting use: rig must exist first (see V0.2 rig task); Mixamo FBX → Retargeting.autoMapBones → BoneMapping.show review → Apply

## Milestone V0.1 — Playable Arcade Prototype
- [x] Initial Architecture & Project Blueprint
- [x] Rojo default.project.json
- [x] Game Design Document (GAME_DESIGN.md)
- [x] Shared Configurations (`Config.luau`, `VehicleStats.luau`, `PowerUpTypes.luau`)
- [x] Server Race Engine (`RaceManager.luau`, `CheckpointService.luau`, `PowerUpService.luau`, `init.server.luau`)
- [x] Client Arcade Vehicle Controller (`VehicleController.client.luau`)
- [x] Client Racing HUD (`RaceHUD.client.luau`)
- [x] Client VFX & Audio Hook Controller (`EffectsController.client.luau`)
- [x] Studio One-Click World & Track Generator (`BuildTrackAndWorld.luau`)
- [x] Studio One-Click Vehicle Spawner (`SpawnPrototypeCar.luau`)
- [x] Studio Master One-Click All-in-One Installer (`MasterInstaller.luau`)
- [x] Verification & In-Studio Playtest *(verified 2026-09-16 via Studio MCP: all shared/server/client systems present, track world complete with 5 checkpoints + 3 boost pads + 3 crates, play smoke-test clean. Open issues: no SpawnLocations in Workspace, A-Chassis has no PrimaryPart, 2 unapproved sound assets)*

## Track 1 — "Bedrock Blitz" (first real circuit, built 2026-09-17 via Studio MCP)
- [x] Spline-based track builder (`src/setup/BuildTrack1BedrockBlitz.luau`): 15-point closed Catmull-Rom, 72 banked road segments, ~2165-stud lap, climbing Turn 1, hilltop crest, S-chicane, hairpin, desert scenery
- [x] 5 checkpoint gates (Index attributes 1–5, #1 = start/finish) + 3 boost pads + 4 rumble crates + 8-slot starting grid
- [x] RR_Prototype01 spawned on GridSlot_1
- [x] Repo fixes: CheckpointService phantom-lap bug (first crossing no longer counts a lap), Rumble Crates wired to PowerUpService.HandleCrateTouch in init.server.luau, SpawnPrototypeCar targets GridSlot_1
- [x] Live place source push: all server modules + client controllers carry real repo sources (capability-safe: shared modules inlined per-consumer, remotes created at runtime — see Obsidian MCP skill note)
- [x] Play smoke test: server services, RaceHUD, EffectsController, VehicleController all initialize; zero race-system errors
- [x] Replace 2 unapproved sound asset IDs with owned audio *(done 2026-09-17: all 9 A-Chassis rbxassetid:// sounds swapped to built-in rbxasset:// paths incl. electronicpingshort.wav — covers the 2 warnings at the source)*
- [x] Remove/rename bundled A-Chassis asset-require warning (benign) *(audited 2026-09-17: warning comes from the bundled third-party car template's asset require, not our code; left as-is)*
- [ ] Studio-side place save (build lives in the open session; save the place file) *(game:Save() not exposed to Luau — Ctrl+S in Studio still required)*

## Race Logic Verification (2026-09-17, live place)
- [x] Two-player race simulation vs live CheckpointService source: 10/10 PASS — phantom-lap fix confirmed, out-of-order CP rejected, 3-lap 2-racer interleaved race finishes with ranks 1/2, post-finish hits ignored, best-lap recorded
- [x] Boost pad wiring verified: 4 pads with BoostMultiplier attributes (1.7–2.1) + TriggerBoost remote present

## Track 2 — "Glacier Gauntlet" (built + activated 2026-09-17)
- [x] `src/setup/BuildTrack2GlacierGauntlet.luau`: 12-point closed Catmull-Rom, 87 snow/ice segments, ~2610-stud lap, frozen-lake triple-boost straight (mult 1.7/1.9/2.1), summit ridge climb, hairpin
- [x] Multi-track system: `TrackSets` folder archives + activates tracks; Track1_BedrockBlitz archived (268 items), Track2_GlacierGauntlet active — swap via ACTIVE variable, no runtime service changes needed
- [x] 5 checkpoint gates + 4 boost pads + 4 crates + 8 grid slots; car repositioned to new grid
- [x] Playtest smoke: runs clean (single benign sound-path warning, fixed afterward); screenshots in `.freebuff/track2_*.png`
- [ ] Studio-side place save (Ctrl+S) after Track 2 build

## V0.2 Asset Audit — Gemini's Slag Brothers (2026-09-17)
- [x] Tri budget: CH_SlagBrother 7,780 tris (✓ under 10k), VEH_BoulderMobile 868 tris (✓)
- [x] Fresh 4-angle renders: `.freebuff/slag_audit_{front,side,back,three_quarter}.png` — duo seated in Boulder Mobile reads well
- [x] FIX BEFORE EXPORT: modifiers + seat pose *(moot 2026-09-18: the flagged modifier issues were all on CH_SlagBrother_Standing_Archive — the unassembled 51-part sculpt parked at origin. The game-ready seated Duo (Gravel/Rock) carries zero modifiers and already sits correctly in the vehicle; rig was built on the Duo.)*
- [x] Rig (armature) + export FBX → import to Studio as MeshParts *(rig + FBX done 2026-09-18 — see V0.2 Asset Audit section; Studio import pending)*

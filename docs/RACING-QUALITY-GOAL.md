# Rumble Rides racing quality goal

Gran Turismo is the presentation and completeness reference. Rumble Rides keeps its own names, designs, stylized 3D art, and original circuits. This is an active development goal, not a claim of equivalent production quality.

## First playable circuit

Finish one continuous, drivable course before multiplying environments. Woodland's existing roads and landscape are the initial candidate; inspect the currently opened Studio place before applying any builder because newer Apex Bay work also exists locally.

Acceptance: no terrain or vegetation through asphalt, no abrupt road seams, readable corner exits, appropriate runoff, continuous barriers without dangerous snags, differentiated vegetation layers, believable pit facilities, and consistent material scale. Review the entire course from the driving camera, including both road edges. Capture daylight screenshots and measure performance on a phone as well as desktop. Preserve the original world and terrain backup.

## Driving view and interface

The October 15 source pass replaces placeholder opponents and fabricated gear/RPM with server standings, server race time and best laps, chassis-derived speed, a speed dial, and D/R/N direction indication. A full circuit outline is replicated independently of terrain streaming. The HUD uses safe-area edge anchors and separate compact layouts rather than shrinking the whole screen canvas.

Verify startup, menu-to-grid, countdown, complete laps, personal finish, other players finishing, timeout, restart, respawn, and leaving/rejoining. Inspect 1920x1080, 1366x768, and 874x402. Test actual controller input, touch holds/releases, and camera cycling. Until these checks run in Studio, the new layout is source work, not a visually approved result.

## Remaining production stages

1. Finish and approve the first circuit and HUD in-game; profile rendering, collisions, and frame time.
2. Integrate and refine the five original vehicle concepts with consistent dimensions, wheel pivots, paint materials, collision proxies, and distance detail levels.
3. Tune acceleration, braking, grip, steering, cameras, sound, and assists. Implement a drivetrain before exposing numerical gears or engine RPM.
4. Complete cinematic menus, loading transitions, settings, and controller focus across every screen.
5. Build race-earned progression and car upgrades with server validation and persistent saves. Keep competitive performance available through play; paid cosmetics can support the game.
6. Expand the circuit roster using the first approved course as the quality baseline.
7. Run multiplayer, persistence, mobile, controller, accessibility, performance, and release checks before publication.

## Current delivery boundary

October 15: Studio bridge returned no connected instances. Source repairs and automated Luau tests can proceed; live terrain changes, screenshots, driving verification, and publication cannot be claimed. The pending Woodland road-underlay correction must be checked against the actual open world before application. Jev evidence review was unavailable because its provider rejected credentials/model access; Codex performs the review directly.

## Local validation, October 15

`python -X utf8 tools/test.py` compiles the source scripts and passes 14 race regressions plus display math checks. The regression harness embeds production Config instead of a separate mock configuration. The generated installer has been refreshed from source and reuses an existing project namespace. It has not been run against Studio. `AuditCircuitClearance.luau` is a read-only edit-time diagnostic prepared for road/verge/seam and obstacle sampling; it has not yet run in the game.

## Controller and menu continuation

Added a device-independent driving input reducer with analog pedals, continuous stick deadzone, separate key/finger holds, global touch release, and resets on focus loss, menus, respawn, and controller disconnect. Added a touch camera button. Menu navigation now uses two columns in desktop and compact layouts; garage receives controller focus and inactive background buttons stop receiving navigation focus. Placeholder profile balances, level, and horsepower were replaced with unavailable values or factual labels. Paint previews no longer overwrite server-owned attributes, and rapid selections send the final choice after a short debounce. Physical controller/touch behavior and rendered layouts still require Studio validation.

## Live Studio pass, October 15

Studio reconnected to the verified Rumble Rides place. Selected source updates and the Woodland terrain correction were applied with backups. Startup, actual Continue/Join clicks, seating, countdown, race HUD, and brief keyboard acceleration were verified. Overlapping trackside sections were archived and terrain intersections corrected. See `STUDIO-VERIFICATION-2026-10-15.md` for evidence, backup names, and limitations. Studio was left in Edit mode; publication and persistent place save were not performed. The full quality goal remains open.

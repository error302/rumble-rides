# TURBO WORLD — Definitive master specification and living production ledger

**Audience:** autonomous coding and Blender agents working with the project owner.  
**Target:** a distinctive, mobile-friendly Roblox multiplayer racing experience with sustainable cosmetic revenue.  
**Local workspace:** `C:\Users\user\Desktop\rumble rides`  
**Existing Studio place (historically documented):** `135666456473770` — verify before editing.  
**Public working title:** Turbo World. Existing internal identifiers `RumbleRides`, `RumbleRidesWorld` and DataStore keys must remain compatible. Do not rename storage namespaces casually.  
**Revision:** 1.0 definitive — 29 November 2026. Canonical filename `TURBO_WORLD_MASTER_SPEC.md`. This file supersedes earlier design manuals. Sections 17–21 govern world, gameplay, UI, controller and continuity; Sections 9.3–9.5 govern premium products. Read the entire file and live ledger before work.
**Status:** implementation brief, not a claim of a finished or published game. Numeric art and performance budgets below are proposed production targets, subject to device testing.

## Navigation

- §§1–4: agent rules, current baseline, identity and delivery gates
- §§5–7: vehicle engineering, progression and store
- §§8–9.5: Blender production and premium signature collections
- §§10–16: interface foundations, safety, data, testing and commercial release
- §17: canonical map and environment construction
- §18: signature multiplayer Rumble Cup and voice chat
- §19: definitive interface and in-game visual composition
- §20: mandatory controller support and test matrix
- §21: mandatory agent continuity protocol and live production ledger

## 1. Instructions to the executing agent

You are the lead gameplay engineer, technical artist and release engineer. Execute the work, not merely describe it. Work through coherent batches, inspect the actual code and visual output, fix discovered faults, and run verification before marking any task complete. Prefer small reversible changes within larger functional milestones. Use the owner's existing Roblox Studio, Blender, Python, Luau CLI, Rojo configuration and available local automation. Detect tools and versions rather than assuming availability. If an integration is unavailable, continue with independent work and clearly record the blocked engine check. Never fabricate screenshots, tests, revenue, or successful imports.

- Before touching anything, inventory current working tree, local files, Studio place, active scripts, imported assets and actual source differences. Preserve unsaved Studio work. Do not reset, clean, force-push, blanket install, delete old assets or publish to production without explicit approval.
- Git was previously observed with no commits and numerous staged/untracked files. Create a dated recoverable source snapshot first; inspect `.gitignore`, staged files, local config, logs, third-party licenses and secrets before creating a curated local baseline commit. Do not automatically add every file or push to a remote. Keep large binary assets in an appropriate separately backed-up asset directory or LFS if approved.
- Reuse existing scripts, modules and assets. Inspect `AGENTS.md` for environment instructions and any surviving README, architecture, task notes and October verification reports for historical evidence only. None is required as a design source; this master file supersedes them. Treat old completion claims as historical until reproduced. Jev routing is optional if available; never send secrets or entire repositories to it.
- Maintain the live production ledger in §21 of this master file with milestone, changed files, commands, observed results, screenshot paths, risks and next executable task. Supporting test logs and screenshots may remain separate. Do not ask the owner to resolve every cosmetic judgment. Follow this manual's defaults, document decisions, and ask only for destructive operations, purchases, publishing, or material changes in direction.
- Use a read-only Studio inventory first. Capture script paths, classes and source hashes, place version and world structure. Compare with local sources, manually merge meaningful Studio-only changes, archive originals, then apply only targeted diffs to a test copy. Confirm read-back hashes. Never run MasterInstaller over the live place as a shortcut.

## 2. Starting point and known risks

| Existing component | Evidence / expected action |
|---|---|
| `src/client/VehicleController.client.luau` | Client-driven CFrame/velocity prototype. Recent local changes: cockpit up-vector fix, exponential acceleration, braking on opposite input, speed-dependent steering, reverse steering, low-speed drift scaling. These compile but are not physically validated in Studio. |
| `src/server/CheckpointService.luau`, `RaceManager.luau`, `VehicleSpawnerService.luau` | Existing race loop, ordered checkpoints, return/rejoin, spawning. Audit authority and network ownership; test real laps. |
| `src/server/CareerService.luau`, `src/shared/CareerRules.luau` | DataStore transactions, credits/XP and earned engine upgrades. Persistence not yet proven. |
| `MainMenu`, `RaceHUD`, `Loading`, `DrivingInput`, `SessionPresentation`, `PaintService` | Existing UI, input, paint, race handoff and camera systems. Preserve functional paths. |
| `VoiceChatManager`, `PowerUpService`, `RumbleMomentService` | Existing or archived modules; inspect enabled state and platform compliance. Do not assume active. |
| `TrackDefinitions`, `WorldRegions` | Definitions for multiple circuits/biomes, not proof of finished world geometry. |
| `build/assets/concept-fleet`, `rr-apex`, `gt-coupe`, `racing-operators` | Original Blender/FBX/GLB files and audits; inspect renders and meshes before remodeling. |
| `world.rbxm`, `default.project.json` | Existing world model and Rojo source mapping. Verify active place separately. |
| `tools/check.py` | Added local release gate: compile 73 Luau files, 16 race regressions, input/display/career, paint and 2 packaging tests passed in last observed run. |
| `docs/STUDIO-VERIFICATION-2026-10-15.md` | Historical Woodland road probe pass, single-player UI handoff and acceleration. No complete physical race, multiplayer, hardware mobile/controller, confirmed save or publication. |

Known backups: `.tools/backups/2026-11-28-driving`, older dated backups and Studio ServerStorage snapshots. Confirm these exist before relying on them. Prior report identified Studio/local drift and an uncommitted Git tree. First reproduce current status.

## 3. Product identity and player promise

Turbo World is **a social motorsport playground**: players drive expressive original cars, master accessible skill-based handling, meet friends in a coastal motorsport festival, race in competitive leagues and join opt-in chaotic events. It is not a grind simulator, a licensed car replica collection, a Gran Turismo clone, or a copy of an existing cartoon franchise. Use original names, silhouettes, artwork and music. Distinguish ranked competition from casual progression.

**Launch promise:** From opening the game to driving an attractive car in under 45 seconds on a normal connection after assets are ready. A new player can finish a short race, understand their result, receive a reward, customize their car and immediately choose a rematch or free roam. Keep solo time trials available when servers are quiet. Voice is optional and never a prerequisite.

**Visual language:** kinetic coastal motorsport, stylized realism (not photorealism). Exaggerated readable automotive silhouettes, broad material surfaces, sculpted landscapes, warm sun, petrol-blue shadows and bold track accents. Use consistent graphic motifs: a split-chevron and three parallel speed lines, original Turbo World wordmark, asymmetrical number panels. Avoid default Roblox block scenery, random neon, noisy greebles, excessive bloom, fake sponsor logos and literal copies of real cars. Existing artwork should be assessed against this direction before replacing it.

## 4. Scope and release milestones

| Gate | Deliverable | Exit test |
|---|---|---|
| G0 | Source reconciliation, reproducible build | Local release gate green; test place script inventory and hashes reconciled; backups verified. |
| G1 | One polished circuit + one production vehicle | Full physically driven race, recovery, all four cameras, actual touch/controller input; no critical errors. |
| G2 | Complete repeatable race loop | 2/4/8 clients; start, finish, DNF, disconnect, return, rematch; server-authoritative results and persisted rewards. |
| G3 | Coastal hub and free roam | Drive between garage, race entry, test pad and social plaza; clear navigation; time trial works alone. |
| G4 | Three production-ready cars, cosmetic store | All preview/equip/purchase paths work; idempotent receipts, persisted entitlement, no competitive paid advantage. |
| G5 | Private alpha then limited public beta | Device tests, safety and purchase tests, analytics funnel, feedback and rollback. |
| G6 | Seasonal competitive content | Ranked divisions, fair normalized cars, leaderboards, events and content cadence after retention evidence. |

Do not build ten complete circuits before G2. Use Woodland (if it is still the most advanced active course) as the first competitive slice and Apex Bay as the intended coastal hub/second circuit. Do not replace the existing course until a test copy is approved. Launch with three vehicles, one excellent circuit, one compact hub, one time trial and one casual Rumble event, native voice for eligible users and full controller navigation rather than many unfinished modes.

## 5. Core gameplay engineering

### 5.1 Vehicle architecture

Audit existing prototype before introducing a new chassis. Move toward a predictable arcade-sim hybrid using a rigid chassis, four suspension/contact points, physically meaningful forces, progressive tire slip and bounded assists. Avoid writing CFrame and angular velocity every render frame in the final production model: that can override collision response and make network validation difficult. Keep current controller as rollback option until the new chassis beats it in playtests. Use fixed-step or bounded substep simulation independent of display frame rate; cap catch-up to avoid spirals. Use actual assembly velocity for speedometer, audio and slip calculations. Separate chassis physics, input, presentation, audio and wheel visuals.

Proposed modules (adapt names to existing code): `VehicleDynamics`, `VehicleDefinitions`, `VehicleInput`, `VehiclePresentation`, `VehicleAuthority`, `VehicleRecovery`. Start with an engine-independent pure dynamics helper plus deterministic regression tests before Roblox integration. Preserve keyboard W/A/S/D, arrows, controller triggers/thumbstick, mobile touch controls and camera bindings. Input clear on focus loss, seat exit, respawn, menu open and device disconnect. Camera modes Chase/Wide/Cockpit/Bumper; use collision-aware camera raycasts, independent FOV smoothing and no camera shake when reduced motion is enabled. Camera cycle must use actual current mode, not stale index.

Suggested initial calibration (real-world intent, not guaranteed Roblox simulation units): starter car 0–100 km/h in ~7 s, 100–0 in ~3.5 s, top speed ~180 km/h; wider grip car ~6 s and 195 km/h; drift car ~7 s and 185 km/h. Convert physical design values explicitly using a single project scale (proposed 1 stud = 0.28 m, verify existing world dimensions first). At that scale 180 km/h is about 179 studs/s. Historical speed display was about 111 km/h at 110 studs/s. Never mix arbitrary speed labels with real velocity.

- Tire forces: compute longitudinal and lateral velocity in wheel/contact space, slip ratio/angle with low-speed guards; bound combined grip with a friction ellipse; scale by contact load and surface. No NaN or zero vector normalization. Suspension spring and damper at wheel contact; cap travel, use anti-roll cautiously. Airborne wheels must not generate grounded grip.
- Steering: speed-sensitive curve, low-speed maneuverability, correct reverse sign, modest self-centering, progressive drift initiation and controllable countersteer. Handbrake reduces rear lateral grip gradually rather than instantly teleporting car sideways. Braking should cross zero deliberately, with reverse only after low-speed threshold. No infinite acceleration or speed on ramps.
- Keep first implementation simple: raycast suspension is an option, not a mandated rewrite. Profile physics load with 8 vehicles; choose the simpler model that meets player feel and fairness tests.
- Test same throttle at 30/60/120 FPS, low-speed turning, braking, reversing, slopes, bumps, off-road friction, collision recovery, drift entry/exit and airborne landing. Require finite vectors, bounded speed, no random flips, no stuck input. Record 0–100 time, braking distance, turn circle, lap time variance and subjective handling feedback. Tune against a fixed test pad with 25 m radius skid circle, slalom and straight.

### 5.2 Networking, race authority and security

Server owns race membership, track revision, round ID, grid, timers, results, rewards and entitlements. Clients request actions; never trust client-supplied rank, balance, elapsed time, vehicle ownership, checkpoint index, speed, purchase price or player identity. Existing checkpoint ordering alone does not prove legitimate movement. Validate owned vehicle and actual seat, plausible travel between checkpoint volumes, direction and timing, route bounds and checkpoint debounce. Prefer swept crossing tests where necessary to avoid missing fast cars. Account for latency, collisions and legitimate recovery; flag suspicious results, quarantine leaderboard entries, do not automatically ban based on one anomalous sample.

Roblox network ownership can improve responsiveness but gives clients influence over physics. Use bounded server monitoring, authoritative race results and periodic correction; test actual server-owned versus client-owned chassis tradeoffs. Never reward teleport shortcuts. Race state machine: Lobby → Grid → Countdown → Racing → Finished/Timeout → Results → explicit return/rejoin. Enforce idempotent joins, slot leases, cancellation after async spawn, stale round rejection and cleanup. Avoid blocking solo sessions waiting for an opponent; offer time trial with distinct reward rules and no fabricated rivals. Support DNF and graceful disconnect. Ranked requires enough real participants or an explicitly defined solo leaderboard.

### 5.3 World and session structure

Use a compact streaming-enabled coastal festival hub. Proposed first playable footprint ~1.2 km × 0.9 km in-world physical scale, adjusted to existing circuit; do not fill with empty roads. Hub includes garage/showroom, race board, training pad, photo overlook, plaza, short waterfront loop and clearly marked race portal. Keep collision simplification and landmarks. Separate public free roam and race sessions logically; use reserved-server teleport only when testing demonstrates need. Avoid splitting early small population into many queues. Free roam has no forced PvP; use collision groups or opt-in contact where appropriate. Navigation shows actual paths and destinations, never fake GPS.

Casual Rumble Cup (legacy prototype name Chaos Cup): first event is a permanent-deck shortcut with occupancy-safe entrance barrier, using existing RumbleMoment modules after audit. Telegraph opening/closing with audio and clear icons, no disappearing road under racers. Other later events: temporary alternate route, weather grip modifier, skill-based checkpoint challenge. Ranked excludes random powerups and disruptive world effects. No purchasable boost or paid competitive advantage.

## 6. Progression and economy

Use one earned soft currency (Credits) at launch and XP/driver level. Avoid a premium gem currency until a real need; direct Robux cosmetics are clearer. Existing engine upgrades can remain earnable for casual play, but ranked uses fixed homologated performance or equal class budgets. Do not sell power. Start with three cars obtainable by play: starter free, second accessible after several sessions, third longer goal. If ownership code is missing, implement a versioned profile migration preserving existing credits/XP/engine and receipt history. Never silently reset corrupted data.

Illustrative economy targets, tune after analytics: completed race 200 credits, podium bonus 50–150 (matches existing rules approximately); XP 100; cosmetic paint 300–800 credits; earned wheels 900–2,000; second car ~2,500; third ~6,000. Reward valid participation and legitimate finishes; time-trial rewards capped by repeatable challenges to prevent AFK farming. Do not penalize network failures unfairly. Show progress and clear requirements, no false scarcity, no loss of paid items on season reset. All values must be configurable on server and displayed from a server-approved catalog.

## 7. Store and monetization — build actual working purchases

The aim is voluntary spending on identity, expression and convenience, not paid speed. Treat prices as hypotheses, not forecasts. Use Roblox-native payment mechanisms only; verify current Creator Hub rules, DevEx terms, fees, regional pricing, age restrictions and paid-item policy before publishing. Do not use external checkout or private payment links. No paid random crates, gambling-like wheels or manipulative countdowns. No direct real-money valuation shown to children.

| SKU / example internal ID | Product type (proposed) | Initial price hypothesis | Deliverable |
|---|---|---:|---|
| `pass_founder_garage` | Pass | 299 R$ | Original garage theme, founder plaque and matching wrap; no speed benefit. |
| `pass_livery_studio` | Pass | 199 R$ | Extra saved livery slots and advanced curated color presets; safe filtered text only if supported. |
| `pass_photo_pack` | Pass | 149 R$ | Photo-mode frames, poses and cosmetic camera presets. |
| `pass_signature_wheels` | Pass | 149 R$ | 3 wheel styles, identical physics and collision. |
| `pass_coastal_collection` | Pass | 399 R$ | 3 coordinated wraps, wheel design, garage decoration. |
| `pass_driver_style` | Pass | 199 R$ | Helmet/driver cosmetic set where supported; no gameplay stat changes. |
| Private server | Roblox native feature | Test 99 R$/month | Private driving with friends; no ranked reward farming. |
| `product_cosmetic_tokens_small` | Developer Product, only if needed later | 99 R$ | Fixed amount of cosmetic-only tokens; no random rewards; defer at launch. |
| Season cosmetics | Later fixed season entitlement | Test 399 R$ | Transparent cosmetic track, no paid competitive boost; implement explicit season lifecycle first. |

Prefer permanent passes for the first catalog. Create products in the correct experience through Creator Dashboard with owner approval; agent must not invent IDs or charge real Robux. Maintain server `StoreCatalog` with stable SKU, entitlement ID, kind, approved product ID, asset reference, availability, preview and description. Placeholder IDs disable purchasing visibly. Obtain actual localized price from supported MarketplaceService product-info methods, handle errors, do not hard-code UI price or claim price guaranteed. Show free/owned/equipped state. Preview any cosmetic on current car, rotate it, restore previous appearance on cancel. Preview must not modify server ownership.

**Entitlement workflow:** client selects SKU → server checks catalog/eligibility → native prompt → server verifies ownership or receipt → persist grant if required → refresh authoritative inventory → equip validated cosmetic → replicate appearance. Cancellation is not failure or ownership. Pass ownership checked server-side with platform APIs; refresh after purchase using platform-confirmed ownership, not client events. For developer products use one authoritative `MarketplaceService.ProcessReceipt` handler; durable purchase ID ledger plus entitlement grant in a single idempotent DataStore transaction where feasible. Return `PurchaseGranted` only when durable grant is confirmed; return `NotProcessedYet` on transient failure or unknown product pending investigation. Never grant from prompt-finished events. Account for repeat delivery and concurrent servers; do not prune purchase receipts in a manner that allows replay. Plan storage limits and migration before enabling repeat purchases. Existing race-reward 64-entry receipt history is not sufficient for Robux receipt processing.

**Store QA:** test duplicate receipt, retry after write failure, server crash after grant, simultaneous requests, canceled prompt, already-owned pass, unknown SKU, invalid asset, offline rejoin, price fetch failure, unauthorized equip, cross-car compatibility, mobile safe areas and unavailable catalog. No purchase is required to complete tutorial, race or progress. Use mock provider in deterministic tests; separate test datastore from production. Actual purchase testing only with owner consent.

**Analytics:** log store view, item preview, prompt requested, server-confirmed grant, equip and repeat use; deduplicate events and avoid personal data. Track conversion among active users, ARPPU, refund/support issues and retention; optimize usefulness and quality rather than pressure. Use Roblox analytics where available. Do not log purchase secrets or chat content.

## 8. Blender production system — precise agent instructions

### 8.1 Toolchain and non-negotiable workflow

Inspect installed Blender version and existing assets first. Use Blender Python (`bpy`) in background for repeatable geometry, materials, UVs, export and audit. Use GUI or rendered review for art decisions. Reuse `tools/build_five_concepts.py`, `build_apex_coupe.py`, `build_gt_coupe.py`, `build_racing_operators.py`, optimization and verification scripts where appropriate. Read existing licenses; use original geometry and textures, or properly licensed assets with attribution manifests. Do not use unlicensed manufacturer logos, models or texture packs. Do not regenerate a good asset because a prompt says to model it.

For each asset create `assets/source/<asset_id>/`, `assets/export/<asset_id>/`, `assets/review/<asset_id>/` or preserve established layout under `build/assets/` if already used. Keep `.blend`, exported `.fbx` and `.glb` (GLB for review/interchange; choose Roblox-supported import format after test), preview PNGs and machine-readable audit. Never overwrite sole original. Use deterministic random seeds and stable names. Keep generators parameterized; changes to proportions must update derived wheels, cockpit and collision geometry automatically.

**Coordinate standard (new assets):** Blender meters, Z up, car front +Y, car right +X, origin on ground at wheelbase midpoint. Export axis conversion explicitly and verify imported Roblox model's forward axis and scale using a known-size cube and front marker. Roblox forward convention generally -Z; adapt importer or root transform rather than guessing FBX axes. Apply rotation and scale to static meshes; maintain intentional wheel/rig transforms. Do not apply pose or destructive modifiers to original rig. Wheel centers at design coordinates; each wheel local pivot exactly axle center, spin axis local X. Keep an export-only transform if needed. One vehicle root at origin, no negative scales, no duplicate objects or stray hidden geometry.

### 8.2 Car art direction and exact fleet proportions

Use rounded wedges, sculpted fenders and confident stance. Avoid pure boxy extrusions or excessively rounded soap shapes. Each vehicle must have a readable hood, cabin, shoulders, front/rear fascia, wheel arches, lamps and continuous lower sill. Design originals from geometric landmarks rather than tracing a branded vehicle. Dimensions below are proposed target envelopes in meters (L × W × H, excluding mirrors where applicable). Wheel center coordinates use ±track/2 in X and ±wheelbase/2 in Y, center Z = tire outer radius. Existing mesh may deviate; preserve superior existing art if documented and adapt physics to measured dimensions.

| Vehicle | Role / silhouette | L × W × H | Wheelbase / track F,R | Tire radius / width | Cabin and styling |
|---|---|---|---|---|---|
| COMET | Friendly compact starter coupe | 4.10 × 1.78 × 1.36 | 2.52 / 1.52,1.54 | .32 / .22 | Cabin roof peak Y=-.10; short rounded nose, wide oval-ish intakes, paired angular lamps, small ducktail. |
| IRONCLAD | Heavy muscular GT | 4.65 × 1.98 × 1.40 | 2.78 / 1.70,1.72 | .35 / .27 | Long hood, cabin shifted rearward Y=-.38; broad rectangular shoulders, split-bar lamps, chunky bumper, no giant spoiler. |
| VESPER | Agile drift coupe | 4.35 × 1.86 × 1.28 | 2.60 / 1.58,1.62 | .33 / .25 | Low roof Y=-.12; pronounced rear haunch, slanted front lamps, compact wing, clean side graphic. |
| NOMAD | Rally crossover / future off-road | 4.32 × 1.90 × 1.58 | 2.65 / 1.62,1.62 | .38 / .26 | Upright cabin Y=0; raised clearance, broad arches, short overhangs, functional roof rails, simple skid plate. |
| APEX SPRINT | Hero track sports car | 4.60 × 2.02 × 1.17 | 2.72 / 1.73,1.76 | .34 / .28 | Low wedge nose, roof Y=-.20, teardrop canopy, broad rear haunches, integrated rear wing/diffuser. |

Launch order: COMET, VESPER and APEX SPRINT (or the existing RR Apex if visually stronger and performance budget permits). IRONCLAD and NOMAD follow after content pipeline proven. Proposed body ground clearance .14/.14/.13/.25/.10 m respectively; avoid ground contact at full suspension compression. Wheel arch opening radius tire + .06–.09 m; test steer clearance at ±30° and suspension compression .08 m. Tires must fill arches naturally, not clip fenders or float far below body. Outer wheel faces should not extend beyond declared width; adjust track/width together if necessary (e.g. APEX rear outer span 2.04 m; widen arch envelope to 2.06 m or reduce rear track to 1.74 m). Check mirrors separately.

**COMET canonical construction guide** (coordinates normalized to half width W/2, full length L and height H; mirror across X): create longitudinal cross sections from front to rear at Y/L = +.50,+.40,+.25,+.10,-.15,-.32,-.50. Body half widths as fractions of W/2 = .73,.93,1,.96,.98,1,.83; beltline Z/H roughly .43,.48,.53,.55,.56,.53,.48. Lower sill Z/H .16–.20. Round section corners with controlled bevel, loft quads between sections, create wheel arch cutouts based on measured tire positions, support edges around lamps and fenders. Hood spans Y/L +.18 to +.46, windshield base around +.17, roof front +.03, roof rear -.19, rear window ends -.34. Roof crown ~H, roof half-width .65–.72 of body half-width. Use separate glass and painted roof surround; windshield inclined and not vertical. Rear bumper should taper at corners, front intake should read as inset geometry not a black sticker. Adapt sections per fleet role; do not simply scale COMET for every car. Use mirror modifier during blockout; apply before asymmetric trim/UV if needed.

### 8.3 Detailed mesh split and finishing

Use stable hierarchy `CAR_<ID>_ROOT`, `BODY_PAINT`, `BODY_TRIM`, `GLASS`, `LIGHTS_FRONT`, `LIGHTS_REAR`, `INTERIOR`, `WHEEL_FL`, `WHEEL_FR`, `WHEEL_RL`, `WHEEL_RR`, optional `AERO`, `COLLISION_CHASSIS`, `ATTACH_SEAT`, `ATTACH_EXHAUST_L/R`, `ATTACH_CAMERA`, `ATTACH_WHEEL_*`. In Roblox distinguish render mesh from chassis physics and ensure decorative parts are noncolliding/massless as appropriate. Do not add unnecessary joints or parts per small bolt. Model wheels with a 24–32 segment tire silhouette at LOD0, 16 at LOD1, simplified 8–12 at LOD2; visible rim spokes 5–8, inset hub and tire sidewall bevel. No modeled tread pattern on every wheel; use normal/texture detail. Wheel cosmetics must share diameter, mounting and physical radius with base wheel. Caliper stays stationary relative to knuckle, rim/tire spin; front wheel steering uses a separate pivot if supported.

Cabin: simple two seats, dashboard, steering wheel, center console and dark footwell. Cockpit camera should see hood edge, believable dashboard and clear windshield; no clipping through roof or driver. Use one shared interior atlas per fleet where practical. Lamps use readable emissive material, no huge bloom; emissive map or engine-supported equivalent verify on device. Avoid unnecessary transparency layers (Roblox sorting/performance); glass use tinted surface appropriate to importer and inspect in-engine. Body paint should be independently tintable; decals and number panels use separate UV region or overlay that does not obscure lights. Do not bake base paint into every premium livery if it prevents color change.

### 8.4 Asset budgets (initial targets, not Roblox platform limits)

| Asset | LOD0 triangles | LOD1 | LOD2 | Texture/material target |
|---|---:|---:|---:|---|
| Hero car including wheels/interior | 18k–28k | 8k–12k | 2k–4k | 1–2 atlases 1024/2048, ~4–6 material groups |
| Standard car | 12k–20k | 6k–9k | 1.5k–3k | 1024 atlas, ~4–5 groups |
| Driver avatar cosmetic | 5k–9k | 2k–4k | 1k | 1024 shared atlas |
| Modular building | 1k–4k | 500–1500 | 100–500 | shared trim/atlas |
| Tree | 500–1500 | 150–500 | billboard or ~80 | shared atlas |
| Trackside prop | 100–800 | 50–250 | omit distant | shared atlas |
| Wheel cosmetic set | 500–1000 per wheel | 250–400 | 100 | reuse tire/rim atlas |

Historical GT coupe audit reported ~44,506 triangles; preserve high-quality master and produce a lower-cost game export, not destructive decimation of master. Optimize silhouette first: remove hidden geometry, merge materials, reduce internal detail, use normal baking and retopology, then constrained decimation only if it preserves wheels, UVs, shading and panel lines. Roblox mesh/import limits can change; verify actual limits and split only where required. Test LOD behavior in engine; don't assume a custom LOD system is needed or that Blender LOD naming imports automatically.

### 8.5 Material and texture specification

PBR authoring defaults in Blender: painted body roughness .25–.38, metallic .25–.6 (stylized lacquer), black trim roughness .5–.65 metallic 0, tire roughness .75–.9 metallic 0, rim roughness .25–.4 metallic .7–1, cabin fabric roughness .75, glass approximated per Roblox importer. Use sRGB color, non-color normal/roughness/metallic. UV islands padded at least 8 px at 1024 (16 px at 2048), no unintended overlap, consistent texel density, no stretched branding. Bake high-to-low with cage and inspect normal orientation. Export separate maps compatible with Roblox SurfaceAppearance; do not assume packed ORM channels are interpreted. Verify tint, normal orientation and map color space in Studio under sun and shade. No external missing file paths; pack source assets or provide relative references and license manifest.

Palette default (hex sRGB): deep asphalt #22282D, warm concrete #B8A99A, coastal teal #237E87, cream #F4E8D2, burnt orange #EF773A, midnight navy #16273B, racing white #EDEFF0. Car colors: COMET coral #E85F44, VESPER teal #168D92, APEX ivory #E7E4D9 with charcoal and orange accents. Use no more than one dominant saturated color per object and two supporting tones. Premium cosmetics should be recognizably different at distance without making gameplay visibility unfair.

### 8.6 Review renders and objective visual gates

Before final details, render blockout front/side/rear/top orthographic plus front and rear three-quarter. Use same camera distance/framing per comparable vehicle, neutral gray background, 70–85 mm lens for three-quarter shots, neutral key at front-left ~45°, broad fill on opposite side, rim behind, ground plane and soft contact shadows. Use 1600×1000 review images, car occupies ~75% width, no clipped wheels, no exaggerated perspective. Include scale cube or dimensional overlay on separate audit image. Render wireframe and UV layout. At each stage compare to approved silhouette brief and existing review images; no invented claim of matching a screenshot not actually inspected. If existing renderer differs, retain consistent camera rig and record settings.

**Reject automatically:** missing wheels, wrong axis, floating vehicle, asymmetry without intention, inverted normals, nonmanifold collision mesh, overlapping duplicate parts, tire/body intersection during steering, scale error >1%, wheel pivot error >.005 m, missing textures, broken UV, material count over target without justification, visible shading dents, unreadable lights, unusable cockpit. Inspect at 256 px thumbnail and at 100% render. Record before/after images and asset audit JSON: dimensions, object/triangle/material counts, UV presence, bounds, pivot errors, texture paths, export/import status. Do not mark pass until actual Studio import is inspected from front/side/rear and tested on chassis. Use roundtrip import to fresh Blender scene as additional check, not substitute for Studio.

## 9. Environment and store asset production recipes

### 9.1 Coastal festival modular kit

Design terrain around actual road alignment. Proposed road cross section: two 3.5 m lanes, .5 m shoulders each, curbs .25–.35 m wide, runoff ≥2 m at corners where space permits. Use meters in Blender then map to existing studs convention. Road segment modules 8/16/32 m with matching endpoints; curves generated from centerline with continuous banking and elevation, no abrupt seams. Mesh normals consistent, UV along distance, collision proxy continuous and simple. Use Roblox terrain for broad landscape where practical. Check actual track width against cars, 2-car overtakes and 8-car grid. Preserve sampled road clearance tools and run both high-origin terrain rays and visual inspection. No grass through asphalt.

| Model ID | Dimensions / construction | Visual requirements |
|---|---|---|
| `ENV_GARAGE_BAY_01` | 8×10×4.5 m; 4 m wide opening, modular wall/roof | Cream concrete, teal structural beams, amber number panel, recessed light strips, clean service floor. |
| `ENV_PIT_GANTRY_01` | 11 m span, ≥4.5 m clearance above road; supports outside barriers | Split-chevron sign, original track branding, no obstructive collision. |
| `ENV_GRANDSTAND_01` | 16×8×6 m; stepped silhouette, 4–6 tiers | Repeated seat blocks and canopy, simplified distant crowd silhouettes only if performance permits. |
| `ENV_BARRIER_01` | 4×.35×.8 m; end-cap separate | Alternating teal/cream curb accents, collision continuous, no snagging. |
| `ENV_PALM_01` | 6–9 m height, 0.35 m trunk, 7–9 broad fronds | Stylized swept leaves, atlas alpha tested, low-poly distant variant. |
| `ENV_PINE_01` | 7–12 m, layered crown | Woodland circuit style, irregular yet readable silhouette, no excessive foliage cards. |
| `ENV_ROCK_01` | 1–3 m, 3 variants | Broad angular facets with warm sandstone and cool shaded planes. |
| `ENV_PLAZA_SIGN_01` | 2.4×.3×3 m | Clear arrow/track icon, legible at game camera distance. |
| `ENV_PHOTO_PODIUM_01` | 6×5×.15 m | Flush ramp, original logo, uncluttered scenic backdrop. |
| `ENV_SHOP_KIOSK_01` | 3×2.5×3 m | Visible cosmetic display, no real-world brand, clear interact prompt. |

Hub landmarks: turquoise marina, terracotta roof pit lane, cliffside overlook, stylized coastal hills, start gantry. Keep 3–4 visual focal points rather than cluttering road. Use horizon composition, warm sunlight and readable shadows, not heavy atmospheric fog that hides turns. Avoid procedural randomness without art direction: place props by road distance and sightlines; keep a safe verge. Build kit in Blender, assemble in Studio, use instances and shared textures. First terrain pass blockout; drive every route before final decoration.

### 9.2 Monetizable Blender cosmetic packs

Every pack must be compatible with the vehicle mount/UV spec, with preview render and inventory icon. Author one shared master texture or trim sheet plus car-specific UV adaptation. No branded graphics, no paid collision advantage.

| Pack | Precise art brief | Assets |
|---|---|---|
| Coastline | Navy base, two sweeping cream wave bands from front fender to rear quarter, teal lower sill; leave lamps/window clear | 3 wraps across launch cars, 5-spoke turbine rim, matching garage wall art |
| Ember | Charcoal base, burnt-orange diagonal split-chevron across rear quarter, subtle warm gray pinstripe | 3 wraps, 6-spoke forged rim, orange helmet |
| Circuit Heritage | Ivory base, dark navy number panel, orange thin parallel stripes along shoulder, original fictional team marks | 3 wraps, classic mesh rim, garage trophy plinth |
| Midnight | Deep blue-violet base, muted cyan geometric speed-line accents; non-emissive main wrap to preserve visibility | 3 wraps, dark machined rim, photo frame |
| Founder | Original cream/teal/orange palette, distinctive split-chevron mark, small founder plaque with no fake rarity countdown | One cross-fleet wrap family, garage wall panel, plaque |

Garage themes: use identical geometry footprint and spawn location, change wall trim, floor stripe, light color and approved decoration only. `GARAGE_THEME_COAST`, `GARAGE_THEME_EMBER`, `GARAGE_THEME_HERITAGE`. Props must not obstruct movement. Wheel cosmetics retain physical outer dimensions; tire remains shared. Driver helmets use original aerodynamic shape, visor slit, subtle chin guard and consistent scale; avoid accessories that intersect avatar head. For rigged drivers, validate actual Roblox avatar/animation import requirements before spending on custom skeleton. Existing operators can be showroom NPCs initially; do not replace player avatars or rig until proven compatible. If rigging, neutral A/T pose as required by target, named deform bones, normalized weights, no unweighted vertices, ≤4 influences where feasible, verify idle/seat/steering pose, root scale and animation in Studio.

**Store icon production:** render original car/cosmetic on neutral or brand-gradient background, 1:1 framing at 1024 source, object fills ~75%, no text baked except intentional readable label, no misleading rarity or actual price. Render before/after wrap and 3/4 rear view. Use same camera and lighting for all store items so users can compare. Import approved images through official Roblox asset workflow; track moderation status, never display nonexistent IDs.

## 9.3 Signature Editions — premium product and art bible (supersedes basic pack-only approach)

### Commercial north star: buy an identity, not an advantage

The emotional appeal of high-end shooter cosmetics is the coordinated identity: silhouette, finish, animation, sound, iconography and presentation. Turbo World should deliver that feeling through original motorsport culture, without borrowing Call of Duty characters, brand names, weapon imagery, designs, copyrighted skins or its monetization pressure. A Signature Edition is an alternate visual configuration of an existing race-ready chassis; every element looks as if designed by one fictional racing atelier. It must be desirable even with the price and rarity label hidden. Premium is not an excuse to cover a generic model with glow, spikes or meaningless greebles. No pay-to-win, no blind crates, no paid random outcome, no gambling-like reveals, no artificial scarcity, no purchase prompt triggered by losing. Free players must have excellent cars, accessible customization, and earned prestige. Make premium products distinctive rather than making free products deliberately ugly.

**Default release decision:** launch two flagship editions, VESPER // GHOST CURRENT and APEX SPRINT // HELIOFORGE, plus a smaller COMET // BREAKWATER styling kit and a free achievement collection. Produce the other two flagship editions as post-launch content only after the first catalog and gameplay are proven. Names are proposed original working names; check trademark/platform availability before publication. Existing quality assets may substitute for base meshes after a side-by-side review; preserve their source and adapt these mounts to measured dimensions. Each purchase is a disclosed fixed set, not a loot box. All prices below are experiment hypotheses; UI fetches real platform price and availability. Do not create live product IDs or spend money without owner approval.

| Tier | Product | Initial price hypothesis | What makes it worth considering |
|---|---|---:|---|
| Free / mastery | FIRST LIGHT racing atelier | Earn through valid race milestones | Premium-quality ivory/teal wrap, wheel set, podium pose, achievement plate |
| Entry | Individual signature wrap / wheel / helmet | 79–149 R$ | Fully authored asset with accurate preview; never sell a random selection |
| Style kit | COMET // BREAKWATER | 299 R$ | Body accents, two wraps, rims, matching helmet, profile card |
| Signature | VESPER // GHOST CURRENT | 599 R$ | Unique visual aero kit, 2 liveries, wheel set, driver gear, restrained trail, showcase animation, garage display, profile card |
| Flagship | APEX SPRINT // HELIOFORGE | 799 R$ | Full alternate aero silhouette, 2 finishes, signature wheels, helmet/suit, light sequence, photo set, garage plinth and arrival pose |
| Future flagship | IRONCLAD // BLACK ANVIL | 699 R$ | Muscle GT visual edition, machined accents, gear and pit-wall theme |
| Future flagship | NOMAD // TEMPEST EXPEDITION | 599 R$ | Rally visual kit, exploration gear and garage décor |
| Utility | Livery Studio | 199 R$ | Extra saved configurations and curated graphic layers; free basic editing remains available |
| Seasonal optional | Festival collection | Test 399 R$ | Transparent fixed cosmetic entitlement with clearly stated dates/contents; defer progression track until reliable |

The older store items in Section 7 are optional catalog candidates, not simultaneous mandatory launches. Consolidate overlap: if the flagship includes a wheel or wrap, do not sell a second duplicate entitlement without clearly informing the player. At launch use permanent passes for editions and fixed permanent kits where compatible with Roblox's current rules. See Section 7 for authority and transaction mechanics. The base chassis is available through gameplay; if a player buys an edition for a chassis they do not own, clearly disclose this before the prompt and store the permanent cosmetic entitlement independently. Better default: both launch signature chassis have a free test drive and a clearly documented earned unlock route. Never advertise that a bundle includes a vehicle unlock unless it really does. Preview all editions regardless of ownership; actual equip is gated by base chassis and entitlement. No bonus credits, XP, grip, boost, matchmaking priority, collision changes or access to stronger vehicles for paying customers.

### Shared edition engineering contract (mandatory before modeling)

Use the base car's canonical wheel centers, chassis mass, collision proxy, handling, suspension, seat, camera mount and performance class for all editions. Runtime skin parts are visual-only, massless, noncolliding, nontouching and normally nonqueryable; never weld to wheel rotation unless it belongs to that wheel. Edition silhouettes must stay within the validated body envelope plus small cosmetic clearance (proposed max 0.05 m each side and 0.08 m in length, with camera/track clearance retested); wing height can exceed base roof only if sightline and clearance tests pass. Mirrors stay inside approved mirror envelope. Do not alter vehicle center of mass or visual tire contact patch. Cosmetic brake calipers mount to the static upright, not the spinning rim. Use left/right wheel variants where blade direction matters. Preserve free-camera visibility; disable animated trails and nonessential effects in ranked by default and for reduced motion. No effects may obscure an opponent's car, road, checkpoints or UI.

**Geometry coordinate system:** use Section 8 standards (+Y nose, +X right, +Z up, origin wheelbase midpoint at ground). For an existing body, measure L, W, H and wheelbase, not nominal values if inconsistent. `u=(Y-Y_rear)/(Y_front-Y_rear)` runs 0 tail to 1 nose; `v=X/(W/2)` runs -1 left to +1 right. Define shell-relative shapes on the actual surface using raycasts/shrinkwrap; never treat normalized coordinates as world Z. For art work, sample cross-sections at u=0.05, .15, .30, .45, .60, .75, .90, .97. For each station store shell height, shoulder half-width, sill height and body surface intersections in `design_landmarks.json`. Keep wheel openings, cabin glass, lamps and vents as reserved masks. Curves defining livery use these station/side-surface anchors, not stretched UV-space guessing. Left/right asymmetry is intentional only for explicitly specified numbered livery graphics; structural aero is symmetric.

**Reusable attachment contract:** create empties `MOUNT_FrontLip`, `MOUNT_RearDiffuser`, `MOUNT_Sill_L/R`, `MOUNT_Wing_L/R`, `MOUNT_Mirror_L/R`, `MOUNT_Wheel_FL/FR/RL/RR`, `MOUNT_Lamp_FL/FR/RL/RR`, `MOUNT_Exhaust_L/R`, `MOUNT_Seat`, `MOUNT_CameraCockpit`, `MOUNT_CameraShowcase`. In Blender generate them from measured mesh/axle landmarks, export as metadata if importer drops empties, and recreate Roblox Attachments in a tested conversion pipeline. `asset_manifest.json` records base chassis ID, revision, source path, pivots, transforms, UV atlas version, bounds, triangle counts, material slots, per-part asset IDs, effect IDs and dependencies. No runtime loading from arbitrary client-provided asset IDs. Version manifests so an old purchased edition is not broken by a body revision. Base and premium cosmetics must be interchanged without deleting ownership records.

**Geometry budgets (proposed initial targets):** base vehicle budget from Section 8; premium kit adds no more than ~3,500 visible triangles near player, with no increase in collision geometry; target LOD1 kit <=1,500, LOD2 <=500. Split individual mesh below the current Roblox supported triangle limit (Creator Hub presently documents 20,000 per individual general mesh; check the relevant importer and accessory limits). Prefer removing/replacing base parts to adding layers. Use clean quads on editable shell, bevel only intentional sharp edges, smooth curvature continuous across panel joints; apply weighted normals where appropriate, triangulate export copy. Lip cross-sections should read as structural pieces (15–30 mm edge thickness); panel gaps 3–5 mm scaled to model with subtle baked details, not dark trenches. Bake small bolts, vents, tire lettering and seams; no hundreds of individual tiny objects. Maximum one shared 1024 or 2048 color atlas per edition body and matching maps as needed; 512 atlas for wheel/trim/gear when practical, consolidate material groups. Preserve existing UV map and create a new revision only if necessary. Keep transparent materials minimal, avoid overlapping glass layers and alpha sorting issues. Use normal, roughness, metallic and color textures supported by Studio; Blender shader-node animation, procedural iridescence and emissive tricks are not automatically portable. Bake a static high-quality version and implement any optional runtime visual separately.

**Rim construction shared recipe:** outer rim radius 0.73–0.79 × tire radius; hub radius 0.19–0.24 × tire radius; 32–48 radial segments outer ring, 16–24 hub. Rim width inside tire sidewalls; lip bevel 2–4 mm, spoke edge radius 1.5–3 mm. Build one spoke profile with meaningful taper and duplicate around axle; use handed geometry when swept. Keep disc behind spokes, caliper static. Tire mesh and radius remain base assets; no paid tread or physics difference. Inspect rotated wheel and verify axle pivot within 5 mm. Use painted/metal accents only, no fake luminous tires.

### Signature 01 — VESPER // GHOST CURRENT (launch)

**Fantasy:** a precision drift machine inspired by tidal flow and deep-ocean bioluminescence, with clean athletic proportions. Not a literal fish, not an overdone neon cyberpunk car. VESPER base dimensions 4.35 × 1.86 × 1.28 m; 2.60 m wheelbase, track front/rear 1.58/1.62 m, radius .33 m. Retain roof and glass. Axles Y=±1.30; X=±.79/.81; Z=.33. Styling must read in daytime without lighting effects.

| Component | Precise construction / visual design |
|---|---|
| Front | Replace stock lip with a two-level scalloped splitter. Width ~1.68 m, forward extension <=.06 m, vertical thickness .022–.030 m. Center 50% shallow concave channel, outer quarters sweep upward .025 m. Two small outer intake blades angled 18° inward; keep lamps and cooling openings unobstructed. |
| Side | One flowing sill per side, length ~1.65 m between wheel-arch masks, outward thickness .035 m, rear tip rising .045 m. Rear-quarter scallop inset in normal map, not a cut through chassis. At u=.35–.62 add subtle wave-shaped pressed relief; no loose floating plates. |
| Rear | Low ducktail with 1.30–1.48 m span and chord .12–.16 m, crest <=.09 m above mounting edge; taper tips smoothly. Diffuser 1.20 m wide with 3 fins, .10 m projection within allowed envelope, lower edge above clearance. Avoid giant drift wing. |
| Wheel | Five paired swept spokes, 10 visible blades, midnight barrel and brushed silver outer edges. Radius .25 m within base tire; spoke root width .038 m, tip .022 m, 20° sweep; left/right handed. Teal hub accent no geometry outside tire. |
| Main finish | Abyss ink #111E2D; cyan-teal #0E9EA2; pearl #D8EAE6; gunmetal #28343D. Satin base roughness .30–.36; metallic .35–.50. Wave band along side follows u=.12 at .60 of side panel height, .35 at .74, .60 at .48, .85 at .36; broad band .16 m equivalent, secondary 12–18 mm pale edge. Split the line at wheel arches and door seams intentionally. Hood two narrow asymmetrical stream lines end before windshield. Small original crescent/current mark on rear quarter. |
| Alternate finish | Pale sea-glass #C9E6DF with ink-black lower sections and narrow teal accents, inverse number panel; preserve wave direction. Must be independently composed, not only hue shift. |
| Gear | Helmet dark ink shell, two sweeping teal stripes, visor dark smoke, pearl chin accent. Matching suit fabric with teal upper sleeve and shoulder stripe, asymmetrical small current mark. Use existing avatar-compatible gear workflow. |
| Presentation | 1.8 s garage "current sweep": static orbit plus soft teal traveling light on garage wall, car headlamps briefly brighten, wheels remain still, no camera seizure. Optional 0.4 s faint translucent wake behind rear bumper when drifting in casual/photo mode; short particle life, no trail in ranked. |
| Included decor | 3.0 × 1.8 m garage wall graphic, abstract current pattern; dark floor with .08 m teal perimeter stripe; profile card showing three contour wave bands and original number motif. |

Recognition test: turn all effects off, view at 128×72 equivalent, still identify the car by scalloped lip, ducktail and flowing diagonal body graphic. Reject if it becomes a generic black car with neon strips or if bright aqua hides lamps. Wet-looking reflectivity must not make texture nearly black in Studio shade.

### Signature 02 — APEX SPRINT // HELIOFORGE (launch hero / storefront centerpiece)

**Fantasy:** a factory endurance prototype built around solar heat, brushed titanium and sculpted air channels. Elegant aggressive wedge, not a real manufacturer replica. Base 4.60 × 2.02 × 1.17 m; wheelbase 2.72 m, tracks 1.73/1.76 m, tire radius .34 m. Axles Y=±1.36; X=±.865/.88; Z=.34. Use RR Apex/GT Coupe master if it has stronger proportions and fits chassis; adjust all dimensions from actual landmarks. No sharp decorative spikes, no exposed weapon-like objects.

| Component | Precise construction / visual design |
|---|---|
| Nose | Two sculpted cooling channels each ~.26 m wide at v=±.46, running u=.78–.95; shallow relief maximum .035 m, actual channels only if shell allows clean topology. Splitter span ~1.84 m with center raised .025 m, edges swept inward 12° and lip bevel .004 m. Amber leading-edge strip baked into trim. |
| Side | Broad aerodynamic blades at sill, between wheel arches, .045 m outward maximum; rising trailing blade .075 m, blended shoulder relief near rear intake. Keep door seam and access to cockpit. Car should look low because of wedge and shadow line, not because wheels clip body. |
| Wing | 1.55–1.68 m span, .18–.22 m chord, one sculpted element, 2 inward-leaning mounts ~.40 m from centerline, end plates ~.13×.17 m, top <=1.25 m (check actual roof and sightlines). Keep center blade planar with slight tapered twist; not an enormous fantasy wing. Static visual only. |
| Rear | Full-width central diffuser insert ~1.45 m with 4 low vertical strakes, swept sides and titanium heatshield detail. Use existing exhaust openings; no extra protrusions. Rear lamp graphic: twin horizontal narrow lines in each assembly, actual brake/turn visibility maintained. |
| Wheel | Six split turbine blades (12 narrow tips); titanium face, dark recesses, small amber edge at hub only. Rim radius .26 m, spoke width at root .040 m taper to .018 m, 15° sweep, chamfer .003 m. Match opposite handedness. |
| Main finish | Warm ceramic #E9DFCA, obsidian #191D25, copper-orange #C86E35, titanium #929B9D. Body roughness .30, metallic .32, exposed trim metallic .80 roughness .33. Hood dark center begins u=.95, width .32W and expands to .47W by u=.67, terminates below windshield; copper edge stripe .018 m. Rear quarter amber triangular shoulder panel starts u=.22 high and sweeps down to u=.53 low; split-chevron graphic points noseward, not across lamps. Small original sun-disk cut by three parallel slots on rear fender. |
| Alternate finish | Graphite #30343A with ceramic shoulder blocks, copper-orange centerline and machined titanium mirrors. Contrast by broad fields not a full orange body. |
| Gear | Warm white helmet shell, off-center copper stripe, dark visor, titanium trim; dark suit with ceramic chest panel, copper shoulder seam, original heliodisk logo. |
| Showcase | 2.4 s "Forge ignition" preview: three sequential low-intensity amber light panels behind car (not strobing), slow camera dolly, optional mechanical shutter sound, lights settle to static. In casual garage only, optional stationary rear lamp greeting; no moving aero during race or paid physics changes. |
| Decor | Low plinth 5.2 × 2.8 × .08 m in display garage only (no collision in drive path), ceramic top, dark chamfer edge and copper perimeter stripe; wall art shows sun-disk cut motif and technical linework. Photo frame dark/cream copper corner bars. |

This edition is the key storefront product. Require front, rear, side and cockpit views to look intentionally finished. It must read as a distinct aero variant from a standard APEX without using implausible modifications. Deliver a clean free base APEX alongside it. Use a free public test drive to show that handling is identical. No claims of extra downforce, engine power or faster lap times.

### Style kit 03 — COMET // BREAKWATER (launch accessible price)

**Fantasy:** surf-town club racer, friendly compact shape with rally-influenced details. Base 4.10 × 1.78 × 1.36, wheelbase 2.52, tire radius .32; axles Y=±1.26, X=±.76/.77. Do not alter the cabin or change tire size. Front lip 1.55 m wide, rounded .025 m thick, two contrast inserts; rear ducktail 1.15 m span with .10 m chord; optional side skirt insert from u=.32 to .68 with outward max .025 m. Four chunky double spokes (8 tips), rim radius .24 m, cream painted face and graphite barrel. Main wrap: surf cream #F4E8D2, petrol teal #237E87, sunset coral #E85F44, deep navy #16273B; teal lower third of sides, coral wave crest rises from rear u=.15 to shoulder u=.38 then descends toward nose u=.80. Secondary cream/teal fine stripe .016 m, original wave-chevron badge. Alternate inverted teal upper field with cream number panel and coral lower edge. Matching cream open-face-style helmet or full-face if required by avatar fitting, navy visor; garage poster and profile card. No premium trail necessary. This kit should still feel crafted; do not use a recolor-only lower-quality product.

### Signature 04 — IRONCLAD // BLACK ANVIL (post-launch)

**Fantasy:** industrial GT with forged metal, architectural shoulders and subtle orange heat accents. Base 4.65×1.98×1.40, wheelbase 2.78, tracks 1.70/1.72, tire .35; axles Y=±1.39, X=±.85/.86. Preserve long hood. Front grille insert horizontally divided by two broad bars, no manufacturer grille; lip 1.76 m wide, .03 m thickness. Side sill blade .035 m outward, ends truncated before arches. Rear deck spoiler 1.48 m span, .14 m chord, .055 m rise; diffuser 1.25 m with 3 fins. Five thick beveled hexagonal spokes, .26 m radius, spoke root .055 m, tip .032 m. Finish: basalt #22282D, forged graphite #50545A, molten copper #BF5C30, warm gray #B8A99A. Use diagonal shoulder break crossing u=.22–.50, thin copper pinline .02 m along lower sill, matte hood panel and original anvil-like geometric mark (two trapezoids). Alternate warm gray body with graphite hood and copper marks. Helmet brushed gray/charcoal stripe, matching dark gear. Garage wall industrial perforated panel as texture, no heavy props; showcase slow warm rim light, restrained metallic sound in preview only. Do not model moving pistons, fake fire or weapon elements.

### Signature 05 — NOMAD // TEMPEST EXPEDITION (post-launch)

**Fantasy:** coastal expedition rally machine, weathered but premium. Base 4.32×1.90×1.58, wheelbase 2.65, tracks 1.62/1.62, tire .38; axles Y=±1.325, X=±.81. Cosmetic skid insert 1.30 m wide, no change in ground clearance; front corner guard caps within envelope. Roof rack 1.1×.85×.07 m, low profile and attached to existing rails; fixed strapped expedition case .65×.38×.14 m (if total height clearance approved), no loose rigid bodies. Wheel six stout spokes, radius .28 m; dark steel center with sandstone rim edge. Finish storm slate #3F5966, dune #C7B28B, rescue saffron #E7A94F, ink #1C2932; topographic contour graphics across rear quarter (curves 8–12 mm, consistent spacing 20–30 mm), saffron front fender markers, dune roof. Alternate dune body with storm-slate contours. Gear slate helmet saffron brow, utility suit. Photo-mode dust motes only where appropriate, no visibility-obscuring dust in ranked. Garage gear rack as static backdrop outside drive path; topographic map frame original, no third-party mapping tile. Free NOMAD must remain equally capable off-road.

### Free prestige — FIRST LIGHT (launch alongside paid editions)

Build one genuinely aspirational earned edition family: pearl ivory #EDEFF0, deep navy #16273B, turquoise #237E87 with thin gold #C2A36D accent, original sunrise line motif and clean seven-spoke wheel. Example progression: first valid race grants paint; 5 valid finishes across separate sessions unlock wheel; 15 valid finishes or approved equivalent unlock the full wrap/profile card; no payment option to bypass ranked achievement. Tune milestones with telemetry; do not imply reward is currently available before integration. No AFK farming, no requirement for voice or social invitations. Use the same quality gates, icon resolution and showroom preview as premium products. Offer a small free palette and basic paint immediately.

## 9.4 Production workflow: remove ambiguity from Blender execution

### A. Preflight and file contract

For each edition use `build/assets/editions/<edition_id>/` or existing approved asset layout with `source/`, `export/`, `review/`, `audit/`. Files: `BASE_REFERENCE.blend` (read-only copy), `<edition_id>_MASTER.blend`, `<edition_id>_GAME.blend`, per-part FBX/GLB as needed, `Color.png`, `Normal.png`, `Roughness.png`, `Metalness.png`, `design_landmarks.json`, `asset_manifest.json`, `license_manifest.json`, `audit.json`, `review_contact_sheet.png`, `store_icon.png`, `store_wide.png`. Store image is generated from actual approved asset, not an unrelated AI rendering. Use `tools/build_signature_edition.py` with `--edition ghost_current --stage blockout|finish|export|audit`, or equivalent scripts matching current pipeline. It must be deterministic, idempotent in its own output folder, non-destructive to master/base. Never delete unknown objects or overwrite original file by wildcard. Cache shell landmarks and use shared parameterized functions for aero loft, rim generator, material setup, UV masking, attachment transform, bake and render. Support `--dry-run` for inspection. Write a manifest of inputs/hashes and output paths, record Blender version, CPU/GPU renderer, elapsed stage times and visual decisions.

### B. Six-stage bounded review (do not repeatedly ask the owner)

1. **Measure and diagnose:** Open actual base model, inventory objects, dimensions, pivots, UV islands, triangles, current render. Reuse strong geometry. If base is wrong, fix a copy first rather than compensating in premium kit. Test actual coordinate transform in Studio using a measurement cube and front marker; do not assume a universal meters-to-studs multiplier.
2. **Blockout:** Neutral gray shell + kit, no graphics. Model from mount/landmark coordinates and sections above. Use mirrored geometry, curve lofts with smooth sections, bevels, Boolean cleanup where useful, and deliberately sculpted panel transitions. Review orthographic front/side/rear/top and two three-quarter images. Use overlays to compare base vs premium and visualize tire travel. Require silhouette and wheel fit before detail work. Fix all obvious blockers in one batch, not one edit per prompt.
3. **Look development:** Assign palette and roughness, bake decal masks into atlas with reserved glass/lamp masks, create seam-aware graphics using surface projection. Inspect UV distortion, continuity across doors and mirrored lettering (no mirrored text), day/shade readability, realistic scale of panel lines. Use texture compositing for fine detail. Two liveries must differ compositionally, not just saturation. Render 4-view contact sheet and compare against palette; identify any deviation and correct once in a batch.
4. **Accessories:** Build rims, helmet/suit, garage props, icons and card from approved edition visual language. For helmets, inspect actual avatar rig, reference head bounds and attachment, fit multiple supported body shapes; if compatibility fails, use a showroom/driver cosmetic only with clear store wording rather than falsely promising a global avatar item. Suit may use approved experience-local customization or platform-supported clothing workflow; do not overwrite player avatar without consent. Avoid claiming avatar marketplace rights. For props, match exact safe garage footprint and don't block path. Integrate existing avatar rig only after testing.
5. **Game optimization/export:** Duplicate master, hide/delete only verified export-only non-game objects on copy; apply correct transforms, remove hidden/internal geometry, triangulate export copy, bake high-poly normal maps, check individual importer mesh limits. Produce documented low-detail variants if supported by runtime, fallback to Studio's supported rendering behavior. Audit counts, material groups, UVs, pivots, collisions. Roundtrip import in new Blender scene, then import approved copy in Studio test place and inspect at native resolution and phone graphics. No publishing or external paid assets without consent.
6. **In-engine approval:** Verify visual mounting, tire rotation, steering ±30°, suspension range, camera views and track clearance in actual race, night/shade and daytime. Screenshot real game at low graphics and high graphics. Test eight-car scenario and mixed skins, equip/removal, respawn, rejoin, downgrade visual settings. Confirm equal lap-time dynamics via deterministic chassis input replay or measured fixed-input comparison; visual editions must use identical physics configuration and no extra colliders. Verify product preview matches delivered items. Log failures and fix before marking approved. If a tool cannot render or access Studio, stop only the affected gate and proceed with independent tasks, report that art/integration remains unverified.

**Visual scoring rubric (agent must include evidence, not simply give itself a score):** silhouette readability (20), coherent design language (20), geometric finish/fit (20), texture/material quality (15), in-engine performance and compatibility (15), accurate presentation and accessory coherence (10). Target >=85/100 and no hard failures. Independent human review recommended for subjective premium quality. Hard failures: existing car merely recolored when advertised as alternate kit; visible tire clipping; unlit black materials; fake store render; missing product contents; non-original copied mark; silhouette obscuring race; mismatched pivot/scale; broken UV; increased competitive stats; purchase before tested delivery. Render at consistent 70–85 mm equivalent camera, 3/4 front and rear, neutral gray plus actual coastal garage daylight. Include flat-lit ortho and wireframe. At thumbnail size compare all base cars and editions on one board. Do not rely on a giant cinematic render to hide weak topology. If an asset fails, list highest-impact 3 defects and make one correction batch; preserve prior version and compare before/after. Escalate only conflicting product direction or persistent tool/geometry blocker.

### C. Store presentation: the vehicle is the hero

Create a cinematic but lightweight showroom using a 3D ViewportFrame/WorldModel where practical, with a dedicated camera, approved runtime mesh and static lighting fallback; if runtime PBR differs in ViewportFrame, show an accurate captured preview alongside and provide real test-drive view. The visual system is not a generic grid of loot boxes. Home: one featured car banner, complete contents visible, compact price/ownership and "Inspect edition". Collection page: base vs edition toggle; rotate 360°, zoom within bounds, front/rear/side/cockpit camera buttons; toggle each included cosmetic; two finish thumbnails; reduced-motion/static fallback. Test drive: server-approved preview on isolated pad or dedicated session, no ranked participation/rewards, restore previous outfit/car on exit. Catalog cards: image of actual car, edition title, chassis requirement, exact contents, current Robux price and owned/equipped state. Full breakdown before native prompt. A single purchase CTA, separate explicit back button, no auto-prompt, no pressure timer. Show `Preview only` and `Not owned` visibly; for gear/garage props use close-up and dimensions. After purchase, confirm verified grant with a short optional reveal animation, list all items and offer Equip or Later. No randomized reward visual, no spinning roulette or fake unboxing.

Create actual image outputs: 1024×1024 product icon, 1600×900 featured image, 1024×1024 wheel/helmet close-up, 1920×1080 store showcase capture. Use original title typography and graphic motif, adequate contrast and safe-area margins. Price never baked into image. Keep thumbnails honest: distinguish photo-mode scene, actual race graphics and render. Use small fallback image while 3D loads; cap preview models to one active displayed instance and clean up on tab close. UI must be responsive on phone, gamepad and PC. No paid purchase necessary to access photo-mode basics or free car preview.

## 9.5 Technical implementation — ownership, visual equip, store release

Implement stable IDs rather than tying ownership to a display name. Example: `edition_vesper_ghost_current_v1`, `kit_vesper_ghost_current_v1`, `wrap_vesper_current_abyss`, `wrap_vesper_current_glass`, `rim_current_twinblade`, `helmet_current`, `suit_current`, `vfx_current_wake`, `garage_current`, `card_current`. Use an analogous namespace for helioforge, breakwater, black_anvil, tempest, first_light. Define compatibility list (base chassis and atlas revision) for every cosmetic, whether visual part replacement or material/texture swap, attachment slot, dependency, fallback and performance flags. Grant the exact immutable bundle item set associated with the product at the time of sale; preserve old entitlements during catalog revisions. If an asset becomes unavailable/moderated, provide safe fallback and support path; never silently take away paid entitlement. Future standalone SKU overlap: show already-owned items and whether buying a bundle adds any new items. Do not promise dynamic bundle discounts if native payment mechanism cannot implement them.

Proposed modules (reuse existing equivalents): shared `CosmeticDefinitions`, `StorePresentation` and safe `VehicleAssetManifest`; server `StoreCatalog`, `EntitlementService`, `CosmeticInventoryService`, `VehicleAppearance` extension; client `StoreController`, `ShowroomPreview`, `CosmeticEffects` and garage inventory panel. Keep Roblox asset/product identifiers in trusted config, placeholders disabled. Store state is separate from race-credit economy and cannot be directly set by client. Platform pass ownership is source of truth for permanent passes; derive included items server-side from immutable catalog version, cache carefully, retry transient ownership verification rather than falsely revoke. Persist earned items and equipped selections with migration; no arbitrary user-supplied mesh URLs, Lua or asset IDs. Developer products only where appropriate: durable ledger and grants via the single official receipt handler. No direct off-platform payments or speculative premium currency. See Section 7 for transaction rules.

**Equip pipeline:** client requests allowed item ID + slot → server validates profile/entitlement/base ownership, compatibility, rate limit, current race state → server updates equipped preset safely → applies whitelist appearance or replicates sanitized IDs → clients render noncritical cosmetic effects with distance/graphics caps. Never spawn arbitrary scripts from asset bundles; inspect imported descendants and remove untrusted executable objects from approved cosmetic templates. On despawn clear effect listeners and instances; respawn/rejoin restores authoritative skin, fallback to base when asset unavailable without deleting ownership. Block body/appearance changes mid-ranked race to avoid resets; allow preview locally without ownership mutation. Preserve handling/config checksum across editions. Set any attached visual assembly parts Massless and CanCollide/CanTouch/CanQuery false where appropriate; check Roblox assembly mass, center of mass and physics parameters equal to base, not just source flags. Garage-only animations do not affect race chassis. Pool particles and sound, local only; clamp optional effects at low graphics and allow off. Never add paid collision, speed or hidden aerodynamics.

**Prove a real product vertical slice:** implement Ghost Current end-to-end first. Mock purchase only in explicit test provider isolated from production. Test free preview, no entitlement equip denial, cancel, correct platform confirmation, entitlement refresh, all included item slots, reconnect, compatibility on wrong chassis, unequip, fallback missing asset, client tampering and duplicate/retry behavior. Real purchase only after owner-approved Creator Dashboard configuration and explicit test consent. Validate on Studio test place and actual Roblox client as necessary; Studio mocks do not prove live payment. Then replicate proven pipeline for Helioforge and Breakwater. Release at most three premium kits initially; do not implement dozens of products before proving purchase delivery, and do not claim purchasable inventory until all assets and platform IDs are approved.

**Commercial measures:** first 100 genuine testers: blinded preference test base vs editions, ask which one they would choose and why, including no-purchase option; measure preview-to-equip intent and visibility of exact content. After launch log item view, preview time bucket, test-drive completion, prompt, confirmed entitlement, first equip, repeat equip after a week, support incidents, and gameplay retention. Avoid intrusive data, forced purchase prompts or targeting vulnerable users. A premium bundle is worth expanding only if users like it and continue using it; if preview interest but low conversion, test value/price clarity and contents, not manipulative pressure. If high purchases but low repeat use, improve delivered cosmetics. Evaluate actual net earnings and cost per edition, not gross advertised Robux. Use a sustainable cadence of one cohesive kit at a time; if demand isn't there, do not sink months into more cars. The initial two premium editions are a quality benchmark, not a revenue promise.

**Current official implementation references (verify again before release):** Roblox monetization https://create.roblox.com/docs/production/monetization ; passes https://create.roblox.com/docs/production/monetization/passes ; developer products https://create.roblox.com/docs/production/monetization/developer-products ; paid random items rules https://create.roblox.com/docs/production/monetization/paid-random-items (not used by this design); general modeling https://create.roblox.com/docs/art/modeling/specifications ; texture specs https://create.roblox.com/docs/art/modeling/texture-specifications ; PBR https://create.roblox.com/docs/art/modeling/surface-appearance ; shop listing https://create.roblox.com/docs/production/monetization/shop .

## 10. UI/UX implementation

Preserve working loading/menu handoff and adapt public identity to Turbo World only after auditing internal references. Design tokens: navy/charcoal surfaces, ivory text, teal primary, orange accent, clear hierarchy; restrained speed-line motif. Use existing shared theme/layout modules where appropriate. No placeholder stats, fake leaderboard, fake progress or unimplemented interactive button. Use actual server data or clearly label unavailable content. Loading stages reflect real readiness, with timeout/retry and minimal assets; never force long cinematic for returning players. First-time tutorial can skip and replay.

Screens: (1) loading with actual readiness; (2) main hub menu with Drive, Race, Garage, Store, Settings; (3) vehicle selector with real ownership and stats, compare class; (4) garage customization tabs paint/wrap/wheels/driver/garage, preview and equip; (5) store catalog with filters and clear Robux vs Credits; (6) race queue with track, mode and cancel; (7) HUD with position/lap/time/speed/minimap, touch controls; (8) results with rank, time, valid reward, replay/garage; (9) progression/challenges; (10) settings/accessibility and moderation/report entry points.

Mobile first: safe insets, adaptive UI layouts not fixed desktop scaling, portrait menu if supported and landscape race, readable text at small screen sizes, hit areas target ≥48 px equivalent, no overlapping controls with Roblox system UI, thumb reach for accelerator/brake/steer, simultaneous touches. Use gamepad focus navigation with explicit selected state and back action. Test 16:9, 4:3, ultrawide and small phones; no clipping or scrolling traps. Respect reduced motion, color contrast and audio sliders. Never show essential information only by color. Avoid forcing voice chat. Use device-specific hints and update when input type changes.

## 11. Social, safety and competitive systems

Voice chat is a mandatory launch feature for eligible users (see §18.4). Use Roblox-native text/voice where eligible; verify current voice requirements and platform APIs, user consent, privacy settings, moderation, mute/block/report. No custom unfiltered chat, no age-gate bypass, no recording players' voice or chat. Keep gameplay fully functional for users without voice. Club names, custom labels and liveries with text require server-side platform filtering and moderation; prefer curated decals initially. Disable arbitrary user-uploaded imagery until a compliant pipeline exists. Friend invitations use supported Roblox APIs; no spam prompts. Racing clubs later: role permissions, ownership transfer, opt-in membership, filtered names and reporting. Ranked seasons: server-authoritative rating, minimum valid races, anti-cheat review, no paid boosts, no fabricated entries. Separate time-trial leaderboard per track revision and class. Reset seasonal rankings transparently, preserve earned cosmetics.

## 12. Data, analytics and security checklist

- Versioned player profiles: credits, XP, earned cars, equipped cosmetic IDs, settings, challenge state, durable purchase entitlements. Use migrations tested on historical fixtures. Distinguish game-owned cosmetics from platform passes. DataStore retry with backoff, budget awareness, bounded queues, shutdown flush, session concurrency checks and explicit degraded mode. No client balance writes. No secret keys in scripts, screenshots, logs or Git.
- Remote validation: typed payloads, bounded string/array lengths, finite numbers, SKU allowlists, rate limits per player/action, state validation, ownership checks, no dynamic require from user input, no arbitrary instance references. Check malformed table, NaN, infinity, oversized values, rapid fire, unauthorized item and spoofed checkpoint tests. Preserve server control of rewards.
- Analytics funnel: join → ready → first drive → race join → race finish → reward → garage → second race → return next day → store preview → purchase confirmed. Log event versions, server timestamps and anonymous/platform-safe identifiers as permitted; minimize data. Use Roblox native analytics and respect privacy. No chat transcripts or sensitive personal data.
- Proposed beta targets (not industry benchmarks): ≥70% of ready new players drive, ≥50% of starters finish their first race, ≥20% return next day, ≥8% return after a week, 30 FPS stable on target low/mid mobile, 60 FPS target PC, no critical purchase/data-loss bugs. Track cohort size and uncertainty. If retention weak, fix onboarding/driving before ad spending. Do not buy fake traffic or incentivize misleading reviews.

## 13. QA and release protocol

Run `py tools/check.py` after each source batch. When source changes, regenerate `py tools/build_installer.py` and `py tools/prepare_studio_sync.py` as appropriate, then rerun gate. Existing test suite does not prove engine behavior. Add deterministic tests for dynamics math, receipt idempotency, catalog validation, session concurrency, checkpoint plausibility, migration and UI layout; update test gate to include new tests. Keep generated installer and manifest in sync, but never blanket deploy without comparison. Use a Studio test copy and incremental script sync. Save test place explicitly and record version; no publication without owner approval.

| Test scenario | Pass criterion |
|---|---|
| First join, slow load | Actual readiness, retry works, no stuck overlay, can drive. |
| Full three-lap physical race | Ordered checkpoints, real elapsed/best times, finish, reward once, result and return. |
| 2/4/8 clients | Correct grid, synchronized start, all racers visible, valid rank, no stuck state. |
| Disconnect/late join/rejoin | Slots released, no duplicate car, no duplicate reward, clear feedback. |
| 30/60/120 FPS input | Stable acceleration and steering; no stuck keys/touch. |
| Physical mobile/controller | All actions accessible; no overlap, no lost camera, no unintended jump/eject. |
| Track clearance | Dense samples + full-height terrain rays + physical driving; no gaps, snagging or penetrations. |
| Network latency | Simulate latency/loss using supported tools; recover without corrupt results or data. |
| Store failure/retry | No duplicate charges/grants, correct ownership after rejoin; disabled unknown products. |
| Save failure | Explicit status, no silent reset, idempotent retry; no incorrect success banner. |
| Abuse tests | Invalid remotes ignored, suspicious checkpoints flagged, no free items or leaderboard exploits. |
| Performance | Profile representative device with 8 cars; stable frame time, memory and streaming, no major GC spikes. |

Performance budgets: target mobile p95 frame time ≤33 ms in representative race, PC target ≤16.7 ms where practical; record device, graphics setting, server population and route. Start with 8-player races, no need for 30 before profiling. Use MicroProfiler/Developer Console and device emulator for layout, physical devices for input/performance. Profile mesh/material counts, transparency, physics assemblies, replication traffic, Lua allocation and streaming. Use object pooling for VFX, distance culling for audio/particles, simplified collision, no per-frame full-world traversal. Never degrade track collision for visual LOD. Measure rather than claim optimization.

## 14. Launch and revenue strategy

Start private alpha with 10–20 testers, then 50–100 invited real players. Ask for first-race completion, handling feel, confusion points, favorite car, reasons to return and willingness to buy a cosmetic. Use short capture clips of actual gameplay, not fake renders presented as gameplay. Publish original thumbnail/icon with strongest race scene, clear title and honest description. Produce short videos showing drifting, race finishes, car customization and friends racing. Do not spend scarce funds on ads until the retention funnel works. Test one thumbnail/description change at a time where platform tools allow. If ads become viable, use a capped experiment budget approved by owner; compare acquisition cost against measured long-term revenue rather than assume profitability.

Illustrative revenue model: monthly active players × payer conversion × average Robux spent per payer × applicable creator share × applicable DevEx rate. Example: 10,000 players × 3% × 300 R$ × 70% = 63,000 earned R$; at illustrative $0.0038/R$ this is ~$239 before taxes/costs, subject to eligibility, actual rules and payout rate. These rates are assumptions for modeling, not verified current terms. At 100,000 with same assumptions ~$2,394. Do not promise income; use current Creator Hub official terms before financial decisions. Track actual eligible earned Robux, not gross spending. Reinvest only from measured results and affordable budget.

Cadence after launch: weekly bug fixes and small challenges; monthly cosmetic pack or track event only when stable; seasonal league after enough recurring players. Maintain a public changelog and rollback plan. Avoid feature bloat. Stop expansion if crashes, data loss, poor retention or exploit rates are unresolved.

## 15. Exact first execution batch for the next agent

1. Inspect current project and Git status without exposing secrets. Confirm Studio place and installed Blender/Roblox tools; back up current local source and unsaved Studio state. Write source inventory/hashes. Curate local baseline if safe. No remote push.
2. Run existing release gate; record results. Compare latest `VehicleController` with Studio script; merge only confirmed differences. Fix cockpit runtime issue and test all modes, then physically drive full race. Inspect race manager and server checkpoint touch wiring. Add pure tests for handling improvements and race state failures. Do not claim physical testing from synthetic checkpoint invocations.
3. Read asset audits and visually inspect existing COMET, VESPER and RR Apex/GT Coupe. Render consistent front/side/rear/three-quarter review. Measure bounds, triangle/material counts, wheel pivots. Pick the best starter; optimize a copy and import into test place. Keep current physics chassis while validating visual mount and camera; switch dynamics only after measurable improvement.
4. Polish one complete Woodland race route, verify terrain/road clearance, start grid, checkpoint direction and finish; run 2/4/8 player tests. Fix bugs and repeat. Add telemetry and a time trial if quiet-server experience requires it.
5. Implement store catalog, owned inventory and equip pipeline with mock purchases and earned cosmetics first. Build VESPER // GHOST CURRENT end-to-end first using Sections 9.3–9.5, including precision aero kit, two wraps, wheel, gear, presentation, earned/free counterpart and tested inventory/entitlement pipeline. Follow with APEX SPRINT // HELIOFORGE and COMET // BREAKWATER only after the first vertical slice passes its acceptance gates (owner approval only for material scope changes or restricted actions). Render review and verify in engine. Implement real platform entitlement integration only with approved product IDs. Add persistence tests and security checks.
6. Assemble compact coastal hub, link to garage/race/time trial, add tutorial, settings and social features. Reuse existing circuit and assets. Test streaming and mobile performance. Collect alpha feedback before building more circuits.
7. Deliver actual changed files, test logs, before/after screenshots and remaining blockers. Update the live ledger in §21 with exact next work. Keep working through independent tasks within the available execution session; never stop merely to repeat this roadmap. Never claim background work or final success without evidence.

## 16. Definition of done

A feature is done only when implemented, integrated, tested, usable on intended devices, documented and recoverable. A model is done only when its geometry, pivots, materials, performance, export and actual Studio presentation pass review. A store item is done only when actual geometry and every advertised component pass the premium art gates, preview matches delivered contents, ownership, purchase/equip, persistence, physics parity and failure paths are verified. A release is done only after owner-approved publication, version record and rollback plan. A business is successful only when real players return and voluntarily spend enough to cover costs; no engineering plan can guarantee that outcome.

### Official documentation to consult at implementation time

- Roblox Creator Hub: https://create.roblox.com/docs — MarketplaceService, passes/developer products, DataStores, analytics, security, mesh import, voice, performance and policy.
- Roblox DevEx: https://en.help.roblox.com/hc/en-us/categories/200217934-Developer-Exchange — verify latest eligibility and rates.
- Blender manual: https://docs.blender.org/manual/en/latest/ — match installed version for Python, modifiers, FBX/glTF export and baking.
- Rojo: https://rojo.space/docs/ — match installed version and preserve Studio-only assets.

## 17. Canonical world atlas and track construction specification

This chapter is normative for world layout. The existing Woodland circuit is the initial engineering proving ground; it is not permission to replace the public map blindly. Preserve existing world geometry until an inventoried test-copy migration proves the new connections. All coordinates below are design-space meters, not existing world coordinates. Use the project conversion in §5.1, verified with a calibration cube; transform a route once into Roblox X/Z (east = +X, north = -Z). Blender environment files use X east, Y north, Z up. Water datum is Z=0. Hub coordinates are local to an approved site; record the transform in the world manifest. Do not claim that these coordinates currently exist in Studio.

### 17.1 World identity and geographic plan

The fictional Turbo World Motorsport Festival occupies a coastal peninsula, a wooded ridge inland and eventually a network of distinctive districts. It is a place with its own visual story: ingenious amateur builders and professional racing teams transform ordinary terrain into spectacular competitions. No licensed characters, real franchise logos, copied vehicle silhouettes, or borrowed track geometry. Rumble is the name of the casual event format, not the public game title. The design contrast is **serious driving, playful situations**. Clean racing is one choice, not the whole game.

Launch hub footprint 1,200 × 900 m, with accessible drivable area approximately X=-600..600, N=-450..450. Water south; forested high ground north; commercial/industrial architecture east; sandy headland west. Use compact connected routes, not an empty square. Festival loop follows a deliberately curved figure around the plaza, with sightlines to a lighthouse and ridge. Later districts are expansions, not promised launch geometry.

```text
                             NORTH / wooded ridge
                 [WOODLAND race gateway / ridge overlook]
                        /                         \
             [Training park]                 [Crew yards / future]
                    |                             |
  WEST [Breakwater bend] --- [Festival plaza] --- [Workshop / store] EAST
                    |           [Race control]    |
            [Lighthouse]                          [Pit garages]
                    \                             /
                    [Waterfront promenade / photo deck]
                         SOUTH / sea and cliffs
```

| Anchor ID | X east (m) | N north (m) | Approx. ground (m) | Function / distinctive silhouette |
|---|---:|---:|---:|---|
| HUB_SPAWN | 0 | -65 | 12 | Paddock spawn, orientation toward plaza, three readable exits |
| PLAZA | 0 | 20 | 12 | 65 × 50 m social plaza; sculptural split-chevron canopy |
| GARAGE | 230 | -110 | 13 | 42 × 24 m pit row, open bays, personal garage entry |
| STORE | 250 | 75 | 14 | 28 × 20 m signature showroom, transparent display frontage |
| RACE_CONTROL | 65 | 120 | 16 | Race boards, queue terminals, results wall |
| TRAINING | -300 | 180 | 20 | 160 × 110 m test pad and slalom, recoverable boundaries |
| WOODLAND_GATE | -80 | 350 | 35 | Clearly marked forest gateway / transition to competitive track |
| CREW_YARD | 380 | 250 | 22 | Social meeting area; future crew features disabled until built |
| LIGHTHOUSE | -480 | -220 | 17 | Landmark, overlook, camera-friendly pullout |
| PHOTO_DECK | 10 | -340 | 7 | Waterfront parking, photo-mode trigger; guardrail |
| BREAKWATER | -390 | -15 | 14 | Low-speed scenic bend and event signage |
| EAST_BEND | 480 | -30 | 16 | Curved approach, future industrial district exit |

Road graph: SPAWN→PLAZA→RACE_CONTROL→WOODLAND_GATE; PLAZA→STORE→EAST_BEND→GARAGE→PHOTO_DECK→LIGHTHOUSE→BREAKWATER→TRAINING→PLAZA; STORE→CREW_YARD; GARAGE→SPAWN. Connect all nodes with spline-based roads and named lane intersections. Main road paved width 9 m (two 3.5 m lanes plus edge strips); service road 6.5 m; plaza access 5 m; designated race route 11–13 m; runoff 3–8 m according to bend speed. Target hub speed ~65–100 km/h via layout and optional assists, not invisible punitive walls. Minimum normal hub centerline bend radius 20 m, grade ≤8% except training ramp, crossfall 1.5–2%, no unintended vertical steps. Add sidewalk 1.8–2.5 m where players walk, protected by bollards. All roads connect at matching elevation and slope. Landscape outside map perimeter with terrain, safe barriers and recovery; avoid abrupt voids. Hub loop target 2.5–3.5 km after spline construction; measure actual length. Spawn points must be off traffic lanes, facing a clear exit with ≥8 m free ahead. Add safe parking and turnarounds near every destination. On-foot and vehicle interactions should never require resetting character.

### 17.2 Construction kit and environment precision

Use the existing §9.1 coastal kit and the following additional module contract. Work in 4 m grid increments for architecture; roads are spline modules, not building-grid snapped. UV texel density target 256 px/m on hero facades, 128 px/m general props; use tiled trim sheets and reusable material atlases; limit unique textures. Mesh colliders separate and simple. Model full silhouettes, not facade-only boxes unless distant. Use shared material families: warm off-white plaster (#E7DFCD), dark petrol-painted steel (#19313C), warm concrete (#A89C8B), asphalt (#333C40), teal race markers (#268D91), coral-orange warning (#EF7548). Material colors are sRGB design values, not guarantees of engine appearance; adjust lighting in engine. No gratuitous neon, random signs, repeated identical buildings or default-gray baseplate.

| Module | Exact starting envelope / assembly | Distinctive feature / budget |
|---|---|---|
| Pit bay | 7 × 10 × 4.8 m, 0.25 m columns, 5.5 × 3.5 m opening | Slanted canopy, numbered bay, tool wall; 2k–4k tris without props |
| Showroom | 28 × 20 × 7 m, 4 m bays, 1 m plinths | Sawtooth roof, glazed entrance, gallery wall, dedicated display lights; modular 12k–20k tris total hero building |
| Race control | 18 × 12 × 9 m, two floors | Cantilevered observation box and chevron gantry; 6k–10k tris |
| Plaza canopy | 14 × 9 × 5 m, paired supports outside walk path | Tensioned split-chevron fabric, solid collision only on supports; 1.5k–3k tris |
| Lighthouse | 6 m base diameter, 18 m height, tapered 4 m tower | White/teal stripe, lantern gallery; 2k–4k tris |
| Grandstand | 12 × 8 × 6 m repeatable section, stepped seating | 0.9 m row spacing, roof modules, simple solid collision; 3k–6k tris |
| Guardrail | 4 m segment, 0.75 m high, posts every 2 m | Rounded beam, continuous collision proxy; 120–300 tris |
| Curb | 2 m segment, 0.65 m wide, raised 0.035–0.07 m | Alternate teal/ivory; no tall tire-catching steps |
| Palm / coastal tree | 6–9 m height, 3–5 m crown | 500–1,200 tris near, reduced silhouette far; no per-leaf physics |
| Forest pine | 9–16 m height, 4–7 m crown | 3–4 asymmetric branch tiers, 400–1,200 tris near |
| Cliffs | 8/16/24 m length, varied strata | Repeatable rock silhouette with three variations; collision simplified |
| Event gate | 12 m road span, 5.5 m clearance, supports outside runoff | Twin chevrons, light states and text/symbol; no hanging collider in travel path |

Export each module and audit scale, normals, UVs, triangles, material slots, colliders. Build in Studio using stable IDs and reusable prefabs; do not import one enormous mesh for the whole island. Terrain road underlay must sit below road by measured margin; retain prior high-origin raycast audit. Road collision stays independent of LOD. Place foliage by deterministic seeds and exclusion masks for roads, runoff and sightlines. Leave at least 2 m clear verge on hub roads, 3–8 m on race roads. Use terrain grass only outside pavement. Ensure terrain doesn't visually or physically penetrate the road. Validate both directions, full physical laps and low clearance vehicles. Build separate low-detail skyline for distant districts rather than pretending they are playable.

### 17.3 Tracks and future map expansion

Launch: Woodland circuit (existing, audit exact geometry; target lap 90–150 s depending on car), compact festival loop, training pad, and Rumble Cup variant of a proven route. Do not set fake track length/turn count. The UI derives actual route metadata and version from measured spline/checkpoint manifest. Provide time-trial variant, no opponent needed. For subsequent Apex Bay use existing `BuildApexBayCircuit` and `TrackDefinitions`; inspect before changing. Proposed route: coastal main straight → sea-wall sweep → harbor chicane → uphill overlook → ridge switchback → broad downhill esses → pit straight. Target 2.8–3.5 km, 12–18 meaningful turns, elevation change 20–45 m, minimum radius 12 m on deliberate hairpin, 35–100 m for flowing bends. Start straight ≥180 m, 8 grid slots with ~8 m longitudinal × 3.5 m lateral clearance; launch build must confirm actual stud scale. Avoid blind unavoidable obstacles. Checkpoints perpendicular to lane, extend across legal route and runoff; race direction and alternate-route legality explicit. Use track-specific marshal sectors and recovery anchors.

Future map regions (not launch blockers): Neon Metropolis (night street grid, illuminated signage not visual noise), Jade Forest (technical bends), Karu Desert (rally cross), Grand Plains (high-speed sprint), Volcano Island (closed-course terrain), Aeria (highland), Tideport (industrial dock), Solstice (winter festival). Existing region names and circuit definitions are inventory inputs. Connect each new district through clear map gateways; implement only when player retention and device budgets permit. World map is generated from actual navigable centerlines, region boundaries, portals and current position; unfinished zones are visibly locked, not clickable fake travel.

## 18. Signature multiplayer gameplay — the Rumble identity

The defining feature is **Rumble Cup**, a real skill-based race whose track offers spectacular, telegraphed opportunities. It must be fun to watch, tell stories about, and play with friends. Preserve normal race modes for competitive players. No borrowed franchise characters, copycat powerups or pay-to-win. No intentionally unavoidable punishment or player-targeted griefing. Make the first event excellent before adding others.

### 18.1 Modes and matchmaking

| Mode | Launch status / players | Rules and reward |
|---|---|---|
| Festival free roam | Required, target 16–24 players per hub subject to profiling | Cruise, meet, photograph, tune and queue; no forced combat; safe social zones |
| Rumble Cup | Required, 2–8 racers; optional solo practice | 2–3 laps, server-controlled route opportunities, credits/XP for legitimate result |
| Circuit Sprint | Required, 2–8 racers | Clean racing, no disruptive modifiers; separate results |
| Time Attack | Required, solo or shared practice with ghost/noncontact | Track/version/class leaderboard; explicit practice rewards |
| Ranked League | Post-alpha gate, target 4–8 racers | Fixed class performance, no Rumble modifiers, verified results, season progression |
| Crew Relay / convoy challenges | Later | Cooperative clean handoff or route targets; no fabricated teammates |

Start with one visible race queue offering the two supported competitive formats; do not fragment low population into many servers. Lobby shows actual participants, course, countdown and cancel. For solo players offer time attack without waiting. No fake human rivals; any AI/ghost explicitly identified. Server session membership states: FreeRoam, Queued, Grid, Countdown, Racing, Results, Returning. Use explicit transition ownership, round ID, server timestamps and atomic slot lease. A player cannot be in two queues or simultaneously drive in free roam and race. Race return restores safe garage spawn and equipped cosmetics. Reserve separate place/server only when tested, and handle teleport failure with requeue/return. Maintain party intent without exposing private contact information.

### 18.2 First Rumble mechanic — Tidal Gate

Reuse existing occupancy-safe Rumble bridge work. At a coastal split, normal route stays permanently open. The alternate short route uses a permanent road deck and a visible entrance gate that opens for a limited window. Normal path ~150 m, alternate ~115 m, tune actual gap to ~1–2 s for a clean run; alternate has tighter bend so skill matters. Gate upstream warning at least 70 m at typical approach speed, with additional 35 m sign; hazard cue text + chevron + short chime (not color-only). Phase server state IDLE→WARNING (4 s)→OPEN (8 s)→DRAIN (until lane clear)→COOLDOWN (minimum 15 s). Trigger only on configured lap/sector and seeded per-round schedule communicated before race; never make a purchase affect timing. At DRAIN, close admission only when entrance clear, never lower collision into a vehicle; allow admitted cars to finish; preserve permanent deck and fallback road. If occupancy sensor fails, default open/safe or disable event. Map shows route status, server-sourced timestamp; client presentation cannot control gate or rewards. Both branches have route-aware checkpoint graph that merges back into same next checkpoint and cannot be farmed. Recovery preserves legal checkpoint progression, does not grant shortcut.

Other candidates after first event verified: Wind Tunnel (predictable grip/speed-zone choice with warning, no client randomness), Rolling Cargo (moving scenery outside main racing line; optional timed lane), Festival Switchback (alternate static routes selected between rounds), Drift Duel (score based on measured slip and clean path), Crew Relay (cooperative timed sectors). Each must provide one clear skill choice, readable before decision point, escape route, server authority, mobile-friendly cue and separate regression. Do not build weapons or random paid item crates. Chaos comes from shared spectacle and strategy, not cheap tricks.

### 18.3 Netcode and event validation

Implement server-owned event state, replication of phase/round/start time, late-join snapshot, monotonic version, cancellation/reset and disconnect cleanup. Use supported Roblox timing source consistently; do not compare unrelated client/server clocks. Client FX never affect physics authority. Test eight clients taking both branches, occupied gate at cooldown/reset, network lag, rejoin, simultaneous entrants, malicious requests, server shutdown and low FPS. Record actual race finishes. Add replayable deterministic rule tests and Studio integration tests. No success label from synthetic checkpoint progression alone. Race finish awards only once; track stats keyed by layout version and mode.

### 18.4 Voice chat and social presence (mandatory launch feature where eligible)

Use Roblox-native voice, not an external voice server. Current official documentation: https://create.roblox.com/docs/chat/voice-chat and https://create.roblox.com/docs/tutorials/use-case-tutorials/audio/add-voice-chat. Verify live platform eligibility, user/account and experience settings on implementation day. Enable Voice Chat in Studio Experience Settings → Communication when authorized, and validate in a suitable private published test experience with eligible opt-in users; owner approval required for publication. Roblox eligibility, privacy and moderation always override game preference. Target server capacities well below documented maximum voice capacity; do not claim voice works merely because a module exists.

Launch use cases: proximity conversation in plaza, garage forecourt and photo deck; in vehicles voice originates from player/vehicle location via platform-supported routing; voice in race is optional. Recommended initial race policy: native proximity voice if reliable, with user-controlled mute and volume. If custom audio routing is implemented, use only documented Roblox Audio API and voice access rules; test that no audio leaks between restricted audiences. Optional crew/race radio is post-launch until permission and isolation proven, not a promise of global voice. Never route around platform access controls, record or transcribe players, or treat an eligibility failure as a reason to block play. Do not force microphone permissions or bind a custom microphone toggle that bypasses native mute. Show actual voice availability, local mute state and speaker indicator only from supported APIs; otherwise omit indicator. Preserve native Roblox mute/block/report paths; add accessible player-list shortcuts without falsely promising custom report delivery. Provide filtered text chat and predefined quick-chat phrases for every player, including Good race, Ready, Need help, Nice drift and Meet at garage. No free-form unfiltered names or plates. Test eligible/unavailable users, disabled mic, muting/blocking, proximity attenuation, seat transitions, device disconnection, respawn, teleport, privacy restrictions and menu navigation. Voice unavailable must not block queue or rewards. No voice audio in analytics/logs.

## 19. Definitive interface and in-game presentation bible

This chapter extends §10 and is the authoritative screen contract. Use original Turbo World visual language. Premium automotive showcase combined with vibrant coastal event graphics, not a generic military shooter store or a copy of another racing game's menus. Design at 1920×1080 reference, scale through responsive constraints; 1280×720 baseline, 360×640 portrait menu, 640×360 landscape race, 4:3 and ultrawide. Use actual safe insets. Reference pixels below are layout intent at 1920×1080, not hardcoded Roblox offsets. Text contrast target 4.5:1 normal, 3:1 large. Typography use supported readable condensed display font for titles and neutral sans for UI; verify actual available fonts, no external copyrighted font redistribution. Main surfaces #14232E, raised #20333D, text #F4E8D2, action #2A9798, caution #EF7548, muted #A9B7B8. Large title 48–64, section 26–32, body 18–22, metadata 15–18 reference px, adjust to screen. Focus indicator 3 px high-contrast outline with shape and label, not color alone. Limit transitions to 150–300 ms, allow reduced motion. No decorative card clutter or tiny text.

| Screen | Desktop composition and behavior | Compact/mobile/gamepad adaptation |
|---|---|---|
| Loading | Full-bleed real game art, wordmark top left, progress stage bottom left and retry; actual ready state, no fake progress | Safe-area title, single continue/retry; skip cinematic after ready |
| Festival home | Live showroom/car on right 60%; left 32% menu Drive, Race, Garage, Store, Map, Career; top profile/credits; bottom contextual controls | Portrait stacked car preview then action list; selected button visibly focused |
| Free roam | Minimal speed/gear bottom center, minimap upper left, destination indicator top center, voice/players upper right | Touch driving bottom corners; dock shrinks when controller active |
| World map | Full map with current position, actual road graph, race gateways, legend and selected destination details on right | Pan/zoom gestures or stick/triggers; list alternative, waypoint confirm |
| Race queue | Route preview left, mode/rules/actual participants right, bottom ready/cancel | Vertical participants list; default focus on ready when safe |
| Garage | 3D car center/right, left tab rail, bottom component carousel; performance and ownership panel; compare before equip | Full-screen preview, collapsible inspector; shoulder buttons cycle tabs |
| Store | Featured edition hero 60%, product gallery 40%, clear price/currency and contents; compare, rotate, preview, explicit purchase | Stacked detail and sticky action in safe area; separate preview/equip/purchase focus |
| Product detail | 3/4 car hero, views front/side/rear/interior, itemized contents, owned/locked state, direct price, fair-performance note | One item at a time; no truncated purchase terms; cancel native prompt safely |
| Race HUD | Position/lap top left; real elapsed/best top center; standings top right; minimap bottom left (or upper left if touch); speed/gear lower center/right; event cue centered above road | Condensed data, no overlap with steering/brake; essential cues visible at 640×360 |
| Results | Actual finishing rank, total/best time, reward/saving state; leaderboard; prominent rematch/garage | Stack rank, earned items, actions; safe default focus rematch/garage, never purchase |
| Career | Driver level, earned progression, challenges, track records and explicit unlock requirements | Scrolling list with focused row and details |
| Settings | Tabs Controls, Audio/Voice, Camera, Graphics, Accessibility, Privacy/help; reset defaults and confirm remap | Full controller access; no mouse-required sliders or tiny hit areas |
| Pause / social | Resume, settings, players/mute/report, leave race confirmation; game state continues honestly in multiplayer | B/Circle back; native Roblox menu remains available |

```text
RACE HUD (1920x1080 composition intent)
┌ P 02/08 · LAP 2/3 ──── LAP 01:23.456 ──── LIVE STANDINGS ┐
│                         BEST 01:21.0        1 ...        │
│                                                         │
│                unobstructed road / horizon              │
│           [TIDAL GATE OPEN  05s] directional cue        │
│                                                         │
│ [actual minimap]        car / chase view                │
│       recovery hint                 142 km/h  GEAR 4    │
└──────────────────── context controls / voice status ───┘
```

Store purchase flow: preview → itemized detail → explicit buy → native Roblox confirmation → server entitlement pending/confirmed → reveal or recover. Default controller selection on entry must not be a buy button. No custom confirmation impersonating Roblox, no misleading discounts, no loss of purchased items. Full screen must work before monetization enabled. Show actual platform price/ownership as supported; hide unavailable SKUs. Use no invented countdown, fake stock or artificial social pressure. For every screenshot use actual running game, label concept mockups separately.

In-game appearance: warm late-afternoon sun over sea, clear blue-green shadows, soft haze at horizon only, readable road markings, asphalt subtly rough and layered, car paint metallic/clearcoat where supported. Hero car visually ~25–35% screen width chase view, horizon near upper third, camera not obscuring apex. At night use practical light sources, reflective marker visibility and safe road readability. No overexposure, excessive motion blur, lens dirt or full-screen effects that hide obstacles. Use speed streaks only on edges and subtle camera response, disabled under reduced motion. Audio layers: engine/load/gear, tire slip, road surface, wind, environment, event chime, UI feedback; never drown voice. Volume sliders master/music/engine/effects/voice where platform permits. Use original or properly licensed audio. Define low graphics fallback for shadow, foliage, particles and reflection quality; track cues remain identical. Capture mandatory screenshots: loading, home, garage, premium store, free roam plaza, cockpit, chase entering bend, Rumble event warning/open, full grid, results, controller focus, portrait menu, landscape touch HUD, and low graphics. Compare against these composition rules, not just an attractive Blender still.

## 20. Controller support — mandatory from launch

Target Xbox-style and PlayStation DualShock/DualSense-style gamepads on supported Roblox clients; PC Bluetooth/USB physical test first, including the owner's PS4 controller if available. Console and mobile-connected gamepad tests are separate; do not claim unsupported platform compatibility. Official docs: https://create.roblox.com/docs/input/gamepad and https://create.roblox.com/docs/input . Preserve existing `DrivingInput` and `VehicleController` unless replacement demonstrates parity. Choose current Roblox Input Action System or existing ContextActionService after version/compatibility audit; do not run competing handlers for same action. Abstract logical actions and bind by context. Respect Roblox reserved/system buttons and native menu/chat. Controller must work from loading through store, racing and return without mouse.

### 20.1 Default control mapping

| Logical action | Keyboard/mouse | Xbox | PlayStation | Touch |
|---|---|---|---|---|
| Throttle | W / Up | RT analog | R2 analog | Right gas hold |
| Brake / reverse when stopped | S / Down | LT analog | L2 analog | Right brake hold |
| Steering | A/D, arrows | Left stick X | Left stick X | Left steering pair or optional analog pad |
| Handbrake / drift | Space | A | Cross | Drift hold |
| Camera cycle | C | Y | Triangle | Camera tap |
| Context event / interact | E | X | Square | Context action |
| Look back | Q | LB | L1 | Look-back tap/hold |
| Recovery request | R hold | RB hold 0.8 s | R1 hold 0.8 s | Recovery hold |
| Race exit/return | M, confirmed | B, confirmed | Circle, confirmed | Leave / confirm |
| Pause/settings | Escape/native menu or in-game action | Menu if permitted / dedicated selectable UI | Options if permitted / dedicated selectable UI | Pause button |
| Quick chat | T | D-pad down | D-pad down | Quick-chat button |
| Map | Tab or bound key (avoid native conflict) | D-pad up | D-pad up | Map icon |
| Menu navigation | Arrows/mouse | D-pad/left stick | D-pad/left stick | Tap/scroll |
| Menu accept/back | Enter/Escape | A/B | Cross/Circle | Tap/back |
| Tab change | Q/E in menu | LB/RB | L1/R1 | Tap tab |
| Showroom orbit/zoom | Mouse drag/wheel | Right stick / triggers | Right stick / triggers | Drag/pinch |

Context priority: native modal/system → purchase prompt → text/chat → in-game modal → menu/garage/map → driving. A/Cross is drift only while driving; in menu it confirms selected UI. B/Circle must not simultaneously leave race and back out of a dialog. Recovery validated server-side (cooldown, safe location, no shortcut). Use menu focus with explicit NextSelection directions where necessary; restore selection to opening control on close. Ensure hidden/disabled objects are not focusable. Scroll focused items into view; support sliders with D-pad increments, list pagination, native purchase prompt dismissal. Controller look back/camera orbit must not change steering. Avoid binding thumbstick click as mandatory accessibility action. Voice via native controls or supported optional binding only; never override platform mute. Device glyphs reflect recognized hardware; fallback to generic controller names instead of wrong PlayStation labels.

### 20.2 Analog handling and settings

Normalize trigger input [0,1], use independent throttle and brake values internally (both held: brake priority by default; test); steering [-1,1]. Deadzone initial .15, configurable .05–.30; rescale outside deadzone to full range. Sensitivity expo initial 1.4, adjustable 1.0–2.2; invert option if desired, no accidental sign changes. Apply frame-rate-independent smoothing separately from physics; target digital steering ramp ~0.12–0.20 s and analog response ~0.06–0.10 s; tune with playtest, avoid lag. Clamp non-finite values. Preserve speed-sensitive steering, reverse sign and low-speed drift scaling; test actual turning. Clear all held inputs on focus loss, menu/modal open, seat loss, respawn, disconnect and input context change. On reconnect require fresh press, no phantom throttle. Mixed device input ownership must not cause stuck pedals; touch release outside button and multiple fingers supported. Use preferred input or supported equivalent to adapt prompts and hide mobile dock only when appropriate; retain a fallback to touch if controller disconnects. No device switching resets race. Per-player settings versioned; control remap conflicts warned, reset defaults, retain essential actions and native escape. Add optional haptics with support detection and strength slider/off; low-intensity engine feedback only if wanted, brief collision/shift pulses; no continuous strong vibration. Haptics disabled in menu, on disconnect or reduced-motion preference when applicable.

### 20.3 Controller acceptance matrix

- Studio controller emulator covers logical bindings and focus order; **physical hardware** is required to certify support. Test Windows USB/Bluetooth DualShock 4 and Xbox-style pad if available, then supported mobile/controller and console as separate device gates. Record hardware, OS, Roblox client and version. If hardware unavailable mark BLOCKED/UNVERIFIED, not PASS.
- Test 0%, 25%, 50%, 100% trigger positions, full stick range/deadzone, gradual corner, braking-to-reverse, left/right drifting, reverse steering, camera modes, recovery, quick chat, map, pause, exit confirmation, disconnect under throttle, reconnect, seat replacement, focus loss and switching between keyboard/touch/gamepad.
- Traverse every screen with no mouse; navigate all tabs, select car and cosmetics, rotate/zoom preview, adjust settings, cancel purchase prompt and confirm return. Verify focus visible and never lost when inventory changes or modal appears. Use mock/test purchase environment or owner-approved controlled real transaction only.
- Compare 30/60/120 FPS where achievable; no stuck keys, incorrect glyphs, double event fire, phantom selection, unwanted jump/exit, inaccessible buttons or camera errors. Target controller latency and comfort judged by actual laps; report subjective observations separately. Add deterministic regression coverage for deadzone, curves, triggers, release, input context, remap and disconnect. Update unified test gate.

## 21. Mandatory continuity protocol — one living source of truth

**This file is the sole authoritative design and production specification. Every agent reads it first, including this chapter and the live ledger at the end, then inspects actual project state.** Previous manuals, historical TODOs and notes are superseded as instructions; retain them only as evidence if useful. The owner may archive or remove obsolete design documents, but agents must never delete source, test fixtures, asset originals, local agent configuration, backups, git metadata, generated manifests or historical verification evidence solely because this manual replaces the design brief. `AGENTS.md` may become a short pointer to this file plus environment/security instructions; do not retain competing product requirements. The file alone is sufficient to understand target scope; the actual project is still required to know current implementation. If supplied a stale downloaded copy, prefer the newer canonical local copy with verifiable revision and ledger; never overwrite newer progress silently.

Canonical filename: `TURBO_WORLD_MASTER_SPEC.md` at the project root. The owner gives this same file to every new agent. **Edit this file in place after every substantial work batch**, and return the updated file or tell the owner precisely where it was saved. A handoff without updating the ledger is incomplete. Keep normative design separate from the factual ledger. Other files such as test logs, hash manifests and screenshots are supporting evidence, not competing requirements. Do not create another master roadmap. If requirements change on explicit owner instruction, increment spec revision and log the change here; implementation observations alone do not silently alter the creative brief. Later chapters 17–21 clarify and take priority over earlier condensed descriptions; the detailed premium recipes in §9.3–9.5 override older generic cosmetic suggestions. Preserve all other compatible requirements.

### Every new agent: mandatory start/resume algorithm

1. Read entire master file and ledger. Verify canonical path, revision, project root, available tools, Git branch/status and last commit (if any), active Studio place/test copy and unsaved edits. Inspect real code, assets and source hashes; do not assume last agent's claims are still valid.
2. Check last recorded batch, changed files, current blockers and next task. Re-run targeted failing/changed tests and `py tools/check.py` when appropriate. Reconcile disagreement between ledger and actual evidence; mark discrepancy, preserve backups and fix, rather than restarting the project. Never blanket reinstall or regenerate everything just to match an old plan.
3. Select the earliest incomplete gate whose prerequisites are met, or highest-priority defect affecting that gate. Prefer end-to-end implementation over superficial placeholders. If a required device/tool is unavailable, document the blocker and work on another independent task. Do not ask questions whose answers already exist in this file or project.
4. Implement a coherent batch, preserve working systems and internal namespaces, test with actual tools, inspect visual results. Verify new Blender assets against numerical constraints and in-game screenshots; iterate only the failed criteria, not entire design. Update local test gate as needed, regenerate source payloads only after reviewing differences, use test copy before changing active Studio.
5. Before ending the session, append a compact factual entry to this ledger, update gate and task status, record reproducible commands, evidence paths, affected files, backup/rollback, unverified behavior, and exact next action. Do not mark a task PASS if only written or compiled. Do not promise continued background work. Keep owner approval gates for destructive actions, external spending, live purchases, publishing and material design changes. Continue independently during the available session instead of stopping after trivial milestones.

Status vocabulary: NOT_STARTED, IN_PROGRESS, IMPLEMENTED_LOCAL, VERIFIED_STATIC, VERIFIED_STUDIO, VERIFIED_HARDWARE, BLOCKED, FAILED, DONE. These are evidence levels, not interchangeable. DONE means all relevant acceptance criteria met, not merely source written. For design-only specifications use NOT_STARTED unless actual evidence shows otherwise. If Studio cannot be accessed, keep engine claims unverified. A green regression suite is necessary but not sufficient. For verification entries include date, tool/client version when known and test environment. Never enter credentials or personal chat/audio data into this file. Keep append-only work history; update compact current status table. If ledger grows, summarize older entries accurately in this same file with evidence paths, retaining milestone decisions and unresolved failures.

### Live production ledger — initial handoff baseline

**Spec revision:** 1.0 definitive, 2026-11-29. **Implementation state last directly inspected:** previous Desktop Commander sessions; reverify now. **Public brand:** Turbo World. **Internal legacy namespace:** RumbleRides, preserve compatibility. **No new implementation was made by this specification revision.** Prior reports may be absent after archival; the facts below are sufficient to resume and must be rechecked in project files.

| Task ID | Status | Evidence and next action |
|---|---|---|
| G0-A source inventory | IN_PROGRESS | Directory and selected modules inspected; git had staged/untracked files and no commits. Make curated backup and verify baseline; do not reset or commit secrets. |
| G0-B local gate | VERIFIED_STATIC | `tools/check.py` created; last observed 73 Luau compiled, 16/16 race regressions, driving/input/display/career and paint checks, 2 packaging tests passed. Re-run. |
| G0-C Studio reconciliation | BLOCKED | Previous source drift and unknown persistence; inspect current Studio and merge targeted changes into test copy. |
| G1-A vehicle controller | VERIFIED_STATIC | Cockpit scope fix, exponential speed smoothing, braking rate, speed-sensitive/reverse steering and low-speed drift scaling; backup `.tools/backups/2026-11-28-driving`; 46 runtime payloads regenerated. Need physical laps, cockpit and actual hardware. |
| G1-B existing circuit | VERIFIED_STUDIO (historical, partial) | October 15 prior report: Woodland sampled 3,807 clearance probes, single-player menu/seat/HUD and short acceleration; no complete physical laps or confirmed save. Reverify geometry and race. |
| G1-C original car assets | IN_PROGRESS | Existing COMET/IRONCLAD/VESPER/NOMAD/APEX SPRINT, GT Coupe, RR Apex, driver models and audits in `build/assets`. Inspect actual renders and import/mount best starter. |
| G1-D cross-platform controls | IN_PROGRESS | Existing keyboard/touch/gamepad code and pure driving-input tests; hardware and full focus navigation not verified. Implement §20, validate physical controller. |
| G2 multiplayer race | IN_PROGRESS | Ordered checkpoint and race return code; prior synthetic finish, no physical multi-client proof. Test 2/4/8 clients and persistent rewards. |
| G2 Rumble Cup | IN_PROGRESS | Existing shortcut safety prototype/event modules; active runtime and complete branch race unverified. Implement §18 Tidal Gate. |
| G3 hub/map | NOT_STARTED (new canonical design) | Region/track definitions exist; §17 is design target, no proof of completed festival. Assemble after G1/G2 route works. |
| G3 social/voice | IN_PROGRESS | VoiceChatManager exists; availability, settings, native routing and actual eligible users unverified. Implement §18.4. |
| G4 store | NOT_STARTED (premium production) | Paint and career foundations exist, no verified complete paid store; implement free/earned equip, Ghost Current and Helioforge, Breakwater, native entitlement tests. |
| G4 UI | IN_PROGRESS | Existing menu/HUD/garage paths; §19 final layout and complete store/controller navigation not verified. |
| G5 alpha/beta | NOT_STARTED | Requires actual playtests, approvals and publication. |
| G6 league/live ops | NOT_STARTED | Follow retention and fair-play gates. |

**Next executable batch:** 1) verify local tree and current Studio, make recoverable snapshots; 2) run unified tests and inspect current controller script; 3) reconcile controller with Studio test copy and test actual input/cockpit; 4) if engine unavailable, implement and test pure dynamics/input/focus improvements and asset audit independently; 5) resume G1 then G2 without remaking already working components. Prioritize actual game progress, not writing more planning files.

**Append future entries using this template:**

```text
BATCH ID / DATE / AGENT:
Gate and task IDs:
Starting evidence and observed discrepancy:
Implemented changes (exact paths and behavior):
Verification commands + observed output + device/Studio version:
Visual evidence paths / measured performance:
Status per affected task:
Backup / rollback path and saved place version (if any):
Blockers and unverified criteria:
Exact next executable action:
Owner-approved spec changes (if any):
```

### Final release decision checklist

Do not mark Turbo World ready until real players can enter, drive, recover, participate in Rumble and clean races, finish, receive durable rewards, use garage and premium store, rematch or return, and communicate via eligible native voice or accessible alternatives. All critical flows must be operable with keyboard, touch and controller; certify only tested devices. At least one attractive fully modeled launch car per planned role, coherent map and screen visuals, secure native purchase handling, equal competitive performance, working multiplayer, clear player safety controls, stable device performance and documented rollback are mandatory. A published private test is not public launch. The owner authorizes public release and real spending. Success is a commercial aspiration, not a guarantee.


**End of master specification — keep the ledger current.**

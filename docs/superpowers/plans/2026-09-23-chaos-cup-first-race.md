# Chaos Cup First Race Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce one testable Chaos Cup race on the existing prototype with a fair, announced bridge event, clear HUD feedback, and verified desktop, touch, and two-client behavior.

**Architecture:** Keep `RaceManager` authoritative for round state and use a focused `RumbleMomentService` for the bridge event. A pure `RumbleMomentRules` module defines legal event transitions so the timing can be tested without Studio. The existing track and installer remain available until the new slice passes visual and driving review.

**Tech Stack:** Roblox Studio, Luau, existing Python/Luau regression harness, Blender exports for later visual polish. No new runtime package dependency.

**Spec:** `docs/superpowers/specs/2026-09-23-rumble-rides-chaos-cup-design.md`

**Progress, 23 September:** Local policy, lifecycle integration, HUD cue, and isolated
bridge geometry are implemented. Fresh checks: 25 source compilations, 13 race
regressions, policy/lifecycle checks, and 2 packaging tests pass. Studio Edit
confirmed 507 safe-route samples and real overlap-query closure behavior.
Runtime installation, driving, world warning synchronization, multiplayer,
and hardware testing remain open; detailed evidence is in README and TASKS.

**Safety refinement:** The shortcut deck stays solid in every phase. Only the
entrance barrier changes collision, and it waits for the deck plus entrance
margin to be empty before closing. Pending closure callbacks are invalidated
on every phase transition. This supersedes disabling the shortcut surface.

## Global Constraints

- Preserve the existing Studio place and local asset files; take backups before replacing any Studio source or world object.
- Original or licensed public art and characters only. Existing Wacky Races-like models remain internal prototypes.
- A Rumble Moment is warned by world, HUD, and sound before collision changes; the safe outside route remains open.
- Do not call local compilation or a one-player smoke test a multiplayer, mobile, or published-server verification.
- Driving feel and final-quality art require owner approval after playable and visual review.
- Jev may classify playtest observations and check claims; Codex verifies primary evidence and owns code and conclusions.

## File map

- `src/shared/RumbleMomentRules.luau`: pure transition policy and public event payload shape.
- `src/server/RumbleMomentService.luau`: owns bridge event state and server collision geometry.
- `src/server/RaceManager.luau`: exposes round transitions to the event service through the existing state listener.
- `src/server/init.server.luau`: ensures `RumbleMomentChanged` remote and initializes the event service.
- `src/client/RaceHUD.client.luau`: warning, active-state, and reset presentation.
- `src/setup/BuildRumbleMomentPrototype.luau`: isolated bridge and safe outside route for Studio geometry review.
- `src/setup/BuildTrack1BedrockBlitz.luau`: add the reviewed bridge route to the first playable layout; change the active track only after Studio review.
- `tools/build_installer.py` and `tools/prepare_studio_sync.py`: include new runtime modules in generated installers and synchronization.
- `tools/test.py`, `tests/RumbleMomentRegression.luau`: deterministic rules and lifecycle checks.
- `README.md`, `TASKS.md`: exact validation results and remaining gaps.

---

### Task 1: Establish a clean baseline and preserve Studio state

**Files:** Read `README.md`, `TASKS.md`, `src/**`, `tests/**`; create a dated backup under `build/` only if Studio source or world objects will be edited.

**Interfaces:** Consumes the existing Studio place and regression harness. Produces a recorded source list, build result, and explicit unverified list for later tasks.

- [ ] Run `python tools/test.py` and `python -m unittest tests/test_packaging.py`; record exact counts and failures in `TASKS.md`.
- [ ] Run `python tools/build_installer.py` and inspect its output before using it in Studio.
- [ ] Confirm the Studio place ID and read back relevant existing scripts through Studio MCP. Back up each source/world object that will be replaced; do not overwrite an uninspected object.
- [ ] Capture current desktop and phone screenshots with reproducible filenames. Record that screenshots and single-player Play do not establish full three-lap or multiplayer behavior.
- [ ] If this directory remains outside Git, preserve the baseline as a dated source snapshot. Do not claim a commit exists.

### Task 2: Implement a testable Rumble Moment policy

**Files:** Create `src/shared/RumbleMomentRules.luau`, `tests/RumbleMomentRegression.luau`; modify `tools/test.py` to load/run the new module and test.

**Interfaces:** `Rules.next(phase: string, event: string): string?` returns the next phase or `nil` for an illegal transition. Legal phases are `idle`, `warning`, `active`, `cooldown`; legal events are `warn`, `activate`, `cool`, `reset`. `Rules.payload(roundId: number, phase: string, endsAt: number): table` returns `{RoundId, Phase, EndsAt}`.

- [ ] Write failing tests for `idle→warning→active→cooldown→idle`, illegal activation from idle, and reset from every phase. Example: `assert(Rules.next('idle', 'activate') == nil); assert(Rules.next('idle', 'warn') == 'warning')`.
- [ ] Run `python tools/test.py`; verify the new regression fails before implementing the module.
- [ ] Implement the transition table and payload constructor with type checks for `roundId >= 0` and finite `endsAt`. The policy must not use Workspace or time globals.
- [ ] Run `python tools/test.py`; require old and new checks to pass and all Luau sources to compile.
- [ ] Review the diff against the documented event states; record the tested contract in `TASKS.md`.

### Task 3: Add the server event without changing the track yet

**Files:** Create `src/server/RumbleMomentService.luau`; modify `src/server/init.server.luau`, `src/server/RaceManager.luau`, packaging scripts, and lifecycle tests.

**Interfaces:** `Service.Init(world: Instance, remote: RemoteEvent, rules: table)` binds existing `RumbleBridge` parts when present. `Service.OnRaceState(state: string, roundId: number)` starts or cancels an event; `Service.Reset()` restores the safe pre-race bridge state. The remote sends only the `Rules.payload` shape. The outside road never changes collision.

- [ ] Extend the deterministic harness with a fake bridge and remote; assert warning precedes collision change, reset restores default collision, and a cancelled round cannot activate a stale timer.
- [ ] Run `python tools/test.py` to confirm these checks fail before the service exists.
- [ ] Add `RumbleMomentChanged` creation and service loading in `init.server.luau`. Feed lifecycle changes from the existing `RaceManager.Init` state listener. Pass a monotonically increasing round identifier so old callbacks cannot alter a new race.
- [ ] Implement warning, activation, cooldown, and reset using one server-owned sequence. Keep the bridge module optional: if `RumbleBridge` is absent, the race behaves exactly as before and emits no event.
- [ ] Update installer/sync lists for both normal and Studio-installed hierarchy, run `python tools/test.py`, `python -m unittest tests/test_packaging.py`, and `python tools/build_installer.py`.

### Task 4: Build one readable bridge choice and warning HUD

**Files:** Modify `src/setup/BuildTrack1BedrockBlitz.luau` and `src/client/RaceHUD.client.luau`; create or modify the minimum asset files required for a visually readable prototype. Preserve Glacier Gauntlet.

**Interfaces:** Builder creates `RumbleBridge` with a permanent `ShortcutSurface`, an occupancy-aware `EntryGate`, visible warning props, and a permanently drivable safe route. The isolated prototype remains outside the active world until integration is verified. HUD consumes `{RoundId, Phase, EndsAt}` and ignores older round IDs.

- [ ] Create the bridge first in an isolated test place or backed-up copy. Measure safe-route width against the current car and verify a driver can traverse it with the shortcut unavailable.
- [ ] Add a local HUD preview for warning, active, and reset. Check that text and icon remain legible in the existing phone portrait/landscape and desktop layouts, outside touch control zones.
- [ ] Wire the remote to show a short warning and a route-status cue. Use shape/text as well as color and respect reduced-flash settings. Never cover the road center or steering controls.
- [ ] In Studio, verify warning visuals and collision agree for both racers under a two-client Play session. If the bridge feels arbitrary, adjust warning duration or geometry before any polish pass.
- [ ] Capture before/after screenshots and a short behavior log. Owner reviews the visible event before it replaces the active track.

### Task 5: Verify the playable slice and decide what to polish

**Files:** Update `README.md`, `TASKS.md`, and dated evidence in `build/`; fix only defects demonstrated by the checks below.

**Interfaces:** Produces a release-gate report with pass/fail/unknown for each platform and race behavior. This report is the input to the separate visual-quality plan.

- [ ] Run a full three-lap race and a restart in Studio. Record lap order, finish rank, event timing, and any console errors.
- [ ] Run a two-client race, including one disconnect and one rematch. Verify both players see the same bridge state and standings; record latency observations.
- [ ] Test actual touch driving and HUD on a phone, and controller input on hardware. If access is unavailable, mark those gates unverified rather than passing them.
- [ ] Repeat Luau compilation, race regression, packaging tests, and installer generation after the final fix; record exact results.
- [ ] Review observations with the owner. Use Jev only to cluster non-sensitive playtest notes and flag uncertain claims; decide from screenshots, recordings, metrics, and player behavior.

## Follow-on plans after this slice

1. **Visual quality bar:** original car and cast concepts in stylized realism / stylized PBR, one finished track corner, lighting/materials/effects/audio, and GT-inspired original garage/results UI; owner approves real Studio renders at desktop and phone size.
2. **First-session and social flow:** playable onboarding, solo time trial, friend party/rematch, analytics funnel, performance budgets.
3. **Commercial release:** durable cosmetic inventory, direct-purchase shop, policy checks, limited launch, dashboards, and rollback. A season pass is a later decision based on return play and production capacity.

Each follow-on subsystem gets its own implementation plan and verification gate. The first-race plan cannot prove commercial success; it establishes the fun and reliability needed to justify the next investment.

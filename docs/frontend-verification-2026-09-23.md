# Loading screen and main menu — 23 September 2026

## Delivered scope

The current opening flow is: four real readiness stages, explicit Enter Garage,
Race/Garage navigation, controls and session preferences, then a server-acknowledged
Race Now handoff. There is no simulated percentage or mandatory loading delay.
Each readiness stage times out after 20 seconds and offers retry. Hidden menu
buttons cannot accept input while booting or while a dialog is open.

The visual treatment uses a dark pit-garage palette, warm yellow accents, strong
motorsport typography, and an original procedural Patchwork vehicle showcase.
The 144-part showcase is a labelled design preview, not an equipped racing vehicle
or the final stylized PBR asset. It uses no downloaded art or third-party models.
Settings control existing ReducedMotion and ImpactFlash attributes for this session.
The showroom camera stops when reduced motion is enabled or a dialog is open.

## Installation and preservation

Four front-end scripts were installed and read back exactly in Studio place
135666456473770: FrontendKit, Showroom, Loading, and MainMenu. Studio was returned
to Edit mode after verification. Local sources and generated packages are saved.
Publication and saving the complete place to Roblox were not performed.

Previous front-end source is in `build/frontend-before-2026-09-23.json` and
`ServerStorage.FrontendBackup_20260923_122438`.

Studio's existing RaceHUD was newer/different from the local RaceHUD. A real Play
session exposed `Enum.TextAlignment.Left`, which aborts that HUD. Only that enum
was changed to `Enum.TextXAlignment.Left`; the remaining Studio HUD was preserved.
Its original source is in `build/StudioRaceHUD.before-enum-fix-2026-09-23.luau` and
`ServerStorage.RaceHUD_BeforeEnumFix_20260923`.

**Do not use a blanket installer to overwrite the current Studio race scripts
until that pre-existing source divergence is reconciled.** Only the four front-end
sources and the targeted HUD enum correction were deployed during this UI stage.
The generated installer includes all local work, including the earlier bridge code,
and is not a snapshot of every current Studio script.

## Evidence

| Check | Result |
| --- | --- |
| Four stages ready, loading still owns input | Pass in Studio Play |
| Enter Garage removes loading and enables menu | Pass via mouse input |
| Garage and Back to Race navigation | Pass via mouse input |
| Settings toggles update player attributes | Pass via mouse input |
| Modal prevents background Race Now | Pass |
| Missing FrontendReady times out with retry | Pass with controlled missing-readiness condition |
| Restored readiness + Retry reaches ready again | Pass |
| Race Now receives server acknowledgement | Pass |
| Menu closes, driving unlocks, player occupies DriverSeat | Pass |
| HUD exists; fresh session client errors | Pass; zero errors after enum correction |
| Desktop layout, 1365 x 768 viewport | Visually inspected and text-fit checks pass |
| iPhone 13 portrait, 388 x 762 viewport | Visually inspected; menu, settings and controls text-fit checks pass |
| iPhone 13 landscape, 749 x 367 viewport | Visually inspected; loading, menu, settings and controls text-fit checks pass |
| Tested selectable buttons at least 44 px high | Pass in checked layouts after increasing compact targets |
| Local Luau compilation | 27 sources pass |
| Local race regressions | 13/13 pass |
| Event policy and lifecycle regressions | Pass |
| Packaging | 2/2 pass; 19 runtime scripts generated |

The reusable observable-state assertions are in `tests/StudioFrontendSmoke.luau`.
The menu screenshot is `build/frontend-menu-preview.png`.
Device simulation used Roblox's documented
[StudioDeviceSimulatorService](https://create.roblox.com/docs/reference/engine/classes/StudioDeviceSimulatorService).
Mouse automation was reliable in the desktop profile; simulated phone taps did
not reliably activate controls through the current automation path. Phone results
above establish layout, not physical touch usability. No physical phone/controller,
multiplayer race, persistent preferences, or published-server behavior was verified.

## Next sequential work

Owner visual review of the opening experience; then a focused pass on the actual
starter vehicle, driving feel, and the first track section. Store, progression,
season pass, friends flow, and durable preferences remain separate future work.

# Rumble Rides car presentation and economy direction

Status: design proposal; economy, purchases and customization are not implemented by this document.

## Visual direction
Retain stylized 3D art. Use believable vehicle proportions, deliberate panel lines, curved body surfaces, readable wheel arches and polished paint, with simplified details and stylized environments. Use original vehicle identities. Exact branded replicas require a separate rights review.

Reference: assets/references/cinematic-car-menu-target.png. Extract the low front camera, headlights, layered forest backdrop, restrained navigation and large race/practice buttons. The eventual animated menu should display the actual owned car with its saved paint and parts. Avoid fake balance or level labels. Maintain readable mobile controls, controller focus and reduced-motion behavior.

## Proposed player loop
Starter car -> complete races -> earn Race Credits -> buy cars or performance upgrades -> enter appropriate performance classes. Reward completion as well as placement and clean driving. Balance prices through measured race duration and playtests, not arbitrary grinding targets.

Customization: color picker and presets; paint finishes; wheel styles; decals; body kits. Separate visual parts from parts affecting handling. Preview before purchase and persist ownership and equipped configuration.

## Proposed business model
Free entry. Race Credits buy performance upgrades. Robux offers optional cosmetic liveries, special finishes, garage themes and private race servers. No paid speed advantage in competitive racing. Race Credits are gameplay currency, not withdrawable cash.

Creator revenue comes from eligible Roblox purchases and programs, with eligible Earned Robux exchanged through DevEx. Roblox eligibility and applicable fees/rates govern payouts; revenue is not guaranteed. Sources: https://create.roblox.com/docs/production/monetization and https://en.help.roblox.com/hc/en-us/articles/203314100-Developer-Exchange-DevEx-Overview-How-to-Submit-Requirements

## First implementation milestone
One polished original starter car, configurable paint, one earnable upgrade and a complete race-to-garage loop. Server validates race completion and upgrade costs, persists balances/ownership, and prevents duplicate rewards. Paid products follow only after persistence and purchase-receipt handling are verified.

## Blender skills installation
Installed all 94 skills from arjun988/blender-skills commit 8f778d2405a214b508d4c7d80742be8e43acdd52 into the Codex skills directory, including shared references. Verified installed contents against the pinned repository archive. The installation does not itself change game assets or the open Blender scene.

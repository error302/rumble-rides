# Rumble Rides: Chaos Cup — design proposal

Status: draft for owner review, 23 September 2026. This document defines a direction and release gates. It is not proof that the game is published, multiplayer-ready, or commercially successful.

## Product promise

Rumble Rides is an original Roblox arcade racing show. Players drive expressive machines through short, close races. A clearly announced **Rumble Moment** changes one part of the circuit, creating a chance to take a risk, outdrive a rival, or make a comeback. The player can understand why they won or lost and wants to race again with friends.

The intended audience is players who want instantly readable driving, funny competition, and visible self-expression. The first public version supports mobile, desktop, and controller only after each has been played on real hardware. Success is measured by first-race completion, repeat races, return visits, intentional friend play, performance, and player feedback; revenue follows a game people choose to keep playing.

## Original world and story

The Chaos Cup is a traveling race show visiting districts built by unusual garage crews. Each district has a machine that shapes its circuit. The season-one rivalry begins when an old Cup trophy resurfaces and a showy demolition crew challenges everyone to win it. The player joins as a new independent racer, earns recognition from crews, and discovers that the trophy is a key to the abandoned Grand Garage. The Cup finale opens that garage as a social gathering place for all players. Story is told in short arrival scenes, race introductions, track events, and results; no long mandatory dialogue delays a first race.

Proposed original cast, subject to visual and naming review:

| Crew | Lead | Silhouette and machine | Personality and race function |
| --- | --- | --- | --- |
| Patchwork | Pip | Small round mechanic, tall goggles, spring-backed buggy | Welcoming guide; demonstrates recovery and risk-taking. |
| Spark Union | Nia | Sharp lightning silhouette, turbine roadster | Skillful rival; teaches clean lines and drift timing. |
| Night Shift | Moth | Lantern cape shape, folding-panel racer | Knows shortcuts; hints at upcoming track changes. |
| Ironhowl | Brass | Broad theatrical silhouette, comic demolition machine | Season-one rival who turns losses into funny spectacle. |

These are narrative characters, not mandatory player avatars. Players retain Roblox avatar identity and customize their own vehicle. All publicly released names, likenesses, models, audio, and promotional art must be original or licensed. Existing Wacky Races-inspired assets are prototypes for internal evaluation, not a public-release roster.

## Three design pillars

1. **Driving is satisfying before items.** Immediate steering response, readable drift, stable landings, useful braking, and fast recovery. A skilled player can take a better line and win.
2. **Chaos has readable counterplay.** A Rumble Moment is signaled in advance by the world, HUD, and sound. It affects a shared track feature and offers a choice, never a hidden punishment. Items have visible tells, limited disruption, and a way to recover.
3. **Rivals make each race a story.** Close finishes, near misses, shortcuts, harmless slapstick, and friend rematches matter more than a large empty map or a long grind.

## First-session and repeat loop

On first join, the player sees a car and a prominent Race action. A brief playable drive teaches steering and drift through the first corner; an explanation is shown only where needed. The first race introduces one Rumble Moment. Results show place, a personal improvement, an earned cosmetic-progress reward, and a clear Race Again / Join Friends choice. Do not interrupt this flow with a store prompt.

The repeat loop is: race → improve a line or discover a route → celebrate and earn progress → customize → rematch or invite. Solo time trial keeps the game useful when a server is quiet. Public races and friend parties are the social center. A compact garage paddock supports practice and meeting others without delaying entry into a race.

## Race rules and launch content

- Short circuit races with an initial target of roughly 2–4 minutes, tuned through playtests rather than fixed from this document.
- Up to eight players only if network and device tests prove it stable. Fewer-player races remain fun; solo time trial is always available.
- Server verifies checkpoints, laps, item grants, and results. Client-side vehicle feel is tested under realistic network delay.
- Launch with one finished signature district and a meaningful alternate layout, two balanced vehicle silhouettes, three to four items, and one Rumble Moment type. Expand only after these are fun and reliable.
- First proposed district: **Grand Garage / Scrapline**. Its signature Rumble Moment is a crane swinging a bridge between a safer outside line and a shorter, harder inside line. Visual warning, countdown, and collision state must agree for every racer.
- Existing Glacier Gauntlet remains prototype material until it receives the same art and play quality bar.

## Art, graphics, animation, and audio

Visual identity: **stylized realism / stylized PBR**, adapted for Roblox. Use Fortnite's broad visual principle—exaggerated silhouettes and saturated art direction supported by believable material response and carefully controlled lighting—without copying its characters, assets, textures, or UI. Rumble Rides adds kinetic Saturday-morning slapstick and original outrageous machines. Cars have readable silhouettes, chunky mechanical forms, strong color grouping by district, layered metal/rubber/paint materials, expressive exhaust and suspension, and oversized but legible track machinery. Restrained, well-placed effects amplify impacts and speed; the road and upcoming hazards remain readable on a phone. The first quality-bar scene must be compared on low-end mobile and desktop, with effects scaled to device capability.

Make one final-quality slice before mass production: one car and driver, one track corner with landmark, one Rumble Moment, one item effect, one menu screen, one results screen, and a sound pass. Review this slice in a thumbnail, at actual phone size, and in motion. Every new asset follows a shape-language sheet, palette, material library, naming rules, and measured device budgets established from this slice.

Audio supplies much of the comedy: engine voices, mechanical warnings, impact punctuation, crowd reactions, and a short recognizable Cup theme. Warnings remain distinguishable when music is lowered. Provide separate music, effects, and motion/flash settings.

## Interface and controls

Borrow the **principle** of Gran Turismo's polished world-map/garage flow: a clear place for racing, vehicle ownership, events, and progress. Create original graphics, typography, layout, iconography, and animation for Rumble Rides. The garage is calm and precise; the race HUD is energetic but minimal.

Primary navigation: **Race, Garage, Cup, Friends**. The shop becomes visible after the player understands the game, never the first screen's main action. A selected car is the visual hero. Buttons describe actions plainly. Results explain what happened and offer an immediate rematch.

Mobile landscape is the design baseline; desktop and controller receive adapted layouts, not stretched phone UI. Respect Roblox safe areas and touch control zones. Support focus navigation, input-specific hints, readable text, non-color-only warnings, reduced flash, and adjustable effects. Test actual finger and controller play before claiming support.

## Progression and monetization

All competitive cars share a balanced performance envelope. New vehicle bodies, paint, decals, wheels, horns, driver reactions, podium animations, and garage decorations express identity. Earnable cosmetics must look desirable. The shop starts with direct, clearly described cosmetic purchases after the core game has proven retention. No paid speed, paid item advantage, or paid random crates in the initial release.

Do not launch a season pass with the prototype. Once the team can deliver recurring content and retention supports it, test a Cup season with a free reward track and an optional paid cosmetic track. Promise only content that is ready or can be reliably delivered. Purchases and entitlements require server-side receipt handling, durable saves, and recovery tests. Review current Roblox policies before release.

## Production and release gates

1. **Identity gate:** owner approves original cast, visual references, and the final-quality slice; audit existing assets for IP issues.
2. **Handling gate:** compare playable grip, drift, camera, and recovery variants on phone, PC, and controller. Owner selects feel after play, not from a document.
3. **Vertical slice gate:** one complete race with stable results, one track event, finished art/audio/UI, and a repeat-race flow. Verify real two-client racing and poor-network behavior.
4. **Private playtest gate:** observe unfamiliar players without coaching. Fix confusion, early exits, control problems, unreadable hazards, and unfair-feeling losses. Record device and crash data.
5. **Limited public release gate:** verify saved data, purchases if enabled, content ownership, moderation/safety settings, performance, and rollback. Compare D1/D7, session time, first-race funnel, and co-play with relevant Creator Analytics benchmarks when available.
6. **Live operation:** review feedback and analytics after each update; prioritize reliability, onboarding, and driving feel before new content. Use experiments only when enough traffic supports meaningful comparison.

There is no calendar promise or revenue forecast until capacity, test results, and an operating budget are known.

## Work division: Codex and Jev

Codex owns creative direction, architecture, implementation, debugging, numerical checks, Studio/Blender verification, safety-critical judgments, and final release recommendations. Jev receives compact, non-sensitive evidence for repeated narrow decisions: cluster playtest feedback, classify bug reports, rank candidate issues against explicit criteria, check claims against supplied sources, and flag uncertain completion claims. Batch related independent questions where useful; preserve raw evidence and probabilities. A Jev score never substitutes for real players, device tests, source review, or owner approval. If rate-limited or unavailable, continue directly and record that fact.

## Evidence and references

- Current project state: `README.md`, `TASKS.md`, `GAME_DESIGN.md`, and previews under `build/`. The current menu and Glacier track are prototypes; touch driving, two-client races, full three-lap play, and published-server behavior remain to be verified.
- Roblox discovery and analytics: https://create.roblox.com/docs/discovery and https://create.roblox.com/docs/production/analytics
- Roblox mobile and adaptive UI: https://create.roblox.com/docs/production/game-design/design-for-roblox and https://create.roblox.com/docs/production/publishing/adaptive-design
- Roblox monetization and IP: https://create.roblox.com/docs/production/monetization and https://create.roblox.com/docs/ip-licensing/creators
- Gran Turismo's world-map/garage structure as interaction reference, not an asset or layout source: https://www.gran-turismo.com/us/news/00_1796083

# Rumble Rides — approved visual direction

The user's September 23 correction supersedes the earlier yellow/teal slogan-led Chaos Cup presentation. The supplied Gran Turismo 7 screenshots are the visual benchmark for loading, menu composition, racing instruments, camera framing and circuit presentation. This is a premium motorsport presentation for an accessible Roblox racer.

## Opening screens

Use cinematic automotive imagery as the main visual. Keep the interface restrained: charcoal, silver/white typography, fine separators, a small red accent and clear controls. No giant joke slogans or blocky buggy showroom. Top information and bottom navigation should leave the car visible. Display only functional modes; do not invent credits, car statistics, rewards, tuning menus or collection progress.

Installed opening artwork: `assets/cinematic/garage-concept.png`, generated using the built-in image-generation tool, uploaded as `rbxassetid://106943182362288`. This is concept artwork, not a claim that the pictured car is already playable.

Artwork prompt: premium automotive game background, original unbranded silver endurance coupe with a crimson stripe, sculpted fenders, dark canopy, five-spoke wheels, splitter and restrained rear wing; low three-quarter camera in a dark pit garage at blue hour, alpine mountains outside; realistic paint, rubber, metal and glass, softbox lighting, subdued reflections, clear space for navigation. No text or logos baked into the picture.

## Race presentation

### Supplied gameplay reference — September 24

Reference preserved at `assets/references/gt7-gameplay-target.png`. This is the
user's supplied visual reference, not an asset to publish inside Rumble Rides.
It establishes the in-race quality target, beyond the cinematic menu.

The image uses a low forward road-level view with no player car visible, a long
clear view into the corner, and nearby opponents establishing speed and scale.
Match that composition with an additional bumper camera; retain chase views as
options. A rear-view strip appears at the top center. Its implementation needs
a separate rendering/performance investigation, not a static decorative image.

The environment is a sunny, wooded mountain circuit: dense irregular conifers,
grassy banks, exposed rock, layered vegetation, dark asphalt with fine aggregate
and tire wear, continuous metal barriers and clearly painted curbs. This is a
closer target than the existing sparse snowy mountain presentation. Prioritize
the visible foreground road and vegetation density before distant mountains.

Cars have convincing GT proportions, low bodies, wide wheels, substantial rear
wings, recognizable lamps and realistic paint/glass/rubber response. Original
Rumble Rides models should meet that silhouette and material standard. Menu
artwork does not count as a finished vehicle asset.

HUD reference: translucent position/lap at upper left, compact standings below,
thin white circuit outline upper right, floating timer near upper center and a
large low central speed reading with fine circular instruments. Use white with
small red highlights instead of teal cards. Keep the road ahead clear. Current
chassis has measured speed but no simulated gearbox/RPM/fuel model: do not fill
matching-looking gauges with invented telemetry. Opponent labels should represent
actual racers; do not create fake competition to imitate the screenshot.

First acceptance image: actual Studio gameplay from the new low camera, looking
into one finished wooded corner with the imported hero car visible in chase
view as a second comparison. Review asphalt, barriers, foliage, car materials,
camera and HUD together. Verify motion and mobile performance before repeating
the assets around the course. A menu screenshot or external render does not
satisfy this gameplay acceptance check.

Road ahead remains the focus. Position/standings sit at upper left, lap/time centrally, actual circuit map at upper right, measured speed and drive direction low in the frame. Keep speed units physically defined. Don't display invented engine RPM or gear telemetry. Camera has Chase/Wide/Low presets, smooth bounded FOV and reduced-motion support. Phone controls need independent thumb zones and at least 44-pixel targets.

## Circuit

Glacier Gauntlet is being developed as an alpine club circuit, retaining its route and five checkpoint rules. Road surface, drainage/runoff, curbs, guardrail, pit complex, spectator infrastructure, vegetation and mountain silhouettes must feel like one place. Avoid giant wedge ice blocks, neon road borders, toy trees, floating road pieces and glowing spawn platforms. Lighting should support material depth without obscuring the next turn.

The installed circuit infrastructure and terrain are a stronger environment base, not final Blender asset quality. Driving verification and art review remain distinct.

## Blender production brief

1. Model one hero coupe matching the installed concept image's silhouette and proportions. Treat the image as the visual target, not a finished engineering blueprint. Separate body, glazing, wheels, brake assemblies, interior, lights and aero parts.
2. Build readable paint, rubber, brushed metal, carbon trim and glass materials. Bake details for Roblox; provide texture atlases and collision geometry separate from visuals. Establish LODs and measured mobile budgets before scaling the asset roster.
3. Make a modular circuit kit: Armco with posts/end caps, tire barriers, pit fascia/garage bays, grandstand seating/supports, floodlights, curbs, drainage and track signs. Add natural alpine firs, rocks and varied mountain silhouettes.
4. Use a shared metres/studs conversion, named pivots and wheel axes. Align the visual vehicle to the existing chassis and validate driver seating, camera obstruction, wheel rotation and ground clearance in Studio.
5. First review should show the hero car, one finished corner and the pit/start area under the installed lighting, on desktop and an actual phone. Keep the existing prototype available until the replacement is tested.

Jev may assess a small supplied asset checklist or reference comparison if available. Modeling, implementation, numerical budgets and final visual review stay with Codex. Blender was running on this computer during this pass, but a callable Blender MCP tool was not exposed.

## Test-view requirement

The normal Studio test view must open without a cropped phone simulation. For device testing use Fit to Window in both the Edit and active Client simulator state. Full-screen artwork extends behind device insets; buttons and text use the safe content rectangle. A viewport screenshot alone does not prove that Studio's entire editor pane is fitted.

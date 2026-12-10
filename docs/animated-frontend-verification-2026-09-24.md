# Animated front end, music and controller follow-up

Installed CircuitMotion, Soundtrack, Loading and MainMenu; backed up existing
sources in ServerStorage.AnimatedFrontendBefore_1790201228 and verified exact
source readback. Full installer generated only, not run against live server code.

CircuitMotion renders an actual ViewportFrame sculpture with orbiting camera and
moving red marker. It is decorative, not a representation of the current race
route. Loading, menu and settings mount separate instances. Reduced Motion stops
the movement; destroying loading disconnects its render listener.

Live checks: loading camera changed over 0.4 seconds; first music asset loaded
and played (171.68 seconds, menu volume 0.16). Clicking the settings music toggle
set MusicEnabled false and volume zero; Reduced Motion froze the settings camera.
No client errors were recorded. The music playlist uses free Creator Store rock
search candidates Emotional Thunder (140150120541456), Inner Storm
(140101756508377), and Rise of Strength (139672639644481), DistrokidOfficial.
Only the first track's availability/playback was verified. Listening review of
genre suitability and subsequent tracks remains pending; mute is session-local.

Controller: existing RT/LT throttle/brake, left-stick steering, A drift, X item,
Y camera retained. Menu directional focus now includes Controls in the horizontal
navigation; Settings links Motion -> Flash -> Music -> Back. B closes dialogs;
connected-gamepad input selects a default control. Synthetic Studio ButtonA input
did not activate the loading control and reported Keyboard as the last input
type, even when explicitly focused. This is not evidence of physical-controller
success. An actual connected controller test remains required.

Local: 38 Luau sources compile; 13 race regressions, event rules/lifecycle and
display checks pass. Two packaging checks and ten layout regressions pass.
The new settings layout uses 44-pixel toggles; physical phone testing is pending.

Circuit proposal: docs/concepts/woodland-circuit.svg, informed by the user's
preserved circuit-layout-ideas.png. Proposal only; route/checkpoints not changed.

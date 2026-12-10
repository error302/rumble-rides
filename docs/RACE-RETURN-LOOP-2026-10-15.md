# Race results and garage return

Implemented and installed in the verified Rumble Rides Studio place.

- HUD has a Leave Race / Garage button. M and gamepad B request the same server-confirmed return.
- Server removes checkpoint eligibility, cancels an empty countdown, releases the car/grid slot, returns the character to the paddock, and acknowledges before the menu opens.
- Finished races retain results instead of forcing a new countdown. An explicit Join Grid starts the next session.
- Late joins are rejected while a race/countdown is active. A second state check after asynchronous vehicle spawning closes the overlapping-join window; that final guard is source-reviewed and installed, not multiplayer verified.
- Returning after a finish shows the earned position and final time in the menu. No currency or persistent progression is implied by this result display.

## Verification

All 71 Luau files compile. Sixteen race regressions pass, including no forced restart, explicit rejoin, timeout, withdrawal during countdown, and loss of checkpoint eligibility. Driving-input and display tests also pass.

Live Studio: entered the race through actual UI, returned with M, joined again, and returned using the HUD button. Menu enabled, HUD disabled, RaceReady false, no remaining player car. The Studio emulator offsets synthetic pointer coordinates; an initial top-left instance-path click missed the button. A temporary pointer probe established the actual hit location and the successful button activation. The probe existed only during Play and was discarded on Stop.

Controlled finish integration: a temporary server Script invoked the real CheckpointService in order for three laps. This is synthetic checkpoint progression, not physical driving. It produced a Finished state and a 6.933-second synthetic result, remained Finished beyond the former intermission, then returned P1 and that time to the menu. Client error history was empty. No live progression currency was awarded. An earlier command-context require had no active progress; the server Script test was used to access the actual runtime module state.

Backup: `ServerStorage.ReturnLoopBackup_1792087971`. Studio was left in Edit mode. No place publication or confirmed persistent save. Full driven laps, touch/controller hardware, concurrent clients, and persistence remain unverified.

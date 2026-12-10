# Studio verification — October 15

Target: Rumble Rides, place 135666456473770. Connected Studio ID during this pass: 88749422-6133-4659-94a3-c8bf893f137b. Re-enumerate before future calls.

## Applied in edit mode

- Seventeen selected runtime scripts/modules installed, with originals cloned to `ServerStorage.RacingSourceBackup_1792086546`. Preserved Studio-only SoundController and restored its sound configuration in local Config. The generated installer is refreshed but was not blanket-run against the place.
- Woodland road-underlay correction completed. Previous terrain preserved in `ServerStorage.WoodlandUnderlayCorrection_1792086579.TerrainBeforeCorrection`.
- Nine overlapping runoff/curb sections archived to `ServerStorage.WoodlandCorridorBeforeRepair_1792087266`, rather than deleted.
- Localized voxel cuts cleared remaining terrain intersections. Backup: `ServerStorage.TerrainVergeRepair_1792087539`. Reusable source: `RepairWoodlandTerrainClearance.luau`.
- Menu circuit card and map title now read active course metadata rather than advertise the default Apex Bay definition. These final metadata changes were applied after the startup smoke test; rerun the UI test to confirm their rendered result.

## Observed evidence

- Inspected start-straight screenshot after correction: asphalt no longer covered in decorative grass.
- All 423 road segments sampled at nine points: 3,807 surface/clearance probes, zero missing road samples. Initial check found 20 obstruction samples; after archiving overlapping sections the count was zero. The check permits normal curb lips up to 0.3 studs.
- Additional high-origin terrain raycasts detected intersections missed by the short headroom rays. After localized repairs: 3,807 terrain probes, zero penetrations above 0.05 studs; highest terrain sample was 0.4077 studs below its nominal road surface. These are sampled checks, not proof of every triangle or vehicle path.
- Started Play, clicked the actual loading Continue button, inspected the menu, and clicked Join Grid. Player was seated in `Vehicle_ronin_716.DriverSeat`; race state reached Racing; HUD showed position 1/1, lap 1/3, elapsed time and the circuit outline. Client LogService error history was empty at that check.
- Held W through the input tool: chassis speed 110.1296 studs/second and HUD read 111 km/h. Released W and stopped Play. This proves short acceleration and speed display, not a complete lap or steering balance.
- Inspected race screenshot: detailed coupe visible, driving HUD and touch dock present. It remains a development-quality environment, not Gran Turismo parity.

## Remaining verification

Studio is left in Edit mode. No publication or confirmed disk/cloud save was performed. Save the place through Studio to retain edit-time work. Full laps, all corner sightlines, mobile touch hardware, controller hardware, multiple clients, race finishes, persistent progression, and production performance remain unverified. Cars/operators from the Blender pass are still separate prototype assets.

The first clearance-only pass was insufficient. Future audits must retain both full-height terrain sampling and visual review in addition to short collision probes.
